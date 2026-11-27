package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.ConnectionRequestBody;
import br.com.conectaplus.api.api.ApiDtos.ConnectionStatusBody;
import br.com.conectaplus.api.api.ApiDtos.ConnectionView;
import br.com.conectaplus.api.api.ApiDtos.InteractionItemView;
import br.com.conectaplus.api.service.ConnectionService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/connections")
@Tag(name = "Conexões", description = "Gerenciamento de conexões e solicitações entre usuários")
public class ConnectionController {
    private final ConnectionService connectionService;

    public ConnectionController(ConnectionService connectionService) {
        this.connectionService = connectionService;
    }

    @GetMapping
    @Operation(summary = "Listar todas as conexões e solicitações do usuário")
    public List<ConnectionView> list(@AuthenticationPrincipal UUID userId) {
        return connectionService.list(userId);
    }

    @GetMapping("/history")
    @Operation(summary = "Obter histórico cronológico de interações do usuário")
    public List<InteractionItemView> history(@AuthenticationPrincipal UUID userId) {
        return connectionService.getInteractionHistory(userId);
    }

    @PostMapping
    @Operation(summary = "Enviar solicitação de conexão")
    public ConnectionView request(
            @AuthenticationPrincipal UUID userId,
            @Valid @RequestBody ConnectionRequestBody request) {
        return connectionService.request(userId, request.targetId(), request.message());
    }

    @PatchMapping("/{connectionId}")
    @Operation(summary = "Responder solicitação de conexão (ACCEPTED / REJECTED)")
    public ConnectionView respond(
            @AuthenticationPrincipal UUID userId,
            @PathVariable UUID connectionId,
            @Valid @RequestBody ConnectionStatusBody request) {
        return connectionService.respond(connectionId, userId, request.status());
    }
    @org.springframework.web.bind.annotation.DeleteMapping("/{connectionId}")
    @org.springframework.web.bind.annotation.ResponseStatus(org.springframework.http.HttpStatus.NO_CONTENT)
    public void end(@AuthenticationPrincipal UUID userId,@PathVariable UUID connectionId){connectionService.end(connectionId,userId);}
}
