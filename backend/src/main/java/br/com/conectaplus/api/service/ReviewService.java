package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.ReviewBody;
import br.com.conectaplus.api.api.ApiDtos.ReviewView;
import br.com.conectaplus.api.domain.ConnectionRequest;
import br.com.conectaplus.api.domain.Notification;
import br.com.conectaplus.api.domain.Review;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.repository.NotificationRepository;
import br.com.conectaplus.api.repository.ReviewRepository;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class ReviewService {
    private final ConnectionService connections;
    private final ReviewRepository reviews;
    private final NotificationRepository notifications;

    public ReviewService(ConnectionService connections, ReviewRepository reviews, NotificationRepository notifications) {
        this.connections = connections;
        this.reviews = reviews;
        this.notifications = notifications;
    }

    @Transactional
    public void create(UUID reviewerId, ReviewBody request) {
        ConnectionRequest connection = connections.requireAccepted(request.connectionId(), reviewerId);
        UserAccount reviewed = connection.getRequester().getId().equals(reviewerId)
                ? connection.getRecipient()
                : connection.getRequester();
        if (reviews.existsByConnectionIdAndReviewerId(connection.getId(), reviewerId)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Você já avaliou esta conexão.");
        }
        reviews.save(new Review(connection, connection.getRequester().getId().equals(reviewerId)
                ? connection.getRequester() : connection.getRecipient(), reviewed, request.rating(), request.comment()));
        notifications.save(new Notification(
                reviewed,
                "CONNECTION_REVIEW",
                "Você recebeu uma avaliação de uma conexão."));
    }

    @Transactional(readOnly = true)
    public List<ReviewView> listForUser(UUID targetUserId) {
        return reviews.findByReviewedIdOrderByCreatedAtDesc(targetUserId).stream()
                .map(r -> new ReviewView(
                        r.getId(),
                        r.getConnection().getId(),
                        r.getReviewer().getId(),
                        r.getReviewer().getProfile() != null ? r.getReviewer().getProfile().getFullName() : "Membro Conecta+",
                        r.getRating(),
                        r.getComment(),
                        r.getCreatedAt()))
                .toList();
    }

    @Transactional(readOnly = true)
    public List<ReviewView> listMyReviews(UUID userId) {
        return listForUser(userId);
    }
}