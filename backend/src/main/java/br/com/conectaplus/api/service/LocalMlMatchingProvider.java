package br.com.conectaplus.api.service;

import br.com.conectaplus.api.domain.Profile;
import com.fasterxml.jackson.databind.JsonNode;
import java.net.URI;
import java.util.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.server.ResponseStatusException;

/** Local predictive API. Never sends account IDs, name, age, location, bio or contacts. */
@Service
@org.springframework.boot.autoconfigure.condition.ConditionalOnProperty(name="app.matching.mode", havingValue="ml")
public class LocalMlMatchingProvider implements MatchingProvider {
    private final RestClient client;
    private final String endpoint;
    private final String token;
    private final boolean allowSynthetic;

    public LocalMlMatchingProvider(RestClient.Builder builder,
            @Value("${app.ml.endpoint:http://127.0.0.1:18090/rank}") String endpoint,
            @Value("${app.ml.token:}") String token,
            @Value("${app.ml.allow-synthetic:false}") boolean allowSynthetic) {
        URI uri=URI.create(endpoint);
        // Initial deployment is same-host only; no external inference URL accepted.
        if (!"http".equals(uri.getScheme()) || !Set.of("127.0.0.1","localhost","[::1]").contains(uri.getHost())
                || uri.getUserInfo()!=null || uri.getQuery()!=null || uri.getFragment()!=null || !"/rank".equals(uri.getPath()))
            throw new IllegalArgumentException("ML deve usar /rank em loopback na mesma infraestrutura.");
        var factory=new SimpleClientHttpRequestFactory();
        factory.setConnectTimeout(2000);factory.setReadTimeout(5000);
        this.client=builder.requestFactory(factory).build();this.endpoint=endpoint;this.token=token;this.allowSynthetic=allowSynthetic;
    }

    public List<Rating> rank(Profile requester,List<Profile> candidates) {
        if(candidates.isEmpty())return List.of();
        if(token.length()<32)throw unavailable();
        try {
            Map<String,Profile> allowed=new LinkedHashMap<>();
            List<Map<String,Object>> payload=new ArrayList<>();
            for(int i=0;i<candidates.size();i++) {
                String key="c"+i;allowed.put(key,candidates.get(i));
                var entry=attributes(candidates.get(i));entry.put("candidateId",key);payload.add(entry);
            }
            JsonNode response=client.post().uri(endpoint).header("X-ML-Token",token)
                    .body(Map.of("requester",attributes(requester),"candidates",payload))
                    .retrieve().body(JsonNode.class);
            if(response==null || !response.path("matches").isArray() || response.path("matches").size()>candidates.size())throw unavailable();
            Set<String> seen=new HashSet<>();List<Rating> ratings=new ArrayList<>();
            for(JsonNode node:response.path("matches")) {
                String key=node.path("candidateId").asText();
                double score=node.path("score").asDouble(Double.NaN);
                String explanation=node.path("explanation").asText("").trim();
                String version=node.path("modelVersion").asText("");
                String origin=node.path("trainingDataOrigin").asText("");
                // This release has no reviewed real-user training protocol.
                if(!allowed.containsKey(key) || !seen.add(key) || !node.path("score").isNumber() || !Double.isFinite(score)
                        || score<0 || score>1 || explanation.isBlank() || explanation.length()>240
                        || !version.matches("[A-Za-z0-9._-]{1,80}") || !origin.equals("synthetic") || !allowSynthetic
                        || !node.path("validatedOnRealUsers").isBoolean() || node.path("validatedOnRealUsers").asBoolean())throw unavailable();
                ratings.add(new Rating(allowed.get(key).getUser().getId(),score,explanation,version,origin));
            }
            return ratings;
        } catch(Exception ignored) {
            // Do not leak response/request bodies or token; no silent fallback.
            throw unavailable();
        }
    }

    private Map<String,Object> attributes(Profile p) {
        var map=new LinkedHashMap<String,Object>();
        map.put("skillsOffered",bounded(p.getSkillsOffered()));map.put("needs",bounded(p.getNeeds()));
        map.put("interests",bounded(p.getInterests()));
        map.put("experiences",bounded(p.getExperiences()));
        map.put("connectionGoal",Set.of("LEARN","TEACH","BOTH").contains(Objects.toString(p.getConnectionGoal(),""))?p.getConnectionGoal():"LEARN");
        return map;
    }
    private List<String> bounded(Set<String> values) {
        if(values==null)return List.of();
        return values.stream().filter(Objects::nonNull).map(String::trim).filter(s->!s.isBlank())
                .sorted().limit(30).map(s->s.substring(0,Math.min(160,s.length()))).toList();
    }
    private ResponseStatusException unavailable() {
        return new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE,
                "Recomendações experimentais indisponíveis. Você pode explorar pessoas cadastradas.");
    }
}
