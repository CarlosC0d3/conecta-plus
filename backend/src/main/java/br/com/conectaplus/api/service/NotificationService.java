package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.NotificationView;
import br.com.conectaplus.api.domain.Notification;
import br.com.conectaplus.api.repository.NotificationRepository;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class NotificationService {
    private final NotificationRepository notifications;

    public NotificationService(NotificationRepository notifications) {
        this.notifications = notifications;
    }

    @Transactional(readOnly = true)
    public List<NotificationView> list(UUID userId) {
        return notifications.findTop50ByUserIdOrderByCreatedAtDesc(userId).stream()
                .map(this::toView)
                .toList();
    }

    @Transactional
    public NotificationView markRead(UUID userId, UUID notificationId) {
        Notification notification = notifications.findByIdAndUserId(notificationId, userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Notificação não encontrada."));
        notification.markRead();
        return toView(notification);
    }

    @Transactional
    public void markAllRead(UUID userId) {
        List<Notification> list = notifications.findTop50ByUserIdOrderByCreatedAtDesc(userId);
        for (Notification n : list) {
            n.markRead();
        }
    }

    private NotificationView toView(Notification notification) {
        return NotificationView.of(
                notification.getId(),
                notification.getType(),
                notification.getMessage(),
                notification.getCreatedAt(),
                notification.getReadAt());
    }
}
