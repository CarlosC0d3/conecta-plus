package br.com.conectaplus.api.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.header;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.method;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess;

import br.com.conectaplus.api.domain.Profile;
import br.com.conectaplus.api.domain.UserAccount;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;
import org.springframework.web.server.ResponseStatusException;

class AiMatchingServiceTest {
    private static final String ENDPOINT = "https://ai.example.test/v1/chat/completions";

    @Test
    void requestsSemanticRankAndReturnsOnlyTheProviderCompatibility() {
        RestClient.Builder builder = RestClient.builder();
        MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();
        AiMatchingService service = new AiMatchingService(builder, new ObjectMapper(), ENDPOINT, "test-model", "secret-key");
        String candidateId = "47d7aa9e-e994-4db4-a6a1-2c5beaa9f728";
        UserAccount candidateUser = mock(UserAccount.class);
        when(candidateUser.getId()).thenReturn(UUID.fromString(candidateId));
        Profile candidate = mock(Profile.class);
        when(candidate.getUser()).thenReturn(candidateUser);
        when(candidate.getCity()).thenReturn("Aracaju");
        when(candidate.getConnectionGoal()).thenReturn("TEACH");
        when(candidate.getSkillsOffered()).thenReturn(Set.of("Costura"));
        when(candidate.getNeeds()).thenReturn(Set.of("Culinária"));
        when(candidate.getInterests()).thenReturn(Set.of("Artesanato"));
        server.expect(requestTo(ENDPOINT))
                .andExpect(method(HttpMethod.POST))
                .andExpect(header("Authorization", "Bearer secret-key"))
                .andRespond(withSuccess(
                        """
                        {"choices":[{"message":{"content":"{\\"matches\\":[{\\"userId\\":\\"%s\\",\\"compatibility\\":91,\\"explanation\\":\\"Pode ensinar costura que você quer aprender.\\"}]}"}}]}
                        """.formatted(candidateId),
                        MediaType.APPLICATION_JSON));

        List<AiMatchingService.AiMatchRating> ratings = service.rank(
            profile("Maria", Set.of("Culinária"), Set.of("Costura")), List.of(candidate));

        assertEquals(1, ratings.size());
        assertEquals(candidateId, ratings.get(0).userId().toString());
        assertEquals(91, ratings.get(0).compatibility());
        server.verify();
    }

    @Test
    void failsClearlyWhenAiProviderKeyIsMissing() {
        AiMatchingService service = new AiMatchingService(RestClient.builder(), new ObjectMapper(), ENDPOINT, "test-model", "");

        ResponseStatusException error = assertThrows(
                ResponseStatusException.class,
                () -> service.rank(profile("Maria", Set.of("Costura"), Set.of()), List.of(profile("João", Set.of(), Set.of("Costura")))));

        assertEquals(HttpStatus.SERVICE_UNAVAILABLE, error.getStatusCode());
    }

    private Profile profile(String name, Set<String> offers, Set<String> needs) {
        UserAccount user = new UserAccount(name.toLowerCase() + "@example.test", "hashed-password");
        Profile profile = new Profile(name, LocalDate.of(1965, 1, 1), "Aracaju", "SE");
        profile.update(name, LocalDate.of(1965, 1, 1), "Aracaju", "SE", "", "BOTH", offers, needs, Set.of());
        user.attachProfile(profile);
        return profile;
    }
}