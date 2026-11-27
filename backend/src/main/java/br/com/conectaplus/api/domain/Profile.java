package br.com.conectaplus.api.domain;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;
import java.time.LocalDate;
import java.util.LinkedHashSet;
import java.util.Set;
import java.util.UUID;
import org.hibernate.annotations.UuidGenerator;

@Entity
@Table(name = "profiles")
public class Profile {
    @Id
    @GeneratedValue
    @UuidGenerator
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false, unique = true)
    private UserAccount user;

    @Column(name = "full_name", nullable = false, length = 120)
    private String fullName;

    @Column(name = "birth_date", nullable = false)
    private LocalDate birthDate;

    @Column(nullable = false, length = 100)
    private String city;

    @Column(length = 100)
    private String neighborhood;

    @Column(nullable = false, length = 2)
    private String state;

    @Column(length = 600)
    private String bio = "";

    @Column(name = "avatar_url", length = 500)
    private String avatarUrl = "";

    @Column(name = "connection_goal", nullable = false, length = 20)
    private String connectionGoal = "LEARN";

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "profile_offered_skills", joinColumns = @JoinColumn(name = "profile_id"))
    @Column(name = "skill", nullable = false, length = 80)
    private Set<String> skillsOffered = new LinkedHashSet<>();

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "profile_needs", joinColumns = @JoinColumn(name = "profile_id"))
    @Column(name = "need", nullable = false, length = 160)
    private Set<String> needs = new LinkedHashSet<>();

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "profile_interests", joinColumns = @JoinColumn(name = "profile_id"))
    @Column(name = "interest", nullable = false, length = 80)
    private Set<String> interests = new LinkedHashSet<>();

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "profile_experiences", joinColumns = @JoinColumn(name = "profile_id"))
    @Column(name = "experience", nullable = false, length = 160)
    private Set<String> experiences = new LinkedHashSet<>();

    public Set<String> getExperiences() { return experiences; }
    public void setExperiences(Set<String> values) { experiences = normalize(values); updatedAt = Instant.now(); }

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    protected Profile() {
    }

    public Profile(String fullName, LocalDate birthDate, String city, String state) {
        this.fullName = fullName.trim();
        this.birthDate = birthDate;
        this.city = city.trim();
        this.state = state.trim().toUpperCase();
    }

    @PrePersist
    void onCreate() {
        updatedAt = Instant.now();
    }

    public void update(String fullName, LocalDate birthDate, String city, String state, String bio,
            String connectionGoal, Set<String> skillsOffered, Set<String> needs, Set<String> interests) {
        update(fullName, birthDate, city, state, bio, this.avatarUrl, connectionGoal, skillsOffered, needs, interests);
    }

    public void update(String fullName, LocalDate birthDate, String city, String state, String bio, String avatarUrl,
            String connectionGoal, Set<String> skillsOffered, Set<String> needs, Set<String> interests) {
        this.fullName = fullName.trim();
        this.birthDate = birthDate;
        this.city = city.trim();
        this.state = state.trim().toUpperCase();
        this.bio = bio == null ? "" : bio.trim();
        this.avatarUrl = avatarUrl == null ? "" : avatarUrl.trim();
        this.connectionGoal = connectionGoal;
        this.skillsOffered = normalize(skillsOffered);
        this.needs = normalize(needs);
        this.interests = normalize(interests);
        this.updatedAt = Instant.now();
    }

    public void setAvatarUrl(String avatarUrl) {
        this.avatarUrl = avatarUrl == null ? "" : avatarUrl.trim();
        this.updatedAt = Instant.now();
    }

    private static Set<String> normalize(Set<String> values) {
        if (values == null) return new LinkedHashSet<>();
        Set<String> normalized = new LinkedHashSet<>();
        values.stream()
                .filter(value -> value != null && !value.isBlank())
                .map(String::trim)
                .map(value -> value.length() > 160 ? value.substring(0, 160) : value)
                .forEach(normalized::add);
        return normalized;
    }

    void setUser(UserAccount user) {
        this.user = user;
    }

    public UUID getId() { return id; }
    public UserAccount getUser() { return user; }
    public String getFullName() { return fullName; }
    public LocalDate getBirthDate() { return birthDate; }
    public String getNeighborhood() { return neighborhood; }
    public void setNeighborhood(String neighborhood) {
        this.neighborhood = neighborhood == null ? null : neighborhood.trim();
        this.updatedAt = Instant.now();
    }
    public String getCity() { return city; }
    public String getState() { return state; }
    public String getBio() { return bio; }
    public String getAvatarUrl() { return avatarUrl; }
    public String getConnectionGoal() { return connectionGoal; }
    public Set<String> getSkillsOffered() { return skillsOffered; }
    public Set<String> getNeeds() { return needs; }
    public Set<String> getInterests() { return interests; }
}
