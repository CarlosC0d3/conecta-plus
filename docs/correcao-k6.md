# Correção de latência - autenticação

Critérios k6 mantidos: p95 < 1500 ms, erros login < 1%, checks 100%; integração sem erros inesperados. Scripts de carga/integração não tiveram critérios alterados.

Reprodução antes da correção: instância nova na porta 18083, mesmo PostgreSQL isolado conecta_flyway_copy; p95 integrado 2089,25 ms, falha. Evidências em output/k6/cold-before.

Mudanças: JwtService deriva a chave e constrói JwtParser uma vez; inicializa/verifica o pipeline criptográfico na inicialização, sem criar contas ou persistir tokens; AuthService emite JWT com a sessionVersion da entidade já carregada, eliminando a consulta redundante. Validação da versão no banco continua ativa. BCrypt preservado.

Primeira execução após correção: instância nova na porta 18084, sem aquecimento HTTP; p95 integrado 706,46 ms, 3/3 checks, aprovado. A comparação não isola efeitos de JVM/OS e a amostra integrada é pequena. Não é benchmark de capacidade de produção.

Regressão: gradlew.bat test bootJar aprovado; 18 testes, incluindo assinatura com chave incorreta e revogação após mudança de senha. Evidências finais: output/k6/after. Relatório original preservado.

Carga final: 1883 logins, 0 erros, p95 347,61 ms, aprovado. Segunda partida: teste integrado novamente aprovado; summary em output/k6/after-restart. PDF atualizado em output/pdf/Relatorio-k6-Conecta-Plus-Corrigido.pdf. A instância adicional da porta 18084 foi encerrada após a validação; a API anterior na porta 18080 não foi substituída.
