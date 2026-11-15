package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.ReviewBody;
import br.com.conectaplus.api.service.ReviewService;
import jakarta.validation.Valid;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/reviews")
public class ReviewController {
    private final ReviewService reviewService;

    public ReviewController(ReviewService reviewService) {
        this.reviewService = reviewService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, String> create(@AuthenticationPrincipal UUID userId, @Valid @RequestBody ReviewBody request) {
        reviewService.create(userId, request);
        return Map.of("message", "Avaliação registrada.");
    }
}