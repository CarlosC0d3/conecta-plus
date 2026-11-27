# Contratos, segurança e interfaces

## API pública (JWT)
GET /api/matches (Flutter) e /api/matches/recommendations (React) usam o mesmo serviço. Retornam perfis públicos, score [0,1], modelVersion, trainingDataOrigin=synthetic, validatedOnRealUsers=false, scoreMeaning e explicações. compatibility permanece como alias legado inteiro 0-100, não probabilidade. As telas usam score como índice experimental.

- 200 []: sem candidatos, preferência desativada ou perfil sem texto.
- 503: modelo/serviço indisponível, resposta inválida ou demonstração sintética não autorizada.
- Anônimo: acesso negado pelo Spring Security.

## Serviço privado
POST http://127.0.0.1:18090/rank com X-ML-Token, segredo forte de pelo menos 32 caracteres compartilhado só com backend.
```json
{"requester":{"skillsOffered":["jardinagem"],"needs":["informática"],"interests":[],"connectionGoal":"BOTH"},"candidates":[{"candidateId":"c0","skillsOffered":["informática"],"needs":["jardinagem"],"interests":[],"connectionGoal":"BOTH"}]}
```
Resposta matches: candidateId, score, explanation, modelVersion, trainingDataOrigin, validatedOnRealUsers. Java remapeia c0 para um candidato real consultado.

GET /health requer o mesmo token. Sem docs/OpenAPI público ou CORS; bind em loopback. Java recusa host externo, credenciais na URL, query, fragment e caminho diferente de /rank. Não expor a porta Python. Co-localização é escolha desta versão, não suporte a URL remota arbitrária.

Máximos: 30 candidatos, 30 itens/campo, 160 caracteres/item, corpo de 512 KiB e duas inferências concorrentes por processo. Validação recusa campos extras/IDs duplicados e não ecoa dados sensíveis. Sem access log. Timeout Java: conexão 2 s/leitura 5 s. Não há coleta para treinamento durante requisições.

## Explicações e UI
Explicações citam somente atributos realmente declarados em comum/complementares. Não são explicações causais/SHAP. Quando não há interseção explícita, pedem conferência do perfil sem inventar conhecimentos.

React tem carregamento, vazio e erro distintos, detalhe e solicitação real de conexão. Flutter tem aviso sintético na lista/detalhe e não inventa índice ausente. Ambos usam Spring, nunca o serviço Python diretamente. Conversa depende de aceite.

## Limites de privacidade
Textos fornecidos em habilidades/necessidades ainda podem conter dados pessoais indevidos; minimizar campos não garante anonimização. Não usar requisições/logs para treino. Autorização de treinamento real não é inferida de preferência por recomendações. Exclusão completa de conta é funcionalidade do produto a revisar, não implementada pelo serviço de inferência sem estado. Não se declara certificação de conformidade legal.
