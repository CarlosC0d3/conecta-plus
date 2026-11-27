# API Conecta+

Spring Boot, Java 17, PostgreSQL e migrações Flyway. A instalação completa está no [README principal](../README.md).

A API inicia sem usuários de exemplo. O cálculo padrão de afinidades não depende de Python: `MATCHING_MODE=affinity`. Os controladores existentes de matches mantêm compatibilidade com ambas as interfaces.

A migração V7 acrescenta autorização opcional e snapshots anteriores às avaliações. A autorização é desligada por padrão; revogação exclui snapshots. Endpoints públicos não expõem nascimento, e-mail nem bairro de outras pessoas.

Para testes: `gradlew.bat --no-daemon test`. Para compilar: `gradlew.bat --no-daemon bootJar`. O Docker compila a partir do código-fonte. Configure DATABASE_URL, DB_USERNAME, DB_PASSWORD e JWT_SECRET para executar fora do Compose; não use o banco de uso nos testes.
