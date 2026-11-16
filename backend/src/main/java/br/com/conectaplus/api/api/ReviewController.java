package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.ReviewBody;
import br.com.conectaplus.api.api.ApiDtos.ReviewView;
import br.com.conectaplus.api.service.ReviewService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/reviews")
@Tag(name = "Avaliações", description = "Endpoints para avaliação de conexões e feedback mútuo")
public class ReviewController {
    private final ReviewService reviewService;

    public ReviewController(ReviewService reviewService) {
        this.reviewService = reviewService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(summary = "Registrar avaliação e estrelas para uma conexão realizada")
    public Map<String, String> create(@AuthenticationPrincipal UUID userId, @Valid @RequestBody ReviewBody request) {
        reviewService.create(userId, request);
        return Map.of("message", "Avaliação registrada com sucesso.");
    }

    @GetMapping("/my")
    @Operation(summary = "Listar avaliações recebidas pelo usuário logado")
    public List<ReviewView> myReviews(@AuthenticationPrincipal UUID userId) {
        return reviewService.listMyReviews(userId);
    }

    @GetMapping("/user/{targetUserId}")
    @Operation(summary = "Listar avaliações públicas recebidas por um usuário")
    public List<ReviewView> userReviews(@PathVariable UUID targetUserId) {
        return reviewService.listForUser(targetUserId);
    }
}