param(
  [switch]$WhatIfMode
)

$ErrorActionPreference = "SilentlyContinue"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$LogDir = Join-Path $Root "logs"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$LogFile = Join-Path $LogDir ("optimize-{0}.txt" -f (Get-Date -Format "yyyyMMdd-HHmmss"))

function Log($Message) {
  $Message | Tee-Object -FilePath $LogFile -Append
}

function Set-ServiceManualIfExists($Name) {
  $svc = Get-Service -Name $Name
  if (-not $svc) { return }
  Log "Service found: $($svc.DisplayName) [$Name] CurrentStart=$($svc.StartType)"
  if ($WhatIfMode) {
    Log "WHATIF: Set $Name startup to Manual"
    return
  }
  Set-Service -Name $Name -StartupType Manual
  Log "Changed startup to Manual: $Name"
}

function Stop-ServiceIfExists($Name) {
  $svc = Get-Service -Name $Name
  if (-not $svc) { return }
  if ($WhatIfMode) {
    Log "WHATIF: Stop service $Name"
    return
  }
  Stop-Service -Name $Name -Force
  Log "Stopped service: $Name"
}

Log "Windows Performance Optimizer - Safe Optimize"
Log "Generated: $(Get-Date)"
Log "Wallpaper Engine is excluded by design."

$servicesToManual = @(
  "postgresql-x64-18",
  "PCManager Service Store"
)

foreach ($svc in $servicesToManual) {
  Set-ServiceManualIfExists $svc
}

Stop-ServiceIfExists "PCManager Service Store"

$runKey = "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run"
if ((Get-ItemProperty $runKey).PSObject.Properties.Name -contains "Riot Vanguard") {
  Log "Startup entry found: Riot Vanguard"
  if ($WhatIfMode) {
    Log "WHATIF: Remove Riot Vanguard startup entry"
  } else {
    Remove-ItemProperty -Path $runKey -Name "Riot Vanguard"
    Log "Removed startup entry: Riot Vanguard"
  }
}

$processesToStop = @(
  "RobloxPlayerBeta",
  "RobloxCrashHandler",
  "RiotClientServices",
  "RiotClientCrashHandler",
  "vgtray",
  "MSPCManager",
  "MSPCManagerCore",
  "MSPCManagerService"
)

foreach ($processName in $processesToStop) {
  $targets = Get-Process -Name $processName
  foreach ($target in $targets) {
    Log "Process found: $($target.ProcessName) [$($target.Id)] RAM=$([math]::Round($target.WorkingSet64/1MB,1))MB"
    if ($WhatIfMode) {
      Log "WHATIF: Stop process $processName"
    } else {
      Stop-Process -Id $target.Id -Force
      Log "Stopped process: $processName [$($target.Id)]"
    }
  }
}

Log "Optimization complete."
Write-Host "Safe optimization complete. Log: $LogFile" -ForegroundColor Green
