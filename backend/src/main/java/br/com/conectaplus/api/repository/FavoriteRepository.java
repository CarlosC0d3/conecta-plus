package br.com.conectaplus.api.repository;
import br.com.conectaplus.api.domain.Favorite;
import java.util.*;
import org.springframework.data.jpa.repository.JpaRepository;
public interface FavoriteRepository extends JpaRepository<Favorite,UUID> {
 List<Favorite> findByOwnerId(UUID ownerId);
 boolean existsByOwnerIdAndTargetId(UUID ownerId,UUID targetId);
 void deleteByOwnerIdAndTargetId(UUID ownerId,UUID targetId);
}
