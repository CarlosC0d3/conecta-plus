param([switch]$LocalMail)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$listener = Get-NetTCPConnection -State Listen -LocalPort 18085 -ErrorAction SilentlyContinue | Select-Object -First 1
if (!$listener) { throw 'A API esperada não está na porta 18085. Verifique antes de ativar.' }
$apiProcess = Get-CimInstance Win32_Process -Filter "ProcessId=$($listener.OwningProcess)"
if ($apiProcess.Name -ne 'java.exe' -or $apiProcess.CommandLine -notlike '*conecta-plus*tmp*runtime-*conecta-plus-api.jar*') { throw 'Processo diferente da API local esperada; nenhuma alteração realizada.' }
$runtime = Join-Path $root ('tmp/runtime-cadastro-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $runtime | Out-Null
Copy-Item -LiteralPath (Join-Path $root 'backend/build/libs/conecta-plus-api-0.1.0.jar') -Destination (Join-Path $runtime 'conecta-plus-api.jar')
. (Join-Path $root 'scripts/start-local-demo.ps1') -ConfigureOnly -LocalMail:$LocalMail
if ($env:DATABASE_URL -ne 'jdbc:postgresql://127.0.0.1:55433/conecta_ml_test_v5') { throw 'Banco diferente do ambiente local de teste.' }
$java = if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME 'bin/java.exe'))) { Join-Path $env:JAVA_HOME 'bin/java.exe' } else { (Get-Command java.exe -ErrorAction Stop).Source }
Stop-Process -Id $apiProcess.ProcessId
$started = Start-Process -FilePath $java -ArgumentList ('-Xms32m -Xmx384m -XX:MaxMetaspaceSize=256m -jar "' + (Join-Path $runtime 'conecta-plus-api.jar') + '"') -WorkingDirectory (Join-Path $root 'backend') -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $root 'tmp/ml-backend.out.log') -RedirectStandardError (Join-Path $root 'tmp/ml-backend.err.log')
$started.Id | Set-Content (Join-Path $root 'tmp/ml-backend.pid')
Write-Output ('API local iniciada. PID: ' + $started.Id)
