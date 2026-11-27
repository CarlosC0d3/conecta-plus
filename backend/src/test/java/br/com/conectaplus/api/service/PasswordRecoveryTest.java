package br.com.conectaplus.api.service;

import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.repository.UserAccountRepository;
import br.com.conectaplus.api.api.ApiDtos.*;
import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.web.server.ResponseStatusException;
import java.time.Instant;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class PasswordRecoveryTest {
    @Test
    void deliversTokenOnlyByMailAndConsumesItOnce() {
        var users = mock(UserAccountRepository.class);
        var mail = mock(RecoveryMailService.class);
        when(mail.available()).thenReturn(true);
        var encoder = new BCryptPasswordEncoder();
        var user = new UserAccount("person@example.test", encoder.encode("old-password"));
        when(users.lockByEmail("person@example.test")).thenReturn(Optional.of(user));
        var service = new AuthService(users, null, encoder, null);
        ReflectionTestUtils.setField(service, "recoveryMail", mail);
        var response = service.forgotPassword(new ForgotPasswordRequest("person@example.test"));
        assertFalse(response.containsKey("resetCode"));
        var token = org.mockito.ArgumentCaptor.forClass(String.class);
        verify(mail).send(eq("person@example.test"), token.capture());
        assertEquals(43, token.getValue().length());
        assertNotEquals(token.getValue(), ReflectionTestUtils.getField(user, "recoveryHash"));
        service.forgotPassword(new ForgotPasswordRequest("person@example.test"));
        verify(mail, times(1)).send(anyString(), anyString());
        assertThrows(ResponseStatusException.class, () -> service.resetPassword(new ResetPasswordRequest("person@example.test", "123456", "new-password")));
        service.resetPassword(new ResetPasswordRequest("person@example.test", token.getValue(), "new-password"));
        assertTrue(encoder.matches("new-password", user.getPasswordHash()));
        assertThrows(ResponseStatusException.class, () -> service.resetPassword(new ResetPasswordRequest("person@example.test", token.getValue(), "other-password")));
    }

    @Test
    void expirationAndUnknownMailboxDoNotExposeAccounts() {
        var user = new UserAccount("person@example.test", "hash");
        var now = Instant.now();
        user.beginRecovery("hash", now);
        assertTrue(user.acceptsRecovery("hash", now.plusSeconds(899)));
        assertFalse(user.acceptsRecovery("hash", now.plusSeconds(900)));
        assertFalse(user.acceptsRecovery("other", now));
        var users = mock(UserAccountRepository.class);
        when(users.lockByEmail(anyString())).thenReturn(Optional.empty());
        var mail = mock(RecoveryMailService.class);
        when(mail.available()).thenReturn(true);
        var service = new AuthService(users, null, null, null);
        ReflectionTestUtils.setField(service, "recoveryMail", mail);
        assertFalse(service.forgotPassword(new ForgotPasswordRequest("absent@example.test")).containsKey("resetCode"));
        verify(mail, never()).send(anyString(), anyString());
    }
}
