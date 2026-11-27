> Histórico anterior à substituição de IA em 21/11/2026. Consulte [ML atual](ml/execucao.md); instruções de provedores e seed abaixo são obsoletas.

# Continuação da implementação — 17/11/2026

Estado: entrega parcial, não pronta para publicação. Este relatório complementa e atualiza a auditoria inicial.

## Implementado nesta continuação

- PostgreSQL é o banco padrão. H2 ficou em perfil explícito local-h2. JWT_SECRET obrigatório no perfil padrão.
- Recuperação: 32 bytes aleatórios, token de 43 caracteres enviado por SMTP; somente SHA-256 persistido; expiração de 15 minutos; consumo único sob bloqueio pessimista; intervalo de 60 segundos entre solicitações por conta; resposta genérica para conta inexistente; senha mínima de 8 caracteres. SMTP desabilitado retorna 503. React e Flutter recebem o token por entrada manual, nunca pela resposta HTTP.
- Migração SQL incremental não destrutiva para as três colunas de recuperação. Ainda não existe pipeline completo de migrações/baseline: Hibernate update permanece ativo por padrão.
- IA: timeout de conexão 5s/leitura 20s, validação de array, quantidade, UUID candidato conhecido, duplicação, inteiro entre 0 e 100 e explicação não vazia de até 240 caracteres. Logs de fallback não incluem corpo de erro do provedor. Fallback continua desativado por padrão.
- Removidos todos os mocks da camada HTTP Web, inclusive autenticação simulada e conversas fictícias.
- Removido contador fixo de notificações da barra lateral. Rótulos Explorar pessoas e Recomendações (IA).
- Símbolo PNG original fornecido aplicado na marca React, favicon e componente BrandMark Flutter. Sem alteração dos pixels da imagem. Verde-petróleo definido como cor primária Web. Isso não comprova fidelidade completa ao layout.

## Evidências executadas

- Gradle test: 16 casos passaram (incluindo 2 novos de recuperação e 3 casos parametrizados de resposta inválida da IA).
- Gradle bootJar: passou.
- Build React: passou antes e depois das alterações iniciais; reconstrução final realizada após remoção dos mocks.
- Flutter pub get, analyze, test e build web executados. Resultado final na resposta da continuação. Testes anteriores ao asset: 2 passaram; analyze sem problemas; build web passou.
- PostgreSQL 17.11 em container separado conecta-audit-postgres-20261117, porta 55432. Sem uso do volume original.
- scripts/verify-api-postgres.mjs passou contra a API na porta 18080: contas isoladas, solicitação/aceite, chat bloqueado antes do aceite, envio bilateral, conteúdo do histórico conferido, acesso de terceiro e anônimo negado.
- Quatro mensagens persistidas antes e depois de reiniciar o PostgreSQL. A primeira execução criou dados antes de falhar na leitura de uma resposta vazia; o teste foi corrigido e passou. Não é teste pela interface Web/Flutter.

## Limitações e próximos passos executáveis

1. Recuperação: validar entrega com SMTP configurado; adicionar controle de abuso global/IP, fila assíncrona e revogação de sessões anteriores à troca de senha. O intervalo por conta não substitui proteção global. SMTP síncrono ainda pode produzir diferenças de tempo entre contas existentes e inexistentes.
2. Implementar favoritos completos e páginas faltantes, cancelamento/desconexão, validar exclusão de conta e e-mail. Não foram concluídos nesta etapa.
3. Criar baseline SQL versionado e executar migrações automaticamente; validar migração de banco existente com backup. Não converter nem apagar H2 existente automaticamente.
4. Configurar provedor de IA e validar compatibilidade semântica real. Nenhuma chamada externa real comprovada. Pontuação do modelo é estimativa e não probabilidade calibrada.
5. Aplicar a estrutura integral do design, revisar responsividade e acessibilidade visual; testar navegação real em Chrome e o cenário cruzado Web/Flutter. Não houve comparação por screenshots nesta etapa. Ícones nativos Android/iOS não atualizados.
6. Obter Canvas e roadmap originais, liderança e governança da equipe, sem inventar informações.

## Configuração de execução

Backend: definir DATABASE_URL=jdbc:postgresql://localhost:5432/conecta_plus, DB_USERNAME, DB_PASSWORD e JWT_SECRET privado; executar gradlew.bat bootRun em backend. O compose existente em database usa a porta 5432 e exige senha consistente. Para base existente, revisar e aplicar database/migrations/001_password_recovery.sql. Hibernate update ainda é provisório.

SMTP: MAIL_ENABLED=true, MAIL_FROM, SMTP_HOST, SMTP_PORT, SMTP_USERNAME, SMTP_PASSWORD, SMTP_AUTH e SMTP_STARTTLS. A configuração padrão usa STARTTLS na porta 587. Não inserir credenciais em arquivos versionados.

IA: MATCH_AI_ENDPOINT, MATCH_AI_MODEL, MATCH_AI_API_KEY quando exigida. Não habilitar MATCH_AI_SEMANTIC_FALLBACK para comprovar o edital.

React: cd web; npm install; npm run dev. VITE_API_URL aponta para a API. Flutter: cd mobile/conecta_mobile; flutter pub get; flutter analyze; flutter test; flutter run -d chrome. Revisar a URL de API do app para dispositivo físico.

Teste API isolado: iniciar API na porta 18080 com PostgreSQL exclusivo, então node scripts/verify-api-postgres.mjs. O script cria contas identificadas como teste e não deve ser usado em produção. Container de testes preservado para inspeção; não confundir com banco principal.

## Conformidade

Stack exigida preservada e PostgreSQL executado. Arquitetura MVC existente. IA configurável e testes de contrato, mas inferência externa pendente. Fidelidade ao roadmap não demonstrada sem original. Layout, funcionalidades e demonstração cruzada ainda parciais. Não há base para atribuir nota nem declarar prontidão.

## Arquivos e encerramento

A lista de arquivos modificados está em arquivos-alterados-2026-11-17.txt (inclui a alteração preexistente em backend/bin/main/application.yml, preservada). A suíte backend terminou com 16 testes, zero falhas/erros. Build React final passou: bundle JavaScript 292,32 kB, gzip 80,48 kB. Flutter final: dependências resolvidas, analyze sem problemas e 2 testes aprovados. A prova de banco foi feita por HTTP e SQL; não houve execução visual do cenário completo.

Build Flutter Web final aprovado após inclusão da marca original (59,2 segundos). API e container isolados de teste foram encerrados após as verificações, preservando os dados do container.
