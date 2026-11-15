package br.com.conectaplus.api.repository;

import br.com.conectaplus.api.domain.UserBlock;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserBlockRepository extends JpaRepository<UserBlock, UUID> {
    List<UserBlock> findByBlockerIdOrderByCreatedAtDesc(UUID blockerId);
    boolean existsByBlockerIdAndBlockedId(UUID blockerId, UUID blockedId);
    Optional<UserBlock> findByBlockerIdAndBlockedId(UUID blockerId, UUID blockedId);
    List<UserBlock> findByBlockerIdOrBlockedId(UUID blockerId, UUID blockedId);
}
