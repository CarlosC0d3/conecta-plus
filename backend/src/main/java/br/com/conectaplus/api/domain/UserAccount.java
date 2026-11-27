package br.com.conectaplus.api.domain;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.Id;
import jakarta.persistence.OneToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;
import org.hibernate.annotations.UuidGenerator;

@Entity
@Table(name = "user_accounts")
public class UserAccount {
    @Id
    @GeneratedValue
    @UuidGenerator
    private UUID id;

    @Column(nullable = false, unique = true, length = 320)
    private String email;

    @Column(name = "password_hash", nullable = false, length = 100)
    private String passwordHash;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @OneToOne(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.LAZY)
    private Profile profile;

    @Column(nullable=false)
    private long sessionVersion;
    public long getSessionVersion(){return sessionVersion;}
    @Column(length = 64)
    private String recoveryHash;
    private Instant recoveryExpiresAt;
    private Instant recoveryRequestedAt;

    public boolean canRequestRecovery(Instant now) {
        return recoveryRequestedAt == null || !recoveryRequestedAt.plusSeconds(60).isAfter(now);
    }
    public void beginRecovery(String hash, Instant now) {
        recoveryHash = hash;
        recoveryExpiresAt = now.plusSeconds(900);
        recoveryRequestedAt = now;
    }
    public boolean acceptsRecovery(String hash, Instant now) {
        return recoveryHash != null && recoveryExpiresAt != null && recoveryExpiresAt.isAfter(now)
                && java.security.MessageDigest.isEqual(recoveryHash.getBytes(java.nio.charset.StandardCharsets.UTF_8),
                    hash.getBytes(java.nio.charset.StandardCharsets.UTF_8));
    }
    public void clearRecovery() { recoveryHash = null; recoveryExpiresAt = null; }

    protected UserAccount() {
    }

    public UserAccount(String email, String passwordHash) {
        this.email = email.toLowerCase().trim();
        this.passwordHash = passwordHash;
    }

    @PrePersist
    void onCreate() {
        createdAt = Instant.now();
    }

    public void attachProfile(Profile profile) {
        this.profile = profile;
        profile.setUser(this);
    }

    public UUID getId() {
        return id;
    }

    public String getEmail() {
        return email;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public void changePassword(String newPasswordHash) {
        this.passwordHash = newPasswordHash;
        this.sessionVersion++;
    }

    public Profile getProfile() {
        return profile;
    }
}
