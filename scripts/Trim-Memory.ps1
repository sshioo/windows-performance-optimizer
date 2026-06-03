param(
  [switch]$SkipStandby,
  [int]$MinWorkingSetMB = 80
)

$ErrorActionPreference = "SilentlyContinue"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$LogDir = Join-Path $Root "logs"
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$LogFile = Join-Path $LogDir ("memory-trim-{0}.txt" -f (Get-Date -Format "yyyyMMdd-HHmmss"))

function Log($Message) {
  $Message | Tee-Object -FilePath $LogFile -Append
}

Log "Windows Performance Optimizer - Memory Trim"
Log "Generated: $(Get-Date)"

if (-not $SkipStandby) {
  $ramMapCandidates = @(
    "$env:USERPROFILE\Downloads\RAMMap.exe",
    "C:\Tools\RAMMap.exe",
    "C:\Program Files\RAMMap\RAMMap.exe"
  )
  $ramMap = $ramMapCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
  if ($ramMap) {
    Log "RAMMap found: $ramMap"
    Start-Process -FilePath $ramMap -ArgumentList "-E" -Wait
    Log "Requested standby/cache empty through RAMMap."
  } else {
    Log "RAMMap not found. Skipping standby/cache empty."
  }
}

$signature = @"
using System;
using System.Runtime.InteropServices;
public static class PsApi {
  [DllImport("psapi.dll")]
  public static extern bool EmptyWorkingSet(IntPtr hProcess);
}
"@
Add-Type -TypeDefinition $signature

$excluded = @(
  "System","Idle","Registry","Secure System","Memory Compression",
  "csrss","wininit","winlogon","services","lsass","smss","dwm"
)

$trimmed = @()
Get-Process |
  Where-Object { $_.WorkingSet64 -gt ($MinWorkingSetMB * 1MB) -and $excluded -notcontains $_.ProcessName } |
  ForEach-Object {
    try {
      $before = [math]::Round($_.WorkingSet64 / 1MB, 1)
      if ([PsApi]::EmptyWorkingSet($_.Handle)) {
        $trimmed += [pscustomobject]@{
          ProcessName = $_.ProcessName
          Id = $_.Id
          BeforeMB = $before
        }
      }
    } catch {}
  }

$trimmed | Sort-Object BeforeMB -Descending | Format-Table -AutoSize | Tee-Object -FilePath $LogFile -Append
Log "Memory trim complete. Programs were not closed."
Write-Host "Memory trim complete. Log: $LogFile" -ForegroundColor Green
