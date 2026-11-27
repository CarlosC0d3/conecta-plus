param([switch]$LocalMail, [switch]$Rebuild)
$ErrorActionPreference = 'Stop'
$root=Split-Path $PSScriptRoot -Parent
Push-Location $root
try {
  & ./scripts/configure-local.ps1
  docker compose up -d --build
  if ($LASTEXITCODE) { throw 'Falha ao iniciar o Docker. Consulte os logs.' }
  Write-Output 'Web: http://localhost:8088 | Mobile: http://localhost:8089'
} finally { Pop-Location }
