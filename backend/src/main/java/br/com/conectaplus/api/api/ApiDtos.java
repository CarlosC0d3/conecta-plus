package br.com.conectaplus.api.api;

import br.com.conectaplus.api.domain.ConnectionStatus;
import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Past;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.Instant;
import java.time.LocalDate;
import java.time.Period;
import java.util.Set;
import java.util.UUID;

public final class ApiDtos {
    private ApiDtos() {
    }

    public record RegisterRequest(
            @NotBlank @Email @Size(max = 320) String email,
            @NotBlank @Size(min = 6, max = 72) String password,
            @NotBlank @Size(max = 120) String fullName,
            @NotNull @Past LocalDate birthDate,
            Integer age,
            @NotBlank @Size(max = 100) String city,
            @Pattern(regexp = "(?i)SE") String state,
            Set<String> skills,
            Set<String> interests,
            Set<String> needs,
            String bio,
            @Size(max = 100) String neighborhood) {
    }

    public record LoginRequest(
            @NotBlank @Email String email,
            @NotBlank String password) {
    }

    public record ProfileUpdateRequest(
            @NotBlank @Size(max = 120) String fullName,
            @Past LocalDate birthDate,
            Integer age,
            @NotBlank @Size(max = 100) String city,
            @Pattern(regexp = "(?i)SE") String state,
            @Size(max = 600) String bio,
            String avatarUrl,
            String connectionGoal,
            @Size(max = 30) Set<@Size(max = 80) String> skillsOffered,
            @Size(max = 30) Set<@Size(max = 160) String> needs,
            @Size(max = 30) Set<@Size(max = 80) String> interests,
            Set<String> skills,
            @Size(max = 30) Set<@Size(max = 160) String> experiences,
            @Size(max = 100) String neighborhood) {
    }

    public record ProfileView(
            UUID userId,
            String id,
            @com.fasterxml.jackson.annotation.JsonInclude(com.fasterxml.jackson.annotation.JsonInclude.Include.NON_NULL) String email,
            String fullName,
            String name,
            int age,
            @com.fasterxml.jackson.annotation.JsonInclude(com.fasterxml.jackson.annotation.JsonInclude.Include.NON_NULL) LocalDate birthDate,
            String city,
            String state,
            String bio,
            String avatarUrl,
            String avatar,
            String connectionGoal,
            String roleType,
            Set<String> skillsOffered,
            Set<String> skills,
            Set<String> needs,
            Set<String> interests,
            Double averageRating,
            Integer reviewsCount,
            Set<String> experiences,
            @com.fasterxml.jackson.annotation.JsonInclude(com.fasterxml.jackson.annotation.JsonInclude.Include.NON_NULL) String neighborhood) {

        public ProfileView publicView() {
            return new ProfileView(userId, id, null, fullName, name, age, null, city, state,
                    bio, avatarUrl, avatar, connectionGoal, roleType, skillsOffered, skills,
                    needs, interests, averageRating, reviewsCount, experiences, null);
        }

        public static ProfileView of(
                UUID userId,
                String email,
                String fullName,
                LocalDate birthDate,
                String city,
                String state,
                String bio,
                String avatarUrl,
                String connectionGoal,
                Set<String> skillsOffered,
                Set<String> needs,
                Set<String> interests,
                Double avgRating,
                Integer revCount, Set<String> experiences, String neighborhood) {
            int calculatedAge = birthDate != null ? Period.between(birthDate, LocalDate.now()).getYears() : 55;
            String safeAvatar = (avatarUrl != null && !avatarUrl.isBlank())
                    ? avatarUrl
                    : "";
            String role = "BOTH".equalsIgnoreCase(connectionGoal)
                    ? "Oferece"
                    : "TEACH".equalsIgnoreCase(connectionGoal) ? "Ensina" : "Precisa";

            return new ProfileView(
                    userId,
                    userId.toString(),
                    email,
                    fullName,
                    fullName,
                    calculatedAge,
                    birthDate,
                    city,
                    state,
                    bio,
                    safeAvatar,
                    safeAvatar,
                    connectionGoal,
                    role,
                    skillsOffered,
                    skillsOffered,
                    needs,
                    interests,
                    avgRating != null ? avgRating : 5.0,
                    revCount != null ? revCount : 0, experiences, neighborhood);
        }
    }

    public record AuthResponse(
            String token,
            ProfileView profile,
            @JsonProperty("user") ProfileView user) {

        public AuthResponse(String token, ProfileView profile) {
            this(token, profile, profile);
        }
    }

    public record MatchSuggestion(
            UUID userId,
            String id,
            String fullName,
            String name,
            int age,
            String city,
            String state,
            String bio,
            String avatar,
            String roleType,
            Set<String> skillsOffered,
            Set<String> skills,
            Set<String> needs,
            Set<String> interests,
            int compatibility,
            String explanation,
            String compatibilityReason,
            double score,
            String modelVersion,
            String trainingDataOrigin,
            boolean validatedOnRealUsers,
            String scoreMeaning, Set<String> experiences) {

        public static MatchSuggestion of(
                UUID userId,
                String fullName,
                int age,
                String city,
                String state,
                String bio,
                String avatar,
                String connectionGoal,
                Set<String> skillsOffered,
                Set<String> needs,
                Set<String> interests,
                int compatibility,
                String explanation, double score, String modelVersion, String trainingDataOrigin, Set<String> experiences) {
            String role = "BOTH".equalsIgnoreCase(connectionGoal)
                    ? "Oferece"
                    : "TEACH".equalsIgnoreCase(connectionGoal) ? "Ensina" : "Precisa";
            String safeAvatar = (avatar != null && !avatar.isBlank())
                    ? avatar
                    : "";

            return new MatchSuggestion(
                    userId,
                    userId.toString(),
                    fullName,
                    fullName,
                    age,
                    city,
                    state,
                    bio,
                    safeAvatar,
                    role,
                    skillsOffered,
                    skillsOffered,
                    needs,
                    interests,
                    compatibility,
                    explanation,
                    explanation, score, modelVersion, trainingDataOrigin, false,
                    "user-provided".equals(trainingDataOrigin) ? "Afinidade entre informações cadastradas; não representa probabilidade." : "Índice experimental de ordenação, não uma probabilidade de compatibilidade. Modelo treinado com dados sintéticos.", experiences);
        }
    }

    public record ConnectionRequestBody(
            UUID recipientId,
            UUID targetUserId,
            String message) {

        public UUID targetId() {
            return recipientId != null ? recipientId : targetUserId;
        }
    }

    public record ConnectionStatusBody(@NotNull ConnectionStatus status) {
    }

    public record ConnectionView(
            UUID id,
            UUID otherUserId,
            String otherName,
            String otherCity,
            String otherAvatar,
            int otherAge,
            ConnectionStatus status,
            boolean incoming,
            String message,
            Instant createdAt,
            String connectedSince,
            String lastMessage,
            String lastMessageTime,
            int unreadCount,
            ProfileView fromUser,
            ProfileView user) {
    }

    public record MessageBody(
            String content,
            String text) {

        public String messageText() {
            return (content != null && !content.isBlank()) ? content.trim() : (text != null ? text.trim() : "");
        }
    }

    public record MessageView(
            UUID id,
            UUID senderId,
            String senderName,
            String content,
            String text,
            Instant createdAt,
            String timestamp,
            boolean isMe,
            Instant readAt) {

        public static MessageView of(
                UUID id,
                UUID senderId,
                String senderName,
                String content,
                Instant createdAt,
                boolean isMe,
                Instant readAt) {
            String timeStr = createdAt != null
                    ? createdAt.toString().substring(11, 16)
                    : "";
            return new MessageView(
                    id,
                    senderId,
                    senderName,
                    content,
                    content,
                    createdAt,
                    timeStr,
                    isMe,
                    readAt);
        }
    }

    public record ConversationView(
            String id,
            ProfileView participant,
            String lastMessage,
            String timestamp,
            int unread) {
    }

    public record NotificationView(
            UUID id,
            String type,
            String title,
            String message,
            String time,
            Instant createdAt,
            Instant readAt,
            boolean read) {

        public static NotificationView of(UUID id, String type, String message, Instant createdAt, Instant readAt) {
            String title = switch (type != null ? type.toUpperCase() : "") {
                case "CONNECTION_REQUEST", "REQUEST" -> "Nova solicitação de conexão";
                case "CONNECTION_ACCEPTED", "MATCH" -> "Nova conexão realizada!";
                case "MESSAGE" -> "Nova mensagem no chat";
                default -> "Atualização Conecta+";
            };
            boolean isRead = readAt != null;
            return new NotificationView(
                    id,
                    type,
                    title,
                    message,
                    createdAt != null ? createdAt.toString().substring(0, 10) : "",
                    createdAt,
                    readAt,
                    isRead);
        }
    }

    public record ReviewBody(
            @NotNull UUID connectionId,
            @Min(1) @Max(5) int rating,
            @Size(max = 500) String comment) {
    }

    public record ReviewView(
            UUID id,
            UUID connectionId,
            UUID reviewerId,
            String reviewerName,
            int rating,
            String comment,
            Instant createdAt) {
    }

    public record BlockRequest(@NotNull UUID targetUserId) {
    }

    public record BlockView(
            UUID id,
            UUID blockedUserId,
            String blockedName,
            Instant createdAt) {
    }

    public record ReportRequest(
            @NotNull UUID reportedUserId,
            @NotBlank @Size(max = 100) String reason,
            @Size(max = 1000) String details) {
    }

    public record ReportView(
            UUID id,
            UUID reportedUserId,
            String reportedName,
            String reason,
            String details,
            String status,
            Instant createdAt) {
    }

    public record ForgotPasswordRequest(
            @NotBlank @Email String email) {
    }

    public record ResetPasswordRequest(
            @NotBlank @Email String email,
            @NotBlank String resetCode,
            @NotBlank @Size(min = 6) String newPassword) {
    }

    public record InteractionItemView(
            UUID id,
            String type,
            String title,
            String description,
            UUID otherUserId,
            String otherUserName,
            String otherUserAvatar,
            Instant timestamp,
            String formattedDate) {
    }

    public record UserSettingsDto(
            boolean showInExplore,
            boolean receiveAiRecommendations,
            boolean highContrast,
            double fontSizeScale,
            Boolean learningConsent) {
    }
}
