$ErrorActionPreference = 'Stop'
# Fixed origin already allowed by the local demo API; Flutter otherwise picks a random port.
Push-Location $PSScriptRoot
try {
    & flutter run -d chrome --web-hostname localhost --web-port 18086 --dart-define=API_BASE_URL=http://localhost:18088/api
    if ($LASTEXITCODE -ne 0) { throw 'Flutter encerrou com erro. Consulte a mensagem acima.' }
} finally { Pop-Location }
