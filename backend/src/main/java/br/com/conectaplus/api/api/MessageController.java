package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.ConversationView;
import br.com.conectaplus.api.api.ApiDtos.MessageBody;
import br.com.conectaplus.api.api.ApiDtos.MessageView;
import br.com.conectaplus.api.service.ChatService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/messages")
@Tag(name = "Mensagens e Chat", description = "Endpoints de comunicação direta e conversas")
public class MessageController {
    private final ChatService chatService;

    public MessageController(ChatService chatService) {
        this.chatService = chatService;
    }

    @GetMapping("/conversations")
    @Operation(summary = "Listar todas as conversas ativas do usuário")
    public List<ConversationView> listConversations(@AuthenticationPrincipal UUID userId) {
        return chatService.listConversations(userId);
    }

    @GetMapping("/{conversationId}")
    @Operation(summary = "Listar mensagens de uma conversa específica")
    public List<MessageView> listMessages(
            @AuthenticationPrincipal UUID userId,
            @PathVariable UUID conversationId) {
        return chatService.list(userId, conversationId);
    }

    @PostMapping("/{conversationId}")
    @Operation(summary = "Enviar mensagem em uma conversa")
    public MessageView sendMessage(
            @AuthenticationPrincipal UUID userId,
            @PathVariable UUID conversationId,
            @Valid @RequestBody MessageBody request) {
        return chatService.send(userId, conversationId, request);
    }
}
