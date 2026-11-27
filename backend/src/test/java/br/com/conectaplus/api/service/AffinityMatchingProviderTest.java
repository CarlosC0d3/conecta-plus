package br.com.conectaplus.api.service;
import br.com.conectaplus.api.domain.*;
import java.util.*;
import org.junit.jupiter.api.Test;
import static org.mockito.Mockito.*;
import static org.junit.jupiter.api.Assertions.*;

class AffinityMatchingProviderTest {
    Profile profile(Set<String> skills, Set<String> needs, Set<String> interests) {
        Profile p=mock(Profile.class); UserAccount u=mock(UserAccount.class);
        when(u.getId()).thenReturn(UUID.randomUUID()); when(p.getUser()).thenReturn(u);
        when(p.getSkillsOffered()).thenReturn(skills); when(p.getNeeds()).thenReturn(needs);
        when(p.getInterests()).thenReturn(interests); return p;
    }
    @Test void matchesUserAttributesWithoutTrainingAndNormalizesAccents() {
        var a=profile(Set.of("Costura"),Set.of(" INFORMÁTICA "),Set.of("Música"));
        var b=profile(Set.of("informatica"),Set.of("costura"),Set.of("musica"));
        var results=new AffinityMatchingProvider().rank(a,List.of(b));
        assertEquals(1,results.size()); assertEquals(1,results.get(0).score(),.00001);
        assertEquals("user-provided",results.get(0).trainingDataOrigin());
        assertTrue(results.get(0).explanation().contains("interesses em comum"));
    }
    @Test void doesNotInventAffinityForUnrelatedOrEmptyProfiles() {
        var a=profile(Set.of("costura"),Set.of(),Set.of());
        var b=profile(Set.of("jardinagem"),Set.of("música"),Set.of());
        assertTrue(new AffinityMatchingProvider().rank(a,List.of(b)).isEmpty());
    }
}
