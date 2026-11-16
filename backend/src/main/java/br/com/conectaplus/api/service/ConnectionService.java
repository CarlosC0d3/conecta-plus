package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.ConnectionView;
import br.com.conectaplus.api.api.ApiDtos.InteractionItemView;
import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import br.com.conectaplus.api.domain.ConnectionRequest;
import br.com.conectaplus.api.domain.ConnectionStatus;
import br.com.conectaplus.api.domain.Message;
import br.com.conectaplus.api.domain.Notification;
import br.com.conectaplus.api.domain.Profile;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.repository.ConnectionRequestRepository;
import br.com.conectaplus.api.repository.MessageRepository;
import br.com.conectaplus.api.repository.NotificationRepository;
import br.com.conectaplus.api.repository.UserAccountRepository;
import br.com.conectaplus.api.repository.UserBlockRepository;
import java.time.LocalDate;
import java.time.Period;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class ConnectionService {
    private final ConnectionRequestRepository connections;
    private final UserAccountRepository users;
    private final NotificationRepository notifications;
    private final MessageRepository messages;
    private final UserBlockRepository blocks;

    public ConnectionService(
            ConnectionRequestRepository connections,
            UserAccountRepository users,
            NotificationRepository notifications,
            MessageRepository messages,
            UserBlockRepository blocks) {
        this.connections = connections;
        this.users = users;
        this.notifications = notifications;
        this.messages = messages;
        this.blocks = blocks;
    }

    @Transactional(readOnly = true)
    public List<ConnectionView> list(UUID userId) {
        return connections.findByRequesterIdOrRecipientIdOrderByCreatedAtDesc(userId, userId).stream()
                .filter(c -> !isBlocked(userId, c))
                .map(connection -> toView(connection, userId))
                .toList();
    }

    @Transactional(readOnly = true)
    public List<ConnectionView> listAccepted(UUID userId) {
        return connections.findByRequesterIdOrRecipientIdOrderByCreatedAtDesc(userId, userId).stream()
                .filter(c -> c.getStatus() == ConnectionStatus.ACCEPTED)
                .filter(c -> !isBlocked(userId, c))
                .map(connection -> toView(connection, userId))
                .toList();
    }

    @Transactional(readOnly = true)
    public List<ConnectionView> listRequests(UUID userId) {
        return connections.findByRequesterIdOrRecipientIdOrderByCreatedAtDesc(userId, userId).stream()
                .filter(c -> c.getStatus() == ConnectionStatus.PENDING && c.getRecipient().getId().equals(userId))
                .filter(c -> !isBlocked(userId, c))
                .map(connection -> toView(connection, userId))
                .toList();
    }

    @Transactional(readOnly = true)
    public List<InteractionItemView> getInteractionHistory(UUID userId) {
        List<ConnectionRequest> userConns = connections.findByRequesterIdOrRecipientIdOrderByCreatedAtDesc(userId, userId);
        List<InteractionItemView> items = new java.util.ArrayList<>();

        for (ConnectionRequest conn : userConns) {
            if (isBlocked(userId, conn)) continue;
            boolean incoming = conn.getRecipient().getId().equals(userId);
            UserAccount other = incoming ? conn.getRequester() : conn.getRecipient();
            String otherName = other.getProfile() != null ? other.getProfile().getFullName() : "Membro Conecta+";
            String otherAvatar = (other.getProfile() != null && other.getProfile().getAvatarUrl() != null && !other.getProfile().getAvatarUrl().isBlank())
                    ? other.getProfile().getAvatarUrl()
                    : "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&q=80&w=250";

            if (conn.getStatus() == ConnectionStatus.ACCEPTED) {
                items.add(new InteractionItemView(
                        conn.getId(),
                        "CONNECTION_ACCEPTED",
                        "Conexão com " + otherName,
                        "Conexão confirmada para troca de saberes e aprendizagem mútua.",
                        other.getId(),
                        otherName,
                        otherAvatar,
                        conn.getCreatedAt(),
                        conn.getCreatedAt() != null ? conn.getCreatedAt().toString().substring(0, 10) : ""));
            } else if (conn.getStatus() == ConnectionStatus.PENDING) {
                items.add(new InteractionItemView(
                        conn.getId(),
                        incoming ? "REQUEST_RECEIVED" : "REQUEST_SENT",
                        incoming ? "Solicitação de " + otherName : "Solicitação para " + otherName,
                        conn.getMessage() != null && !conn.getMessage().isBlank() ? conn.getMessage() : "Interesse em compartilhar experiências e conhecimentos.",
                        other.getId(),
                        otherName,
                        otherAvatar,
                        conn.getCreatedAt(),
                        conn.getCreatedAt() != null ? conn.getCreatedAt().toString().substring(0, 10) : ""));
            }
        }
        return items;
    }

    @Transactional
    public ConnectionView request(UUID requesterId, UUID recipientId, String message) {
        if (requesterId.equals(recipientId)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Não é possível solicitar conexão com o próprio perfil.");
        }
        if (blocks.existsByBlockerIdAndBlockedId(requesterId, recipientId)
                || blocks.existsByBlockerIdAndBlockedId(recipientId, requesterId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Não é possível interagir com este usuário.");
        }

        UserAccount requester = findUser(requesterId);
        UserAccount recipient = findUser(recipientId);
        var existing = connections.findByRequesterIdAndRecipientId(requesterId, recipientId)
                .or(() -> connections.findByRecipientIdAndRequesterId(requesterId, recipientId));
        if (existing.isPresent()) {
            ConnectionRequest prior = existing.get();
            if (prior.getStatus() != ConnectionStatus.REJECTED) {
                throw new ResponseStatusException(HttpStatus.CONFLICT, "Já existe uma solicitação ou conexão entre estes perfis.");
            }
            connections.delete(prior);
            connections.flush();
        }

        ConnectionRequest connection = connections.save(new ConnectionRequest(requester, recipient, message));
        notifications.save(new Notification(
                recipient,
                "CONNECTION_REQUEST",
                requester.getProfile().getFullName() + " enviou uma solicitação de conexão."));
        return toView(connection, requesterId);
    }

    @Transactional
    public ConnectionView respond(UUID connectionId, UUID recipientId, ConnectionStatus status) {
        if (status != ConnectionStatus.ACCEPTED && status != ConnectionStatus.REJECTED) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Escolha aceitar ou recusar a solicitação.");
        }
        ConnectionRequest connection = connections.findById(connectionId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Solicitação não encontrada."));
        if (!connection.getRecipient().getId().equals(recipientId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Somente quem recebeu pode responder à solicitação.");
        }
        if (connection.getStatus() != ConnectionStatus.PENDING) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Esta solicitação já foi respondida.");
        }
        connection.setStatus(status);
        String message = status == ConnectionStatus.ACCEPTED
                ? connection.getRecipient().getProfile().getFullName() + " aceitou sua solicitação de conexão."
                : connection.getRecipient().getProfile().getFullName() + " respondeu à sua solicitação de conexão.";
        notifications.save(new Notification(connection.getRequester(), status == ConnectionStatus.ACCEPTED ? "CONNECTION_ACCEPTED" : "CONNECTION_REJECTED", message));
        return toView(connection, recipientId);
    }

    public ConnectionRequest requireAccepted(UUID connectionId, UUID userId) {
        ConnectionRequest connection = connections.findById(connectionId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Conexão não encontrada."));
        boolean participant = connection.getRequester().getId().equals(userId)
                || connection.getRecipient().getId().equals(userId);
        if (!participant) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Você não participa desta conexão.");
        }
        if (connection.getStatus() != ConnectionStatus.ACCEPTED) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "O chat fica disponível depois que a solicitação for aceita.");
        }
        return connection;
    }

    private boolean isBlocked(UUID userId, ConnectionRequest c) {
        UUID otherId = c.getRequester().getId().equals(userId) ? c.getRecipient().getId() : c.getRequester().getId();
        return blocks.existsByBlockerIdAndBlockedId(userId, otherId)
                || blocks.existsByBlockerIdAndBlockedId(otherId, userId);
    }

    private UserAccount findUser(UUID userId) {
        return users.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Perfil não encontrado."));
    }

    private ConnectionView toView(ConnectionRequest connection, UUID viewerId) {
        boolean incoming = connection.getRecipient().getId().equals(viewerId);
        UserAccount other = incoming ? connection.getRequester() : connection.getRecipient();
        Profile otherProfile = other.getProfile();

        int age = otherProfile.getBirthDate() != null
                ? Period.between(otherProfile.getBirthDate(), LocalDate.now()).getYears()
                : 55;
        String avatar = (otherProfile.getAvatarUrl() != null && !otherProfile.getAvatarUrl().isBlank())
                ? otherProfile.getAvatarUrl()
                : "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&q=80&w=250";

        Optional<Message> lastMsg = messages.findTopByConnectionIdOrderByCreatedAtDesc(connection.getId());
        String lastMsgContent = lastMsg.map(Message::getContent).orElse("");
        String lastMsgTime = lastMsg.map(m -> m.getCreatedAt().toString().substring(11, 16)).orElse("");
        int unread = (int) messages.countByConnectionIdAndSenderIdNotAndReadAtIsNull(connection.getId(), viewerId);

        String connectedSince = connection.getCreatedAt() != null
                ? connection.getCreatedAt().toString().substring(0, 10)
                : "";

        ProfileView otherProfileView = ApiMapper.profile(other);

        return new ConnectionView(
                connection.getId(),
                other.getId(),
                otherProfile.getFullName(),
                otherProfile.getCity(),
                avatar,
                age,
                connection.getStatus(),
                incoming,
                connection.getMessage(),
                connection.getCreatedAt(),
                connectedSince,
                lastMsgContent,
                lastMsgTime,
                unread,
                incoming ? otherProfileView : null,
                otherProfileView);
    }
}
