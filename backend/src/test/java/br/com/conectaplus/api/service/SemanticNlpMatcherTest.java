package br.com.conectaplus.api.service;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import br.com.conectaplus.api.domain.Profile;
import br.com.conectaplus.api.domain.UserAccount;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class SemanticNlpMatcherTest {
    private SemanticNlpMatcher matcher;

    @BeforeEach
    void setUp() {
        matcher = new SemanticNlpMatcher();
    }

    @Test
    @DisplayName("Cenário do Edital: Identifica compatibilidade semântica entre 'pequenos reparos em roupas' e 'ajustar roupas'")
    void matchesDifferentSemanticPhrasingsForClothingRepair() {
        // Pessoa A: Sabe realizar pequenos reparos em roupas
        Profile pessoaA = createProfile("Maria Silva", "Aracaju",
                Set.of("Pequenos reparos em roupas"),
                Set.of("Aprender informática básica"),
                Set.of("Costura", "Artesanato"));

        // Pessoa B: Quer aprender a ajustar minhas roupas
        Profile pessoaB = createProfile("João Santos", "Aracaju",
                Set.of("Informática", "Computador"),
                Set.of("Quero aprender a ajustar minhas roupas"),
                Set.of("Tecnologia", "Costura"));

        SemanticNlpMatcher.MatchScore scoreAtoB = matcher.computeSemanticScore(pessoaB, pessoaA);

        assertTrue(scoreAtoB.compatibility() >= 65,
                "A compatibilidade semântica calculada deve ser alta (>65%), obteve: " + scoreAtoB.compatibility());
        assertNotNull(scoreAtoB.explanation());
        assertFalse(scoreAtoB.explanation().isBlank());
        assertTrue(scoreAtoB.explanation().contains("Maria") || scoreAtoB.explanation().contains("ensinar"),
                "A explicação gerada pela IA deve ser compreensível e citar as afinidades");
    }

    @Test
    @DisplayName("Calcula bônus de reciprocidade quando ambas as partes podem trocar conhecimentos mutuamente")
    void awardsReciprocityBonusForMutualExchange() {
        // Pessoa A ensina Culinária e quer Jardinagem
        Profile pessoaA = createProfile("Ana Oliveira", "São Cristóvão",
                Set.of("Culinária", "Bordado"),
                Set.of("Jardinagem e cultivo de orquídeas"),
                Set.of("Gastronomia"));

        // Pessoa B ensina Jardinagem e quer Culinária
        Profile pessoaB = createProfile("Roberto Lima", "São Cristóvão",
                Set.of("Jardinagem", "Horta caseira"),
                Set.of("Culinária tradicional e bolos"),
                Set.of("Gastronomia"));

        SemanticNlpMatcher.MatchScore score = matcher.computeSemanticScore(pessoaA, pessoaB);

        assertTrue(score.compatibility() >= 80,
                "A compatibilidade para reciprocidade mútua deve ser superior a 80%, obteve: " + score.compatibility());
        assertTrue(score.explanation().contains("Roberto"), "Deve citar o nome do parceiro compatível");
    }

    @Test
    @DisplayName("Ranqueia lista de candidatos colocando os de maior afinidade primeiro")
    void ranksCandidatesInDescendingOrderOfCompatibility() {
        Profile requester = createProfile("Carlos", "Aracaju",
                Set.of("Informática"),
                Set.of("Costura"),
                Set.of("Música"));

        Profile c1 = createProfile("Marceneiro", "Aracaju",
                Set.of("Marcenaria"),
                Set.of("Eletricidade"),
                Set.of("Esportes"));

        Profile c2 = createProfile("Costureira", "Aracaju",
                Set.of("Costura e corte"),
                Set.of("Informática e celular"),
                Set.of("Música"));

        List<AiMatchingService.AiMatchRating> ranked = matcher.matchAndRank(requester, List.of(c1, c2));

        assertFalse(ranked.isEmpty());
        assertTrue(ranked.get(0).compatibility() >= ranked.get(ranked.size() - 1).compatibility(),
                "A lista de sugestões deve ser ordenada da maior para a menor compatibilidade");
        assertTrue(ranked.get(0).explanation().contains("Costureira") || ranked.get(0).compatibility() > 70);
    }

    private Profile createProfile(String name, String city, Set<String> skills, Set<String> needs, Set<String> interests) {
        UserAccount user = new UserAccount(name.toLowerCase().replaceAll("\\s+", ".") + "@exemplo.se", "hash12345678");
        Profile profile = new Profile(name, LocalDate.of(1965, 5, 20), city, "SE");
        profile.update(name, LocalDate.of(1965, 5, 20), city, "SE", "Bio de " + name, "https://avatar.test/" + name, "BOTH", skills, needs, interests);
        user.attachProfile(profile);
        return profile;
    }
}
