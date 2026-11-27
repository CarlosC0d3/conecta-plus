# Conecta+ — conclusão da reconstrução de ML

Revisão concluída em 22/11/2026. Escopo: treinamento próprio, inferência privada, integração Spring/PostgreSQL, React e Flutter e validação em ambiente isolado.

**O pipeline foi implementado e demonstrado. A qualidade das recomendações com usuários reais NÃO foi comprovada. Não foi identificada uma base real rotulada e autorizada suficiente para esse treinamento; nenhum histórico real foi exportado para substituí-la.**

## Resultado entregue

A recomendação usa regressão logística treinada localmente, selecionada entre três classificadores pelo F1 de validação. TF-IDF fornece atributos textuais; não é uma chamada a um provedor externo. O baseline de comparação ordena pela similaridade cosseno. O modelo combina 12 atributos derivados de habilidades, necessidades, interesses e experiências.

O Spring autentica o solicitante, filtra candidatos do PostgreSQL e envia apenas atributos necessários ao Python privado, com identificadores temporários. O cliente não recebe o segredo do serviço. Bloqueios, preferências de visibilidade, solicitações pendentes e conexões aceitas excluem candidatos conforme os testes. Não são inventados usuários para preencher a interface.

O serviço exige token, artefato íntegro e habilitação explícita do modelo sintético. Sem inferência disponível, retorna erro: o teste com o processo Python realmente desligado confirmou HTTP 503, sem fallback heurístico. Os clientes apresentam aviso experimental, índice e estados distintos de carregamento, vazio e falha. Experiências são persistidas e utilizadas pelo pipeline.

## Dados e avaliação

Dataset integralmente sintético: 200 perfis e 2.400 pares direcionados. Usuários separados antes da formação dos pares: 120/40/40 em treino/validação/teste; 1.440/480/480 pares. O vocabulário TF-IDF é ajustado apenas no treino. Seed 2026; origem, hashes, divisão e versão ficam nos artefatos.

Versão final: `synthetic-v1-2db02ffc1b15`. Algoritmo: `logistic_regression`.

| Medida no teste reservado | Modelo | Baseline TF-IDF |
|---|---:|---:|
| Precisão | 0,7500 | 0,5935 |
| Recall | 0,6100 | 0,8299 |
| F1 | 0,6728 | 0,6920 |
| Precision@5 | 0,7150 | 0,6200 |
| Recall@5 | 0,6113 | 0,5195 |

O modelo melhora a precisão e as métricas de ranking deste teste sintético, mas perde em recall e F1. Portanto, não há alegação de superioridade geral. O índice não é uma probabilidade calibrada de compatibilidade humana. A avaliação não demonstra eficácia, satisfação, equidade nem generalização para usuários reais. Detalhes, matrizes e tempos estão em [avaliação](avaliacao.md).

## Verificações executadas

| Camada | Resultado e limite | Evidência |
|---|---|---|
| Python | 12 testes passaram: dados, separação, reprodução, artefato, autorização e limites de entrada | `../../ml/artifacts/python-tests.xml` |
| Spring | 17 testes passaram, incluindo 7 específicos de matching/provedor | `evidence/test-summary.json` e XMLs em `backend/build/test-results/test` |
| PostgreSQL/API | 10 verificações passaram: ausência de candidatos, persistência de experiências, autenticação, ranking, rotas dos clientes, privacidade, bloqueio e conexões | `evidence/api-integration.json` |
| React no Chromium | 3 testes passaram: integração real e solicitação; falha e vazio com respostas explicitamente simuladas | `evidence/react-browser.json` |
| Flutter | 5 testes passaram: 4 widgets e 1 cliente HTTP real no ambiente isolado | `evidence/flutter-tests.jsonl` |
| Flutter Web no Chromium | Login, resposta real do modelo, aviso, detalhes e solicitação de conexão passaram pela interface | `evidence/flutter-browser.json` |
| Falha real do modelo | Python interrompido; Spring retornou 503, sem recomendação substituta | `evidence/model-unavailable.json` |
| Compilação e análise | Gradle test/bootJar, React build, Flutter analyze e Flutter Web build concluídos | Saídas locais de execução e artefatos de build |

Capturas: [React](evidence/react-recommendations.png) e [Flutter Web](evidence/flutter-recommendations.png). Esses resultados não equivalem a teste nativo Android/iOS, nova rodada de k6 ou certificação de segurança. Não foram executados builds nativos nesta revisão.

Banco de QA separado: PostgreSQL 17, container `conecta-ml-test-20261121`, porta 55433, database `conecta_ml_test_v5`. As migrações V1–V5 foram aplicadas em base nova; não foi ensaiada atualização de uma base real preexistente. Contas `[TESTE ML]` são fixtures somente dessa base; não são dados de treinamento. Os bancos originais foram preservados. Não houve deploy. Ao concluir, os processos de QA e esse container foram parados; seus dados foram preservados.

## Inventário do escopo desta revisão

O checkout já continha outras alterações. Esta lista descreve a reconstrução de ML e não atribui à tarefa todos os arquivos do status Git.

- **Pipeline novo:** `ml/conecta_ml/{features,dataset,train,evaluate,service}.py`, testes, dependências fixadas, dataset sintético e artefatos em `ml/artifacts/synthetic-v1`.
- **Backend:** novos `MatchingProvider` e `LocalMlMatchingProvider`; revisão de `MatchingService`, `MatchingController`, `ApiDtos`, `ApiMapper`, `Profile`, `ProfileService` e `application.yml`; migração `V5__profile_experiences.sql`; testes `LocalMlMatchingProviderTest` e `MatchingServiceTest`.
- **Remoções:** integração ativa anterior `AiMatchingService`, `SemanticNlpMatcher`, configuração antiga de matching, testes correspondentes e `DataInitializer` que criava usuários automaticamente. Resíduos específicos de classes/configuração geradas foram removidos ou ajustados; o JAR Gradle é o artefato executável de referência.
- **React:** `MatchesPage.jsx`, `DashboardPage.jsx`, `ProfilePage.jsx`, configuração/testes Playwright e dependência de testes. Solicitação real de conexão, experiências e retirada de conteúdo fictício usado como fallback de perfil.
- **Flutter:** `matches_tab.dart`, `match_detail_screen.dart`, `profile_tab.dart`, `ml_recommendations_test.dart` e `ml_live_api_test.dart`.
- **Evidências:** `scripts/verify-ml-integration.mjs`, `verify-flutter-web-ml.cjs`, `verify-ml-unavailable.mjs`, `report-ml-evidence.py`, relatórios e imagens em `docs/ml/evidence`.
- **Documentação:** README, oito documentos desta pasta, cópia do edital e avisos de conteúdo histórico nos relatórios anteriores. `.gitignore` exclui ambiente virtual, caches, sessões locais e resultados temporários.

## Limitações e próximos critérios de aceitação

1. Coletar avaliações reais com base legal e autorização adequadas; definir o significado do rótulo e medir cobertura e viés. Não reutilizar conversas ou histórico pessoal automaticamente.
2. Treinar novamente e avaliar em pessoas/tempo separados, comparando baseline, ranking, calibração, equidade e intervalos de confiança. Somente essa etapa poderá sustentar alegações sobre qualidade real.
3. A seleção atual limita a 30 candidatos elegíveis, ordenados por UUID antes do ranking. Isso pode excluir bons candidatos; `findAll` e consultas associadas precisam evoluir para busca paginada/recuperação eficiente antes de escala maior.
4. Os tempos medidos são locais e isolados, não capacidade de produção nem latência p95. Validar carga novamente com a arquitetura final antes de afirmar desempenho operacional.
5. A arquitetura privada atual usa loopback no mesmo host. Outra topologia exige uma revisão explícita de transporte e controle de acesso. Artefatos joblib só devem vir de origem confiável.
6. Exclusão futura de dados de treinamento exige rastreabilidade e retreinamento. Esta entrega não certifica conformidade jurídica nem implementa um programa integral de governança de dados.

## Como reproduzir e apresentar

Seguir [execução](execucao.md), [treinamento](treinamento.md) e [integração](integracao.md). O modelo sintético e os perfis de teste ficam desabilitados por padrão; habilitar somente conscientemente em ambiente experimental. Para repetir a integração de primeiro usuário, criar outra base isolada vazia; o script não apaga dados.

A matriz do [edital](conformidade-edital.md) distingue requisitos documentados de interpretações e limites. A entrega mantém React, Flutter, Spring/Hibernate e PostgreSQL, com serviço Python privado de inferência. Cumprimento técnico demonstrado não é garantia de avaliação ou aprovação pela banca.
