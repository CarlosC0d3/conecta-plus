# Arquitetura do ML próprio

React/Flutter -> JWT no Spring Boot -> candidatos do PostgreSQL -> filtros de elegibilidade/privacidade -> POST local /rank autenticado -> modelo scikit-learn -> resposta validada -> lista ordenada.

## Decisão
API Python privada, na mesma máquina do backend. Simplifica uso do mesmo vetorizador no treino e inferência, sem converter o modelo para Java. Não acessa banco, não chama provedores externos e não treina durante requisições. Spring mantém MVC, persistência e regras do produto.

## Componentes
- MatchingService: exclui solicitante, bloqueios mútuos, conexões PENDING/ACCEPTED, perfis fora de SE, menores de 50, perfis ocultos e quem desativou recomendações. CANCELLED/DISCONNECTED/REJECTED não bloqueiam para sempre novas sugestões.
- Contas .invalid e nomes [TESTE...] são excluídos por padrão. ML_ALLOW_TEST_PROFILES=true é exclusivo de QA isolado.
- LocalMlMatchingProvider: envia skillsOffered, needs, interests, experiences, connectionGoal e identificadores efêmeros c0...c29. Não envia deliberadamente nome, UUID, contato, foto, idade, cidade, bio ou histórico.
- Python: normalização, TF-IDF, doze características dos pares, classificador treinado e ordenação.
- Java valida candidatos conhecidos, duplicatas, score finito em [0,1], explicação até 240 caracteres, versão e origem. Falhas retornam 503, sem fallback.
- Interfaces apresentam índice experimental e aviso sobre treinamento sintético. O usuário decide a conexão.

## Limites
O backend usa findAll e preferências por perfil (N+1), limita os primeiros 30 elegíveis ordenados por UUID e retorna 15. Não recupera os melhores candidatos de toda a população; há viés de seleção e limitação de escala. A chamada ocorre em transação de leitura, com timeout de 5 segundos. Serviço Python admite duas inferências concorrentes por processo.

N-gramas de caracteres representam texto; não oferecem compreensão semântica geral nem entendimento garantido de sinônimos. Explicações destacam atributos declarados, não são explicações causais do estimador.

## Remoção e reversão
Removidos dos fontes ativos: AiMatchingService, SemanticNlpMatcher, MatchingConfiguration, DataInitializer e testes específicos antigos. Nenhuma tabela/conta/mensagem/conexão real foi apagada. Cópias das versões locais anteriores ficam em tmp/ml-before; Git conserva versões rastreadas. O build Gradle foi limpo. backend/bin é saída do IDE, não fonte do JAR; deve ser regenerado pelo IDE. Relatórios anteriores são históricos.
