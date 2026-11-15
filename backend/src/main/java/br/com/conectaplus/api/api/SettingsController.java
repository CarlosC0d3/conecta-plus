package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.UserSettingsDto;
import br.com.conectaplus.api.service.SettingsService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/settings")
@Tag(name = "Configurações e Acessibilidade", description = "Preferências de privacidade, alto contraste e tamanho de fonte")
public class SettingsController {
    private final SettingsService settingsService;

    public SettingsController(SettingsService settingsService) {
        this.settingsService = settingsService;
    }

    @GetMapping
    @Operation(summary = "Obter configurações e preferências do usuário")
    public UserSettingsDto getSettings(@AuthenticationPrincipal UUID userId) {
        return settingsService.getSettings(userId);
    }

    @PutMapping
    @Operation(summary = "Atualizar configurações e preferências do usuário")
    public UserSettingsDto updateSettings(
            @AuthenticationPrincipal UUID userId,
            @RequestBody UserSettingsDto dto) {
        return settingsService.updateSettings(userId, dto);
    }
}
