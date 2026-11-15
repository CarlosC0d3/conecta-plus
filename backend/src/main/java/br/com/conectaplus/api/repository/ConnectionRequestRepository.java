package br.com.conectaplus.api.repository;

import br.com.conectaplus.api.domain.ConnectionRequest;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ConnectionRequestRepository extends JpaRepository<ConnectionRequest, UUID> {
    List<ConnectionRequest> findByRequesterIdOrRecipientIdOrderByCreatedAtDesc(UUID requesterId, UUID recipientId);
    Optional<ConnectionRequest> findByRequesterIdAndRecipientId(UUID requesterId, UUID recipientId);
    Optional<ConnectionRequest> findByRecipientIdAndRequesterId(UUID recipientId, UUID requesterId);
}