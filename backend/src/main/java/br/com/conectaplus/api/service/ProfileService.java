package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.ProfileUpdateRequest;
import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import br.com.conectaplus.api.domain.Profile;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.repository.UserAccountRepository;
import java.time.LocalDate;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class ProfileService {
    private final UserAccountRepository users;

    public ProfileService(UserAccountRepository users) {
        this.users = users;
    }

    @Transactional(readOnly = true)
    public ProfileView get(UUID userId) {
        UserAccount user = users.findWithProfileById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
        return ApiMapper.profile(user);
    }

    @Transactional
    public ProfileView update(UUID userId, ProfileUpdateRequest request) {
        UserAccount user = findUser(userId);
        Profile profile = user.getProfile();

        LocalDate birthDate = request.birthDate();
        if (birthDate == null) {
            if (request.age() != null && request.age() >= 50) {
                birthDate = LocalDate.now().minusYears(request.age());
            } else if (profile.getBirthDate() != null) {
                birthDate = profile.getBirthDate();
            } else {
                birthDate = LocalDate.now().minusYears(55);
            }
        }

        String state = (request.state() == null || request.state().isBlank()) ? "SE" : request.state().trim().toUpperCase();
        AuthService.validateAudience(birthDate, state);

        Set<String> skills = new LinkedHashSet<>();
        if (request.skillsOffered() != null) skills.addAll(request.skillsOffered());
        if (request.skills() != null) skills.addAll(request.skills());

        String goal = request.connectionGoal();
        if (goal == null || goal.isBlank()) {
            goal = profile.getConnectionGoal() != null ? profile.getConnectionGoal() : "BOTH";
        }

        String avatar = (request.avatarUrl() != null && !request.avatarUrl().isBlank())
                ? request.avatarUrl().trim()
                : profile.getAvatarUrl();

        profile.update(
                request.fullName(),
                birthDate,
                request.city(),
                state,
                request.bio(),
                avatar,
                goal,
                skills,
                safeSet(request.needs()),
                safeSet(request.interests()));

        return ApiMapper.profile(user);
    }

    private UserAccount findUser(UUID userId) {
        return users.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
    }

    private Set<String> safeSet(Set<String> values) {
        return values == null ? Set.of() : values;
    }
}
