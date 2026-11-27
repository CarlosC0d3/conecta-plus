# Conecta+ API

Java 17, Spring Boot, Hibernate e PostgreSQL. Flyway aplica migracoes; Hibernate valida o schema. Inferencia de ML local em Python, sem provedor externo.

## Demonstracao nesta maquina

Flutter com atualizacao durante desenvolvimento: em `mobile/conecta_mobile`, execute `powershell -ExecutionPolicy Bypass -File .\run-local-web.ps1`. A porta fixa 18086 e permitida pela API local; uma porta aleatoria do Flutter nao e. A demonstracao ja compilada continua em http://localhost:18087.

Se o terminal ja estiver em `backend`, execute `powershell -ExecutionPolicy Bypass -File .\run-local.ps1`. Esse iniciador configura o ambiente de demonstracao; nao execute `bootRun` simultaneamente. A API roda em uma copia em `tmp/runtime-*`, separada do JAR que o Gradle pode recompilar.

Na raiz do projeto:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start-local-demo.ps1
```

Reinicia o container de QA preservado, configura segredos locais em tmp (ignorado no Git) e inicia API 18085, ML 18091 e o build Flutter Web existente em 18087. Requer Docker Desktop e dependencias instaladas. Nao cria ou apaga bancos, nem substitui processos em portas ocupadas. Logs em tmp/ml-*.log. O build Flutter deve usar http://localhost:18085/api.

Para bootRun manual no mesmo PowerShell, na raiz:

```powershell
. .\scripts\start-local-demo.ps1 -ConfigureOnly
.\backend\gradlew.bat -p backend bootRun
```

ConfigureOnly prepara banco e variaveis, mas nao inicia Python. Nao executar dois backends na mesma porta. Para React, definir VITE_API_URL=http://localhost:18085/api antes de npm run dev.

## Memoria e compilacao

O iniciador usa o JAR ja compilado diretamente, com heap de 64 a 384 MB e metaspace limitado a 256 MB. Assim, o Gradle nao permanece aberto enquanto voce usa a demonstracao. A JVM tambem usa memoria nativa fora desses limites.

Depois de alterar o backend, compile com `start-local-demo.ps1 -Rebuild` (com a API parada) ou `backend\gradlew.bat -p backend --no-daemon bootJar`. O iniciador nao substitui uma API que ja ocupa a porta. Sem `-Rebuild`, reutiliza o JAR existente.

O backend limita a compilacao a um worker e nao mantem daemon ocioso. O projeto Android limita o heap a 2 GB em vez de 8 GB, com dois workers; essa alteracao nao equivale a validar um build Android. Se o Windows ainda estiver sem memoria, feche builds/emuladores que nao estiver usando antes de tentar novamente.

## Outro ambiente

Definir DATABASE_URL, DB_USERNAME, DB_PASSWORD e JWT_SECRET antes de iniciar. JWT_SECRET deve ser privado; nao ha chave padrao embutida. O aviso de depreciacao do Gradle nao explica sozinho uma falha: procurar Caused by antes de bootRun FAILED.

ML_SERVICE_TOKEN deve ser compartilhado somente entre Python e Spring. O modelo disponivel usa dados sinteticos e exige habilitacao explicita; qualidade com usuarios reais nao validada. Nao usar credenciais de QA em producao.

Veja [execucao](../docs/ml/execucao.md), [arquitetura](../docs/ml/arquitetura.md) e [relatorio](../docs/ml/relatorio-final.md).

```powershell
.\backend\gradlew.bat -p backend test bootJar
```
