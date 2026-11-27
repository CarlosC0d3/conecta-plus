package br.com.conectaplus.api.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.time.LocalDate;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

class AuthServiceTest {
    @Test
    void acceptsUsersWhoAreAtLeastFiftyAndLiveInSergipe() {
        AuthService.validateAudience(LocalDate.now().minusYears(50), "SE");
    }

    @Test
    void rejectsUsersYoungerThanFifty() {
        ResponseStatusException error = assertThrows(
                ResponseStatusException.class,
                () -> AuthService.validateAudience(LocalDate.now().minusYears(49), "SE"));

        assertEquals(HttpStatus.BAD_REQUEST, error.getStatusCode());
    }

    @Test
    void rejectsUsersOutsideSergipeInTheMvp() {
        ResponseStatusException error = assertThrows(
                ResponseStatusException.class,
                () -> AuthService.validateAudience(LocalDate.now().minusYears(60), "BA"));

        assertEquals(HttpStatus.BAD_REQUEST, error.getStatusCode());
    }
    @Test
    void recoveryFailsClosedWithoutReadingOrChangingAccounts() {
        var users = org.mockito.Mockito.mock(br.com.conectaplus.api.repository.UserAccountRepository.class);
        var service = new AuthService(users, null, null, null);
        assertEquals(HttpStatus.SERVICE_UNAVAILABLE,
                assertThrows(ResponseStatusException.class, () -> service.forgotPassword(null)).getStatusCode());
        assertEquals(HttpStatus.SERVICE_UNAVAILABLE,
                assertThrows(ResponseStatusException.class, () -> service.resetPassword(null)).getStatusCode());
        org.mockito.Mockito.verifyNoInteractions(users);
    }
}
