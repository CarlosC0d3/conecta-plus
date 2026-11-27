# Treinamento reproduzível

Na pasta ml, com Python 3.12:
```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements-lock.txt
.\.venv\Scripts\python.exe -m conecta_ml.dataset
.\.venv\Scripts\python.exe -m conecta_ml.train
.\.venv\Scripts\python.exe -m conecta_ml.evaluate
.\.venv\Scripts\python.exe -m pytest -q
```
Linux/macOS: .venv/bin/python. Bibliotecas precisam ser instaladas inicialmente; não há API externa no treino/inferência. Versão validada: Python 3.12.14/scikit-learn 1.7.2. O lock registra dependências da execução, sem prometer compatibilidade com qualquer versão de Python.

## Características
TF-IDF char_wb, n-gramas 3-5, sublinear_tf, até 12.000 termos. Fit somente em treino. Produtos escalares de vetores normalizados calculam cosseno. Doze características:
1. Oferta A / necessidade B.
2. Necessidade A / oferta B.
3. Interesses comuns.
4. Habilidades comuns.
5. Necessidades comuns.
6. Texto completo.
7. Produto dos escores direcionais (reciprocidade).
8. Complementaridade de objetivos.
9-10. Fração de campos vazios em cada perfil.
11-12. Experiências A / necessidades B e necessidades A / experiências B.

## Algoritmos e seleção
Regressão logística C=1/max_iter=1000; Random Forest 80 árvores/profundidade 5/min_samples_leaf=8; Gradient Boosting 60 estimadores/profundidade 2. Seed 2026. Escolha pré-definida: maior F1 de validação; desempate pelo nome. Teste não seleciona modelo. Limiar .5 para classificação; ranking usa score contínuo. Sem calibração ou busca extensa.

Baseline: TF-IDF/cosseno do texto completo, limiar escolhido entre .1 e .9 só na validação. Não é fallback de produção. O classificador aprende parâmetros de exemplos rotulados em vez de executar a regra do baseline.

## Persistência
model.joblib contém vetorizador/modelo/metadados; metadata.json contém hashes, versão e métricas; split-manifest.json lista usuários sintéticos por split. Versão depende de dataset, fontes do pipeline, algoritmo e scikit-learn. Alterar código/dados exige retreino e reinício.

joblib pode executar código ao carregar: confiar apenas em artefatos produzidos/revisados localmente. Hash detecta corrupção/troca acidental, não substitui assinatura de origem. Serviço verifica hash e versão antes de carregar; falha fechado se inválido.

Teste de reprodutibilidade compara seleção, métricas e previsões em dois treinos. Tempos e bytes do arquivo podem variar; não se promete igualdade binária do artefato. evaluate reavalia o holdout do modelo congelado sem fit.
