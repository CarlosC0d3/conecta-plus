# Execução e apresentação

## Dependências
Java 17/toolchain, Node/npm, Flutter/Dart compatível com pubspec, Python 3.12, PostgreSQL 17. Instalar dependências antes de demonstração offline. Não precisa de chave de IA externa ou modelo baixado de provedor.

## Treino
Na pasta ml, seguir [treinamento](treinamento.md). O artefato sintético versionado permite demonstrar o pipeline. Não inserir perfis synthetic-* no banco.

## Banco e Spring
Usar database/compose.yaml ou PostgreSQL preparado. Para QA, banco/container separado, nunca o real. DataInitializer foi removido.
Variáveis: DATABASE_URL (jdbc:postgresql://127.0.0.1:5432/conecta_plus), DB_USERNAME, DB_PASSWORD, JWT_SECRET forte, SERVER_PORT e CORS_ORIGINS adequados.
ML_ENDPOINT=http://127.0.0.1:18090/rank; ML_SERVICE_TOKEN forte (mínimo 32 caracteres); ML_ALLOW_SYNTHETIC=true somente para ativação explícita experimental; ML_ALLOW_TEST_PROFILES=true somente QA. Ambos flags padrão false.
```powershell
.\backend\gradlew.bat -p backend test bootJar
java -jar backend/build/libs/conecta-plus-api-0.1.0.jar
```
Flyway migra schema vazio; Hibernate valida. Não usar ddl-auto=create em dados reais.

## Inferência (outro terminal, pasta ml)
Definir ML_SERVICE_TOKEN com o MESMO segredo do Spring, sem salvá-lo no Git/clientes/URLs.
```powershell
$env:ML_ALLOW_SYNTHETIC='true'
$env:ML_ARTIFACT_DIR='artifacts/synthetic-v1'
.\.venv\Scripts\python.exe -m uvicorn conecta_ml.service:app --host 127.0.0.1 --port 18090 --no-access-log
```
Ausência de token ou opt-in impede inferência; não existe fallback.

## Clientes
React/web: VITE_API_URL=http://localhost:8080/api; npm ci; npm run dev/build.
Flutter/mobile/conecta_mobile: flutter pub get; flutter analyze; flutter test; flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080/api. Emulador Android usa 10.0.2.2 para host. Build validado nesta revisão é Flutter Web, não Android/iOS.

## Teste isolado real
Container conecta-ml-test-20261121, porta 55433; banco final conecta_ml_test_v5; Spring 18085; Python 18090. Não reaproveitar bancos originais.
```powershell
$env:ML_ISOLATED_TEST='true'
node scripts/verify-ml-integration.mjs
cd web
npx playwright test --config=playwright.ml.config.js
cd ../mobile/conecta_mobile
flutter test --no-pub
```
O primeiro script pressupõe base vazia para verificar primeiro usuário sem candidatos. Não limpa dados automaticamente. Para nova rodada, preparar outro banco isolado. Cria somente contas [TESTE ML], necessárias para testar os clientes; não são dataset de treinamento.
Sessão de QA fica em tmp/ml-e2e/session.json, ignorada no Git. Teste live Flutter só roda com ML_ISOLATED_TEST=true; widgets comuns usam fixtures explícitas. Playwright cobre consumo real no primeiro caso; falha/vazio são injeções de contrato identificadas nos nomes.

Na primeira execução dos testes de navegador, instalar o Chromium com `npx playwright install chromium` em web. A suíte cria seu próprio solicitante de QA para não esgotar candidatos ao repetir solicitações.

Para conferir também o Flutter Web visualmente, compilar com API_BASE_URL=http://localhost:18085/api, servir mobile/conecta_mobile/build/web em http://localhost:18087 e executar, na raiz, `node scripts/verify-flutter-web-ml.cjs` com ML_ISOLATED_TEST=true. O script faz login, abre recomendações e solicita conexão pelo navegador. É Flutter Web, não emulador Android ou iPhone.

Teste de falha real: após as verificações normais, parar somente o processo de ML iniciado para QA e rodar `node scripts/verify-ml-unavailable.mjs`. Esperado: 503 do Spring, sem sugestões heurísticas. Não encerrar processos ou serviços compartilhados.

## Roteiro acadêmico
1. Explicar: dados sintéticos; qualidade real não comprovada.
2. Mostrar dataset sem dados pessoais, artefato e versão.
3. Iniciar PostgreSQL, Spring e Python privado.
4. Entrar em ambiente isolado com perfil de QA (ou conta real autorizada sem fabricar contas no ambiente real).
5. Abrir recomendações, explicar índice, conferir atributos e solicitar conexão.
6. Mostrar bloqueio/privacidade e exclusão de candidatos inelegíveis.
7. Mostrar métricas e reconhecer F1 inferior ao baseline no teste.
8. Explicar necessidade de coleta rotulada, consentida e validação futura. Não prometer eficácia.
