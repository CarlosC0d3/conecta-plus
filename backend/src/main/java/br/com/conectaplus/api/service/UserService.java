package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import br.com.conectaplus.api.domain.Profile;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.domain.UserBlock;
import br.com.conectaplus.api.domain.UserSettings;
import br.com.conectaplus.api.repository.ProfileRepository;
import br.com.conectaplus.api.repository.ReviewRepository;
import br.com.conectaplus.api.repository.UserAccountRepository;
import br.com.conectaplus.api.repository.UserBlockRepository;
import br.com.conectaplus.api.repository.UserSettingsRepository;
import java.time.LocalDate;
import java.time.Period;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class UserService {
    private final UserAccountRepository userRepository;
    private final ProfileRepository profileRepository;
    private final UserBlockRepository blockRepository;
    private final UserSettingsRepository settingsRepository;
    private final ReviewRepository reviewRepository;

    public UserService(
            UserAccountRepository userRepository,
            ProfileRepository profileRepository,
            UserBlockRepository blockRepository,
            UserSettingsRepository settingsRepository,
            ReviewRepository reviewRepository) {
        this.userRepository = userRepository;
        this.profileRepository = profileRepository;
        this.blockRepository = blockRepository;
        this.settingsRepository = settingsRepository;
        this.reviewRepository = reviewRepository;
    }

    @Transactional(readOnly = true)
    public List<ProfileView> searchUsers(
            UUID currentUserId,
            String query,
            String city,
            String role,
            String skill,
            Integer minAge,
            Integer maxAge) {
        // Obter IDs bloqueados para filtrar
        Set<UUID> blockedIds = new HashSet<>();
        blockedIds.add(currentUserId);
        for (UserBlock block : blockRepository.findByBlockerIdOrBlockedId(currentUserId, currentUserId)) {
            blockedIds.add(block.getBlocker().getId());
            blockedIds.add(block.getBlocked().getId());
        }

        List<Profile> all = profileRepository.findAllActiveInSergipe();

        return all.stream()
                .filter(p -> !blockedIds.contains(p.getUser().getId()))
                .filter(p -> {
                    // Respeita preferência do usuário de aparecer no Explorar
                    return settingsRepository.findByUserId(p.getUser().getId())
                            .map(UserSettings::isShowInExplore)
                            .orElse(true);
                })
                .filter(p -> {
                    if (city == null || city.isBlank() || "all".equalsIgnoreCase(city)) return true;
                    return p.getCity() != null && p.getCity().toLowerCase().contains(city.trim().toLowerCase());
                })
                .filter(p -> {
                    if (role == null || role.isBlank() || "all".equalsIgnoreCase(role)) return true;
                    String goal = p.getConnectionGoal();
                    if ("Ensina".equalsIgnoreCase(role)) return "TEACH".equalsIgnoreCase(goal) || "BOTH".equalsIgnoreCase(goal);
                    if ("Precisa".equalsIgnoreCase(role)) return "LEARN".equalsIgnoreCase(goal) || "BOTH".equalsIgnoreCase(goal);
                    if ("Oferece".equalsIgnoreCase(role)) return "BOTH".equalsIgnoreCase(goal);
                    return true;
                })
                .filter(p -> {
                    if (skill == null || skill.isBlank() || "all".equalsIgnoreCase(skill)) return true;
                    String s = skill.trim().toLowerCase();
                    return p.getSkillsOffered().stream().anyMatch(v -> v.toLowerCase().contains(s))
                            || p.getInterests().stream().anyMatch(v -> v.toLowerCase().contains(s));
                })
                .filter(p -> {
                    int age = p.getBirthDate() != null ? Period.between(p.getBirthDate(), LocalDate.now()).getYears() : 55;
                    if (minAge != null && age < minAge) return false;
                    if (maxAge != null && age > maxAge) return false;
                    return true;
                })
                .filter(p -> {
                    if (query == null || query.isBlank()) return true;
                    String q = query.trim().toLowerCase();
                    boolean matchName = p.getFullName() != null && p.getFullName().toLowerCase().contains(q);
                    boolean matchCity = p.getCity() != null && p.getCity().toLowerCase().contains(q);
                    boolean matchBio = p.getBio() != null && p.getBio().toLowerCase().contains(q);
                    boolean matchSkill = p.getSkillsOffered().stream().anyMatch(s -> s.toLowerCase().contains(q));
                    boolean matchNeed = p.getNeeds().stream().anyMatch(n -> n.toLowerCase().contains(q));
                    boolean matchInterest = p.getInterests().stream().anyMatch(i -> i.toLowerCase().contains(q));
                    return matchName || matchCity || matchBio || matchSkill || matchNeed || matchInterest;
                })
                .map(ApiMapper::profile)
                .toList();
    }

    @Transactional(readOnly = true)
    public ProfileView getUserById(UUID currentUserId, UUID targetUserId) {
        if (blockRepository.existsByBlockerIdAndBlockedId(currentUserId, targetUserId)
                || blockRepository.existsByBlockerIdAndBlockedId(targetUserId, currentUserId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Não é possível visualizar o perfil deste usuário.");
        }

        UserAccount target = userRepository.findWithProfileById(targetUserId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));

        return ApiMapper.profile(target);
    }
}
