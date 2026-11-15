package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.MessageBody;
import br.com.conectaplus.api.api.ApiDtos.MessageView;
import br.com.conectaplus.api.service.ChatService;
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
@RequestMapping("/api/connections/{connectionId}/messages")
public class ChatController {
    private final ChatService chatService;

    public ChatController(ChatService chatService) {
        this.chatService = chatService;
    }

    @GetMapping
    public List<MessageView> list(@AuthenticationPrincipal UUID userId, @PathVariable UUID connectionId) {
        return chatService.list(userId, connectionId);
    }

    @PostMapping
    public MessageView send(
            @AuthenticationPrincipal UUID userId,
            @PathVariable UUID connectionId,
            @Valid @RequestBody MessageBody request) {
        return chatService.send(userId, connectionId, request);
    }
}