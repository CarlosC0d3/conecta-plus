package br.com.conectaplus.api.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import java.time.Instant;
import java.util.UUID;
import org.hibernate.annotations.UuidGenerator;

@Entity
@Table(name = "connection_requests", uniqueConstraints = @UniqueConstraint(columnNames = {"requester_id", "recipient_id"}))
public class ConnectionRequest {
    @Id
    @GeneratedValue
    @UuidGenerator
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "requester_id", nullable = false)
    private UserAccount requester;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "recipient_id", nullable = false)
    private UserAccount recipient;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private ConnectionStatus status = ConnectionStatus.PENDING;

    @Column(length = 500)
    private String message = "";

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    @Column(name="requester_snapshot", length=16000)
    private String requesterSnapshot;
    @Column(name="recipient_snapshot", length=16000)
    private String recipientSnapshot;
    @Column(name="snapshot_at")
    private Instant snapshotAt;
    public void setLearningSnapshot(String a,String b) { requesterSnapshot=a; recipientSnapshot=b; snapshotAt=a==null?null:Instant.now(); }

    protected ConnectionRequest() {
    }

    public ConnectionRequest(UserAccount requester, UserAccount recipient) {
        this(requester, recipient, "");
    }

    public ConnectionRequest(UserAccount requester, UserAccount recipient, String message) {
        this.requester = requester;
        this.recipient = recipient;
        this.message = message == null ? "" : message.trim();
    }

    @PrePersist
    void onCreate() {
        createdAt = Instant.now();
        updatedAt = createdAt;
    }

    public void reopen(UserAccount requester, UserAccount recipient, String message) {
        this.requester=requester;this.recipient=recipient;
        this.message=message==null?"":message.trim();setStatus(ConnectionStatus.PENDING);
    }
    public void setStatus(ConnectionStatus status) {
        this.status = status;
        this.updatedAt = Instant.now();
    }

    public UUID getId() { return id; }
    public UserAccount getRequester() { return requester; }
    public UserAccount getRecipient() { return recipient; }
    public ConnectionStatus getStatus() { return status; }
    public String getMessage() { return message; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
