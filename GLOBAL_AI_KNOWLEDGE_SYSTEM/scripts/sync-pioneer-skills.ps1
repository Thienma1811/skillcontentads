<#
.SYNOPSIS
    Validate, sync Google Ads Pioneer Playbook skills to Global Skills, and optionally commit/push to GitHub.
.DESCRIPTION
    Windows PowerShell 5.1 compatible continuous sync tool for gads-pioneer-playbook.
    - Runs secret-scan.ps1 and validates YAML frontmatter (name:, description:) on all pioneer SKILL.md files.
    - Defaults to safe -DryRun mode unless -Apply or -DryRun:$false is explicitly passed.
    - Syncs only pioneer skill folders containing SKILL.md into ~\.gemini\config\skills\<skill-name>\
      (never deleting or touching other user skills) and optionally into -WorkspaceSkillsDir.
    - With -CommitAndPush and -Apply, runs verify-knowledge-system.ps1, commits GLOBAL_AI_KNOWLEDGE_SYSTEM,
      MANIFEST.json, and README.md, and pushes cleanly to origin HEAD without --force.
.EXAMPLE
    .\sync-pioneer-skills.ps1
.EXAMPLE
    .\sync-pioneer-skills.ps1 -Apply -CommitAndPush -Message "chore(pioneer): add new field insight"
#>
[CmdletBinding()]
param(
    [Parameter()][string]$GeminiRoot = (Join-Path $env:USERPROFILE '.gemini'),
    [Parameter()][string]$WorkspaceSkillsDir,
    [Parameter()][switch]$Apply,
    [Parameter()][switch]$DryRun = $true,
    [Parameter()][switch]$CommitAndPush,
    [Parameter()][string]$Message = 'chore(pioneer): update Google Ads pioneer playbook skills & field log'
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
    foreach ($child in @(Get-ChildItem -LiteralPath $SourceDir -Force)) {
        Copy-Item -LiteralPath $child.FullName -Destination $DestinationDir -Recurse -Force
    }
}

function Sync-SkillDirectory {
    param(
        [Parameter(Mandatory = $true)][string]$SourceDir,
        [Parameter(Mandatory = $true)][string]$TargetParentDir,
        [Parameter(Mandatory = $true)][string]$SkillName,
        [Parameter(Mandatory = $true)][bool]$IsDryRunMode
    )
    $destSkillDir = Join-Path $TargetParentDir $SkillName
    if ($IsDryRunMode) {
        Write-Host ("[DRY-RUN] Would sync '{0}': {1} -> {2}" -f $SkillName, $SourceDir, $destSkillDir)
        return
    }
    if (-not (Test-Path -LiteralPath $TargetParentDir)) {
        [void](New-Item -ItemType Directory -Path $TargetParentDir -Force)
    }
    if (Test-Path -LiteralPath $destSkillDir) {
        Remove-Item -LiteralPath $destSkillDir -Recurse -Force
    }
    Copy-DirectoryContent -SourceDir $SourceDir -DestinationDir $destSkillDir
    Write-Host ("[OK] Synced pioneer skill '{0}' -> {1}" -f $SkillName, $destSkillDir)
}

if ($PSBoundParameters.ContainsKey('DryRun')) {
    $isDryRun = [bool]$DryRun
} elseif ($Apply) {
    $isDryRun = $false
} else {
    $isDryRun = $true
}

$scriptDir = $PSScriptRoot
$systemRoot = Split-Path -Parent $scriptDir
$repoRoot = Split-Path -Parent $systemRoot
$playbookDir = Join-Path (Join-Path $systemRoot '02_GLOBAL_SKILLS') 'gads-pioneer-playbook'
$secretScanScript = Join-Path $scriptDir 'secret-scan.ps1'
$verifyScript = Join-Path $scriptDir 'verify-knowledge-system.ps1'
$globalSkillsDir = Join-Path (Join-Path $GeminiRoot 'config') 'skills'

if (-not (Test-Path -LiteralPath $playbookDir)) {
    Write-Error ("Pioneer playbook directory not found: {0}" -f $playbookDir)
    exit 1
}
if (-not (Test-Path -LiteralPath $secretScanScript)) {
    Write-Error ("Secret scan script not found: {0}" -f $secretScanScript)
    exit 1
}

$modeLabel = 'DRY-RUN (safe default, no files modified)'
if (-not $isDryRun) { $modeLabel = 'APPLY (live sync)' }

Write-Host "=== Google Ads Pioneer Playbook Sync ==="
Write-Host ("RepoRoot        : {0}" -f $repoRoot)
Write-Host ("PlaybookSource  : {0}" -f $playbookDir)
Write-Host ("GlobalSkillsDir : {0}" -f $globalSkillsDir)
if (-not [string]::IsNullOrWhiteSpace($WorkspaceSkillsDir)) {
    Write-Host ("WorkspaceSkills : {0}" -f $WorkspaceSkillsDir)
}
Write-Host ("Mode            : {0}" -f $modeLabel)

# Step 1: Security scan & YAML frontmatter validation
Write-Host "`n--- Step 1: Security Scan & SKILL.md Frontmatter Gate ---"
& $secretScanScript -RootPath $repoRoot
if ($LASTEXITCODE -ne 0) {
    Write-Error ("Secret scan failed with exit code {0}. Sync aborted." -f $LASTEXITCODE)
    exit 1
}

$pioneerSkillDirs = @(Get-ChildItem -LiteralPath $playbookDir -Directory | Where-Object {
    Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md')
} | Sort-Object Name)

if ($pioneerSkillDirs.Count -eq 0) {
    if (-not $isDryRun) {
        Write-Error ("No pioneer skill subdirectories with SKILL.md found under: {0}" -f $playbookDir)
        exit 1
    }
    Write-Host ("[WARN] No pioneer skill subdirectories with SKILL.md found yet under: {0}" -f $playbookDir)
}

foreach ($skillDir in $pioneerSkillDirs) {
    $skillMdPath = Join-Path $skillDir.FullName 'SKILL.md'
    $content = [System.IO.File]::ReadAllText($skillMdPath, [System.Text.Encoding]::UTF8)
    $fmMatch = [regex]::Match($content, '(?s)\A---\r?\n(.*?)\r?\n---')
    if (-not $fmMatch.Success) {
        Write-Error ("SKILL.md missing YAML frontmatter: {0}" -f $skillMdPath)
        exit 1
    }
    $fmBody = $fmMatch.Groups[1].Value
    if (($fmBody -notmatch '(?m)^name:\s*\S+') -or ($fmBody -notmatch '(?m)^description:\s*\S+')) {
        Write-Error ("SKILL.md frontmatter missing 'name:' or 'description:': {0}" -f $skillMdPath)
        exit 1
    }
    Write-Host ("[OK] Valid frontmatter: {0}" -f $skillDir.Name)
}

# Step 2: Sync Pioneer Skills cleanly (without touching unrelated skills)
Write-Host "`n--- Step 2: Sync Pioneer Skills -> Global & Optional Workspace ---"
foreach ($skillDir in $pioneerSkillDirs) {
    Sync-SkillDirectory -SourceDir $skillDir.FullName -TargetParentDir $globalSkillsDir -SkillName $skillDir.Name -IsDryRunMode $isDryRun
    if (-not [string]::IsNullOrWhiteSpace($WorkspaceSkillsDir)) {
        Sync-SkillDirectory -SourceDir $skillDir.FullName -TargetParentDir $WorkspaceSkillsDir -SkillName $skillDir.Name -IsDryRunMode $isDryRun
    }
}

# Step 3: Optional Verification + Git Commit & Push
if ($CommitAndPush) {
    Write-Host "`n--- Step 3: Verify Knowledge System, Git Commit & Push ---"
    if (-not (Test-Path -LiteralPath $verifyScript)) {
        Write-Error ("Required verification script not found: {0}" -f $verifyScript)
        exit 1
    }
    & $verifyScript -RepoRoot $repoRoot
    if ($LASTEXITCODE -ne 0) { Write-Error ("verify-knowledge-system.ps1 failed ({0})." -f $LASTEXITCODE); exit 1 }

    $gitStatus = @(git -C $repoRoot status --porcelain)
    if ($LASTEXITCODE -ne 0) { Write-Error ("git status failed ({0})." -f $LASTEXITCODE); exit 1 }

    if ($gitStatus.Count -eq 0) {
        Write-Host "[INFO] Git working tree is clean. Nothing to commit or push."
    } elseif ($isDryRun) {
        Write-Host ("[DRY-RUN] Detected {0} changed path(s). Would stage GLOBAL_AI_KNOWLEDGE_SYSTEM, MANIFEST.json, README.md, commit '{1}', and push to origin HEAD." -f $gitStatus.Count, $Message)
    } else {
        $stageTargets = @()
        foreach ($relTarget in @('GLOBAL_AI_KNOWLEDGE_SYSTEM', 'MANIFEST.json', 'README.md')) {
            if (Test-Path -LiteralPath (Join-Path $repoRoot $relTarget)) { $stageTargets += $relTarget }
        }
        if ($stageTargets.Count -eq 0) { Write-Error "No expected repository targets found to stage."; exit 1 }

        & git -C $repoRoot add -- $stageTargets
        if ($LASTEXITCODE -ne 0) { Write-Error ("git add failed ({0})." -f $LASTEXITCODE); exit 1 }

        $stagedFiles = @(git -C $repoRoot diff --cached --name-only)
        if ($LASTEXITCODE -ne 0) { Write-Error ("git diff --cached failed ({0})." -f $LASTEXITCODE); exit 1 }

        if ($stagedFiles.Count -eq 0) {
            Write-Host "[INFO] No staged changes under GLOBAL_AI_KNOWLEDGE_SYSTEM, MANIFEST.json, or README.md."
        } else {
            & git -C $repoRoot commit -m $Message
            if ($LASTEXITCODE -ne 0) { Write-Error ("git commit failed ({0})." -f $LASTEXITCODE); exit 1 }

            & git -C $repoRoot push origin HEAD
            if ($LASTEXITCODE -ne 0) { Write-Error ("git push origin HEAD failed ({0})." -f $LASTEXITCODE); exit 1 }
            Write-Host "[OK] Committed and pushed pioneer updates cleanly to origin HEAD."
        }
    }
}

if ($isDryRun) {
    Write-Host "`n[DRY-RUN COMPLETE] No files were modified. Run with -Apply (or -DryRun:`$false) to sync skills."
} else {
    Write-Host "`n[SYNC COMPLETE] Pioneer playbook skills synced safely."
}
exit 0
