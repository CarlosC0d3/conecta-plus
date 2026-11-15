package br.com.conectaplus.api.service;

import br.com.conectaplus.api.domain.Profile;
import br.com.conectaplus.api.domain.UserAccount;
import br.com.conectaplus.api.domain.UserSettings;
import br.com.conectaplus.api.repository.UserAccountRepository;
import br.com.conectaplus.api.repository.UserSettingsRepository;
import java.time.LocalDate;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Inicializador de dados de demonstração com perfis reais de cidadãos 50+ em Sergipe,
 * garantindo que a plataforma comece com um catálogo rico de saberes, habilidades e
 * necessidades para conexões inteligentes da IA.
 */
@Component
public class DataInitializer implements CommandLineRunner {
    private static final Logger log = LoggerFactory.getLogger(DataInitializer.class);

    private final UserAccountRepository userRepository;
    private final UserSettingsRepository settingsRepository;
    private final PasswordEncoder passwordEncoder;

    public DataInitializer(
            UserAccountRepository userRepository,
            UserSettingsRepository settingsRepository,
            PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.settingsRepository = settingsRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(String... args) {
        if (userRepository.count() > 0) {
            log.info("Banco de dados já contém usuários cadastrados. Pulando carga inicial.");
            return;
        }

        log.info("Populando base inicial de usuários 50+ de Sergipe com saberes e necessidades...");

        String defaultPasswordHash = passwordEncoder.encode("ConectaPlus@2026");

        List<SeedUser> seedUsers = List.of(
                new SeedUser(
                        "maria.silva@conectaplus.se.gov.br",
                        "Maria Silva",
                        LocalDate.of(1964, 4, 12),
                        "Aracaju",
                        "SE",
                        "Gosto de ensinar costura tradicional, bainhas e artesanato em tecido. Tenho muita vontade de aprender a usar melhor o celular e fazer chamadas de vídeo com meus netos.",
                        "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&q=80&w=350",
                        "BOTH",
                        Set.of("Costura", "Artesanato", "Reparos em roupas"),
                        Set.of("Aprender a usar smartphone e aplicativos bancários", "Chamada de vídeo no WhatsApp"),
                        Set.of("Informática", "Culinária", "Artesanato")
                ),
                new SeedUser(
                        "joao.santos@conectaplus.se.gov.br",
                        "João Santos",
                        LocalDate.of(1968, 8, 25),
                        "Aracaju",
                        "SE",
                        "Trabalhei como marceneiro e sei fazer pequenos reparos elétricos e pintura em madeira. Gostaria de aprender informática básica e fotografia amadora.",
                        "https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&q=80&w=350",
                        "BOTH",
                        Set.of("Marcenaria", "Pintura residencial", "Reparos residenciais"),
                        Set.of("Informática básica", "Fotografia amadora pelo celular"),
                        Set.of("Tecnologia", "Música clássica", "Jardinagem")
                ),
                new SeedUser(
                        "ana.oliveira@conectaplus.se.gov.br",
                        "Ana Oliveira",
                        LocalDate.of(1960, 2, 18),
                        "São Cristóvão",
                        "SE",
                        "Faço doces tradicionais sergipanos, bolos e bordados típicos. Adoraria aprender técnicas para cultivar orquídeas e cuidar de hortas em casa.",
                        "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&q=80&w=350",
                        "BOTH",
                        Set.of("Culinária", "Bordado", "Doces caseiros"),
                        Set.of("Cultivo de orquídeas", "Cuidar de horta caseira"),
                        Set.of("Jardinagem", "Gastronomia", "Plantas")
                ),
                new SeedUser(
                        "roberto.lima@conectaplus.se.gov.br",
                        "Roberto Lima",
                        LocalDate.of(1966, 11, 5),
                        "Aracaju",
                        "SE",
                        "Entendo de pequenos reparos elétricos, troca de tomadas e manutenção doméstica. Busco quem queira trocar receitas e me ensinar jardinagem.",
                        "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&q=80&w=350",
                        "BOTH",
                        Set.of("Eletricidade", "Pequenos reparos", "Instalações simples"),
                        Set.of("Aprender cultivo de ervas", "Dicas de jardinagem"),
                        Set.of("Jardinagem", "Música", "Culinária")
                ),
                new SeedUser(
                        "clara.menezes@conectaplus.se.gov.br",
                        "Clara Menezes",
                        LocalDate.of(1962, 7, 30),
                        "Nossa Senhora do Socorro",
                        "SE",
                        "Professora aposentada de literatura. Adoro contação de histórias, redação de memórias e leitura compartilhada. Quero companhia para caminhar e conversar.",
                        "https://images.unsplash.com/photo-1567532939604-b6b5b0db2604?auto=format&fit=crop&q=80&w=350",
                        "TEACH",
                        Set.of("Literatura", "Contação de histórias", "Escrita criativa"),
                        Set.of("Companhia para caminhadas na orla", "Clube de leitura"),
                        Set.of("Música", "Poesia", "Saúde e bem-estar")
                )
        );

        for (SeedUser s : seedUsers) {
            UserAccount account = new UserAccount(s.email, defaultPasswordHash);
            Profile profile = new Profile(s.fullName, s.birthDate, s.city, s.state);
            profile.update(
                    s.fullName,
                    s.birthDate,
                    s.city,
                    s.state,
                    s.bio,
                    s.avatarUrl,
                    s.goal,
                    new LinkedHashSet<>(s.skills),
                    new LinkedHashSet<>(s.needs),
                    new LinkedHashSet<>(s.interests));
            account.attachProfile(profile);

            UserAccount saved = userRepository.save(account);
            settingsRepository.save(new UserSettings(saved));
        }

        log.info("Carga inicial de dados concluída com sucesso! ({} perfis sergipanos criados)", seedUsers.size());
    }

    private record SeedUser(
            String email,
            String fullName,
            LocalDate birthDate,
            String city,
            String state,
            String bio,
            String avatarUrl,
            String goal,
            Set<String> skills,
            Set<String> needs,
            Set<String> interests) {
    }
}
