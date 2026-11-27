# Suíte k6 do Conecta+

Executar somente em ambiente isolado. A suíte cria contas identificadas [TESTE K6].

- load_test.js: rampa 10s/10 VUs, 15s/25, 15s/50, 20s/50, 10s/0; pausa de 1s por iteração. Uma conta criada no setup, fora das métricas customizadas de login.
- teste_integracao.js: 1 VU, 1 iteração, 3 requisições: cadastro, login e cadastro duplicado (409 esperado somente nessa requisição).
- Critérios prévios: todos os checks passam; login_errors < 1%; login_latency p95 < 1500ms. Integração: zero erro HTTP inesperado e p95 < 1500ms.

PowerShell, na raiz do repositório, com API de testes na porta 18080:

```powershell
docker run --rm -v "${PWD}/tests/k6:/scripts:ro" -v "${PWD}/output/k6:/results" grafana/k6:1.4.2 run /scripts/load_test.js
docker run --rm -v "${PWD}/tests/k6:/scripts:ro" -v "${PWD}/output/k6:/results" grafana/k6:1.4.2 run /scripts/teste_integracao.js
```

BASE_URL padrão no container: http://host.docker.internal:18080/api. Para outra API isolada, adicionar `-e BASE_URL=http://.../api` antes do nome da imagem. Os summaries JSON são gravados em output/k6. Código de saída 99 indica limiar reprovado, não erro de execução do script.

Resultados locais não representam capacidade de produção nem teste de interface React/Flutter. Não foram testados IA, SMTP ou carga de chat. Credenciais geradas são exclusivamente de teste, e tokens não são gravados nos summaries.

## Fluxos locais de chat e recomendações

`workflow_test.js` usa 3 usuários simultâneos por 20 segundos, cria duas contas de teste, aceita a conexão, consulta recomendações, envia mensagens e verifica a persistência. Limites prévios: checks 100%, erros HTTP zero e p95 abaixo de 3000 ms. Executar com `BASE_URL=http://host.docker.internal:18085/api`, montando esta pasta em `/scripts` e `output/prontidao-local` em `/results`. O resultado fica em `workflow-summary.json`. A afirmação anterior de que chat/IA não foram testados refere-se à rodada histórica; a nova evidência está em `output/prontidao-local`.
