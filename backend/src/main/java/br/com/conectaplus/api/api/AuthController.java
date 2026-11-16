package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.AuthResponse;
import br.com.conectaplus.api.api.ApiDtos.ForgotPasswordRequest;
import br.com.conectaplus.api.api.ApiDtos.LoginRequest;
import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import br.com.conectaplus.api.api.ApiDtos.RegisterRequest;
import br.com.conectaplus.api.api.ApiDtos.ResetPasswordRequest;
import br.com.conectaplus.api.service.AuthService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.Map;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
@Tag(name = "Autenticação", description = "Endpoints de cadastro, login, perfil atual e recuperação de senha")
public class AuthController {
    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    @Operation(summary = "Cadastrar novo usuário (50+ anos, residente em Sergipe)")
    public AuthResponse register(@Valid @RequestBody RegisterRequest request) {
        return authService.register(request);
    }

    @PostMapping("/login")
    @Operation(summary = "Realizar login e obter token JWT")
    public AuthResponse login(@Valid @RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @GetMapping("/me")
    @Operation(summary = "Obter dados do perfil do usuário autenticado")
    public ProfileView me(@AuthenticationPrincipal UUID userId) {
        return authService.currentProfile(userId);
    }

    @PostMapping("/forgot-password")
    @Operation(summary = "Solicitar código para recuperação de senha")
    public Map<String, Object> forgotPassword(@Valid @RequestBody ForgotPasswordRequest request) {
        return authService.forgotPassword(request);
    }

    @PostMapping("/reset-password")
    @Operation(summary = "Redefinir senha com código de verificação")
    public Map<String, Object> resetPassword(@Valid @RequestBody ResetPasswordRequest request) {
        return authService.resetPassword(request);
    }
}