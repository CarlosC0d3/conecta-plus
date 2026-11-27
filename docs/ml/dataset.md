# Dataset e privacidade

**Não há validação com usuários reais nesta entrega.** ml/data/synthetic-v1.json é produzido por conecta_ml.dataset sem acessar PostgreSQL. Os identificadores synthetic-* não são contas da aplicação.

## Construção e rótulos
200 perfis sintéticos e 2.400 pares direcionados. Usuários são separados ANTES de construir pares: 120 treino, 40 validação, 40 teste. Cada solicitante tem 12 candidatos da mesma partição: 1.440/480/480 pares. Nenhum usuário, par ou par invertido cruza partições; TF-IDF é ajustado só nos perfis de treino.

Tópicos latentes determinam ofertas, necessidades e interesses. Rótulo positivo representa complementaridade oferta/necessidade ou ao menos dois tópicos de interesse em comum; 8% de inversões introduzem ruído. Textos usam variantes dos tópicos. O modelo não recebe os IDs latentes, rótulos, identificadores de usuário ou split como características. Aprende dos vetores de texto/objetivo.

Esses rótulos são artificiais e aproximam o gerador, não satisfação humana. O vocabulário temático compartilhado entre splits e a pequena variedade tornam o problema simplificado. Separação correta não transforma dados artificiais em evidência real.

## Campos
skillsOffered (habilidades/conhecimentos), needs (desejos de aprendizado), interests, experiences e connectionGoal. Ausentes viram listas vazias/LEARN; normalização remove acentos, caixa e espaços redundantes. Perfis sem conteúdo não geram recomendações.

Experiências são opcionais e declaradas em campo próprio nas interfaces, persistido pela migração V5; não são extraídas da bio. No dataset sintético são variantes de tópicos oferecidos, ausentes em parte dos perfis. Histórico e mensagens não são usados sem protocolo próprio. Idade/UF são elegibilidade, não características de classificação. Nome, contato, foto e bio não entram no treinamento.

## Dados reais futuros
Definir finalidade e autorização apropriada; coletar avaliações explícitas de relevância após exposição; registrar data/versão do perfil e janela de resultado; revisar rótulos e retirar contas de teste. Ausência de clique não é negativo confiável; aceite não prova benefício da troca. Evitar viés de registrar só pares escolhidos pelo modelo anterior. Usar divisão por pessoas/pares e tempo, com atributos anteriores ao resultado; avaliar cobertura, incerteza e curvas de aprendizado. Nenhum número universal de exemplos garante confiança.

O importador atual rejeita origin diferente de synthetic. Receber recomendações não autoriza automaticamente uso dos dados para treinar.

## Versionamento e exclusão
JSON canônico, SHA-256, seed e manifesto dos splits. Dados privados futuros ficam fora do Git em ml/data/private, com acesso restrito e retenção definida. Em exclusão/retirada aplicável, retirar registros e reconstruir modelos afetados: apagar uma linha não desfaz aprendizado. Hoje o artefato não contém treino sobre usuários reais. Inferência não persiste os perfis recebidos. Textos livres em campos estruturados ainda podem conter informação pessoal; seleção de campos não é garantia de anonimização.
