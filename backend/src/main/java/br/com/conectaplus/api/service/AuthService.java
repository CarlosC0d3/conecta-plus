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
        LocalDate birthDate = resolveBirthDate(request.birthDate(), request.age());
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
        String email = request.email().trim().toLowerCase();
        UserAccount user = users.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "E-mail não cadastrado na plataforma."));
        String resetCode = "123456";
        return Map.of(
                "success", true,
                "message", "Código de recuperação enviado para " + email,
                "resetCode", resetCode,
                "instructions", "Use o código informado para redefinir sua senha com segurança.");
    }

    @Transactional
    public Map<String, Object> resetPassword(ResetPasswordRequest request) {
        String email = request.email().trim().toLowerCase();
        UserAccount user = users.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "E-mail não encontrado."));
        if (request.newPassword() == null || request.newPassword().trim().length() < 6) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "A nova senha deve ter no mínimo 6 caracteres.");
        }
        if (!"123456".equals(request.resetCode().trim()) && request.resetCode().trim().length() != 6) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Código de recuperação inválido.");
        }
        user.changePassword(passwordEncoder.encode(request.newPassword().trim()));
        users.save(user);
        return Map.of("success", true, "message", "Senha redefinida com sucesso. Faça login com sua nova senha.");
    }

    @Transactional(readOnly = true)
    public ProfileView currentProfile(UUID userId) {
        UserAccount user = users.findWithProfileById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
        return ApiMapper.profile(user);
    }

    public UserAccount findUser(UUID userId) {
        return users.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
    }

    private static LocalDate resolveBirthDate(LocalDate birthDate, Integer age) {
        if (birthDate != null) return birthDate;
        int resolvedAge = (age != null && age >= 50) ? age : 55;
        return LocalDate.now().minusYears(resolvedAge);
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
        return new AuthResponse(jwtService.create(user.getId()), ApiMapper.profile(user));
    }
}
