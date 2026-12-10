<#
.SYNOPSIS
    Baseline environment check for the RTX 4060 creative stack (task P0-02).
.DESCRIPTION
    Checks NVIDIA GPU, driver, VRAM, CUDA toolkit, Python, Git, RAM, and free disk.
    Writes a JSON report to reports/env-<timestamp>.json and exits 1 when a required check fails.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File scripts\check-env.ps1 -DataDrive E
#>
[CmdletBinding()]
param(
    [string]$DataDrive = $env:SystemDrive.TrimEnd(':'),
    [int]$MinFreeDiskGB = 150,
    [int]$MinRamGB = 16,
    [int]$MinVramMiB = 7900
)

$ErrorActionPreference = 'Stop'
$results = New-Object System.Collections.Generic.List[object]

function Add-Check {
    param([string]$Name, [string]$Status, [string]$Detail, [bool]$Required = $true)
    $results.Add([pscustomobject]@{ name = $Name; status = $Status; required = $Required; detail = $Detail })
    $color = switch ($Status) { 'PASS' { 'Green' } 'WARN' { 'Yellow' } default { 'Red' } }
    Write-Host ("[{0}] {1}: {2}" -f $Status, $Name, $Detail) -ForegroundColor $color
}

function Get-CommandOutput {
    param([string]$Exe, [string[]]$Arguments)
    if (-not (Get-Command $Exe -ErrorAction SilentlyContinue)) { return $null }
    try {
        $out = & $Exe @Arguments 2>$null
        if ($LASTEXITCODE -ne 0) { return $null }
        return ($out | Out-String).Trim()
    } catch { return $null }
}

# GPU and driver
$gpu = Get-CommandOutput 'nvidia-smi' @('--query-gpu=name,driver_version,memory.total', '--format=csv,noheader,nounits')
if ($gpu) {
    $first = ($gpu -split "`r?`n")[0]
    $parts = $first -split ',\s*'
    $name = $parts[0]; $driver = $parts[1]; $vram = [int]$parts[2]
    Add-Check 'GPU' 'PASS' $name
    Add-Check 'Driver' 'PASS' $driver
    if ($vram -ge $MinVramMiB) { Add-Check 'VRAM' 'PASS' "$vram MiB" }
    else { Add-Check 'VRAM' 'FAIL' "$vram MiB, expected at least $MinVramMiB MiB" }
} else {
    $igpu = (Get-CimInstance Win32_VideoController | Select-Object -ExpandProperty Name) -join '; '
    Add-Check 'GPU' 'FAIL' "nvidia-smi not found or no NVIDIA GPU. Detected adapters: $igpu. Connect the RTX 4060 eGPU and install the NVIDIA driver."
}

# CUDA toolkit (optional, only for tools that compile extensions)
$nvcc = Get-CommandOutput 'nvcc' @('--version')
if ($nvcc) {
    $line = ($nvcc -split "`r?`n" | Where-Object { $_ -match 'release' } | Select-Object -First 1)
    Add-Check 'CUDA Toolkit' 'PASS' $line.Trim() $false
} else {
    Add-Check 'CUDA Toolkit' 'WARN' 'nvcc not found; needed only for P1-04 (Nerfstudio, InstantMesh)' $false
}

# Python launcher versions
$pyList = Get-CommandOutput 'py' @('-0')
if ($pyList) {
    foreach ($ver in @('3.10', '3.11')) {
        if ($pyList -match [regex]::Escape("-V:$ver") -or $pyList -match [regex]::Escape("-$ver")) {
            Add-Check "Python $ver" 'PASS' 'available via py launcher'
        } else {
            Add-Check "Python $ver" 'FAIL' "install Python $ver (task P1-02)"
        }
    }
} else {
    Add-Check 'Python' 'FAIL' 'py launcher not found (task P1-02)'
}

# Git
$git = Get-CommandOutput 'git' @('--version')
if ($git) { Add-Check 'Git' 'PASS' $git } else { Add-Check 'Git' 'FAIL' 'git not found (task P1-02)' }

# RAM
$ramGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
if ($ramGB -ge ($MinRamGB - 1)) { Add-Check 'RAM' 'PASS' "$ramGB GB" }
else { Add-Check 'RAM' 'WARN' "$ramGB GB, model offload will be slow" $false }

# Free disk on data drive
$disk = Get-CimInstance Win32_LogicalDisk -Filter ("DeviceID='{0}:'" -f $DataDrive)
if ($disk) {
    $freeGB = [math]::Round($disk.FreeSpace / 1GB, 1)
    if ($freeGB -ge $MinFreeDiskGB) { Add-Check "Disk ${DataDrive}:" 'PASS' "$freeGB GB free" }
    else { Add-Check "Disk ${DataDrive}:" 'FAIL' "$freeGB GB free, expected at least $MinFreeDiskGB GB" }
} else {
    Add-Check "Disk ${DataDrive}:" 'FAIL' 'drive not found'
}

# Report
$failed = @($results | Where-Object { $_.required -and $_.status -eq 'FAIL' })
$overall = if ($failed.Count -eq 0) { 'PASS' } else { 'FAIL' }
$reportDir = Join-Path (Split-Path $PSScriptRoot -Parent) 'reports'
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
$reportPath = Join-Path $reportDir ("env-{0}.json" -f (Get-Date -Format 'yyyyMMdd-HHmmss'))
[pscustomobject]@{
    timestamp = (Get-Date).ToString('s')
    overall   = $overall
    checks    = $results
} | ConvertTo-Json -Depth 4 | Out-File -FilePath $reportPath -Encoding utf8

Write-Host ''
Write-Host ("Overall: {0}  |  Report: {1}" -f $overall, $reportPath) -ForegroundColor $(if ($overall -eq 'PASS') { 'Green' } else { 'Red' })
if ($overall -ne 'PASS') { exit 1 }
