<#
.SYNOPSIS
    Rollback Antigravity Global configuration from a backup snapshot.
.DESCRIPTION
    Windows PowerShell 5.1 compatible script.
    Restores configuration from the latest timestamped backup in -BackupRoot
    or from an explicitly specified -BackupPath. Supports -DryRun.
.EXAMPLE
    .\rollback-antigravity-global.ps1 -DryRun
.EXAMPLE
    .\rollback-antigravity-global.ps1 -BackupPath "C:\Users\Admin\.gemini\backups\antigravity-global\backup-20261209-100000"
#>
[CmdletBinding()]
param(
    [Parameter()]
    [string]$GeminiRoot = (Join-Path $env:USERPROFILE '.gemini'),

    [Parameter()]
    [string]$TargetRoot,

    [Parameter()]
    [string]$BackupRoot,

    [Parameter()]
    [string]$BackupPath,

    [Parameter()]
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Copy-DirectoryContent {
    param(
        [Parameter(Mandatory = $true)][string]$SourceDir,
        [Parameter(Mandatory = $true)][string]$DestinationDir
    )

    if (-not (Test-Path -LiteralPath $DestinationDir)) {
        [void](New-Item -ItemType Directory -Path $DestinationDir -Force)
    }

    $children = @(Get-ChildItem -LiteralPath $SourceDir -Force)
    foreach ($child in $children) {
        Copy-Item -LiteralPath $child.FullName -Destination $DestinationDir -Recurse -Force
    }
}

if ([string]::IsNullOrWhiteSpace($TargetRoot)) {
    $TargetRoot = Join-Path $GeminiRoot 'config'
}

if ([string]::IsNullOrWhiteSpace($BackupRoot)) {
    $BackupRoot = Join-Path (Join-Path $GeminiRoot 'backups') 'antigravity-global'
}

$resolvedBackup = $BackupPath
if ([string]::IsNullOrWhiteSpace($resolvedBackup)) {
    if (-not (Test-Path -LiteralPath $BackupRoot)) {
        Write-Error ("BackupRoot does not exist: {0}" -f $BackupRoot)
        exit 1
    }

    $latestBackup = Get-ChildItem -LiteralPath $BackupRoot -Directory |
        Where-Object { $_.Name -like 'backup-*' } |
        Sort-Object -Property Name -Descending |
        Select-Object -First 1

    if ($null -eq $latestBackup) {
        Write-Error ("No timestamped backup-* directories found in: {0}" -f $BackupRoot)
        exit 1
    }
    $resolvedBackup = $latestBackup.FullName
}

if (-not (Test-Path -LiteralPath $resolvedBackup)) {
    Write-Error ("Specified BackupPath does not exist: {0}" -f $resolvedBackup)
    exit 1
}

$restoreMap = @(
    [PSCustomObject]@{
        Name       = 'Root GEMINI.md'
        Type       = 'File'
        SourcePath = (Join-Path $resolvedBackup 'GEMINI.md')
        DestPath   = (Join-Path $GeminiRoot 'GEMINI.md')
    },
    [PSCustomObject]@{
        Name       = 'Config GEMINI.md'
        Type       = 'File'
        SourcePath = (Join-Path (Join-Path $resolvedBackup 'config') 'GEMINI.md')
        DestPath   = (Join-Path $TargetRoot 'GEMINI.md')
    },
    [PSCustomObject]@{
        Name       = 'Global Rules Directory'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path $resolvedBackup 'config') 'rules')
        DestPath   = (Join-Path $TargetRoot 'rules')
    },
    [PSCustomObject]@{
        Name       = 'Skill: kiem-thu-toan-dien'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'kiem-thu-toan-dien')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'kiem-thu-toan-dien')
    },
    [PSCustomObject]@{
        Name       = 'Skill: squad-7-agent'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'squad-7-agent')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'squad-7-agent')
    },
    [PSCustomObject]@{
        Name       = 'Skill: gads-keyword-research'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-keyword-research')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-keyword-research')
    },
    [PSCustomObject]@{
        Name       = 'Skill: gads-campaign-builder'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-campaign-builder')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-campaign-builder')
    },
    [PSCustomObject]@{
        Name       = 'Skill: gads-account-audit'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-account-audit')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-account-audit')
    },
    [PSCustomObject]@{
        Name       = 'Skill: gads-guardian-script'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-guardian-script')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-guardian-script')
    },
    [PSCustomObject]@{
        Name       = 'Skill: gads-14day-optimizer'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-14day-optimizer')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-14day-optimizer')
    },
    [PSCustomObject]@{
        Name       = 'Skill Support: gads-suite'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-suite')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-suite')
    },
    [PSCustomObject]@{
        Name       = 'Skill: gads-competitor-trademark-intel'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-competitor-trademark-intel')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-competitor-trademark-intel')
    },
    [PSCustomObject]@{
        Name       = 'Skill: gads-multi-account-waterfall-scale'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-multi-account-waterfall-scale')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-multi-account-waterfall-scale')
    },
    [PSCustomObject]@{
        Name       = 'Skill: gads-shopping-pmax-expansion'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-shopping-pmax-expansion')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-shopping-pmax-expansion')
    },
    [PSCustomObject]@{
        Name       = 'Skill: gads-forensic-realtime-pnl-bot'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-forensic-realtime-pnl-bot')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-forensic-realtime-pnl-bot')
    },
    [PSCustomObject]@{
        Name       = 'Skill Support: gads-pioneer-playbook'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'gads-pioneer-playbook')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'gads-pioneer-playbook')
    },
    [PSCustomObject]@{
        Name       = 'Skill (Optional): bao-cao-camp-2h'
        Type       = 'Directory'
        SourcePath = (Join-Path (Join-Path (Join-Path $resolvedBackup 'config') 'skills') 'bao-cao-camp-2h')
        DestPath   = (Join-Path (Join-Path $TargetRoot 'skills') 'bao-cao-camp-2h')
    }
)

Write-Host "=== Antigravity Global Rollback ==="
Write-Host ("BackupPath : {0}" -f $resolvedBackup)
Write-Host ("GeminiRoot : {0}" -f $GeminiRoot)
Write-Host ("TargetRoot : {0}" -f $TargetRoot)
Write-Host ("Mode       : {0}" -f $(if ($DryRun) { 'DRY-RUN (no changes written)' } else { 'LIVE ROLLBACK' }))

$restoredCount = 0
foreach ($entry in $restoreMap) {
    if (-not (Test-Path -LiteralPath $entry.SourcePath)) {
        Write-Host ("[SKIP] Not present in backup snapshot: {0}" -f $entry.SourcePath)
        continue
    }

    if ($DryRun) {
        Write-Host ("[DRY-RUN] Would restore ({0}): {1} -> {2}" -f $entry.Type, $entry.SourcePath, $entry.DestPath)
    } else {
        $destParent = Split-Path -Parent $entry.DestPath
        if (-not (Test-Path -LiteralPath $destParent)) {
            [void](New-Item -ItemType Directory -Path $destParent -Force)
        }

        if ($entry.Type -eq 'File') {
            Copy-Item -LiteralPath $entry.SourcePath -Destination $entry.DestPath -Force
        } else {
            if (Test-Path -LiteralPath $entry.DestPath) {
                Remove-Item -LiteralPath $entry.DestPath -Recurse -Force
            }
            Copy-DirectoryContent -SourceDir $entry.SourcePath -DestinationDir $entry.DestPath
        }
        Write-Host ("[OK] Restored ({0}): {1} -> {2}" -f $entry.Type, $entry.SourcePath, $entry.DestPath)
    }
    $restoredCount++
}

if ($restoredCount -eq 0) {
    Write-Error ("Backup snapshot contained zero restorable items: {0}" -f $resolvedBackup)
    exit 1
}

Write-Host ("Rollback finished ({0} item(s) processed)." -f $restoredCount)
exit 0
