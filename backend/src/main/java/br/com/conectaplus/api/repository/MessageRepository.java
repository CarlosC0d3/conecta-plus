package br.com.conectaplus.api.repository;

import br.com.conectaplus.api.domain.Message;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MessageRepository extends JpaRepository<Message, UUID> {
    List<Message> findByConnectionIdOrderByCreatedAtAsc(UUID connectionId);
    Optional<Message> findTopByConnectionIdOrderByCreatedAtDesc(UUID connectionId);
    long countByConnectionIdAndSenderIdNotAndReadAtIsNull(UUID connectionId, UUID currentUserId);
}
