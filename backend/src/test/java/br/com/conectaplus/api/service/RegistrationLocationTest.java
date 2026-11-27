package br.com.conectaplus.api.service;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest(properties = {
    "spring.datasource.url=jdbc:h2:mem:registration-location;MODE=PostgreSQL;DB_CLOSE_DELAY=-1",
    "spring.datasource.driver-class-name=org.h2.Driver",
    "spring.datasource.username=sa", "spring.datasource.password=",
    "spring.flyway.enabled=false", "spring.jpa.hibernate.ddl-auto=create-drop",
    "app.jwt.secret=registration-test-only-secret-with-at-least-sixty-four-characters-0123456789"
})
@AutoConfigureMockMvc
class RegistrationLocationTest {
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;

    @Test
    void savesExactBirthdayAndNeighborhoodAndReadsThemAfterLogin() throws Exception {
        String email = "registration-location@example.invalid";
        mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
            .content(json.writeValueAsString(Map.of("email", email, "password", "test-password-123",
                "fullName", "Teste Cadastro", "birthDate", "1962-03-21", "city", "Aracaju",
                "state", "SE", "neighborhood", "  Atalaia  "))))
            .andExpect(status().isOk()).andExpect(jsonPath("$.profile.birthDate").value("1962-03-21"))
            .andExpect(jsonPath("$.profile.neighborhood").value("Atalaia"));
        var login = mvc.perform(post("/api/auth/login").contentType(MediaType.APPLICATION_JSON)
            .content(json.writeValueAsString(Map.of("email",email,"password","test-password-123"))))
            .andExpect(status().isOk()).andReturn();
        String token = json.readTree(login.getResponse().getContentAsString()).get("token").asText();
        mvc.perform(get("/api/profile").header("Authorization", "Bearer " + token))
            .andExpect(status().isOk()).andExpect(jsonPath("$.birthDate").value("1962-03-21"))
            .andExpect(jsonPath("$.city").value("Aracaju"))
            .andExpect(jsonPath("$.neighborhood").value("Atalaia"));
    }

    @Test
    void rejectsMissingBirthdayEvenWhenAgeIsSupplied() throws Exception {
        mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
            .content(json.writeValueAsString(Map.of("email", "no-birthday@example.invalid", "password", "test-password-123",
                "fullName", "Teste", "age", 60, "city", "Aracaju", "state", "SE"))))
            .andExpect(status().isBadRequest());
    }

    @Test
    void preservesBirthdayOnLegacyEditAndKeepsPersonalFieldsPrivate() throws Exception {
        var registered = mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
            .content(json.writeValueAsString(Map.of("email", "privacy-owner@example.invalid", "password", "test-password-123",
                "fullName", "Teste Privacidade", "birthDate", "1962-03-21", "city", "Aracaju", "state", "SE", "neighborhood", "Atalaia"))))
            .andExpect(status().isOk()).andReturn();
        var owner = json.readTree(registered.getResponse().getContentAsString());
        String token = owner.get("token").asText();
        mvc.perform(put("/api/users/me").header("Authorization", "Bearer " + token).contentType(MediaType.APPLICATION_JSON)
            .content(json.writeValueAsString(Map.of("fullName", "Teste Privacidade", "age", 64, "city", "Aracaju", "state", "SE", "bio", "Bio atualizada", "neighborhood", "Centro"))))
            .andExpect(status().isOk()).andExpect(jsonPath("$.birthDate").value("1962-03-21"))
            .andExpect(jsonPath("$.neighborhood").value("Centro"));
        var viewerResult = mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
            .content(json.writeValueAsString(Map.of("email", "privacy-viewer@example.invalid", "password", "test-password-123",
                "fullName", "Teste Visitante", "birthDate", "1960-01-01", "city", "Aracaju", "state", "SE"))))
            .andExpect(status().isOk()).andReturn();
        String viewer = json.readTree(viewerResult.getResponse().getContentAsString()).get("token").asText();
        mvc.perform(get("/api/users/" + owner.get("profile").get("id").asText()).header("Authorization", "Bearer " + viewer))
            .andExpect(status().isOk()).andExpect(jsonPath("$.email").doesNotExist())
            .andExpect(jsonPath("$.birthDate").doesNotExist()).andExpect(jsonPath("$.neighborhood").doesNotExist())
            .andExpect(jsonPath("$.age").isNumber());
        var list = mvc.perform(get("/api/users").header("Authorization", "Bearer " + viewer)).andExpect(status().isOk()).andReturn();
        for (var row : json.readTree(list.getResponse().getContentAsString())) {
            org.junit.jupiter.api.Assertions.assertFalse(row.has("email") || row.has("birthDate") || row.has("neighborhood"));
        }
    }

    @Test
    void rejectsNeighborhoodLongerThanStorageLimit() throws Exception {
        mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON)
            .content(json.writeValueAsString(Map.of("email", "oversized-location@example.invalid",
                "password", "test-password-123", "fullName", "Teste Cadastro", "birthDate", "1962-03-21",
                "city", "Aracaju", "state", "SE", "neighborhood", "a".repeat(101)))))
            .andExpect(status().isBadRequest());
    }

    @Autowired org.springframework.jdbc.core.JdbcTemplate jdbc;
    @Test void learningRequiresBothConsentsAndRevocationErasesSnapshots() throws Exception {
        var a=createLearningUser("consent-a@example.invalid");
        var b=createLearningUser("consent-b@example.invalid");
        mvc.perform(get("/api/settings").header("Authorization","Bearer "+a.get("token").asText()))
            .andExpect(status().isOk()).andExpect(jsonPath("$.learningConsent").value(false));
        consent(a.get("token").asText(),true);
        var first=mvc.perform(post("/api/connections").header("Authorization","Bearer "+a.get("token").asText())
            .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(Map.of("recipientId",b.get("profile").get("id").asText())))).andExpect(status().isOk()).andReturn();
        String id=json.readTree(first.getResponse().getContentAsString()).get("id").asText();
        org.junit.jupiter.api.Assertions.assertNull(jdbc.queryForObject("select requester_snapshot from connection_requests where id=?",String.class,java.util.UUID.fromString(id)));
        mvc.perform(patch("/api/connections/"+id).header("Authorization","Bearer "+b.get("token").asText()).contentType(MediaType.APPLICATION_JSON).content("{\"status\":\"REJECTED\"}")).andExpect(status().isOk());
        consent(b.get("token").asText(),true);
        mvc.perform(post("/api/connections").header("Authorization","Bearer "+a.get("token").asText()).contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(Map.of("recipientId",b.get("profile").get("id").asText())))).andExpect(status().isOk());
        String snapshot=jdbc.queryForObject("select requester_snapshot from connection_requests where id=?",String.class,java.util.UUID.fromString(id));
        org.junit.jupiter.api.Assertions.assertTrue(snapshot.contains("skillsOffered"));
        org.junit.jupiter.api.Assertions.assertFalse(snapshot.contains("email"));
        consent(a.get("token").asText(),false);
        org.junit.jupiter.api.Assertions.assertNull(jdbc.queryForObject("select requester_snapshot from connection_requests where id=?",String.class,java.util.UUID.fromString(id)));
    }
    private com.fasterxml.jackson.databind.JsonNode createLearningUser(String email) throws Exception {
        var r=mvc.perform(post("/api/auth/register").contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(Map.of("email",email,"password","test-password-123","fullName","Teste consentimento","birthDate","1960-01-01","city","Aracaju","state","SE")))).andExpect(status().isOk()).andReturn();
        return json.readTree(r.getResponse().getContentAsString());
    }
    private void consent(String token,boolean value) throws Exception {
        mvc.perform(put("/api/settings").header("Authorization","Bearer "+token).contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(Map.of("showInExplore",true,"receiveAiRecommendations",true,"highContrast",false,"fontSizeScale",1.0,"learningConsent",value)))).andExpect(status().isOk()).andExpect(jsonPath("$.learningConsent").value(value));
    }
}
