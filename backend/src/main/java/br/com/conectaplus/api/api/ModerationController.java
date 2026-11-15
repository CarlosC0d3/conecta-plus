package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.BlockRequest;
import br.com.conectaplus.api.api.ApiDtos.BlockView;
import br.com.conectaplus.api.api.ApiDtos.ReportRequest;
import br.com.conectaplus.api.api.ApiDtos.ReportView;
import br.com.conectaplus.api.service.ModerationService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/moderation")
@Tag(name = "Segurança e Moderação", description = "Endpoints para denúncias, bloqueios e conformidade com a LGPD")
public class ModerationController {
    private final ModerationService moderationService;

    public ModerationController(ModerationService moderationService) {
        this.moderationService = moderationService;
    }

    @PostMapping("/block")
    @Operation(summary = "Bloquear usuário indesejado")
    public BlockView blockUser(
            @AuthenticationPrincipal UUID userId,
            @Valid @RequestBody BlockRequest request) {
        return moderationService.blockUser(userId, request);
    }

    @DeleteMapping("/block/{targetUserId}")
    @Operation(summary = "Desbloquear usuário")
    public Map<String, Object> unblockUser(
            @AuthenticationPrincipal UUID userId,
            @PathVariable UUID targetUserId) {
        moderationService.unblockUser(userId, targetUserId);
        return Map.of("success", true, "message", "Usuário desbloqueado com sucesso.");
    }

    @GetMapping("/blocked")
    @Operation(summary = "Listar usuários bloqueados pelo usuário atual")
    public List<BlockView> listBlocked(@AuthenticationPrincipal UUID userId) {
        return moderationService.listBlocked(userId);
    }

    @PostMapping("/report")
    @Operation(summary = "Denunciar usuário por comportamento inadequado")
    public ReportView reportUser(
            @AuthenticationPrincipal UUID userId,
            @Valid @RequestBody ReportRequest request) {
        return moderationService.reportUser(userId, request);
    }

    @GetMapping("/reports")
    @Operation(summary = "Listar denúncias registradas no sistema (moderação)")
    public List<ReportView> listReports() {
        return moderationService.listReports();
    }
}
