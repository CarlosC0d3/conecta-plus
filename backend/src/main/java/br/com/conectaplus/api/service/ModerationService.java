package br.com.conectaplus.api.service;

import br.com.conectaplus.api.api.ApiDtos.BlockRequest;
import br.com.conectaplus.api.api.ApiDtos.BlockView;
import br.com.conectaplus.api.api.ApiDtos.ReportRequest;
import br.com.conectaplus.api.api.ApiDtos.ReportView;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.domain.UserBlock;
import br.com.conectaplus.api.domain.UserReport;
import br.com.conectaplus.api.repository.UserAccountRepository;
import br.com.conectaplus.api.repository.UserBlockRepository;
import br.com.conectaplus.api.repository.UserReportRepository;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class ModerationService {
    private final UserBlockRepository blockRepository;
    private final UserReportRepository reportRepository;
    private final UserAccountRepository userRepository;

    public ModerationService(
            UserBlockRepository blockRepository,
            UserReportRepository reportRepository,
            UserAccountRepository userRepository) {
        this.blockRepository = blockRepository;
        this.reportRepository = reportRepository;
        this.userRepository = userRepository;
    }

    @Transactional
    public BlockView blockUser(UUID blockerId, BlockRequest request) {
        if (blockerId.equals(request.targetUserId())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Você não pode bloquear o próprio perfil.");
        }
        UserAccount blocker = findUser(blockerId);
        UserAccount blocked = findUser(request.targetUserId());

        if (blockRepository.existsByBlockerIdAndBlockedId(blockerId, request.targetUserId())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Este usuário já está bloqueado.");
        }

        UserBlock block = blockRepository.save(new UserBlock(blocker, blocked));
        return new BlockView(
                block.getId(),
                blocked.getId(),
                blocked.getProfile().getFullName(),
                block.getCreatedAt());
    }

    @Transactional
    public void unblockUser(UUID blockerId, UUID targetUserId) {
        UserBlock block = blockRepository.findByBlockerIdAndBlockedId(blockerId, targetUserId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Bloqueio não encontrado."));
        blockRepository.delete(block);
    }

    @Transactional(readOnly = true)
    public List<BlockView> listBlocked(UUID blockerId) {
        return blockRepository.findByBlockerIdOrderByCreatedAtDesc(blockerId).stream()
                .map(b -> new BlockView(
                        b.getId(),
                        b.getBlocked().getId(),
                        b.getBlocked().getProfile().getFullName(),
                        b.getCreatedAt()))
                .toList();
    }

    @Transactional
    public ReportView reportUser(UUID reporterId, ReportRequest request) {
        if (reporterId.equals(request.reportedUserId())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Você não pode denunciar o próprio perfil.");
        }
        UserAccount reporter = findUser(reporterId);
        UserAccount reported = findUser(request.reportedUserId());

        UserReport report = reportRepository.save(new UserReport(
                reporter,
                reported,
                request.reason(),
                request.details()));

        return new ReportView(
                report.getId(),
                reported.getId(),
                reported.getProfile().getFullName(),
                report.getReason(),
                report.getDetails(),
                report.getStatus(),
                report.getCreatedAt());
    }

    @Transactional(readOnly = true)
    public List<ReportView> listReports() {
        return reportRepository.findAllByOrderByCreatedAtDesc().stream()
                .map(r -> new ReportView(
                        r.getId(),
                        r.getReported().getId(),
                        r.getReported().getProfile().getFullName(),
                        r.getReason(),
                        r.getDetails(),
                        r.getStatus(),
                        r.getCreatedAt()))
                .toList();
    }

    private UserAccount findUser(UUID userId) {
        return userRepository.findById(userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuário não encontrado."));
    }
}
