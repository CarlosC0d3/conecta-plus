# Launch the prepared demo without keeping Gradle resident in memory.
param([switch]$Rebuild)
& (Join-Path $PSScriptRoot '../scripts/start-local-demo.ps1') -Rebuild:$Rebuild
