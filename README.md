# Conecta+

> Uma plataforma de troca de saberes para pessoas 50+ em Sergipe.

O Conecta+ aproxima pessoas que querem ensinar, aprender e compartilhar experiências. Cada perfil informa suas habilidades, interesses e necessidades; a plataforma identifica afinidades entre esses dados e facilita o início de uma conversa segura.

![Web](https://img.shields.io/badge/React-Web-087f5b?logo=react&logoColor=white)
![Mobile](https://img.shields.io/badge/Flutter-Mobile-087f5b?logo=flutter&logoColor=white)
![API](https://img.shields.io/badge/Spring%20Boot-API-087f5b?logo=springboot&logoColor=white)
![Banco](https://img.shields.io/badge/PostgreSQL-Banco-087f5b?logo=postgresql&logoColor=white)

## O que a plataforma oferece

- Cadastro com data de nascimento e localização.
- Perfil com habilidades, interesses, necessidades e experiências.
- Busca de pessoas e sugestões por afinidade.
- Favoritos, pedidos de conexão e aceite ou recusa.
- Conversas liberadas somente após a conexão ser aceita.
- Avaliação da utilidade da troca realizada.
- Notificações, bloqueio e denúncia de perfis.
- Recuperação de senha por e-mail local durante o uso em desenvolvimento.
- Preferências de acessibilidade e privacidade.

As afinidades são transparentes: comparam habilidades, interesses e necessidades informados pelos próprios participantes. Elas não representam probabilidade de sucesso nem dependem de um modelo de IA treinado.

## Arquitetura

```text
Navegador ── React (porta 8088) ─────┐
                                      ├── API Spring Boot (porta 18088)
Navegador ── Flutter Web (porta 8089) ┘             │
                                                    ├── PostgreSQL
                                                    └── Mailpit local (porta 8025)
```

O Docker Compose inicia todos os serviços necessários. O banco fica em um volume persistente, portanto os dados continuam disponíveis após reiniciar os contêineres.

## Início rápido

### Pré-requisito

Instale e inicie o Docker Desktop. Não é necessário instalar Java, Node, PostgreSQL ou Flutter para executar a versão completa por Docker.

### Executar localmente

No PowerShell, na raiz do projeto:

```powershell
.\scripts\configure-local.ps1
docker compose up -d --build
```

Na primeira execução, o Docker baixa imagens e compila os aplicativos; isso pode levar alguns minutos.

| Serviço | Endereço | Finalidade |
| --- | --- | --- |
| Web React | http://localhost:8088 | Interface web principal |
| Flutter Web | http://localhost:8089 | Experiência mobile no navegador |
| API | http://localhost:18088/api/health | Verificação da API |
| Mailpit | http://localhost:8025 | Caixa de e-mail local para recuperação de senha |

Não há contas de demonstração nem dados criados automaticamente. Crie uma conta pela interface para começar a usar.

### Verificar os serviços

```powershell
.\scripts\check-local-health.ps1
```

### Parar sem apagar dados

```powershell
docker compose stop
```

Também é possível usar `docker compose down` para remover os contêineres e manter o banco. **Não execute `docker compose down -v`**: esse comando remove o volume do PostgreSQL e apaga os dados locais.

## Estrutura do repositório

| Pasta | Conteúdo |
| --- | --- |
| `web/` | Interface React e servidor web de produção |
| `mobile/conecta_mobile/` | Aplicativo Flutter para web, Android, iOS, Windows, macOS e Linux |
| `backend/` | API Spring Boot, regras de negócio e migrações do banco |
| `scripts/` | Configuração local e verificação de disponibilidade |
| `compose.yaml` | Serviços Docker da aplicação completa |

## Desenvolvimento

| Parte | Versão principal | Comandos úteis |
| --- | --- | --- |
| Backend | Java 17 / Spring Boot | `cd backend; .\gradlew.bat --no-daemon test` |
| Web | Node 24 / React | `cd web; npm ci; npm run build` |
| Mobile | Flutter 3.44+ | `cd mobile/conecta_mobile; flutter analyze; flutter test` |

Para gerar um APK de desenvolvimento para o emulador Android:

```powershell
cd mobile/conecta_mobile
flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:18088/api
```

Em um celular conectado por USB, execute `adb reverse tcp:18088 tcp:18088` e use `http://localhost:18088/api` como endereço da API.

## Segurança e privacidade

- Senhas são armazenadas de forma protegida; a API usa autenticação por token.
- Data de nascimento, e-mail e bairro não são expostos nos perfis públicos.
- O chat só fica disponível depois do aceite mútuo da conexão.
- A recuperação de senha usa códigos temporários de uso único.
- Os arquivos `.env`, backups e chaves ficam fora do Git. Use `.env.example` apenas como referência de variáveis.
- O Mailpit é somente local: ele exibe e-mails no computador, sem enviar mensagens para a Internet.

## Estado do projeto

O projeto está preparado para uso local completo com Docker. Para disponibilizá-lo publicamente, ainda será necessário configurar hospedagem, domínio com HTTPS, SMTP real, política de privacidade e testes em aparelhos físicos antes da publicação em lojas.

## Documentação por aplicativo

- [API Spring Boot](backend/README.md)
- [Aplicativo Flutter](mobile/conecta_mobile/README.md)

---

Desenvolvido para conectar saberes, experiências e pessoas.
