# Conformidade com o edital

Revisão: 21/11/2026. Fonte: [edital integral](edital-silver-economy-2026.pdf), lido integralmente. Não estava no repositório: foi localizado em Downloads no caminho fornecido pelo usuário e copiado sem alteração.

## Exigências confirmadas
- 6.2.1(b): modelo clássico de **classificação ou regressão**, disponibilizado por **API preditiva** e integrado ao aplicativo Web e/ou Mobile.
- 6.4: IA vale 1,5 ponto; avalia coerência do problema preditivo, funcionamento do modelo e disponibilização por API.
- 7.1: produto deve contemplar Web e Mobile.
- 7.2: React, Flutter ou React Native, Java/Spring Boot/Hibernate e PostgreSQL/MySQL/MariaDB. Permite expressamente serviço/API Python para carregar modelo treinado e inferir.
- 5.1/5.2: público 50+ de Sergipe e troca/compartilhamento de recursos, serviços ou conhecimentos.
- 6.3/6.4: explicar planejamento da IA e demonstrar funcionamento prático.

## Aplicação
A classificação binária de relevância de um par de perfis é um problema preditivo pertinente à troca de saberes. A API Python privada carrega um modelo treinado; a saída ordena candidatos. Spring Boot continua como API principal e ambas interfaces o consomem. **A arquitetura e o tipo de problema se enquadram no caminho permitido.** TF-IDF/cosseno sozinho é baseline, não apresentado como classificador supervisionado.

O edital não fixa algoritmo, tamanho de dataset, F1 mínimo ou necessidade de LLM externo. Também não garante aprovação automática de demonstração sintética. A avaliação acadêmica final cabe aos responsáveis. A proibição de APIs externas nesta revisão vem do pedido do usuário; não é uma proibição inventada do edital.

## Limite crítico
Nenhum dataset real de pares rotulados com protocolo de consentimento foi identificado. Não se exportaram dados reais para treino. O modelo é sintético/experimental, e **não comprova qualidade com usuários reais**. Funcionamento do pipeline não equivale a eficácia real ou garantia de nota.
