# Conecta+
> **"Eu sei. Eu preciso. A IA encontra. Nós nos conectamos."**  
> *Plataforma integrada Web + Mobile para troca de saberes, valorização da experiência e conexões comunitárias entre pessoas 50+ em Sergipe.*

---

## 1. Visão Geral

O **Conecta+** é uma plataforma digital desenvolvida para transformar a forma como pessoas com 50 anos ou mais em Sergipe compartilham seus conhecimentos e aprendem novas habilidades.

Em vez de operar como um marketplace financeiro ou uma rede social genérica, o Conecta+ coloca a **troca mútua e a solidariedade comunitária** no centro da experiência. Através de Inteligência Artificial semântica, a plataforma analisa o que cada usuário sabe ensinar e o que gostaria de aprender, sugerindo conexões complementares com explicabilidade em linguagem natural.

---

## 2. Arquitetura da Plataforma

A arquitetura do Conecta+ segue o princípio de **Fonte Única da Verdade (Single Source of Truth)**:

```
                  ┌──────────────────────────────┐
                  │    React 18 + Vite (Web)     │
                  │      Público 50+ / Desktop   │
                  └──────────────┬───────────────┘
                                 │ HTTP / REST
                                 ▼
┌────────────────────────────────────────────────────────────────┐
│             BACKEND PRINCIPAL (Java 17 + Spring Boot 3.5.5)    │
│  - Controladores MVC RESTful (OpenAPI / Swagger)               │
│  - Autenticação e Autorização JWT Centralizada                 │
│  - Motor de IA Semântica NLP + Fallback LLM Resiliente        │
│  - Regras de Negócio e Moderação (LGPD & Segurança)            │
└────────────────────────────────┬───────────────────────────────┘
                                 ▲
                                 │ HTTP / REST
                  ┌──────────────┴───────────────┐
                  │    Flutter 3.x (Mobile)      │
                  │   Android / iOS / PWA 50+    │
                  └──────────────────────────────┘
                                 │
                                 ▼
                  ┌──────────────────────────────┐
                  │     PostgreSQL / H2 Engine   │
                  │      Banco Relacional Único  │
                  └──────────────────────────────┘
```

### Principais Pilares da Arquitetura:
1. **Backend Unificado:** Atende indistintamente o aplicativo Mobile (Flutter) e a aplicação Web (React), garantindo consistência total nas regras de negócio, dados e permissões.
2. **Compatibilidade Dual de Contratos:** Endpoints e DTOs mapeiam de forma transparente os padrões de rotas e formatos esperados por ambas as aplicações frontend.
3. **Resiliência de IA:** O motor combina **Matching Semântico NLP em Português** (com clusters de sinônimos para saberes como costura, culinária, celular/informática, artesanato, marcenaria) com integração a LLM via API, garantindo zero indisponibilidade mesmo em ambientes de avaliação offline.
4. **Persistência Relacional Confiável:** Suporte nativo a PostgreSQL com fallback embutido persistente em arquivo (`H2 file-mode PostgreSQL compatibility`) para execução sem atrito em qualquer computador de teste.

---

## 3. Tecnologias Utilizadas

| Camada | Tecnologia | Destaques |
|---|---|---|
| **Web** | React 18, Vite, Lucide Icons | Design limpo, acessível, responsivo, sem dependência de dados mockados |
| **Mobile** | Flutter 3.x, Dart 3 | Componentes com alvos de toque mínimos de 48-54px, escala dinâmica de texto, alto contraste |
| **Backend** | Java 17, Spring Boot 3.5.5, Spring Security, Hibernate / JPA | Arquitetura MVC, validações, OpenAPI/Swagger 3 |
| **Banco de Dados** | PostgreSQL 16 / H2 Engine Mode PostgreSQL | Modelagem normalizada, integridade referencial, persistência em disco |
| **Inteligência Artificial** | Semantic NLP Matching + OpenAI/Ollama API | Compatibilidade bidirecional de saberes, bônus de reciprocidade e justificativa natural |
| **Segurança & LGPD** | BCrypt, JWT, Sistema de Denúncias e Bloqueio | Minimização de dados, controle de privacidade de perfis |

---

## 4. Instruções de Execução

### Pré-requisitos
- **Java:** JDK 17 ou superior instalado (`java -version`).
- **Node.js:** Versão 18 ou superior (`node -v`).
- **Flutter:** SDK Flutter 3.x instalado (`flutter --version`) para compilar o mobile.

---

### 4.1. Iniciando o Backend

O backend utiliza o Gradle Wrapper incluído no repositório.

```bash
# Navegar até o diretório do backend
cd backend

# Executar a aplicação Spring Boot
# No Windows:
gradlew.bat bootRun

# No Linux / macOS:
./gradlew bootRun
```

O servidor iniciará na porta **8080**:
* **API REST:** `http://localhost:8080/api`
* **Swagger UI / Documentação Interativa:** `http://localhost:8080/swagger-ui.html`

> **Dica:** O backend vem configurado com um inicializador de dados (`DataInitializer`) que popula automaticamente 5 perfis realistas de pessoas 50+ residentes em Sergipe (Aracaju, São Cristóvão, Lagarto e Itabaiana).

---

### 4.2. Iniciando a Aplicação Web (React)

```bash
# Navegar até o diretório web
cd web

# Instalar dependências (caso seja a primeira execução)
npm install

# Iniciar servidor de desenvolvimento Vite
npm run dev
```

A aplicação Web estará acessível em:
* **Frontend Web:** `http://localhost:5173`

---

### 4.3. Iniciando a Aplicação Mobile (Flutter)

```bash
# Navegar até o diretório do app mobile
cd mobile/conecta_mobile

# Obter dependências do Flutter
flutter pub get

# Executar os testes automatizados
flutter test

# Executar a análise estática
flutter analyze

# Executar no dispositivo conectado ou no navegador Web
flutter run -d chrome
# ou para Android:
# flutter run -d android
```

---

## 5. Personas Pré-Carregadas para Avaliação

Para facilitar a testagem imediata, o banco já contém as seguintes contas ativas:

| Nome | E-mail | Senha | Idade | Cidade | O que ensina | O que precisa |
|---|---|---|---|---|---|---|
| **Maria Silva** | `maria.silva@exemplo.com.br` | `conecta123` | 58 anos | Aracaju | Costura, Culinária sergipana | Usar smartphone, Aplicativos de banco |
| **João Santos** | `joao.santos@exemplo.com.br` | `conecta123` | 64 anos | Aracaju | Informática básica, Celular | Reparos em roupas, Costura |
| **Ana Oliveira** | `ana.oliveira@exemplo.com.br` | `conecta123` | 55 anos | São Cristóvão | Jardinagem e plantas medicinais | Idiomas (Inglês) |
| **Roberto Lima** | `roberto.lima@exemplo.com.br` | `conecta123` | 61 anos | Lagarto | Reparos domésticos, Elétrica básica | Horta comunitária |
| **Clara Menezes** | `clara.menezes@exemplo.com.br` | `conecta123` | 57 anos | Itabaiana | Renda irlandesa, Bordado | Fotografia digital pelo celular |

---

## 6. Funcionalidades Principais

1. **Onboarding & Validação Etária:** Restrição rigorosa de idade (mínimo de 50 anos) e territorial (Sergipe).
2. **Recomendações com IA & Explicabilidade:** Motor semântico com pontuação e justificativa legível ("Por que a IA recomenda esta conexão?").
3. **Exploração & Busca Avançada:** Filtros por cidade de Sergipe, habilidades oferecidas e papéis de interesse.
4. **Ciclo Completo de Conexões:** Solicitação com mensagem personalizada, aceite, recusa e lista ativa.
5. **Comunicação Privada (Chat):** Mensagens em tempo real com indicador de não lidas e atualização periódica.
6. **Avaliação Comunitária de Trocas:** Notas de 1 a 5 estrelas e comentários para enriquecer a reputação dos saberes.
7. **Segurança, Moderação & Bloqueio:** Ferramentas integradas para denúncia e bloqueio imediato com exclusão de buscas.
8. **Acessibilidade 50+ (WCAG 2.1 AA):**
   * Escala dinâmica de tipografia (90% a 140%).
   * Modo Alto Contraste para baixa visão e iluminação intensa.
   * Áreas de toque confortáveis (mínimo de 48px).

---

## 7. Roteiro de Demonstração e Documentação

Consulte o documento detalhado em [roteiro_demonstracao.md](file:///c:/Users/cc005/conecta-plus/docs/roteiro_demonstracao.md) para o passo a passo completo de testes e avaliação acadêmica.
