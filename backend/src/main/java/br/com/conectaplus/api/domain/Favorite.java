package br.com.conectaplus.api.domain;
import jakarta.persistence.*;
import java.util.UUID;
@Entity
@Table(name="favorites", uniqueConstraints=@UniqueConstraint(columnNames={"owner_id","target_id"}))
public class Favorite {
 @Id private UUID id;
 @ManyToOne(fetch=FetchType.LAZY, optional=false) @JoinColumn(name="owner_id") private UserAccount owner;
 @ManyToOne(fetch=FetchType.LAZY, optional=false) @JoinColumn(name="target_id") private UserAccount target;
 protected Favorite() {}
 public Favorite(UserAccount owner, UserAccount target) {this.id=UUID.randomUUID();this.owner=owner;this.target=target;}
 public UserAccount getTarget(){return target;}
}
