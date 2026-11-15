package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.NotificationView;
import br.com.conectaplus.api.service.NotificationService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/notifications")
@Tag(name = "Notificações", description = "Notificações de conexões, matches e mensagens")
public class NotificationController {
    private final NotificationService notificationService;

    public NotificationController(NotificationService notificationService) {
        this.notificationService = notificationService;
    }

    @GetMapping
    @Operation(summary = "Listar notificações do usuário autenticado")
    public List<NotificationView> list(@AuthenticationPrincipal UUID userId) {
        return notificationService.list(userId);
    }

    @PatchMapping("/{notificationId}/read")
    @Operation(summary = "Marcar notificação como lida (PATCH)")
    public NotificationView markReadPatch(
            @AuthenticationPrincipal UUID userId,
            @PathVariable UUID notificationId) {
        return notificationService.markRead(userId, notificationId);
    }

    @PutMapping("/{notificationId}/read")
    @Operation(summary = "Marcar notificação como lida (PUT)")
    public NotificationView markReadPut(
            @AuthenticationPrincipal UUID userId,
            @PathVariable UUID notificationId) {
        return notificationService.markRead(userId, notificationId);
    }

    @PostMapping("/read-all")
    @Operation(summary = "Marcar todas as notificações como lidas")
    public Map<String, Object> markAllRead(@AuthenticationPrincipal UUID userId) {
        notificationService.markAllRead(userId);
        return Map.of("success", true, "message", "Todas as notificações foram marcadas como lidas.");
    }
}
