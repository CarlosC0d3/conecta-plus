package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.UserSettingsDto;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.domain.UserSettings;
import br.com.conectaplus.api.repository.UserAccountRepository;
import br.com.conectaplus.api.repository.UserSettingsRepository;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class SettingsService {
    private final UserSettingsRepository settingsRepository;
    private final UserAccountRepository userRepository;
    private final br.com.conectaplus.api.repository.ConnectionRequestRepository connections;

    public SettingsService(UserSettingsRepository settingsRepository, UserAccountRepository userRepository, br.com.conectaplus.api.repository.ConnectionRequestRepository connections) {
        this.connections=connections;
        this.settingsRepository = settingsRepository;
        this.userRepository = userRepository;
    }

    @Transactional(readOnly = true)
    public UserSettingsDto getSettings(UUID userId) {
        UserSettings settings = settingsRepository.findByUserId(userId)
                .orElseGet(() -> {
                    UserAccount user = userRepository.findById(userId)
                            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
                    return settingsRepository.save(new UserSettings(user));
                });

        return new UserSettingsDto(
                settings.isShowInExplore(),
                settings.isReceiveAiRecommendations(),
                settings.isHighContrast(),
                settings.getFontSizeScale(), settings.isLearningConsent());
    }

    @Transactional
    public UserSettingsDto updateSettings(UUID userId, UserSettingsDto dto) {
        userRepository.lockById(userId).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
        UserSettings settings = settingsRepository.findByUserId(userId)
                .orElseGet(() -> {
                    UserAccount user = userRepository.findById(userId)
                            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
                    return new UserSettings(user);
                });

        settings.update(
                dto.showInExplore(),
                dto.receiveAiRecommendations(),
                dto.highContrast(),
                dto.fontSizeScale());

        if (dto.learningConsent()!=null) {
            settings.setLearningConsent(dto.learningConsent());
            if (!dto.learningConsent()) connections.findByRequesterIdOrRecipientIdOrderByCreatedAtDesc(userId,userId)
                .forEach(c -> c.setLearningSnapshot(null,null));
        }
        UserSettings saved = settingsRepository.save(settings);

        return new UserSettingsDto(
                saved.isShowInExplore(),
                saved.isReceiveAiRecommendations(),
                saved.isHighContrast(),
                saved.getFontSizeScale(), saved.isLearningConsent());
    }
}
