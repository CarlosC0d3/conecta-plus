package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.ProfileUpdateRequest;
import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import br.com.conectaplus.api.service.ProfileService;
import jakarta.validation.Valid;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/profile")
public class ProfileController {
    private final ProfileService profileService;

    public ProfileController(ProfileService profileService) {
        this.profileService = profileService;
    }

    @GetMapping
    public ProfileView get(@AuthenticationPrincipal UUID userId) {
        return profileService.get(userId);
    }

    @PutMapping
    public ProfileView update(@AuthenticationPrincipal UUID userId, @Valid @RequestBody ProfileUpdateRequest request) {
        return profileService.update(userId, request);
    }
}