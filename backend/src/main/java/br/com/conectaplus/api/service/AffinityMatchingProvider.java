package br.com.conectaplus.api.service;

import br.com.conectaplus.api.domain.Profile;
import java.text.Normalizer;
import java.util.*;
import org.springframework.stereotype.Service;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;

/** Transparent matching from user-entered attributes; no training or inferred personal data. */
@Service
@ConditionalOnProperty(name="app.matching.mode", havingValue="affinity", matchIfMissing=true)
public class AffinityMatchingProvider implements MatchingProvider {
    private Set<String> normalized(Set<String> values) {
        Set<String> result = new TreeSet<>();
        if (values != null) for (String value : values) {
            if (value == null) continue;
            String text = Normalizer.normalize(value, Normalizer.Form.NFD)
                    .replaceAll("\\p{M}", "").toLowerCase(Locale.ROOT).trim().replaceAll("\\s+", " ");
            if (!text.isEmpty()) result.add(text);
        }
        return result;
    }
    private int common(Set<String> a, Set<String> b) {
        Set<String> copy = new HashSet<>(a); copy.retainAll(b); return copy.size();
    }
    private double coverage(Set<String> needs, Set<String> skills) {
        return needs.isEmpty() ? 0 : (double)common(needs, skills) / needs.size();
    }
    @Override public List<Rating> rank(Profile requester, List<Profile> candidates) {
        var skills = normalized(requester.getSkillsOffered());
        var needs = normalized(requester.getNeeds());
        var interests = normalized(requester.getInterests());
        List<Rating> result = new ArrayList<>();
        for (Profile candidate : candidates) {
            var offered = normalized(candidate.getSkillsOffered());
            var wanted = normalized(candidate.getNeeds());
            var shared = normalized(candidate.getInterests());
            Set<String> union = new HashSet<>(interests); union.addAll(shared);
            double score = .4 * coverage(needs, offered) + .4 * coverage(wanted, skills)
                    + (union.isEmpty() ? 0 : .2 * common(interests, shared) / union.size());
            if (score <= 0) continue;
            List<String> reasons = new ArrayList<>();
            if (common(needs, offered) > 0) reasons.add("Pode ajudar no que você deseja aprender");
            if (common(wanted, skills) > 0) reasons.add("Pode aprender com suas habilidades");
            if (common(interests, shared) > 0) reasons.add("Vocês têm interesses em comum");
            result.add(new Rating(candidate.getUser().getId(), score, String.join(". ", reasons) + ".",
                    "affinity-v1", "user-provided"));
        }
        result.sort(Comparator.comparingDouble(Rating::score).reversed().thenComparing(Rating::userId));
        return result;
    }
}
