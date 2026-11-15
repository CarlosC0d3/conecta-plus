package br.com.conectaplus.api.repository;

import br.com.conectaplus.api.domain.UserAccount;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserAccountRepository extends JpaRepository<UserAccount, UUID> {
    @EntityGraph(attributePaths = {
            "profile",
            "profile.skillsOffered",
            "profile.needs",
            "profile.interests"
    })
    Optional<UserAccount> findByEmailIgnoreCase(String email);

    @EntityGraph(attributePaths = {
            "profile",
            "profile.skillsOffered",
            "profile.needs",
            "profile.interests"
    })
    Optional<UserAccount> findWithProfileById(UUID id);

    boolean existsByEmailIgnoreCase(String email);
}