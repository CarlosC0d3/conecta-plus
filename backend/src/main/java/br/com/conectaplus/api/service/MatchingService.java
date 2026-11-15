package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.MatchSuggestion;
import br.com.conectaplus.api.domain.ConnectionRequest;
import br.com.conectaplus.api.domain.ConnectionStatus;
import br.com.conectaplus.api.domain.Profile;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.domain.UserBlock;
import br.com.conectaplus.api.domain.UserSettings;
import br.com.conectaplus.api.repository.ConnectionRequestRepository;
import br.com.conectaplus.api.repository.UserAccountRepository;
import br.com.conectaplus.api.repository.UserBlockRepository;
import br.com.conectaplus.api.repository.UserSettingsRepository;
import java.time.LocalDate;
import java.time.Period;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class MatchingService {
    private final UserAccountRepository users;
    private final ConnectionRequestRepository connections;
    private final UserBlockRepository blocks;
    private final UserSettingsRepository settings;
    private final AiMatchingService ai;

    public MatchingService(
            UserAccountRepository users,
            ConnectionRequestRepository connections,
            UserBlockRepository blocks,
            UserSettingsRepository settings,
            AiMatchingService ai) {
        this.users = users;
        this.connections = connections;
        this.blocks = blocks;
        this.settings = settings;
        this.ai = ai;
    }

    @Transactional
    public List<MatchSuggestion> suggestions(UUID userId) {
        UserAccount user = users.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
        Profile profile = user.getProfile();
        if (profile == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Perfil não encontrado.");
        }

        // Se o usuário optou por não receber recomendações de IA
        boolean receiveRecs = settings.findByUserId(userId)
                .map(UserSettings::isReceiveAiRecommendations)
                .orElse(true);
        if (!receiveRecs) {
            return List.of();
        }

        Set<UUID> unavailable = new HashSet<>();
        unavailable.add(userId);

        // Bloqueios mútuos
        for (UserBlock block : blocks.findByBlockerIdOrBlockedId(userId, userId)) {
            unavailable.add(block.getBlocker().getId());
            unavailable.add(block.getBlocked().getId());
        }

        // Conexões existentes
        for (ConnectionRequest connection : connections.findByRequesterIdOrRecipientIdOrderByCreatedAtDesc(userId, userId)) {
            if (connection.getStatus() != ConnectionStatus.REJECTED) {
                unavailable.add(connection.getRequester().getId());
                unavailable.add(connection.getRecipient().getId());
            }
        }

        List<Profile> candidates = users.findAll().stream()
                .filter(candidate -> !unavailable.contains(candidate.getId()))
                .map(UserAccount::getProfile)
                .filter(candidate -> candidate != null && "SE".equalsIgnoreCase(candidate.getState()))
                .filter(candidate -> {
                    return settings.findByUserId(candidate.getUser().getId())
                            .map(UserSettings::isShowInExplore)
                            .orElse(true);
                })
                .limit(30)
                .toList();

        if (candidates.isEmpty()) return List.of();

        Map<UUID, Profile> byId = candidates.stream()
                .collect(Collectors.toMap(candidate -> candidate.getUser().getId(), Function.identity()));

        return ai.rank(profile, candidates).stream()
                .filter(rating -> byId.containsKey(rating.userId()))
                .map(rating -> toSuggestion(byId.get(rating.userId()), rating))
                .sorted(Comparator.comparingInt(MatchSuggestion::compatibility).reversed())
                .limit(15)
                .toList();
    }

    private MatchSuggestion toSuggestion(Profile profile, AiMatchingService.AiMatchRating rating) {
        int age = profile.getBirthDate() != null
                ? Period.between(profile.getBirthDate(), LocalDate.now()).getYears()
                : 55;
        return MatchSuggestion.of(
                profile.getUser().getId(),
                profile.getFullName(),
                age,
                profile.getCity(),
                profile.getState(),
                profile.getBio(),
                profile.getAvatarUrl(),
                profile.getConnectionGoal(),
                profile.getSkillsOffered(),
                profile.getNeeds(),
                profile.getInterests(),
                rating.compatibility(),
                rating.explanation());
    }
}
