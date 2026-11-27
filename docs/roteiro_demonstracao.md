> Histórico anterior à substituição de IA em 21/11/2026. Consulte [ML atual](ml/execucao.md); instruções de provedores e seed abaixo são obsoletas.

# Roteiro Completo de Demonstração e Avaliação — Conecta+
## Plataforma Integrada Web (React) + Mobile (Flutter) + Backend (Java Spring Boot) + IA

---

### 1. Visão Geral do Produto e Missão

O **Conecta+** é uma plataforma comunitária voltada para pessoas com 50 anos ou mais residentes no estado de Sergipe.
A sua proposta de valor central é:

> **"Eu sei. Eu preciso. A IA encontra. Nós nos conectamos."**

Diferente de redes sociais genéricas ou marketplaces puramente transacionais, o Conecta+ promove a valorização de saberes acumulados ao longo da vida (artesanato, costura, culinária tradicional, informática, jardinagem, línguas, música, literatura) através do matching semântico inteligente e da conexão humana.

---

### 2. Acesso aos Ambientes de Demonstração

| Componente | Tecnologia | URL de Acesso Local |
|---|---|---|
| **Backend Principal** | Java 17 + Spring Boot 3.5.5 | `http://localhost:8080/api` |
| **Documentação OpenAPI / Swagger** | SpringDoc OpenAPI 3 | `http://localhost:8080/swagger-ui.html` |
| **Frontend Web** | React 18 + Vite | `http://localhost:5173` |
| **Aplicativo Mobile** | Flutter 3.x | Emulador Android / iOS ou `flutter run -d chrome` |

---

### 3. Usuários e Personas Pré-Cadastradas para Teste

Ao iniciar o backend pela primeira vez, o `DataInitializer` popula o banco de dados com dados realistas de Sergipe:

| Nome | E-mail | Senha | Idade | Cidade (SE) | O que ensina / oferece | O que procura / precisa |
|---|---|---|---|---|---|---|
| **Maria Silva** | `maria.silva@exemplo.com.br` | `conecta123` | 58 anos | Aracaju | Costura, Culinária sergipana | Usar smartphone, Aplicativos de banco |
| **João Santos** | `joao.santos@exemplo.com.br` | `conecta123` | 64 anos | Aracaju | Informática básica, Manutenção de celular | Pequenos reparos em roupas, Costura |
| **Ana Oliveira** | `ana.oliveira@exemplo.com.br` | `conecta123` | 55 anos | São Cristóvão | Jardinagem e plantas medicinais | Aprender idiomas (Inglês) |
| **Roberto Lima** | `roberto.lima@exemplo.com.br` | `conecta123` | 61 anos | Lagarto | Reparos domésticos e elétrica básica | Horta em pequenos espaços |
| **Clara Menezes** | `clara.menezes@exemplo.com.br` | `conecta123` | 57 anos | Itabaiana | Artesanato em renda irlandesa | Fotografia digital pelo celular |

> **Observação:** Qualquer nova conta pode ser criada imediatamente na tela de cadastro da Web ou do Mobile.

---

### 4. Roteiro Passo a Passo de Demonstração

#### Passo 1: Validação de Regras de Negócio e Onboarding (50+ em Sergipe)
1. Acesse o Web (`http://localhost:5173/register`) ou abra o aplicativo Mobile.
2. Tente registrar uma data de nascimento com menos de 50 anos de idade: o sistema bloqueia e exige idade mínima de 50 anos em conformidade com as diretrizes do projeto.
3. Cadastre um novo usuário com cidade em Sergipe (ex: Aracaju, Estância, Lagarto).
4. No fluxo de onboarding, preencha os saberes que pode compartilhar (ex: "Conserto de bicicletas") e o que precisa aprender (ex: "Receitas de doces caseiros").

#### Passo 2: Recomendações Inteligentes com IA e Explicabilidade
1. Faça login como **Maria Silva** (`maria.silva@exemplo.com.br` / `conecta123`).
2. Acesse a aba **Sugestões (Matches)** no Mobile ou no Web.
3. Observe que a IA recomenda **João Santos** com alta compatibilidade (80%+).
4. **Explicabilidade:** Observe o card "Por que a IA recomenda esta conexão?". A justificativa em linguagem natural em português explica de forma transparente a reciprocidade:
   * *Exemplo: "Recomendamos João Santos porque ele ensina Informática básica e uso seguro de smartphones, que é exatamente o que você procura aprender, enquanto você oferece Costura, habilidade que ele tem interesse em receber."*

#### Passo 3: Envio e Aceite de Solicitação de Conexão
1. No perfil recomendado de João, clique em **Solicitar Conexão**.
2. Digite uma mensagem opcional de apresentação: *"Olá Seu João! Adoraria trocar saberes com o senhor."*
3. Abra uma nova janela anônima (ou o app Mobile) e faça login como **João Santos** (`joao.santos@exemplo.com.br` / `conecta123`).
4. Acesse a aba **Conexões**: a solicitação de Maria aparecerá na aba "Recebidas" com a mensagem enviada.
5. Clique em **Aceitar**. A conexão passa para o status `ACCEPTED` em tempo real.

#### Passo 4: Chat Privado Bidirecional em Tempo Real
1. Na lista de conexões aceitas de João, clique em **Abrir Conversa** (ou aba Conversas).
2. Envie uma mensagem para Maria: *"Olá Dona Maria! Que bom nos conectarmos. Podemos marcar uma conversa amanhã?"*
3. Na janela da Maria (Web), abra a aba de **Mensagens**:
   * O indicador visual exibe a mensagem não lida.
   * Ao abrir a conversa, a mensagem é automaticamente marcada como lida e o badge é atualizado.
4. Responda pela Web: *"Perfeito, Seu João! Às 14h é um ótimo horário."*
5. A mensagem é recebida no Mobile via atualização periódica sem necessidade de recarregar a tela.

#### Passo 5: Avaliação da Conexão (Feedback Comunitário)
1. Na aba Conexões, clique no ícone de estrela (**Avaliar Troca**).
2. Selecione a nota (1 a 5 estrelas) e escreva um comentário de feedback.
3. Salve a avaliação: os dados são persistidos na entidade `Review` do backend, alimentando o histórico comunitário.

#### Passo 6: Segurança, Moderação, Denúncia e Bloqueio (LGPD & Proteção ao Idoso)
1. Na visualização de um perfil ou conversa, abra o menu de moderação.
2. **Denúncia:** Selecione *Denunciar*, informe o motivo (ex: "Comportamento abusivo") e confirme. O registro é persistido em `UserReport` para análise dos moderadores.
3. **Bloqueio:** Selecione *Bloquear Usuário*.
4. O usuário bloqueado:
   * Deixa de aparecer imediatamente nas buscas e na tela de Exploração.
   * Não é mais sugerido pelo motor de IA.
   * Não pode mais enviar mensagens ou solicitações.
5. Para gerenciar ou reverter, acesse **Configurações > Pessoas Bloqueadas** e clique em **Desbloquear**.

#### Passo 7: Acessibilidade Dedicada ao Público 50+ (WCAG 2.1 AA)
1. Acesse **Configurações & Acessibilidade**:
   * **Tamanho da Fonte:** Arraste o seletor de escala de 90% a 140%. Todo o aplicativo adapta dinamicamente sua tipografia.
   * **Modo Alto Contraste:** Ative a chave. O aplicativo adota fundo de alto contraste escuro com elementos amarelos e brancos de alta luminância, ideal para pessoas com baixa visão ou sob luz solar intensa.
   * **Áreas de Toque:** Todos os botões e seletores possuem altura mínima de 48px a 54px para facilitar o toque de mãos seniores.

#### Passo 8: Inspeção da API REST e Swagger
1. Abra no navegador `http://localhost:8080/swagger-ui.html`.
2. Explore todos os endpoints documentados:
   * `/api/auth/**` (Cadastro, Login, Me)
   * `/api/profile/**` (Perfil, Saberes, Necessidades)
   * `/api/users/**` (Busca com filtros de cidade e saberes)
   * `/api/matches/**` (Motor de IA e recomendações)
   * `/api/connections/**` (Solicitações, aceite, rejeição)
   * `/api/connections/{id}/messages` (Chat e histórico)
   * `/api/notifications/**` (Notificações in-app e leitura)
   * `/api/moderation/**` (Bloqueios e denúncias)
   * `/api/reviews/**` (Avaliações de trocas)
   * `/api/settings/**` (Preferências de privacidade e acessibilidade)
