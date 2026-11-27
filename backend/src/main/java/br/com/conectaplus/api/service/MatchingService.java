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
    private final MatchingProvider ai;
    private final boolean allowTestProfiles;

    public MatchingService(
            UserAccountRepository users,
            ConnectionRequestRepository connections,
            UserBlockRepository blocks,
            UserSettingsRepository settings,
            MatchingProvider ai,
            @org.springframework.beans.factory.annotation.Value("${app.ml.allow-test-profiles:false}") boolean allowTestProfiles) {
        this.users = users;
        this.connections = connections;
        this.blocks = blocks;
        this.settings = settings;
        this.ai = ai;
        this.allowTestProfiles = allowTestProfiles;
    }

    @Transactional(readOnly = true)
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
            if (connection.getStatus() == ConnectionStatus.PENDING || connection.getStatus() == ConnectionStatus.ACCEPTED) {
                unavailable.add(connection.getRequester().getId());
                unavailable.add(connection.getRecipient().getId());
            }
        }

        List<MatchSuggestion> best = new java.util.ArrayList<>();
        int page = 0;
        org.springframework.data.domain.Page<UserAccount> batch;
        do {
            batch = users.findAll(org.springframework.data.domain.PageRequest.of(page++, 30,
                    org.springframework.data.domain.Sort.by("id")));
            List<Profile> candidates = batch.getContent().stream()
                .filter(candidate -> !unavailable.contains(candidate.getId()))
                .filter(candidate -> allowTestProfiles || !candidate.getEmail().toLowerCase(java.util.Locale.ROOT).endsWith(".invalid"))
                .sorted(Comparator.comparing(candidate -> candidate.getId().toString()))
                .map(UserAccount::getProfile)
                .filter(candidate -> candidate != null && "SE".equalsIgnoreCase(candidate.getState()))
                .filter(candidate -> allowTestProfiles || !candidate.getFullName().startsWith("[TESTE"))
                .filter(candidate -> candidate.getBirthDate() != null && Period.between(candidate.getBirthDate(), LocalDate.now()).getYears() >= 50)
                .filter(candidate -> {
                    return settings.findByUserId(candidate.getUser().getId())
                            .map(pref -> pref.isShowInExplore() && pref.isReceiveAiRecommendations())
                            .orElse(true);
                })
                .toList();
            if (!candidates.isEmpty()) {
                Map<UUID, Profile> byId = candidates.stream().collect(Collectors.toMap(candidate -> candidate.getUser().getId(), Function.identity()));
                ai.rank(profile, candidates).stream()
                        .filter(rating -> byId.containsKey(rating.userId()))
                        .map(rating -> toSuggestion(byId.get(rating.userId()), rating))
                        .forEach(best::add);
                best.sort(Comparator.comparingDouble(MatchSuggestion::score).reversed().thenComparing(MatchSuggestion::id));
                if (best.size() > 15) best.subList(15, best.size()).clear();
            }
        } while (batch.hasNext());
        return best;
    }

    private MatchSuggestion toSuggestion(Profile profile, MatchingProvider.Rating rating) {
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
                (int)Math.round(rating.score()*100),
                rating.explanation(), rating.score(), rating.modelVersion(), rating.trainingDataOrigin(), profile.getExperiences());
    }
}
