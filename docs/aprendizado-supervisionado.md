# Aprendizado supervisionado

## O que funciona agora

Afinidades sem treinamento: 40% de cobertura das necessidades de uma pessoa pelas habilidades da outra, 40% no sentido inverso e 20% de interesses compartilhados (Jaccard). A comparação normaliza letras, acentos e espaços. Sem relação encontrada, não inventa sugestões. Bloqueios, privacidade, idade, estado e conexões existentes continuam respeitados.

## Coleta autorizada

Autorização desativada por padrão, disponível nas duas interfaces. Somente conexões iniciadas depois da autorização de ambos recebem snapshots de habilidades, necessidades, interesses, experiências e objetivo. Nenhum nome, contato, nascimento, localização, comentário ou mensagem é incluído nos snapshots. A avaliação ocorre depois e é uma nota escolhida explicitamente, sem cinco estrelas pré-selecionadas.

Notas 4–5 são positivas, 1–2 negativas; 3 é indeterminada e não entra no treinamento. Ausência de resposta, rejeição de convite e falta de mensagens não viram avaliações negativas. Este alvo mede utilidade declarada entre conexões avaliadas, não qualidade universal de todas as sugestões.

Revogar autorização apaga os snapshots no banco. A exportação também verifica autorização atual de ambos e bloqueios. Exportações e candidatos anteriores são responsabilidade do operador: antes de qualquer nova análise, regenere a exportação e descarte cópias antigas e candidatos que incluam participantes que revogaram consentimento. Nenhum artefato é ativado automaticamente.

## Exportar e avaliar

```powershell
node scripts/export-learning.mjs
python -m venv ml/.venv-real
.\ml\.venv-real\Scripts\python.exe -m pip install -r ml/requirements.txt
cd ml
.\.venv-real\Scripts\python.exe -m conecta_ml.real_feedback --input data/private/feedback.json --output data/private/runs/avaliacao-01
```

Use uma pasta de saída nova por execução. A exportação pseudonimiza identificadores com uma chave local e não imprime dados pessoais. Os arquivos ficam em `ml/data/private`, ignorados pelo Git. Os atributos ainda podem ser identificáveis indiretamente; trate todo o material como privado.

## Critérios e limites

Há separação cronológica 70/15/15 e grupos disjuntos de usuários; pares que cruzam grupos são excluídos. O treino precisa de pelo menos 200 exemplos elegíveis, validação e teste de 40 cada, com pelo menos dez de cada classe em cada grupo. São pisos operacionais, não prova estatística de suficiência. Dados brutos podem ser numerosos e ainda assim não cumprir esses critérios.

Regressão logística usa recursos calculados pelo projeto; o vocabulário é ajustado apenas no treino. Limiares são selecionados na validação. O teste reservado compara precisão, revocação e F1 com o cálculo atual de afinidades. O relatório registra vieses: só existem rótulos de quem conectou e avaliou; não há inferência causal nem prova de equidade.

Se faltarem dados, somente `readiness.json` é produzido com `insufficient-data`. Se houver dados, o candidato fica isolado e o relatório continua exigindo validação prospectiva. Melhor F1 observado não basta para ativação: ainda é necessário avaliar incerteza, desempenho por grupos, satisfação e resultados controlados com usuários. O backend padrão continua em afinidades.
