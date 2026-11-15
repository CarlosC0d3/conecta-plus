package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.AuthResponse;
import br.com.conectaplus.api.api.ApiDtos.LoginRequest;
import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import br.com.conectaplus.api.api.ApiDtos.RegisterRequest;
import br.com.conectaplus.api.service.AuthService;
import jakarta.validation.Valid;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    public AuthResponse register(@Valid @RequestBody RegisterRequest request) {
        return authService.register(request);
    }

    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @GetMapping("/me")
    public ProfileView me(@AuthenticationPrincipal UUID userId) {
        return authService.currentProfile(userId);
    }
}