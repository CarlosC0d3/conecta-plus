package br.com.conectaplus.api.api;

import br.com.conectaplus.api.api.ApiDtos.ProfileUpdateRequest;
import br.com.conectaplus.api.api.ApiDtos.ProfileView;
import br.com.conectaplus.api.service.ProfileService;
import br.com.conectaplus.api.service.UserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/users")
@Tag(name = "Usuários e Exploração", description = "Endpoints para exploração, busca de saberes e perfil de usuários")
public class UserController {
    private final UserService userService;
    private final ProfileService profileService;

    public UserController(UserService userService, ProfileService profileService) {
        this.userService = userService;
        this.profileService = profileService;
    }

    @GetMapping
    @Operation(summary = "Explorar pessoas e saberes em Sergipe com filtros")
    public List<ProfileView> explore(
            @AuthenticationPrincipal UUID currentUserId,
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String query,
            @RequestParam(required = false) String city,
            @RequestParam(required = false) String role,
            @RequestParam(required = false) String skill,
            @RequestParam(required = false) Integer minAge,
            @RequestParam(required = false) Integer maxAge) {
        String searchQuery = (q != null && !q.isBlank()) ? q : query;
        return userService.searchUsers(currentUserId, searchQuery, city, role, skill, minAge, maxAge);
    }

    @GetMapping("/me")
    @Operation(summary = "Obter perfil do usuário autenticado")
    public ProfileView getMe(@AuthenticationPrincipal UUID userId) {
        return profileService.get(userId);
    }

    @PutMapping("/me")
    @Operation(summary = "Atualizar perfil do usuário autenticado")
    public ProfileView updateMe(
            @AuthenticationPrincipal UUID userId,
            @Valid @RequestBody ProfileUpdateRequest request) {
        return profileService.update(userId, request);
    }

    @GetMapping("/{id}")
    @Operation(summary = "Obter detalhes do perfil de um usuário específico")
    public ProfileView getUserById(
            @AuthenticationPrincipal UUID currentUserId,
            @PathVariable UUID id) {
        return userService.getUserById(currentUserId, id);
    }
}
