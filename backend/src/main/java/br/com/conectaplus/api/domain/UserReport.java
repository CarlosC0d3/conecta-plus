package br.com.conectaplus.api.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;
import org.hibernate.annotations.UuidGenerator;

@Entity
@Table(name = "user_reports")
public class UserReport {
    @Id
    @GeneratedValue
    @UuidGenerator
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "reporter_id", nullable = false)
    private UserAccount reporter;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "reported_id", nullable = false)
    private UserAccount reported;

    @Column(nullable = false, length = 100)
    private String reason;

    @Column(length = 1000)
    private String details;

    @Column(nullable = false, length = 30)
    private String status = "PENDING"; // PENDING, REVIEWED, RESOLVED

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    protected UserReport() {
    }

    public UserReport(UserAccount reporter, UserAccount reported, String reason, String details) {
        this.reporter = reporter;
        this.reported = reported;
        this.reason = reason.trim();
        this.details = details == null ? "" : details.trim();
    }

    @PrePersist
    void onCreate() {
        createdAt = Instant.now();
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public UUID getId() { return id; }
    public UserAccount getReporter() { return reporter; }
    public UserAccount getReported() { return reported; }
    public String getReason() { return reason; }
    public String getDetails() { return details; }
    public String getStatus() { return status; }
    public Instant getCreatedAt() { return createdAt; }
}
