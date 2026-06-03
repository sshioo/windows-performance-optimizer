$ErrorActionPreference = "SilentlyContinue"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$LogDir = Join-Path $Root "logs"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$LogFile = Join-Path $LogDir ("restore-{0}.txt" -f (Get-Date -Format "yyyyMMdd-HHmmss"))

function Log($Message) {
  $Message | Tee-Object -FilePath $LogFile -Append
}

Log "Windows Performance Optimizer - Restore Defaults"
Log "Generated: $(Get-Date)"

$restoreServicesAutomatic = @(
  "postgresql-x64-18",
  "PCManager Service Store"
)

foreach ($serviceName in $restoreServicesAutomatic) {
  $svc = Get-Service -Name $serviceName
  if ($svc) {
    Set-Service -Name $serviceName -StartupType Automatic
    Log "Restored Automatic startup: $serviceName"
  }
}

$vanguardPath = "C:\Program Files\Riot Vanguard\vgtray.exe"
if (Test-Path $vanguardPath) {
  New-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Run" -Name "Riot Vanguard" -Value "`"$vanguardPath`"" -PropertyType String -Force | Out-Null
  Log "Restored Riot Vanguard startup entry."
}

Log "Restore complete."
Write-Host "Restore complete. Log: $LogFile" -ForegroundColor Green
