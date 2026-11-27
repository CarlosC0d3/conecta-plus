param([switch]$ConfigureOnly, [switch]$Rebuild, [switch]$LocalMail)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$scratch = Join-Path $projectRoot 'tmp'
New-Item -ItemType Directory -Force $scratch | Out-Null
# Only the preserved isolated QA database; never production.
& docker start conecta-ml-test-20261121 | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Inicie Docker Desktop. O container conecta-ml-test-20261121 precisa existir.' }
$secretFile = Join-Path $scratch 'local-demo-secrets.json'
if (!(Test-Path $secretFile)) {
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $bytes = New-Object byte[] 48
        $rng.GetBytes($bytes); $jwt = [Convert]::ToBase64String($bytes)
        $rng.GetBytes($bytes); $ml = [Convert]::ToBase64String($bytes)
        @{jwt=$jwt; ml=$ml} | ConvertTo-Json | Set-Content -Encoding UTF8 $secretFile
    } finally { $rng.Dispose() }
}
$secrets = Get-Content -Raw $secretFile | ConvertFrom-Json
$env:DATABASE_URL = 'jdbc:postgresql://127.0.0.1:55433/conecta_ml_test_v5'
$env:DB_USERNAME = 'conecta_ml'
$env:DB_PASSWORD = 'isolated-ml-test-only'
$env:JWT_SECRET = $secrets.jwt
$env:SERVER_PORT = '18085'
$env:ML_ENDPOINT = 'http://127.0.0.1:18091/rank'
$env:ML_SERVICE_TOKEN = $secrets.ml
$env:ML_ARTIFACT_DIR = Join-Path $projectRoot 'ml/artifacts/synthetic-v1'
$env:ML_ALLOW_SYNTHETIC = 'true'
$env:ML_ALLOW_TEST_PROFILES = 'true'
$env:CORS_ORIGINS = 'http://localhost:5173,http://localhost:18086,http://localhost:18087'
if ($LocalMail) {
    $mailExists = & docker ps -a --filter 'name=^conecta-mail-local$' --format '{{.Names}}'
    if ($mailExists -eq 'conecta-mail-local') { & docker start conecta-mail-local | Out-Null }
    else { & docker run -d --name conecta-mail-local -p 127.0.0.1:18025:1025 -p 127.0.0.1:18026:8025 axllent/mailpit:v1.27.4 | Out-Null }
    if ($LASTEXITCODE -ne 0) { throw 'Não foi possível iniciar a caixa de e-mail local.' }
    $env:MAIL_ENABLED = 'true'
    $env:MAIL_FROM = 'conecta@example.invalid'
    $env:SMTP_HOST = '127.0.0.1'
    $env:SMTP_PORT = '18025'
    $env:SMTP_AUTH = 'false'
    $env:SMTP_STARTTLS = 'false'
}
if ($ConfigureOnly) { Write-Host 'QA configurado neste terminal. API: porta 18085.'; return }
function Start-DemoProcess($Port, $Executable, $Arguments, $Directory, $Name) {
    if (Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue) {
        Write-Host "Porta $Port ocupada; nenhum processo foi substituido."
        return
    }
    $process = Start-Process -FilePath $Executable -ArgumentList $Arguments -WorkingDirectory $Directory -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $scratch "$Name.out.log") -RedirectStandardError (Join-Path $scratch "$Name.err.log")
    $process.Id | Set-Content (Join-Path $scratch "$Name.pid")
}
$jar = Join-Path $projectRoot 'backend/build/libs/conecta-plus-api-0.1.0.jar'
if ($Rebuild -or !(Test-Path $jar)) {
    & (Join-Path $projectRoot 'backend/gradlew.bat') -p (Join-Path $projectRoot 'backend') --no-daemon bootJar
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao compilar; consulte o erro acima. Nenhuma API foi iniciada.' }
}
$java = (Get-Command java.exe -ErrorAction Stop).Source
$python = Join-Path $projectRoot 'ml/.venv/Scripts/python.exe'
if (!(Test-Path $python)) { throw 'Instale Python conforme docs/ml/execucao.md.' }
Start-DemoProcess 18091 $python '-m uvicorn conecta_ml.service:app --host 127.0.0.1 --port 18091 --no-access-log' (Join-Path $projectRoot 'ml') 'ml-demo-service'
# Run the packaged API directly: no Gradle daemon/client retained during use.
if (!(Get-NetTCPConnection -State Listen -LocalPort 18085 -ErrorAction SilentlyContinue)) {
    # Never run build/libs directly: a later bootJar can replace that open archive.
    $runtimeDirectory = Join-Path $scratch ('runtime-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory $runtimeDirectory | Out-Null
    $runtimeJar = Join-Path $runtimeDirectory 'conecta-plus-api.jar'
    Copy-Item -LiteralPath $jar -Destination $runtimeJar
    Start-DemoProcess 18085 $java ('-Xms32m -Xmx384m -XX:MaxMetaspaceSize=256m -jar "' + $runtimeJar + '"') (Join-Path $projectRoot 'backend') 'ml-backend'
} else {
    Write-Host 'API na porta 18085 ja em execucao; nao foi iniciada outra instancia.'
}
if (Test-Path (Join-Path $projectRoot 'mobile/conecta_mobile/build/web/index.html')) {
    Start-DemoProcess 18087 $python '-m http.server 18087 --bind 127.0.0.1 --directory mobile/conecta_mobile/build/web' $projectRoot 'ml-flutter-http'
}
Write-Host 'Inicializacao solicitada. Logs: tmp/ml-backend.out.log.'
Write-Host 'Flutter Web existente: http://localhost:18087 (build deve apontar para localhost:18085/api).'
Write-Host 'React: definir VITE_API_URL=http://localhost:18085/api antes de npm run dev.'
Write-Host 'Demonstracao sintetica; nao e configuracao de producao.'
