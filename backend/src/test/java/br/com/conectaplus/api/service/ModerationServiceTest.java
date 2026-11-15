package br.com.conectaplus.api.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import br.com.conectaplus.api.api.ApiDtos.BlockRequest;
import br.com.conectaplus.api.api.ApiDtos.BlockView;
import br.com.conectaplus.api.api.ApiDtos.ReportRequest;
import br.com.conectaplus.api.api.ApiDtos.ReportView;
import br.com.conectaplus.api.domain.Profile;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.domain.UserBlock;
import br.com.conectaplus.api.domain.UserReport;
import br.com.conectaplus.api.repository.UserAccountRepository;
import br.com.conectaplus.api.repository.UserBlockRepository;
import br.com.conectaplus.api.repository.UserReportRepository;
import java.time.LocalDate;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

class ModerationServiceTest {
    private UserBlockRepository blockRepository;
    private UserReportRepository reportRepository;
    private UserAccountRepository userRepository;
    private ModerationService moderationService;

    @BeforeEach
    void setUp() {
        blockRepository = mock(UserBlockRepository.class);
        reportRepository = mock(UserReportRepository.class);
        userRepository = mock(UserAccountRepository.class);
        moderationService = new ModerationService(blockRepository, reportRepository, userRepository);
    }

    @Test
    @DisplayName("Bloqueia usuário com sucesso e impede auto-bloqueio")
    void blocksUserSuccessfullyAndPreventsSelfBlock() {
        UUID blockerId = UUID.randomUUID();
        UUID targetId = UUID.randomUUID();

        // Tentativa de se auto-bloquear
        ResponseStatusException ex = assertThrows(ResponseStatusException.class,
                () -> moderationService.blockUser(blockerId, new BlockRequest(blockerId)));
        assertEquals(HttpStatus.BAD_REQUEST, ex.getStatusCode());

        // Bloqueio de outro usuário
        UserAccount blocker = createUser(blockerId, "Carlos");
        UserAccount target = createUser(targetId, "Spammer");

        when(userRepository.findById(blockerId)).thenReturn(Optional.of(blocker));
        when(userRepository.findById(targetId)).thenReturn(Optional.of(target));
        when(blockRepository.existsByBlockerIdAndBlockedId(blockerId, targetId)).thenReturn(false);

        UserBlock savedBlock = new UserBlock(blocker, target);
        when(blockRepository.save(any(UserBlock.class))).thenReturn(savedBlock);

        BlockView result = moderationService.blockUser(blockerId, new BlockRequest(targetId));

        assertNotNull(result);
        assertEquals(targetId, result.blockedUserId());
        verify(blockRepository).save(any(UserBlock.class));
    }

    @Test
    @DisplayName("Registra denúncia com sucesso")
    void reportsUserSuccessfully() {
        UUID reporterId = UUID.randomUUID();
        UUID reportedId = UUID.randomUUID();

        UserAccount reporter = createUser(reporterId, "Maria");
        UserAccount reported = createUser(reportedId, "Infrator");

        when(userRepository.findById(reporterId)).thenReturn(Optional.of(reporter));
        when(userRepository.findById(reportedId)).thenReturn(Optional.of(reported));

        UserReport savedReport = new UserReport(reporter, reported, "Conteúdo ofensivo", "Enviou mensagens grosseiras");
        when(reportRepository.save(any(UserReport.class))).thenReturn(savedReport);

        ReportView result = moderationService.reportUser(reporterId,
                new ReportRequest(reportedId, "Conteúdo ofensivo", "Enviou mensagens grosseiras"));

        assertNotNull(result);
        assertEquals(reportedId, result.reportedUserId());
        assertEquals("Conteúdo ofensivo", result.reason());
        verify(reportRepository).save(any(UserReport.class));
    }

    private UserAccount createUser(UUID id, String name) {
        UserAccount user = mock(UserAccount.class);
        when(user.getId()).thenReturn(id);
        Profile profile = new Profile(name, LocalDate.of(1965, 1, 1), "Aracaju", "SE");
        when(user.getProfile()).thenReturn(profile);
        return user;
    }
}
