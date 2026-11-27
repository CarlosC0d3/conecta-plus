package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.AuthResponse;
import br.com.conectaplus.api.api.ApiDtos.ForgotPasswordRequest;
import br.com.conectaplus.api.api.ApiDtos.LoginRequest;
import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import br.com.conectaplus.api.api.ApiDtos.RegisterRequest;
import br.com.conectaplus.api.api.ApiDtos.ResetPasswordRequest;
import br.com.conectaplus.api.domain.Profile;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.domain.UserSettings;
import br.com.conectaplus.api.repository.UserAccountRepository;
import br.com.conectaplus.api.repository.UserSettingsRepository;
import br.com.conectaplus.api.security.JwtService;
import java.time.LocalDate;
import java.util.LinkedHashSet;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class AuthService {
    private final UserAccountRepository users;
    private final UserSettingsRepository settingsRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    @org.springframework.beans.factory.annotation.Autowired
    private RecoveryMailService recoveryMail;

    public AuthService(
            UserAccountRepository users,
            UserSettingsRepository settingsRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService) {
        this.users = users;
        this.settingsRepository = settingsRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        LocalDate birthDate = request.birthDate();
        String state = (request.state() == null || request.state().isBlank()) ? "SE" : request.state().trim().toUpperCase();
        validateAudience(birthDate, state);

        if (users.existsByEmailIgnoreCase(request.email())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Este e-mail já possui uma conta.");
        }

        UserAccount user = new UserAccount(request.email(), passwordEncoder.encode(request.password()));
        Profile profile = new Profile(request.fullName(), birthDate, request.city(), state);

        Set<String> skills = request.skills() != null ? new LinkedHashSet<>(request.skills()) : new LinkedHashSet<>();
        Set<String> interests = request.interests() != null ? new LinkedHashSet<>(request.interests()) : new LinkedHashSet<>();
        Set<String> needs = request.needs() != null ? new LinkedHashSet<>(request.needs()) : new LinkedHashSet<>();
        String bio = request.bio() != null ? request.bio().trim() : "";

        profile.update(
                request.fullName(),
                birthDate,
                request.city(),
                state,
                bio,
                "BOTH",
                skills,
                needs,
                interests);
        profile.setNeighborhood(request.neighborhood());
        user.attachProfile(profile);

        UserAccount savedUser = users.save(user);

        // Cria configurações padrão
        UserSettings settings = new UserSettings(savedUser);
        settingsRepository.save(settings);

        return response(savedUser);
    }

    @Transactional(readOnly = true)
    public AuthResponse login(LoginRequest request) {
        UserAccount user = users.findByEmailIgnoreCase(request.email().trim())
                .filter(account -> passwordEncoder.matches(request.password(), account.getPasswordHash()))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "E-mail ou senha incorretos."));
        return response(user);
    }

    @Transactional
    public Map<String, Object> forgotPassword(ForgotPasswordRequest request) {
        if (recoveryMail == null || !recoveryMail.available()) throw recoveryUnavailable();
        var now = java.time.Instant.now();
        users.lockByEmail(request.email().trim()).ifPresent(user -> {
            if (!user.canRequestRecovery(now)) return;
            byte[] bytes = new byte[32];
            new java.security.SecureRandom().nextBytes(bytes);
            String token = java.util.Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
            user.beginRecovery(tokenHash(token), now);
            try {
                recoveryMail.send(user.getEmail(), token);
            } catch (org.springframework.mail.MailException failure) {
                // Do not leak mailbox existence, credentials or token through the response/logs.
                user.clearRecovery();
            }
        });
        return Map.of("message", "Se houver uma conta com esse e-mail, você receberá as instruções de recuperação.");
    }

    @Transactional
    public Map<String, Object> resetPassword(ResetPasswordRequest request) {
        if (recoveryMail == null || !recoveryMail.available()) throw recoveryUnavailable();
        if (request.newPassword() == null || request.newPassword().length() < 8)
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Use uma senha com pelo menos 8 caracteres.");
        var user = users.lockByEmail(request.email().trim()).orElseThrow(this::invalidRecovery);
        if (request.resetCode() == null || !user.acceptsRecovery(tokenHash(request.resetCode().trim()), java.time.Instant.now()))
            throw invalidRecovery();
        user.changePassword(passwordEncoder.encode(request.newPassword()));
        user.clearRecovery();
        return Map.of("message", "Senha redefinida. Entre com sua nova senha.");
    }

    private String tokenHash(String token) {
        try {
            return java.util.HexFormat.of().formatHex(java.security.MessageDigest.getInstance("SHA-256")
                    .digest(token.getBytes(java.nio.charset.StandardCharsets.UTF_8)));
        } catch (java.security.NoSuchAlgorithmException e) { throw new IllegalStateException(e); }
    }
    private ResponseStatusException invalidRecovery() {
        return new ResponseStatusException(HttpStatus.BAD_REQUEST, "Código inválido ou expirado.");
    }
    private ResponseStatusException recoveryUnavailable() {
        return new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE,
                "A recuperação de senha está temporariamente indisponível.");
    }
    @Transactional(readOnly = true)
    public ProfileView currentProfile(UUID userId) {
        UserAccount user = users.findWithProfileById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
        return ApiMapper.privateProfile(user);
    }

    public UserAccount findUser(UUID userId) {
        return users.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
    }

    static void validateAudience(LocalDate birthDate, String state) {
        if (birthDate == null || birthDate.isAfter(LocalDate.now().minusYears(50))) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "O Conecta+ é destinado a pessoas com 50 anos ou mais.");
        }
        if (state == null || !state.trim().equalsIgnoreCase("SE")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "No momento, o Conecta+ atende pessoas residentes em Sergipe.");
        }
    }

    private AuthResponse response(UserAccount user) {
        return new AuthResponse(jwtService.create(user.getId(), user.getSessionVersion()), ApiMapper.privateProfile(user));
    }
}
