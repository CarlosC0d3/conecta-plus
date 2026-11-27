package br.com.conectaplus.api.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;
import org.hibernate.annotations.UuidGenerator;

@Entity
@Table(name = "user_settings")
public class UserSettings {
    @Id
    @GeneratedValue
    @UuidGenerator
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false, unique = true)
    private UserAccount user;

    @Column(name = "show_in_explore", nullable = false)
    private boolean showInExplore = true;

    @Column(name = "receive_ai_recommendations", nullable = false)
    private boolean receiveAiRecommendations = true;

    @Column(name = "high_contrast", nullable = false)
    private boolean highContrast = false;

    @Column(name = "font_size_scale", nullable = false)
    private double fontSizeScale = 1.0;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    @Column(name="learning_consent", nullable=false)
    private boolean learningConsent = false;
    public boolean isLearningConsent() { return learningConsent; }
    public void setLearningConsent(boolean value) { learningConsent=value; updatedAt=Instant.now(); }

    protected UserSettings() {
    }

    public UserSettings(UserAccount user) {
        this.user = user;
    }

    @PrePersist
    void onCreate() {
        updatedAt = Instant.now();
    }

    public void update(boolean showInExplore, boolean receiveAiRecommendations, boolean highContrast, double fontSizeScale) {
        this.showInExplore = showInExplore;
        this.receiveAiRecommendations = receiveAiRecommendations;
        this.highContrast = highContrast;
        this.fontSizeScale = fontSizeScale;
        this.updatedAt = Instant.now();
    }

    public UUID getId() { return id; }
    public UserAccount getUser() { return user; }
    public boolean isShowInExplore() { return showInExplore; }
    public boolean isReceiveAiRecommendations() { return receiveAiRecommendations; }
    public boolean isHighContrast() { return highContrast; }
    public double getFontSizeScale() { return fontSizeScale; }
    public Instant getUpdatedAt() { return updatedAt; }
}
