$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$file = Join-Path $root '.env'
if (Test-Path $file) { Write-Output 'Configuração existente preservada.'; exit 0 }
function New-LocalSecret {
    $bytes = New-Object byte[] 48
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes); return [Convert]::ToBase64String($bytes) }
    finally { $rng.Dispose() }
}
@("DB_PASSWORD=$(New-LocalSecret)","JWT_SECRET=$(New-LocalSecret)") | Set-Content -Encoding UTF8 $file
Write-Output 'Segredos locais gerados. Não compartilhe o arquivo .env.'
