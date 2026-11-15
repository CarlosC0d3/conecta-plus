package br.com.conectaplus.api.repository;

import br.com.conectaplus.api.domain.Review;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ReviewRepository extends JpaRepository<Review, UUID> {
    boolean existsByConnectionIdAndReviewerId(UUID connectionId, UUID reviewerId);
}