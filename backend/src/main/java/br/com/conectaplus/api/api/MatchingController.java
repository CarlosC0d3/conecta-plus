package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.ConnectionRequestBody;
import br.com.conectaplus.api.api.ApiDtos.ConnectionView;
import br.com.conectaplus.api.api.ApiDtos.MatchSuggestion;
import br.com.conectaplus.api.domain.ConnectionStatus;
import br.com.conectaplus.api.service.ConnectionService;
import br.com.conectaplus.api.service.MatchingService;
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
@RequestMapping("/api/matches")
@Tag(name = "Inteligência Artificial e Matches", description = "Recomendações experimentais por ML local e conexões")
public class MatchingController {
    private final MatchingService matchingService;
    private final ConnectionService connectionService;

    public MatchingController(MatchingService matchingService, ConnectionService connectionService) {
        this.matchingService = matchingService;
        this.connectionService = connectionService;
    }

    @GetMapping
    @Operation(summary = "Obter recomendações da IA (Mobile e Web)")
    public List<MatchSuggestion> suggestions(@AuthenticationPrincipal UUID userId) {
        return matchingService.suggestions(userId);
    }

    @GetMapping("/recommendations")
    @Operation(summary = "Obter recomendações da IA (Contrato Web)")
    public List<MatchSuggestion> recommendations(@AuthenticationPrincipal UUID userId) {
        return matchingService.suggestions(userId);
    }

    @GetMapping("/connected")
    @Operation(summary = "Listar conexões ativas estabelecidas")
    public List<ConnectionView> connected(@AuthenticationPrincipal UUID userId) {
        return connectionService.listAccepted(userId);
    }

    @GetMapping("/requests")
    @Operation(summary = "Listar solicitações de conexão recebidas pendentes")
    public List<ConnectionView> requests(@AuthenticationPrincipal UUID userId) {
        return connectionService.listRequests(userId);
    }

    @PostMapping("/requests")
    @Operation(summary = "Enviar solicitação de conexão (Contrato Web)")
    public ConnectionView sendRequest(
            @AuthenticationPrincipal UUID userId,
            @Valid @RequestBody ConnectionRequestBody request) {
        return connectionService.request(userId, request.targetId(), request.message());
    }

    @PostMapping("/requests/{requestId}/accept")
    @Operation(summary = "Aceitar solicitação de conexão (Contrato Web)")
    public ConnectionView acceptRequest(
            @AuthenticationPrincipal UUID userId,
            @PathVariable UUID requestId) {
        return connectionService.respond(requestId, userId, ConnectionStatus.ACCEPTED);
    }

    @PostMapping("/requests/{requestId}/reject")
    @Operation(summary = "Recusar solicitação de conexão (Contrato Web)")
    public ConnectionView rejectRequest(
            @AuthenticationPrincipal UUID userId,
            @PathVariable UUID requestId) {
        return connectionService.respond(requestId, userId, ConnectionStatus.REJECTED);
    }
}
