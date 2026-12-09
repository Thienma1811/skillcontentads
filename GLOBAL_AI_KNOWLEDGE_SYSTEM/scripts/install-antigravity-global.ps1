<#
.SYNOPSIS
    Install Global Rules, Global Skills (including 5 gads-* skills + gadskit.py), and optional GEMINI.md into Antigravity Global config.
.DESCRIPTION
    Windows PowerShell 5.1 compatible installer.
    - Installs 01_GLOBAL_RULES\*.md (excluding README.md) to ~\.gemini\config\rules\
    - Installs 02_GLOBAL_SKILLS\kiem-thu-toan-dien and squad-7-agent to ~\.gemini\config\skills\
    - Installs all 5 Google Ads skills (gads-keyword-research, gads-campaign-builder, gads-account-audit,
      gads-guardian-script, gads-14day-optimizer) and gads-suite tools/templates to ~\.gemini\config\skills\
    - Optional -IncludeBaoCaoCamp2h also installs 06_PROJECT_SPECIFIC\adamshistory-us\bao-cao-camp-2h
    - Automatically runs backup-antigravity-global.ps1 BEFORE writing any files
    - Defaults to safe -DryRun mode unless -Apply or -DryRun:$false is explicitly passed
    - NEVER overwrites GEMINI.md unless -IncludeGeminiMd is explicitly passed (uses templates\GEMINI.md < 24KB)
.EXAMPLE
    .\install-antigravity-global.ps1
.EXAMPLE
    .\install-antigravity-global.ps1 -Apply
.EXAMPLE
    .\install-antigravity-global.ps1 -Apply -IncludeGeminiMd
.EXAMPLE
    .\install-antigravity-global.ps1 -Apply -IncludeGeminiMd -IncludeBaoCaoCamp2h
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
    [switch]$IncludeGeminiMd,

    [Parameter()]
    [string]$GeminiMdSource,

    [Parameter()]
    [switch]$IncludeBaoCaoCamp2h,

    [Parameter()]
    [switch]$Apply,

    [Parameter()]
    [switch]$DryRun = $true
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

if ($PSBoundParameters.ContainsKey('DryRun')) {
    $isDryRun = [bool]$DryRun
} elseif ($Apply) {
    $isDryRun = $false
} else {
    $isDryRun = $true
}

if ([string]::IsNullOrWhiteSpace($TargetRoot)) {
    $TargetRoot = Join-Path $GeminiRoot 'config'
}

if ([string]::IsNullOrWhiteSpace($BackupRoot)) {
    $BackupRoot = Join-Path (Join-Path $GeminiRoot 'backups') 'antigravity-global'
}

$scriptDir = $PSScriptRoot
$systemRoot = Split-Path -Parent $scriptDir
$backupScript = Join-Path $scriptDir 'backup-antigravity-global.ps1'

$rulesSourceDir = Join-Path $systemRoot '01_GLOBAL_RULES'
$skillsSourceDir = Join-Path $systemRoot '02_GLOBAL_SKILLS'
$gadsSuiteSourceDir = Join-Path $skillsSourceDir 'gads-suite'
$gadsPioneerSourceDir = Join-Path $skillsSourceDir 'gads-pioneer-playbook'
$targetRulesDir = Join-Path $TargetRoot 'rules'
$targetSkillsDir = Join-Path $TargetRoot 'skills'

$globalSkillNames = @('kiem-thu-toan-dien', 'squad-7-agent')
$gadsSkillNames = @(
    'gads-keyword-research',
    'gads-campaign-builder',
    'gads-account-audit',
    'gads-guardian-script',
    'gads-14day-optimizer'
)
$gadsPioneerSkillNames = @(
    'gads-competitor-trademark-intel',
    'gads-multi-account-waterfall-scale',
    'gads-shopping-pmax-expansion',
    'gads-forensic-realtime-pnl-bot'
)

if (-not (Test-Path -LiteralPath $backupScript)) {
    Write-Error ("Backup script not found: {0}" -f $backupScript)
    exit 1
}
if (-not (Test-Path -LiteralPath $rulesSourceDir)) {
    Write-Error ("Rules source directory not found: {0}" -f $rulesSourceDir)
    exit 1
}
if (-not (Test-Path -LiteralPath $skillsSourceDir)) {
    Write-Error ("Skills source directory not found: {0}" -f $skillsSourceDir)
    exit 1
}
if (-not (Test-Path -LiteralPath $gadsSuiteSourceDir)) {
    Write-Error ("Google Ads suite source directory not found: {0}" -f $gadsSuiteSourceDir)
    exit 1
}
if (-not (Test-Path -LiteralPath $gadsPioneerSourceDir)) {
    Write-Error ("Google Ads pioneer playbook source directory not found: {0}" -f $gadsPioneerSourceDir)
    exit 1
}

Write-Host "=== Antigravity Global Installer ==="
Write-Host ("SystemRoot  : {0}" -f $systemRoot)
Write-Host ("GeminiRoot  : {0}" -f $GeminiRoot)
Write-Host ("TargetRoot  : {0}" -f $TargetRoot)
Write-Host ("Mode        : {0}" -f $(if ($isDryRun) { 'DRY-RUN (safe default, no changes written)' } else { 'APPLY (live write after backup)' }))
Write-Host "[INFO] 06_PROJECT_SPECIFIC is excluded from Global unless -IncludeBaoCaoCamp2h is explicitly passed."

# Step 1: Mandatory pre-install backup
Write-Host "`n--- Step 1: Pre-install Backup ---"
& $backupScript -GeminiRoot $GeminiRoot -BackupRoot $BackupRoot -DryRun:$isDryRun
if ($LASTEXITCODE -ne 0) {
    Write-Error ("Pre-install backup failed with exit code {0}. Installation aborted." -f $LASTEXITCODE)
    exit 1
}

# Step 2: Install Global Rules
Write-Host "`n--- Step 2: Install 01_GLOBAL_RULES -> $targetRulesDir ---"
$ruleFiles = @(Get-ChildItem -LiteralPath $rulesSourceDir -Filter '*.md' -File | Where-Object { $_.Name -ne 'README.md' } | Sort-Object Name)

if (-not $isDryRun -and -not (Test-Path -LiteralPath $targetRulesDir)) {
    [void](New-Item -ItemType Directory -Path $targetRulesDir -Force)
}

foreach ($ruleFile in $ruleFiles) {
    $destRule = Join-Path $targetRulesDir $ruleFile.Name
    if ($isDryRun) {
        Write-Host ("[DRY-RUN] Would copy rule: {0} -> {1}" -f $ruleFile.FullName, $destRule)
    } else {
        Copy-Item -LiteralPath $ruleFile.FullName -Destination $destRule -Force
        Write-Host ("[OK] Installed rule: {0}" -f $destRule)
    }
}

# Step 3: Install Global Skills & Google Ads Suite
Write-Host "`n--- Step 3: Install 02_GLOBAL_SKILLS & gads-suite -> $targetSkillsDir ---"
if (-not $isDryRun -and -not (Test-Path -LiteralPath $targetSkillsDir)) {
    [void](New-Item -ItemType Directory -Path $targetSkillsDir -Force)
}

foreach ($skillName in $globalSkillNames) {
    $srcSkill = Join-Path $skillsSourceDir $skillName
    $dstSkill = Join-Path $targetSkillsDir $skillName

    if (-not (Test-Path -LiteralPath $srcSkill)) {
        Write-Error ("Required Global Skill missing in package: {0}" -f $srcSkill)
        exit 1
    }

    if ($isDryRun) {
        Write-Host ("[DRY-RUN] Would install skill directory: {0} -> {1}" -f $srcSkill, $dstSkill)
    } else {
        if (Test-Path -LiteralPath $dstSkill) {
            Remove-Item -LiteralPath $dstSkill -Recurse -Force
        }
        Copy-DirectoryContent -SourceDir $srcSkill -DestinationDir $dstSkill
        Write-Host ("[OK] Installed skill: {0}" -f $dstSkill)
    }
}

foreach ($gadsName in $gadsSkillNames) {
    $srcGads = Join-Path $gadsSuiteSourceDir $gadsName
    $dstGads = Join-Path $targetSkillsDir $gadsName

    if (-not (Test-Path -LiteralPath $srcGads)) {
        Write-Error ("Required Google Ads Skill missing in package: {0}" -f $srcGads)
        exit 1
    }

    if ($isDryRun) {
        Write-Host ("[DRY-RUN] Would install gads skill: {0} -> {1}" -f $srcGads, $dstGads)
    } else {
        if (Test-Path -LiteralPath $dstGads) {
            Remove-Item -LiteralPath $dstGads -Recurse -Force
        }
        Copy-DirectoryContent -SourceDir $srcGads -DestinationDir $dstGads
        Write-Host ("[OK] Installed gads skill: {0}" -f $dstGads)
    }
}

$dstGadsSuiteSupport = Join-Path $targetSkillsDir 'gads-suite'
if ($isDryRun) {
    Write-Host ("[DRY-RUN] Would install gads-suite tools & templates: {0} -> {1}" -f $gadsSuiteSourceDir, $dstGadsSuiteSupport)
} else {
    if (Test-Path -LiteralPath $dstGadsSuiteSupport) {
        Remove-Item -LiteralPath $dstGadsSuiteSupport -Recurse -Force
    }
    Copy-DirectoryContent -SourceDir $gadsSuiteSourceDir -DestinationDir $dstGadsSuiteSupport
    Write-Host ("[OK] Installed gads-suite (tools/gadskit.py + products/_template): {0}" -f $dstGadsSuiteSupport)
}

foreach ($pioneerName in $gadsPioneerSkillNames) {
    $srcPioneer = Join-Path $gadsPioneerSourceDir $pioneerName
    $dstPioneer = Join-Path $targetSkillsDir $pioneerName

    if (-not (Test-Path -LiteralPath $srcPioneer)) {
        Write-Error ("Required Google Ads Pioneer Skill missing in package: {0}" -f $srcPioneer)
        exit 1
    }

    if ($isDryRun) {
        Write-Host ("[DRY-RUN] Would install gads pioneer skill: {0} -> {1}" -f $srcPioneer, $dstPioneer)
    } else {
        if (Test-Path -LiteralPath $dstPioneer) {
            Remove-Item -LiteralPath $dstPioneer -Recurse -Force
        }
        Copy-DirectoryContent -SourceDir $srcPioneer -DestinationDir $dstPioneer
        Write-Host ("[OK] Installed gads pioneer skill: {0}" -f $dstPioneer)
    }
}

$dstGadsPioneerSupport = Join-Path $targetSkillsDir 'gads-pioneer-playbook'
if ($isDryRun) {
    Write-Host ("[DRY-RUN] Would install gads-pioneer-playbook index & bundle: {0} -> {1}" -f $gadsPioneerSourceDir, $dstGadsPioneerSupport)
} else {
    if (Test-Path -LiteralPath $dstGadsPioneerSupport) {
        Remove-Item -LiteralPath $dstGadsPioneerSupport -Recurse -Force
    }
    Copy-DirectoryContent -SourceDir $gadsPioneerSourceDir -DestinationDir $dstGadsPioneerSupport
    Write-Host ("[OK] Installed gads-pioneer-playbook bundle: {0}" -f $dstGadsPioneerSupport)
}

if ($IncludeBaoCaoCamp2h) {
    $srcBaoCao = Join-Path (Join-Path (Join-Path $systemRoot '06_PROJECT_SPECIFIC') 'adamshistory-us') 'bao-cao-camp-2h'
    $dstBaoCao = Join-Path $targetSkillsDir 'bao-cao-camp-2h'
    if (Test-Path -LiteralPath $srcBaoCao) {
        if ($isDryRun) {
            Write-Host ("[DRY-RUN] Would install optional skill bao-cao-camp-2h: {0} -> {1}" -f $srcBaoCao, $dstBaoCao)
        } else {
            if (Test-Path -LiteralPath $dstBaoCao) {
                Remove-Item -LiteralPath $dstBaoCao -Recurse -Force
            }
            Copy-DirectoryContent -SourceDir $srcBaoCao -DestinationDir $dstBaoCao
            Write-Host ("[OK] Installed optional skill: {0}" -f $dstBaoCao)
        }
    }
}

# Step 4: GEMINI.md protection guard & template install
Write-Host "`n--- Step 4: GEMINI.md Guard ---"
if (-not $IncludeGeminiMd) {
    Write-Host "[SKIP] GEMINI.md preserved untouched (pass -IncludeGeminiMd to install templates\GEMINI.md)."
} else {
    $candidateSource = $GeminiMdSource
    if ([string]::IsNullOrWhiteSpace($candidateSource)) {
        $pkgTemplate2 = Join-Path (Join-Path $systemRoot 'templates') 'GEMINI.md'
        $pkgTemplate1 = Join-Path $rulesSourceDir 'GEMINI.md'
        if (Test-Path -LiteralPath $pkgTemplate2) {
            $candidateSource = $pkgTemplate2
        } elseif (Test-Path -LiteralPath $pkgTemplate1) {
            $candidateSource = $pkgTemplate1
        }
    }

    if ([string]::IsNullOrWhiteSpace($candidateSource) -or -not (Test-Path -LiteralPath $candidateSource)) {
        Write-Host "[WARN] -IncludeGeminiMd was passed, but no GEMINI.md template exists in package and no valid -GeminiMdSource was supplied. Existing GEMINI.md preserved."
    } else {
        $sizeBytes = (Get-Item -LiteralPath $candidateSource).Length
        if ($sizeBytes -ge 24000) {
            Write-Error ("Refusing to install GEMINI.md because size ({0} bytes) exceeds 24,000 bytes budget." -f $sizeBytes)
            exit 1
        }
        $dstGeminiRoot = Join-Path $GeminiRoot 'GEMINI.md'
        $dstGeminiConfig = Join-Path $TargetRoot 'GEMINI.md'
        if ($isDryRun) {
            Write-Host ("[DRY-RUN] Would update GEMINI.md ({0} bytes): {1} -> {2} & {3}" -f $sizeBytes, $candidateSource, $dstGeminiRoot, $dstGeminiConfig)
        } else {
            Copy-Item -LiteralPath $candidateSource -Destination $dstGeminiRoot -Force
            Copy-Item -LiteralPath $candidateSource -Destination $dstGeminiConfig -Force
            Write-Host ("[OK] Updated GEMINI.md ({0} bytes) at {1} and {2}" -f $sizeBytes, $dstGeminiRoot, $dstGeminiConfig)
        }
    }
}

if ($isDryRun) {
    Write-Host "`n[DRY-RUN COMPLETE] No files were modified. Run with -Apply (or -DryRun:`$false) to apply changes."
} else {
    Write-Host "`n[INSTALL COMPLETE] Global Rules, Global Skills, and Google Ads Suite installed safely after backup."
}
exit 0
