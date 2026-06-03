$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path

function Show-Menu {
  Clear-Host
  Write-Host "Windows Performance Optimizer" -ForegroundColor Cyan
  Write-Host "============================="
  Write-Host "1. Analyze system"
  Write-Host "2. Optimize safe"
  Write-Host "3. Trim memory"
  Write-Host "4. Restore defaults"
  Write-Host "5. Exit"
  Write-Host ""
}

do {
  Show-Menu
  $choice = Read-Host "Choose an option"
  switch ($choice) {
    "1" { & (Join-Path $Root "scripts\Analyze-System.ps1"); Pause }
    "2" { & (Join-Path $Root "scripts\Optimize-Safe.ps1"); Pause }
    "3" { & (Join-Path $Root "scripts\Trim-Memory.ps1"); Pause }
    "4" { & (Join-Path $Root "scripts\Restore-Defaults.ps1"); Pause }
    "5" { break }
    default { Write-Host "Invalid option." -ForegroundColor Yellow; Pause }
  }
} while ($choice -ne "5")
