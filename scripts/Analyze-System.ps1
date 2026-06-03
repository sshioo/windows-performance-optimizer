param(
  [int]$Top = 25
)

$ErrorActionPreference = "SilentlyContinue"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$LogDir = Join-Path $Root "logs"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$LogFile = Join-Path $LogDir ("analysis-{0}.txt" -f (Get-Date -Format "yyyyMMdd-HHmmss"))

function Write-Section($Title) {
  "`n==== $Title ====" | Tee-Object -FilePath $LogFile -Append
}

"Windows Performance Optimizer - Analysis" | Tee-Object -FilePath $LogFile
"Generated: $(Get-Date)" | Tee-Object -FilePath $LogFile -Append

Write-Section "Memory Counters"
Get-Counter '\Memory\Available MBytes','\Memory\Cache Bytes','\Memory\Committed Bytes','\Memory\Pool Paged Bytes','\Memory\Pool Nonpaged Bytes' |
  Select-Object -ExpandProperty CounterSamples |
  Select-Object Path,@{Name='Value';Expression={[math]::Round($_.CookedValue,2)}} |
  Format-Table -AutoSize | Tee-Object -FilePath $LogFile -Append

Write-Section "Top Processes By RAM"
Get-Process |
  Sort-Object WorkingSet64 -Descending |
  Select-Object -First $Top ProcessName,Id,@{Name='RAM_MB';Expression={[math]::Round($_.WorkingSet64/1MB,1)}},CPU |
  Format-Table -AutoSize | Tee-Object -FilePath $LogFile -Append

Write-Section "Top Processes By CPU Time"
Get-Process |
  Sort-Object CPU -Descending |
  Select-Object -First $Top ProcessName,Id,@{Name='RAM_MB';Expression={[math]::Round($_.WorkingSet64/1MB,1)}},CPU |
  Format-Table -AutoSize | Tee-Object -FilePath $LogFile -Append

Write-Section "Startup Registry HKCU"
Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' |
  Format-List | Tee-Object -FilePath $LogFile -Append

Write-Section "Startup Registry HKLM"
Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run' |
  Format-List | Tee-Object -FilePath $LogFile -Append

Write-Section "Candidate Services"
$patterns = 'PostgreSQL|PC Manager|Vanguard|Riot|Armoury|ASUS|ROG|AMD'
Get-Service |
  Where-Object { $_.DisplayName -match $patterns -or $_.Name -match $patterns } |
  Select-Object DisplayName,Name,Status,StartType |
  Format-Table -AutoSize | Tee-Object -FilePath $LogFile -Append

Write-Host "Analysis saved to: $LogFile" -ForegroundColor Green
