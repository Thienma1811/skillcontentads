<#
.SYNOPSIS
    Backup existing Antigravity Global configuration before installation or updates.
.DESCRIPTION
    Windows PowerShell 5.1 compatible script that backs up:
      - ~\.gemini\GEMINI.md
      - ~\.gemini\config\GEMINI.md
      - ~\.gemini\config\rules\
      - ~\.gemini\config\skills\kiem-thu-toan-dien
      - ~\.gemini\config\skills\squad-7-agent
    into a timestamped folder under -BackupRoot.
.EXAMPLE
    .\backup-antigravity-global.ps1 -DryRun
.EXAMPLE
    .\backup-antigravity-global.ps1 -BackupRoot "D:\Backups\antigravity"
#>
[CmdletBinding()]
param(
    [Parameter()]
    [string]$GeminiRoot = (Join-Path $env:USERPROFILE '.gemini'),

    [Parameter()]
    [string]$BackupRoot,

    [Parameter()]
    [switch]$DryRun,

    [Parameter()]
    [switch]$PassThru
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

if ([string]::IsNullOrWhiteSpace($BackupRoot)) {
    $BackupRoot = Join-Path (Join-Path $GeminiRoot 'backups') 'antigravity-global'
}

$configRoot = Join-Path $GeminiRoot 'config'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupDir = Join-Path $BackupRoot ("backup-" + $timestamp)

$targets = @(
    [PSCustomObject]@{
        Name         = 'Root GEMINI.md'
        Type         = 'File'
        SourcePath   = (Join-Path $GeminiRoot 'GEMINI.md')
        RelativePath = 'GEMINI.md'
    },
    [PSCustomObject]@{
        Name         = 'Config GEMINI.md'
        Type         = 'File'
        SourcePath   = (Join-Path $configRoot 'GEMINI.md')
        RelativePath = (Join-Path 'config' 'GEMINI.md')
    },
    [PSCustomObject]@{
        Name         = 'Global Rules Directory'
        Type         = 'Directory'
        SourcePath   = (Join-Path $configRoot 'rules')
        RelativePath = (Join-Path 'config' 'rules')
    },
    [PSCustomObject]@{
        Name         = 'Skill: kiem-thu-toan-dien'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'kiem-thu-toan-dien')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'kiem-thu-toan-dien')
    },
    [PSCustomObject]@{
        Name         = 'Skill: squad-7-agent'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'squad-7-agent')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'squad-7-agent')
    },
    [PSCustomObject]@{
        Name         = 'Skill: gads-keyword-research'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-keyword-research')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-keyword-research')
    },
    [PSCustomObject]@{
        Name         = 'Skill: gads-campaign-builder'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-campaign-builder')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-campaign-builder')
    },
    [PSCustomObject]@{
        Name         = 'Skill: gads-account-audit'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-account-audit')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-account-audit')
    },
    [PSCustomObject]@{
        Name         = 'Skill: gads-guardian-script'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-guardian-script')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-guardian-script')
    },
    [PSCustomObject]@{
        Name         = 'Skill: gads-14day-optimizer'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-14day-optimizer')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-14day-optimizer')
    },
    [PSCustomObject]@{
        Name         = 'Skill Support: gads-suite'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-suite')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-suite')
    },
    [PSCustomObject]@{
        Name         = 'Skill: gads-competitor-trademark-intel'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-competitor-trademark-intel')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-competitor-trademark-intel')
    },
    [PSCustomObject]@{
        Name         = 'Skill: gads-multi-account-waterfall-scale'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-multi-account-waterfall-scale')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-multi-account-waterfall-scale')
    },
    [PSCustomObject]@{
        Name         = 'Skill: gads-shopping-pmax-expansion'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-shopping-pmax-expansion')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-shopping-pmax-expansion')
    },
    [PSCustomObject]@{
        Name         = 'Skill: gads-forensic-realtime-pnl-bot'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-forensic-realtime-pnl-bot')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-forensic-realtime-pnl-bot')
    },
    [PSCustomObject]@{
        Name         = 'Skill Support: gads-pioneer-playbook'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'gads-pioneer-playbook')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'gads-pioneer-playbook')
    },
    [PSCustomObject]@{
        Name         = 'Skill (Optional): bao-cao-camp-2h'
        Type         = 'Directory'
        SourcePath   = (Join-Path (Join-Path $configRoot 'skills') 'bao-cao-camp-2h')
        RelativePath = (Join-Path (Join-Path 'config' 'skills') 'bao-cao-camp-2h')
    }
)

Write-Host "=== Antigravity Global Backup ==="
Write-Host ("GeminiRoot : {0}" -f $GeminiRoot)
Write-Host ("BackupDir  : {0}" -f $backupDir)
Write-Host ("Mode       : {0}" -f $(if ($DryRun) { 'DRY-RUN (no changes written)' } else { 'LIVE BACKUP' }))

if (-not $DryRun) {
    if (-not (Test-Path -LiteralPath $backupDir)) {
        [void](New-Item -ItemType Directory -Path $backupDir -Force)
    }
}

$manifestItems = @()
$backedUpCount = 0

foreach ($item in $targets) {
    $exists = Test-Path -LiteralPath $item.SourcePath
    $destPath = Join-Path $backupDir $item.RelativePath

    if (-not $exists) {
        Write-Host ("[SKIP] Not found: {0}" -f $item.SourcePath)
        $manifestItems += [PSCustomObject]@{
            name          = $item.Name
            type          = $item.Type
            source_path   = $item.SourcePath
            relative_path = $item.RelativePath
            existed       = $false
            backed_up     = $false
        }
        continue
    }

    if ($DryRun) {
        Write-Host ("[DRY-RUN] Would backup ({0}): {1} -> {2}" -f $item.Type, $item.SourcePath, $destPath)
    } else {
        $parentDir = Split-Path -Parent $destPath
        if (-not (Test-Path -LiteralPath $parentDir)) {
            [void](New-Item -ItemType Directory -Path $parentDir -Force)
        }

        if ($item.Type -eq 'File') {
            Copy-Item -LiteralPath $item.SourcePath -Destination $destPath -Force
        } else {
            Copy-DirectoryContent -SourceDir $item.SourcePath -DestinationDir $destPath
        }
        Write-Host ("[OK] Backed up ({0}): {1} -> {2}" -f $item.Type, $item.SourcePath, $destPath)
    }

    $backedUpCount++
    $manifestItems += [PSCustomObject]@{
        name          = $item.Name
        type          = $item.Type
        source_path   = $item.SourcePath
        relative_path = $item.RelativePath
        existed       = $true
        backed_up     = (-not $DryRun)
    }
}

$manifestObject = [PSCustomObject]@{
    schema_version = '1.0'
    created_at     = (Get-Date).ToString('o')
    gemini_root    = $GeminiRoot
    backup_dir     = $backupDir
    items_found    = $backedUpCount
    items          = $manifestItems
}

$manifestPath = Join-Path $backupDir 'backup-manifest.json'
if ($DryRun) {
    Write-Host ("[DRY-RUN] Would write backup manifest: {0}" -f $manifestPath)
} else {
    $jsonContent = $manifestObject | ConvertTo-Json -Depth 5
    [System.IO.File]::WriteAllText($manifestPath, $jsonContent, [System.Text.UTF8Encoding]::new($false))
    Write-Host ("[OK] Backup manifest written: {0}" -f $manifestPath)
}

Write-Host ("Completed backup ({0} existing target(s) processed)." -f $backedUpCount)

if ($PassThru) {
    Write-Output $manifestObject
}
exit 0
