$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$checks=@()
foreach($item in @(@{name='API';url='http://localhost:18088/api/health'},@{name='Web';url='http://localhost:8088/'},@{name='Flutter Web';url='http://localhost:8089/'},@{name='E-mail local';url='http://localhost:8025/'})) {
  try { $r=Invoke-WebRequest -Uri $item.url -TimeoutSec 20 -UseBasicParsing; $ok=$r.StatusCode -eq 200 } catch { $ok=$false }
  $checks+=@{service=$item.name;ok=$ok}
  Write-Output ("{0}: {1}" -f $item.name,$ok)
}
New-Item -ItemType Directory -Force (Join-Path $root 'output/uso-local') | Out-Null
$checks | ConvertTo-Json | Set-Content (Join-Path $root 'output/uso-local/health.json')
if (@($checks | Where-Object {!$_.ok}).Count) { exit 1 }
