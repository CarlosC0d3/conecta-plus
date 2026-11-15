package br.com.conectaplus.api.repository;

import br.com.conectaplus.api.domain.Profile;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ProfileRepository extends JpaRepository<Profile, UUID> {
    @EntityGraph(attributePaths = {"skillsOffered", "needs", "interests"})
    Optional<Profile> findByUserId(UUID userId);

    @EntityGraph(attributePaths = {"skillsOffered", "needs", "interests"})
    @Query("SELECT p FROM Profile p WHERE p.state = 'SE' ORDER BY p.fullName ASC")
    List<Profile> findAllActiveInSergipe();

    @EntityGraph(attributePaths = {"skillsOffered", "needs", "interests"})
    @Query("SELECT p FROM Profile p WHERE p.state = 'SE' AND LOWER(p.city) LIKE LOWER(CONCAT('%', :city, '%')) ORDER BY p.fullName ASC")
    List<Profile> findByCityContainingIgnoreCase(@Param("city") String city);
}
