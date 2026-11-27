package br.com.conectaplus.api.service;
import br.com.conectaplus.api.domain.Profile;
import java.util.List;
import java.util.UUID;
public interface MatchingProvider {
 record Rating(UUID userId, double score, String explanation, String modelVersion, String trainingDataOrigin) {}
 List<Rating> rank(Profile requester,List<Profile> candidates);
}
