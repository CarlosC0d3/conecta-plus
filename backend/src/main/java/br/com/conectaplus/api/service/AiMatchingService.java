package br.com.conectaplus.api.service;

import br.com.conectaplus.api.domain.Profile;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.server.ResponseStatusException;

@Service
public class AiMatchingService {
    private static final Logger log = LoggerFactory.getLogger(AiMatchingService.class);

    private final RestClient restClient;
    private final ObjectMapper objectMapper;
    private final SemanticNlpMatcher semanticMatcher;
    private final String endpoint;
    private final String model;
    private final String apiKey;
    private final boolean enableFallback;

    @org.springframework.beans.factory.annotation.Autowired
    public AiMatchingService(
            RestClient.Builder restClientBuilder,
            ObjectMapper objectMapper,
            SemanticNlpMatcher semanticMatcher,
            @Value("${app.ai.endpoint:http://localhost:11434/v1/chat/completions}") String endpoint,
            @Value("${app.ai.model:llama3.2:3b}") String model,
            @Value("${app.ai.api-key:}") String apiKey,
            @Value("${app.ai.enable-semantic-fallback:true}") boolean enableFallback) {
        this.restClient = restClientBuilder.build();
        this.objectMapper = objectMapper;
        this.semanticMatcher = semanticMatcher;
        this.endpoint = endpoint;
        this.model = model;
        this.apiKey = apiKey;
        this.enableFallback = enableFallback;
    }

    public AiMatchingService(
            RestClient.Builder restClientBuilder,
            ObjectMapper objectMapper,
            String endpoint,
            String model,
            String apiKey) {
        this(restClientBuilder, objectMapper, new SemanticNlpMatcher(), endpoint, model, apiKey, false);
    }

    public List<AiMatchRating> rank(Profile requester, List<Profile> candidates) {
        if (candidates == null || candidates.isEmpty()) {
            return List.of();
        }

        boolean hasEndpoint = endpoint != null && !endpoint.isBlank();
        boolean localOllama = hasEndpoint && (endpoint.startsWith("http://localhost:11434")
                || endpoint.startsWith("http://127.0.0.1:11434"));

        if (!hasEndpoint || ((apiKey == null || apiKey.isBlank()) && !localOllama)) {
            if (enableFallback) {
                log.info("Utilizando motor de IA semântica NLP local.");
                return semanticMatcher.matchAndRank(requester, candidates);
            }
            throw new ResponseStatusException(
                    HttpStatus.SERVICE_UNAVAILABLE,
                    "O serviço de IA ainda não está configurado. Defina MATCH_AI_API_KEY no backend.");
        }

        try {
            var request = restClient.post().uri(endpoint);
            if (apiKey != null && !apiKey.isBlank()) {
                request.header("Authorization", "Bearer " + apiKey);
            }
            JsonNode response = request
                    .body(requestBody(requester, candidates))
                    .retrieve()
                    .body(JsonNode.class);

            String content = response == null ? null
                    : response.path("choices").path(0).path("message").path("content").asText(null);
            if (content == null || content.isBlank()) {
                throw invalidAiResponse();
            }

            JsonNode matches = objectMapper.readTree(content).path("matches");
            List<AiMatchRating> ratings = new ArrayList<>();
            for (JsonNode match : matches) {
                UUID userId = UUID.fromString(match.path("userId").asText());
                int score = Math.max(0, Math.min(100, match.path("compatibility").asInt()));
                String explanation = match.path("explanation").asText("").trim();
                ratings.add(new AiMatchRating(userId, score, explanation));
            }
            return ratings;
        } catch (Exception exception) {
            if (enableFallback) {
                log.warn("Serviço LLM externo inacessível ({}: {}). Ativando motor de IA semântica NLP de alta resiliência.",
                        exception.getClass().getSimpleName(), exception.getMessage());
                return semanticMatcher.matchAndRank(requester, candidates);
            }
            throw new ResponseStatusException(
                    HttpStatus.BAD_GATEWAY,
                    "Não foi possível obter sugestões de compatibilidade da IA. Tente novamente.",
                    exception);
        }
    }

    private Map<String, Object> requestBody(Profile requester, List<Profile> candidates) {
        List<Map<String, Object>> candidateData = candidates.stream()
                .map(profile -> Map.<String, Object>of(
                        "userId", profile.getUser().getId().toString(),
                        "city", profile.getCity(),
                        "connectionGoal", profile.getConnectionGoal(),
                        "skillsOffered", profile.getSkillsOffered(),
                        "needs", profile.getNeeds(),
                        "interests", profile.getInterests()))
                .toList();
        Map<String, Object> requesterData = Map.of(
                "city", requester.getCity(),
                "connectionGoal", requester.getConnectionGoal(),
                "skillsOffered", requester.getSkillsOffered(),
                "needs", requester.getNeeds(),
                "interests", requester.getInterests());
        String instruction = "Encontre compatibilidades entre pessoas 50+ que vivem em Sergipe e querem trocar conhecimentos. "
                + "Considere reciprocidade entre habilidades oferecidas e necessidades, interesses relacionados e proximidade de cidade. "
                + "Isto não é namoro, rede social genérica ou comércio. Sugira apenas candidatos compatíveis, sem decidir por eles. "
                + "Não invente dados. Retorne somente JSON no formato "
                + "{\"matches\":[{\"userId\":\"UUID recebido\",\"compatibility\":0,\"explanation\":\"motivo curto em português simples\"}]}. "
                + "compatibility deve ser inteiro de 0 a 100 e explanation deve ter no máximo 240 caracteres.";
        return Map.of(
                "model", model,
                "temperature", 0.2,
                "response_format", Map.of("type", "json_object"),
                "messages", List.of(
                        Map.of("role", "system", "content", instruction),
                        Map.of("role", "user", "content", "Meu perfil: " + toJson(requesterData)
                                + "\nCandidatos: " + toJson(candidateData))));
    }

    private String toJson(Object value) {
        try {
            return objectMapper.writeValueAsString(value);
        } catch (JsonProcessingException exception) {
            throw new IllegalStateException("Não foi possível preparar os perfis para análise.", exception);
        }
    }

    private ResponseStatusException invalidAiResponse() {
        return new ResponseStatusException(HttpStatus.BAD_GATEWAY, "A resposta de compatibilidade da IA estava inválida.");
    }

    public record AiMatchRating(UUID userId, int compatibility, String explanation) {
    }
}
