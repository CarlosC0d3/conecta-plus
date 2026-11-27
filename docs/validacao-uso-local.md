# Validação para uso local — 27/11/2026

## Resultado

Backend, React e Flutter Web construídos e executados em Docker. Banco principal com quatro contas preservadas e nenhuma conta com domínio de teste example.invalid. Foram removidas 51 contas identificadas como teste dos bancos antigos, com backups privados. Contas sem marcação segura foram preservadas. O ambiente descartável usado nesta validação foi removido após os testes.

## Evidências

- Backend: 25 testes aprovados, sem falhas.
- Python: 20 testes aprovados, incluindo o pipeline supervisionado com fixtures isoladas.
- Flutter: análise sem problemas; sete testes aprovados e um teste de integração ao vivo ignorado. Flutter Web também foi validado no Chromium contra a API Docker.
- React: login, busca, favoritos, detalhes, solicitação e aceite de conexão, mensagem persistida, preservação de rascunho em falha simulada, avaliação com nota obrigatória, edição de perfil, autorização/revogação de aprendizado e saída aprovados.
- API: nascimento obrigatório, bairro persistido, proteção de dados privados, recuperação por e-mail local, invalidação da senha/sessão antiga e código de uso único aprovados.
- k6: três usuários virtuais durante 20 segundos; 135 verificações aprovadas, zero falhas HTTP, p95 de 403,52 ms, abaixo do limite de 3.000 ms. Esse cenário não comprova capacidade para cargas maiores.
- Docker: API, web, Flutter Web e caixa de e-mail local respondem com sucesso.
- Backup do banco principal restaurado em banco separado: quatro contas recuperadas.
- APK Android debug gerado com sucesso para emulador, API em 10.0.2.2:18088/api. A execução nativa em aparelho não foi validada nesta rodada. O compilador informou aviso de futura descontinuação da versão Kotlin; não impediu a compilação.

Relatórios detalhados ficam em output/ e backups em tmp/backups/, ambos fora do Git. Não são publicados dados pessoais ou credenciais.

## Como reproduzir os testes de integração

Execute a partir da raiz, com Docker e dependências web instalados:

```powershell
docker compose build
docker compose -f deploy/test.compose.yaml up -d --wait
node tests/local/web-flows.cjs
node tests/local/api-check.mjs
$env:ML_ISOLATED_TEST='true'
node tests/local/flutter-browser.cjs
docker run --rm -e BASE_URL=http://host.docker.internal:18089/api -v "${PWD}/tests/k6:/scripts:ro" -v "${PWD}/output/uso-local:/results" grafana/k6:0.57.0 run /scripts/workflow_test.js
docker compose -f deploy/test.compose.yaml down
```

O Chromium do Playwright deve estar instalado (`cd web`, `npx playwright install chromium`). Os scripts usam exclusivamente as portas do ambiente isolado. O erro HTTP 503 emitido durante o teste de mensagens é provocado intencionalmente para verificar a preservação do rascunho.

## Aprendizado e limites

A aplicação usa afinidades calculadas a partir de habilidades, interesses e necessidades cadastrados. Não usa modelo sintético para recomendar pessoas. O pipeline supervisionado está preparado, mas não há modelo validado com usuários reais: o banco principal tem zero autorizações de aprendizado nesta verificação. Nenhuma exportação de avaliações reais foi realizada. A execução com conjunto vazio produz o estado insufficient-data e não cria modelo. Fixtures demonstram o funcionamento do código, não a qualidade das recomendações.

O e-mail local usa Mailpit e não entrega mensagens pela Internet. A utilização atual é local; domínio, publicação em lojas e hospedagem externa não fazem parte desta entrega. A configuração, os backups e o procedimento de treinamento futuro estão em uso-local.md e aprendizado-supervisionado.md.
