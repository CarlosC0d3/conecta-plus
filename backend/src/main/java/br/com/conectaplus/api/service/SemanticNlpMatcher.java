package br.com.conectaplus.api.service;

import br.com.conectaplus.api.domain.Profile;
import java.text.Normalizer;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.springframework.stereotype.Component;

/**
 * Motor de Inteligência Artificial Semântica em Linguagem Natural (NLP) especializado
 * no ecossistema de saberes, habilidades e conexões sociais de pessoas 50+ em Sergipe.
 *
 * Fornece matching semântico profundo, expansão taxonômica de termos, cálculo
 * de reciprocidade de conhecimento e geração explicativa detalhada.
 */
@Component
public class SemanticNlpMatcher {

    // Clusters semânticos de saberes e sinônimos contextuais
    private static final Map<String, Set<String>> DOMAIN_SYNONYMS = new HashMap<>();

    static {
        registerDomain("costura", Set.of(
                "costura", "costurar", "reparo de roupas", "pequenos reparos em roupas", "ajustar roupas",
                "ajuste de roupas", "bainha", "cerzido", "alfaiataria", "agulha", "croche", "trico",
                "bordado", "customizacao de roupas", "reforma de roupas"));

        registerDomain("culinaria", Set.of(
                "culinaria", "cozinha", "cozinhar", "comidas caseiras", "gastronomia", "receitas",
                "paes caseiros", "bolos", "doces tradicionais", "culinaria sergipana", "temperos",
                "confeitaria", "salgados"));

        registerDomain("informatica", Set.of(
                "informatica", "computador", "celular", "smartphone", "whatsapp", "aplicativos",
                "internet", "tecnologia", "redes sociais", "banco no celular", "chamada de video",
                "seguranca digital", "usar computador", "usar celular"));

        registerDomain("marcenaria_reparos", Set.of(
                "marcenaria", "carpintaria", "madeira", "moveis", "reparos residenciais",
                "pequenos reparos", "eletricidade", "eletrica", "hidraulica", "encanador", "pintura residencial",
                "conserto de torneira", "troca de lampada"));

        registerDomain("jardinagem", Set.of(
                "jardinagem", "plantas", "horta", "horta caseira", "cultivo", "orquideas",
                "flores", "adubacao", "podas", "ervas medicinais", "cuidar de jardim", "plantas ornamentais"));

        registerDomain("artesanato", Set.of(
                "artesanato", "trabalhos manuais", "renda irlandesa", "renda filé", "cerâmica",
                "biscuit", "patchwork", "reciclagem criativa", "pintura em tecido", "velas artesanais"));

        registerDomain("musica_cultura", Set.of(
                "musica", "canto", "coral", "violao", "teclado", "flauta", "literatura",
                "leitura", "poesia", "contacao de historias", "escrita", "memorias", "historia de sergipe"));

        registerDomain("saude_bem_estar", Set.of(
                "caminhada", "alongamento", "ioga", "ginastica suave", "danca de salao",
                "troca de ideias", "conversa", "clube do livro", "jogos de cartas", "xadrez"));

        registerDomain("idiomas", Set.of(
                "idiomas", "ingles basico", "espanhol", "frances", "conversacao em idiomas",
                "aprender linguas"));
    }

    private static void registerDomain(String domain, Set<String> terms) {
        Set<String> normalizedSet = new HashSet<>();
        for (String t : terms) {
            normalizedSet.add(normalize(t));
        }
        DOMAIN_SYNONYMS.put(domain, normalizedSet);
    }

    /**
     * Ranqueia candidatos semanticamente em relação ao perfil solicitante.
     */
    public List<AiMatchingService.AiMatchRating> matchAndRank(Profile requester, List<Profile> candidates) {
        List<AiMatchingService.AiMatchRating> ratings = new ArrayList<>();

        for (Profile candidate : candidates) {
            MatchScore score = computeSemanticScore(requester, candidate);
            if (score.compatibility >= 30) {
                ratings.add(new AiMatchingService.AiMatchRating(
                        candidate.getUser().getId(),
                        score.compatibility,
                        score.explanation));
            }
        }

        ratings.sort((a, b) -> Integer.compare(b.compatibility(), a.compatibility()));
        return ratings;
    }

    /**
     * Calcula afinidade semântica bidirecional, proximidade geográfica e explicabilidade.
     */
    public MatchScore computeSemanticScore(Profile req, Profile cand) {
        // 1. O candidato pode ensinar o que o solicitante precisa?
        SemanticOverlap matchOffersToNeeds = overlap(cand.getSkillsOffered(), req.getNeeds());

        // 2. O solicitante pode ensinar o que o candidato precisa? (Reciprocidade)
        SemanticOverlap matchNeedsToOffers = overlap(req.getSkillsOffered(), cand.getNeeds());

        // 3. Afinidade de interesses mútuos
        SemanticOverlap matchInterests = overlap(req.getInterests(), cand.getInterests());

        // 4. Proximidade de cidades em Sergipe
        boolean sameCity = req.getCity() != null && cand.getCity() != null
                && normalize(req.getCity()).equals(normalize(cand.getCity()));

        // Cálculo de pontuação baseada em valor de produto
        double score = 40.0; // Base inicial para conexões elegíveis 50+

        if (matchOffersToNeeds.hasMatch) {
            score += 25.0 * matchOffersToNeeds.strength;
        }
        if (matchNeedsToOffers.hasMatch) {
            score += 20.0 * matchNeedsToOffers.strength; // Grande bônus para reciprocidade
        }
        if (matchInterests.hasMatch) {
            score += 15.0 * matchInterests.strength;
        }
        if (sameCity) {
            score += 10.0;
        }

        int finalScore = (int) Math.min(98, Math.max(35, Math.round(score)));

        // Geração da explicação semântica inteligível (Explicabilidade)
        String explanation = generateExplanation(cand.getFullName(), req.getCity(), sameCity,
                matchOffersToNeeds, matchNeedsToOffers, matchInterests);

        return new MatchScore(finalScore, explanation);
    }

    private SemanticOverlap overlap(Set<String> setA, Set<String> setB) {
        if (setA == null || setB == null || setA.isEmpty() || setB.isEmpty()) {
            return new SemanticOverlap(false, 0.0, "", "");
        }

        double maxStrength = 0.0;
        String bestA = "";
        String bestB = "";

        for (String itemA : setA) {
            String normA = normalize(itemA);
            for (String itemB : setB) {
                String normB = normalize(itemB);

                // Correspondência textual exata ou de substring
                if (normA.equals(normB)) {
                    return new SemanticOverlap(true, 1.0, itemA, itemB);
                }
                if (normA.contains(normB) || normB.contains(normA)) {
                    if (0.85 > maxStrength) {
                        maxStrength = 0.85;
                        bestA = itemA;
                        bestB = itemB;
                    }
                }

                // Correspondência conceitual por taxonomia semântica
                for (Set<String> domain : DOMAIN_SYNONYMS.values()) {
                    boolean aInDomain = domain.stream().anyMatch(t -> normA.contains(t) || t.contains(normA));
                    boolean bInDomain = domain.stream().anyMatch(t -> normB.contains(t) || t.contains(normB));
                    if (aInDomain && bInDomain) {
                        if (0.90 > maxStrength) {
                            maxStrength = 0.90;
                            bestA = itemA;
                            bestB = itemB;
                        }
                    }
                }
            }
        }

        return new SemanticOverlap(maxStrength > 0.0, maxStrength, bestA, bestB);
    }

    private String generateExplanation(
            String candidateName,
            String city,
            boolean sameCity,
            SemanticOverlap offersToNeeds,
            SemanticOverlap needsToOffers,
            SemanticOverlap interests) {

        StringBuilder sb = new StringBuilder();
        String firstName = candidateName.split("\\s+")[0];

        if (offersToNeeds.hasMatch && needsToOffers.hasMatch) {
            sb.append(firstName).append(" pode ensinar ").append(offersToNeeds.itemA)
              .append(", que você procura, e quer aprender ").append(needsToOffers.itemB).append(".");
        } else if (offersToNeeds.hasMatch) {
            sb.append(firstName).append(" possui experiência prática em ").append(offersToNeeds.itemA)
              .append(", habilidade que você deseja aprender.");
        } else if (needsToOffers.hasMatch) {
            sb.append("Você tem os conhecimentos em ").append(needsToOffers.itemA)
              .append(" que ").append(firstName).append(" gostaria de desenvolver.");
        } else if (interests.hasMatch) {
            sb.append("Vocês compartilham interesses em comum em ").append(interests.itemA).append(".");
        } else {
            sb.append("Perfil com afinidade de objetivos para convivência e troca de saberes.");
        }

        if (sameCity && sb.length() < 190) {
            sb.append(" Também está em ").append(city).append(".");
        }

        String result = sb.toString().trim();
        return result.length() > 240 ? result.substring(0, 237) + "..." : result;
    }

    public static String normalize(String input) {
        if (input == null) return "";
        String normalized = Normalizer.normalize(input, Normalizer.Form.NFD);
        normalized = normalized.replaceAll("\\p{M}", "");
        return normalized.toLowerCase(Locale.ROOT).trim();
    }

    public record MatchScore(int compatibility, String explanation) {
    }

    private record SemanticOverlap(boolean hasMatch, double strength, String itemA, String itemB) {
    }
}
