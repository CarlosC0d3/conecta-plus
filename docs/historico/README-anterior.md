# Conecta+
Plataforma React + Flutter para troca de saberes entre pessoas 50+ em Sergipe, com Spring Boot/Hibernate e PostgreSQL.

## ML próprio e experimental
A implementação ativa usa classificador scikit-learn treinado no projeto e servido por Python local privado. Não chama provedores externos de IA e não usa fallback de regras. React e Flutter consultam somente Spring Boot.

**Ainda não há validação com usuários reais.** O modelo atual usa dados sintéticos, exige ativação explícita e apresenta índice não calibrado. Suas métricas demonstram o pipeline, não qualidade real das recomendações.

## Situação atual

Web e Flutter Web validados localmente; APK Android de teste gerado. Resultados finais desta rodada: [relatório de prontidão local](output/prontidao-local/relatorio.html). Execução em dispositivo Android, iOS, publicação e validação da IA com usuários reais não estão comprovadas.

Continuação da preparação local: [resultados e comandos atualizados](output/prontidao-local/LEIA-ME.txt). Os relatórios anteriores abaixo são históricos; consulte a pasta `output/prontidao-local` para as correções e evidências mais recentes.

MVP demonstrável em ambiente local de QA; ainda não liberado para produção. A atualização de cadastro com bairro (migração V6) foi aplicada e validada nesse ambiente. A vistoria e limpeza atuais, com testes e pendências, estão no [relatório de auditoria](output/auditoria-final/relatorio.html).

## Documentação atual
- [Execução e demonstração](docs/ml/execucao.md)
- [Arquitetura](docs/ml/arquitetura.md)
- [Dataset e privacidade](docs/ml/dataset.md)
- [Treinamento](docs/ml/treinamento.md)
- [Avaliação medida](docs/ml/avaliacao.md)
- [Contratos](docs/ml/integracao.md)
- [Conformidade com edital](docs/ml/conformidade-edital.md)
- [Relatório final](docs/ml/relatorio-final.md)

## Estrutura e início
backend/ contém a API Java; web/ o React; mobile/conecta_mobile/ o Flutter; database/ o ambiente PostgreSQL; ml/ o pipeline, dataset sintético e modelo; docs/ml/ a documentação e evidências.

Configurar DATABASE_URL, DB_USERNAME, DB_PASSWORD e JWT_SECRET; executar Gradle test bootJar. Definir o segredo de serviço compartilhado e iniciar o Python conforme o guia. Configurar VITE_API_URL no React e API_BASE_URL no Flutter. SMTP é independente do ML.

Não há seed automático. Não executar testes que criam perfis em banco real. H2 é apenas perfil alternativo de desenvolvimento e não substitui PostgreSQL na validação acadêmica.

Relatórios de 17/11/2026, incluindo k6, são históricos: não são instruções da nova arquitetura e não validam automaticamente mudanças de 21/11/2026.
