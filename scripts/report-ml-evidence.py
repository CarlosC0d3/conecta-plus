"""Write an evidence report from actual versioned artifacts; never infer test success."""
import json
import xml.etree.ElementTree as ET
from pathlib import Path
R=Path(__file__).resolve().parents[1];D=R/'docs/ml'
m=json.loads((R/'ml/artifacts/synthetic-v1/metadata.json').read_text(encoding='utf-8'))
metrics=['precision','recall','f1','precision_at_5','recall_at_5']
table='| Medida | Classificador | Baseline |\n|---|---:|---:|\n'+''.join(f"| {k} | {m['test'][k]:.6f} | {m['baseline']['test'][k]:.6f} |\n" for k in metrics)
selection='\n'.join(f"- {name}: F1 {v['f1']:.6f}; Precision@5 {v['precision_at_5']:.6f}." for name,v in m['validation'].items())
better=[k for k in metrics if m['test'][k]>m['baseline']['test'][k]]
worse=[k for k in metrics if m['test'][k]<m['baseline']['test'][k]]
(D/'avaliacao.md').write_text(f'''# Avaliação executada - somente dados sintéticos
Versão {m['modelVersion']}; algoritmo {m['algorithm']}; seed 2026.
**Não valida qualidade das recomendações com usuários reais.**

## Seleção pela validação
{selection}
Maior F1 de validação selecionou o classificador. O teste não escolheu o modelo.

## Teste reservado
480 pares, 40 solicitantes, 12 candidatos por solicitante.
{table}
Matriz de confusão do classificador (linhas verdade 0/1; colunas predição 0/1): {m['test']['confusion_matrix']}.
Baseline: {m['baseline']['test']['confusion_matrix']}; limiar {m['baseline']['threshold']} escolhido apenas na validação.

## Interpretação
Medidas maiores que baseline: {', '.join(better) or 'nenhuma'}. Medidas menores: {', '.join(worse) or 'nenhuma'}.
Não se declara superioridade geral, significância estatística, eficácia com pessoas reais ou probabilidade calibrada. O gerador sintético simplifica o problema; pares da mesma pessoa são correlacionados. Não foram calculados intervalos de confiança.
Precision@5 é média por solicitante dos positivos entre os cinco primeiros; Recall@5 divide acertos pelos positivos dentre os 12 candidatos daquele solicitante. Solicitantes sem positivos são excluídos só desse recall. Isso não é recall sobre toda a população.
O score de predict_proba é índice de ranking experimental, não probabilidade confiável de compatibilidade humana. Não há calibração.

## Tempo de inferência
predict_proba do lote de {m['predictionPairs']} pares levou {m['predictionBatchMs']:.4f} ms no registro de treino; exclui TF-IDF, HTTP, banco e Spring. ml/artifacts/evaluation-run.json mede transformação + predição. São medições locais isoladas, não benchmark p95/capacidade de produção.

## Limitações
Rótulos artificiais, tópicos/vocabulário limitados compartilhados entre splits, ausência de avaliações e interações reais, candidatos amostrados e ausência de avaliação de equidade. Usuários separados reduzem vazamento, mas não eliminam essas limitações.
''',encoding='utf-8')
backend=[]
for f in sorted((R/'backend/build/test-results/test').glob('TEST-*.xml')):
 e=ET.parse(f).getroot();backend.append({k:e.attrib.get(k) for k in ['name','tests','failures','errors','skipped']})
python=ET.parse(R/'ml/artifacts/python-tests.xml').getroot()
python_suites=[e.attrib for e in python.iter('testsuite')]
api=json.loads((D/'evidence/api-integration.json').read_text(encoding='utf-8'))
summary={'backend':backend,'python':python_suites,'api':api}
for name in ['react-browser', 'flutter-browser', 'model-unavailable']:
 evidence=D/'evidence'/f'{name}.json'
 if evidence.exists():
  record=json.loads(evidence.read_text(encoding='utf-8'))
  summary[name]=record.get('stats',record)
(D/'evidence/test-summary.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2),encoding='utf-8')
print('Updated evaluation and machine-readable evidence; finalize human report after client checks.')
