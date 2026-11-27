# Avaliação executada - somente dados sintéticos
Versão synthetic-v1-2db02ffc1b15; algoritmo logistic_regression; seed 2026.
**Não valida qualidade das recomendações com usuários reais.**

## Seleção pela validação
- logistic_regression: F1 0.709251; Precision@5 0.700000.
- random_forest: F1 0.707113; Precision@5 0.720000.
- gradient_boosting: F1 0.700210; Precision@5 0.720000.
Maior F1 de validação selecionou o classificador. O teste não escolheu o modelo.

## Teste reservado
480 pares, 40 solicitantes, 12 candidatos por solicitante.
| Medida | Classificador | Baseline |
|---|---:|---:|
| precision | 0.750000 | 0.593472 |
| recall | 0.609959 | 0.829876 |
| f1 | 0.672769 | 0.692042 |
| precision_at_5 | 0.715000 | 0.620000 |
| recall_at_5 | 0.611344 | 0.519469 |

Matriz de confusão do classificador (linhas verdade 0/1; colunas predição 0/1): [[190, 49], [94, 147]].
Baseline: [[102, 137], [41, 200]]; limiar 0.1 escolhido apenas na validação.

## Interpretação
Medidas maiores que baseline: precision, precision_at_5, recall_at_5. Medidas menores: recall, f1.
Não se declara superioridade geral, significância estatística, eficácia com pessoas reais ou probabilidade calibrada. O gerador sintético simplifica o problema; pares da mesma pessoa são correlacionados. Não foram calculados intervalos de confiança.
Precision@5 é média por solicitante dos positivos entre os cinco primeiros; Recall@5 divide acertos pelos positivos dentre os 12 candidatos daquele solicitante. Solicitantes sem positivos são excluídos só desse recall. Isso não é recall sobre toda a população.
O score de predict_proba é índice de ranking experimental, não probabilidade confiável de compatibilidade humana. Não há calibração.

## Tempo de inferência
predict_proba do lote de 480 pares levou 0.6663 ms no registro de treino; exclui TF-IDF, HTTP, banco e Spring. ml/artifacts/evaluation-run.json mede transformação + predição. São medições locais isoladas, não benchmark p95/capacidade de produção.

## Limitações
Rótulos artificiais, tópicos/vocabulário limitados compartilhados entre splits, ausência de avaliações e interações reais, candidatos amostrados e ausência de avaliação de equidade. Usuários separados reduzem vazamento, mas não eliminam essas limitações.
