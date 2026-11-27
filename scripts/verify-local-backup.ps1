param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$container = 'conecta-ml-test-20261121'
$database = 'conecta_ml_test_v5'
$stamp = Get-Date -Format 'yyyyMMddHHmmss'
$restore = "conecta_restore_$stamp"
$folder = Join-Path $root 'tmp/backups'
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$file = Join-Path $folder "$database-$stamp.dump"
& docker exec $container pg_dump -U conecta_ml -d $database -Fc -f /tmp/conecta-local-backup.dump
if ($LASTEXITCODE) { throw 'Falha ao gerar backup.' }
& docker cp "${container}:/tmp/conecta-local-backup.dump" $file
if ($LASTEXITCODE) { throw 'Falha ao copiar backup.' }
& docker exec $container createdb -U conecta_ml $restore
if ($LASTEXITCODE) { throw 'Falha ao criar banco novo de verificação.' }
& docker exec $container pg_restore -U conecta_ml -d $restore --exit-on-error /tmp/conecta-local-backup.dump
if ($LASTEXITCODE) { throw 'Falha ao restaurar backup.' }
# Compare exact counts for every public table; no existing database is altered.
$tables = & docker exec $container psql -U conecta_ml -d $database -Atc "SELECT tablename FROM pg_tables WHERE schemaname='public' ORDER BY tablename"
if ($LASTEXITCODE) { throw 'Falha ao listar tabelas.' }
$counts = @()
foreach ($table in $tables) {
  if ($table -notmatch '^[a-zA-Z0-9_]+$') { throw 'Nome de tabela inesperado.' }
  $sql = 'SELECT count(*) FROM public."' + $table + '"'
  $sourceCount = & docker exec $container psql -U conecta_ml -d $database -Atc $sql
  if ($LASTEXITCODE) { throw 'Falha ao contar origem.' }
  $restoreCount = & docker exec $container psql -U conecta_ml -d $restore -Atc $sql
  if ($LASTEXITCODE -or "$sourceCount" -ne "$restoreCount") { throw "Contagem divergente: $table" }
  $counts += @{table=$table; rows=[long]$sourceCount}
}
@{verifiedAt=(Get-Date).ToString('o');source=$database;restoredDatabase=$restore;backup=$file;tables=$counts} | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $root 'output/prontidao-local/backup-restore.json')
Write-Output "Backup restaurado e verificado em banco separado: $restore"
