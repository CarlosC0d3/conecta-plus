# Conecta+ | Aplicação Web

> Plataforma de conexões sociais, colaboração e troca de habilidades voltada ao público 50+ com foco inicial em Sergipe.

---

## 👥 Equipe do Projeto
- **João Inácio** — Desenvolvedor Web (React, JavaScript, Acessibilidade, Integração REST)
- **Carlos César** — Desenvolvedor Mobile (Flutter, Integração REST)
- **Backend Compartilhado** — Java, Spring Boot, Hibernate / JPA, PostgreSQL, IA de Recomendação

---

## 🎨 Identidade Visual e Acessibilidade (50+)
A identidade visual foi rigorosamente adaptada a partir dos protótipos aprovados:
- **Cores Principais**: Laranja Terracota (`#F47735`), Verde Petróleo Escuro (`#00564F`), Fundo Suave (`#FAF7F2`)
- **Recursos de acessibilidade (sem certificação WCAG)**:
  - Controles de acessibilidade na página de Configurações
  - Controle de tamanho de texto dinâmico (**A-**, **Padrão**, **A+**)
  - Modo de **Alto Contraste** acessível com um clique
  - Foco de teclado visível (`:focus-visible` com offset)
  - Áreas de toque confortáveis (mínimo de 48px a 56px)
  - Links de salto para o conteúdo principal (`.skip-link`)

---

## 🏗️ Arquitetura Front-end
```
conecta+/
├── public/
│   └── favicon.svg           # Logo institucional Conecta+ em SVG
├── src/
│   ├── assets/               # Imagens e ícones
│   ├── components/
│   │   ├── common/           # Logo, Avatar
│   │   ├── layout/           # Sidebar, Header, AppLayout
│   │   └── ui/               # Button, Badge, Card, Input
│   ├── context/
│   │   ├── AccessibilityContext.jsx # Escala de fontes e alto contraste
│   │   └── AuthContext.jsx          # Sessão, token JWT e usuário
│   ├── pages/
│   │   ├── Landing/          # Landing page institucional responsiva
│   │   ├── Auth/             # Login e Cadastro em 3 passos
│   │   ├── Dashboard/        # Visão geral (Hero banner, Matches IA, Filtros rápidos)
│   │   ├── Explore/          # Descoberta de pessoas com busca e filtros por Sergipe
│   │   ├── Matches/          # Recomendações da IA, conexões ativas e solicitações
│   │   ├── Messages/         # Chat 1:1 acessível
│   │   ├── Profile/          # Gestão de habilidades, interesses e necessidades
│   │   └── Settings/         # Configurações de leitura e privacidade
│   ├── routes/
│   │   └── AppRoutes.jsx     # Roteador central com rotas públicas e privadas
│   ├── services/
│   │   └── api.js            # Cliente REST com fallback resiliente para o MVP
│   ├── styles/
│   │   ├── variables.css     # Design tokens e variáveis de acessibilidade
│   │   └── global.css        # Reset, tipografia e utilitários WCAG
│   ├── App.jsx
│   └── main.jsx
├── .env.example
├── package.json
├── vite.config.js
└── README.md
```

---

## ⚙️ Variáveis de Ambiente (`.env`)
```bash
# URL base do backend compartilhado (Spring Boot API)
VITE_API_URL=http://localhost:8080/api

# Fallback simulado caso o backend local esteja offline durante desenvolvimento
VITE_ENABLE_MOCK=true
```

---

## 🚀 Como Executar o Projeto

```bash
# 1. Instalar dependências
npm install

# 2. Executar em modo desenvolvimento
npm run dev

# 3. Gerar build de produção
npm run build

# 4. Pré-visualizar build
npm run preview
```
