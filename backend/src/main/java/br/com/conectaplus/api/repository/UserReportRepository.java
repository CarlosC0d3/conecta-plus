package br.com.conectaplus.api.repository;

import br.com.conectaplus.api.domain.UserReport;
import java.util.List;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserReportRepository extends JpaRepository<UserReport, UUID> {
    List<UserReport> findByReporterIdOrderByCreatedAtDesc(UUID reporterId);
    List<UserReport> findAllByOrderByCreatedAtDesc();
}
