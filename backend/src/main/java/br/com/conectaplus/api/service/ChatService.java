package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.ConversationView;
import br.com.conectaplus.api.api.ApiDtos.MessageBody;
import br.com.conectaplus.api.api.ApiDtos.MessageView;
import br.com.conectaplus.api.domain.ConnectionRequest;
import br.com.conectaplus.api.domain.ConnectionStatus;
import br.com.conectaplus.api.domain.Message;
import br.com.conectaplus.api.domain.Notification;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.domain.UserBlock;
import br.com.conectaplus.api.repository.ConnectionRequestRepository;
import br.com.conectaplus.api.repository.MessageRepository;
import br.com.conectaplus.api.repository.NotificationRepository;
import br.com.conectaplus.api.repository.UserAccountRepository;
import br.com.conectaplus.api.repository.UserBlockRepository;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class ChatService {
    private final ConnectionService connectionService;
    private final ConnectionRequestRepository connectionRepository;
    private final MessageRepository messages;
    private final UserAccountRepository users;
    private final NotificationRepository notifications;
    private final UserBlockRepository blocks;

    public ChatService(
            ConnectionService connectionService,
            ConnectionRequestRepository connectionRepository,
            MessageRepository messages,
            UserAccountRepository users,
            NotificationRepository notifications,
            UserBlockRepository blocks) {
        this.connectionService = connectionService;
        this.connectionRepository = connectionRepository;
        this.messages = messages;
        this.users = users;
        this.notifications = notifications;
        this.blocks = blocks;
    }

    @Transactional
    public List<MessageView> list(UUID userId, UUID connectionId) {
        connectionService.requireAccepted(connectionId, userId);
        List<Message> allMessages = messages.findByConnectionIdOrderByCreatedAtAsc(connectionId);

        // Marca mensagens do outro participante como lidas
        for (Message msg : allMessages) {
            if (!msg.getSender().getId().equals(userId) && msg.getReadAt() == null) {
                msg.markRead();
            }
        }

        return allMessages.stream()
                .map(msg -> toView(msg, userId))
                .toList();
    }

    @Transactional
    public MessageView send(UUID userId, UUID connectionId, MessageBody request) {
        ConnectionRequest connection = connectionService.requireAccepted(connectionId, userId);
        UserAccount sender = users.getReferenceById(userId);
        UserAccount recipient = connection.getRequester().getId().equals(userId)
                ? connection.getRecipient()
                : connection.getRequester();

        if (blocks.existsByBlockerIdAndBlockedId(userId, recipient.getId())
                || blocks.existsByBlockerIdAndBlockedId(recipient.getId(), userId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Não é possível trocar mensagens com este usuário.");
        }

        String text = request.messageText();
        if (text == null || text.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "O conteúdo da mensagem não pode ser vazio.");
        }

        Message message = messages.save(new Message(connection, sender, text));
        notifications.save(new Notification(
                recipient,
                "MESSAGE",
                sender.getProfile().getFullName() + " enviou uma mensagem no chat."));
        return toView(message, userId);
    }

    @Transactional(readOnly = true)
    public List<ConversationView> listConversations(UUID userId) {
        List<ConnectionRequest> accepted = connectionRepository.findByRequesterIdOrRecipientIdOrderByCreatedAtDesc(userId, userId).stream()
                .filter(c -> c.getStatus() == ConnectionStatus.ACCEPTED)
                .toList();

        List<ConversationView> result = new ArrayList<>();
        for (ConnectionRequest conn : accepted) {
            UserAccount other = conn.getRequester().getId().equals(userId) ? conn.getRecipient() : conn.getRequester();
            if (blocks.existsByBlockerIdAndBlockedId(userId, other.getId())
                    || blocks.existsByBlockerIdAndBlockedId(other.getId(), userId)) {
                continue;
            }

            Optional<Message> last = messages.findTopByConnectionIdOrderByCreatedAtDesc(conn.getId());
            int unread = (int) messages.countByConnectionIdAndSenderIdNotAndReadAtIsNull(conn.getId(), userId);

            String lastText = last.map(Message::getContent).orElse("Conexão aceita! Inicie a conversa.");
            String time = last.map(m -> m.getCreatedAt().toString().substring(11, 16)).orElse("");

            result.add(new ConversationView(
                    conn.getId().toString(),
                    ApiMapper.profile(other),
                    lastText,
                    time,
                    unread));
        }
        return result;
    }

    private MessageView toView(Message message, UUID currentUserId) {
        boolean isMe = message.getSender().getId().equals(currentUserId);
        return MessageView.of(
                message.getId(),
                message.getSender().getId(),
                message.getSender().getProfile().getFullName(),
                message.getContent(),
                message.getCreatedAt(),
                isMe,
                message.getReadAt());
    }
}
