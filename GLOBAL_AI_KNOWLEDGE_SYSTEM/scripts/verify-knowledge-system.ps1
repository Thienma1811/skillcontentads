<#
.SYNOPSIS
    Verify structure, MANIFEST.json, always_on rules, SKILL.md frontmatter, Python syntax, PowerShell 5.1 syntax, GEMINI.md template size, and secrets.
.DESCRIPTION
    Windows PowerShell 5.1 compatible verification suite for GLOBAL_AI_KNOWLEDGE_SYSTEM.
    Checks:
      1. Required directories and core files exist (including templates\GEMINI.md and gads-suite)
      2. MANIFEST.json is valid JSON and all declared files exist
      3. All 01_GLOBAL_RULES\*.md have trigger: always_on and all SKILL.md files have name: and description:
      4. Python py_compile check on do_bo_test.py and gads-suite\tools\gadskit.py
      5. All .ps1 files parse cleanly via [System.Management.Automation.Language.Parser]::ParseFile
      6. secret-scan.ps1 returns exit code 0
.EXAMPLE
    .\verify-knowledge-system.ps1
.EXAMPLE
    .\verify-knowledge-system.ps1 -DryRun
#>
[CmdletBinding()]
param(
    [Parameter()]
    [string]$RepoRoot,

    [Parameter()]
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$scriptDir = $PSScriptRoot
$systemRoot = Split-Path -Parent $scriptDir
if ([string]::IsNullOrWhiteSpace($RepoRoot)) {
    $RepoRoot = Split-Path -Parent $systemRoot
}

$resolvedRepo = (Resolve-Path -LiteralPath $RepoRoot).Path
$resolvedSystem = Join-Path $resolvedRepo 'GLOBAL_AI_KNOWLEDGE_SYSTEM'

Write-Host "=== Knowledge System Verification ==="
Write-Host ("RepoRoot   : {0}" -f $resolvedRepo)
Write-Host ("SystemRoot : {0}" -f $resolvedSystem)
Write-Host ("Mode       : {0}" -f $(if ($DryRun) { 'DRY-RUN' } else { 'FULL VERIFICATION' }))

if ($DryRun) {
    Write-Host "[DRY-RUN] Would run the following checks:"
    Write-Host "  1. Directory structure, gads-suite, and templates\GEMINI.md (< 24,000 bytes) check"
    Write-Host "  2. MANIFEST.json JSON parse & declared file path existence check"
    Write-Host "  3. 01_GLOBAL_RULES (trigger: always_on) and SKILL.md (name:, description:) frontmatter check"
    Write-Host "  4. Python py_compile check on do_bo_test.py and gads-suite\tools\gadskit.py"
    Write-Host "  5. PowerShell 5.1 AST parse check on all *.ps1 files"
    Write-Host "  6. Secret scan via secret-scan.ps1"
    exit 0
}

$failures = @()

# 1. Directory & core file structure check
Write-Host "`n[1/6] Checking directory structure, gads-suite, and templates\GEMINI.md..."
$templateGeminiPath = Join-Path (Join-Path $resolvedSystem 'templates') 'GEMINI.md'
$gadsSuitePath = Join-Path (Join-Path $resolvedSystem '02_GLOBAL_SKILLS') 'gads-suite'
$gadsPioneerPath = Join-Path (Join-Path $resolvedSystem '02_GLOBAL_SKILLS') 'gads-pioneer-playbook'
$requiredPaths = @(
    (Join-Path $resolvedRepo '.gitignore'),
    (Join-Path $resolvedRepo 'README.md'),
    (Join-Path $resolvedRepo 'MANIFEST.json'),
    (Join-Path $resolvedSystem 'README.md'),
    (Join-Path $resolvedSystem 'SOURCE_INVENTORY.md'),
    (Join-Path $resolvedSystem '01_GLOBAL_RULES'),
    (Join-Path $resolvedSystem '02_GLOBAL_SKILLS'),
    $gadsSuitePath,
    (Join-Path $gadsSuitePath 'tools\gadskit.py'),
    (Join-Path $gadsSuitePath 'products\_template\product.json'),
    $gadsPioneerPath,
    (Join-Path $gadsPioneerPath 'README.md'),
    (Join-Path $gadsPioneerPath 'gads-competitor-trademark-intel\SKILL.md'),
    (Join-Path $gadsPioneerPath 'gads-multi-account-waterfall-scale\SKILL.md'),
    (Join-Path $gadsPioneerPath 'gads-shopping-pmax-expansion\SKILL.md'),
    (Join-Path $gadsPioneerPath 'gads-forensic-realtime-pnl-bot\SKILL.md'),
    (Join-Path $resolvedSystem '03_WORKFLOWS_SOP'),
    (Join-Path $resolvedSystem '03_WORKFLOWS_SOP\continuous-pioneer-skill-sync.md'),
    (Join-Path $resolvedSystem '04_KNOWLEDGE_BASE'),
    (Join-Path $resolvedSystem '04_KNOWLEDGE_BASE\pioneer-field-log-1000-orders.md'),
    (Join-Path $resolvedSystem '05_USER_PREFERENCES'),
    (Join-Path $resolvedSystem '06_PROJECT_SPECIFIC'),
    $templateGeminiPath,
    (Join-Path $resolvedSystem 'scripts'),
    (Join-Path $resolvedSystem 'scripts\sync-pioneer-skills.ps1')
)

foreach ($reqPath in $requiredPaths) {
    if (-not (Test-Path -LiteralPath $reqPath)) {
        $failures += ("Missing required path: {0}" -f $reqPath)
        Write-Host ("  [FAIL] Missing: {0}" -f $reqPath)
    } else {
        Write-Host ("  [OK]   Exists : {0}" -f $reqPath)
    }
}

if (Test-Path -LiteralPath $templateGeminiPath) {
    $tplSize = (Get-Item -LiteralPath $templateGeminiPath).Length
    if ($tplSize -ge 24000) {
        $failures += ("templates\GEMINI.md size ({0} bytes) exceeds 24,000 bytes limit" -f $tplSize)
        Write-Host ("  [FAIL] templates\GEMINI.md too large: {0} bytes" -f $tplSize)
    } else {
        Write-Host ("  [OK]   templates\GEMINI.md size: {0} bytes (< 24,000)" -f $tplSize)
    }
}

# 2. MANIFEST.json validation
Write-Host "`n[2/6] Validating MANIFEST.json..."
$manifestPath = Join-Path $resolvedRepo 'MANIFEST.json'
if (Test-Path -LiteralPath $manifestPath) {
    try {
        $manifestRaw = [System.IO.File]::ReadAllText($manifestPath, [System.Text.Encoding]::UTF8)
        $manifest = $manifestRaw | ConvertFrom-Json

        $requiredProps = @('name', 'version', 'created_at', 'subsystems', 'scripts', 'scope_separation')
        foreach ($propName in $requiredProps) {
            if ($null -eq $manifest.$propName) {
                $failures += ("MANIFEST.json missing required property: {0}" -f $propName)
                Write-Host ("  [FAIL] Missing property: {0}" -f $propName)
            }
        }

        if ($null -ne $manifest.subsystems) {
            foreach ($sub in $manifest.subsystems) {
                if ($null -ne $sub.files) {
                    foreach ($relFile in $sub.files) {
                        $absFile = Join-Path $resolvedRepo ($relFile -replace '/', '\')
                        if (-not (Test-Path -LiteralPath $absFile)) {
                            $failures += ("MANIFEST.json subsystem file not found: {0}" -f $relFile)
                            Write-Host ("  [FAIL] Missing declared file: {0}" -f $relFile)
                        }
                    }
                }
            }
        }

        if ($null -ne $manifest.scripts) {
            foreach ($scr in $manifest.scripts) {
                if ($null -ne $scr.path) {
                    $absScript = Join-Path $resolvedRepo ($scr.path -replace '/', '\')
                    if (-not (Test-Path -LiteralPath $absScript)) {
                        $failures += ("MANIFEST.json script not found: {0}" -f $scr.path)
                        Write-Host ("  [FAIL] Missing declared script: {0}" -f $scr.path)
                    }
                }
            }
        }

        Write-Host ("  [OK]   MANIFEST.json parsed (version {0}, date {1})" -f $manifest.version, $manifest.created_at)
    } catch {
        $failures += ("MANIFEST.json parse error: {0}" -f $_.Exception.Message)
        Write-Host ("  [FAIL] JSON parse error: {0}" -f $_.Exception.Message)
    }
}

# 3. 01_GLOBAL_RULES & SKILL.md frontmatter check
Write-Host "`n[3/6] Checking 01_GLOBAL_RULES (always_on) and SKILL.md (name:, description:) frontmatter..."
$ruleFiles = @(Get-ChildItem -LiteralPath (Join-Path $resolvedSystem '01_GLOBAL_RULES') -Filter '*.md' -File | Where-Object { $_.Name -ne 'README.md' })
foreach ($rf in $ruleFiles) {
    $rContent = [System.IO.File]::ReadAllText($rf.FullName, [System.Text.Encoding]::UTF8)
    $rMatch = [regex]::Match($rContent, '(?s)\A---\r?\n(.*?)\r?\n---')
    if (-not $rMatch.Success) {
        $failures += ("Global Rule missing YAML frontmatter: {0}" -f $rf.FullName)
        Write-Host ("  [FAIL] Rule no frontmatter: {0}" -f $rf.Name)
        continue
    }
    $rBody = $rMatch.Groups[1].Value
    $hasTrigger = $rBody -match '(?m)^trigger:\s*always_on\s*$'
    $hasRDesc = $rBody -match '(?m)^description:\s*\S+'
    if (-not $hasTrigger -or -not $hasRDesc) {
        $failures += ("Global Rule missing trigger: always_on or description: {0}" -f $rf.FullName)
        Write-Host ("  [FAIL] Rule incomplete frontmatter: {0}" -f $rf.Name)
    } else {
        Write-Host ("  [OK]   Rule always_on: {0}" -f $rf.Name)
    }
}

$skillFiles = @(Get-ChildItem -LiteralPath $resolvedSystem -Filter 'SKILL.md' -Recurse -File)
if ($skillFiles.Count -eq 0) {
    $failures += 'No SKILL.md files found under GLOBAL_AI_KNOWLEDGE_SYSTEM'
    Write-Host "  [FAIL] No SKILL.md files found."
} else {
    foreach ($sf in $skillFiles) {
        $content = [System.IO.File]::ReadAllText($sf.FullName, [System.Text.Encoding]::UTF8)
        $fmMatch = [regex]::Match($content, '(?s)\A---\r?\n(.*?)\r?\n---')
        if (-not $fmMatch.Success) {
            $failures += ("SKILL.md missing YAML frontmatter: {0}" -f $sf.FullName)
            Write-Host ("  [FAIL] No frontmatter: {0}" -f $sf.FullName)
            continue
        }
        $fmBody = $fmMatch.Groups[1].Value
        $hasName = $fmBody -match '(?m)^name:\s*\S+'
        $hasDesc = $fmBody -match '(?m)^description:\s*\S+'
        if (-not $hasName -or -not $hasDesc) {
            $failures += ("SKILL.md frontmatter missing name or description: {0}" -f $sf.FullName)
            Write-Host ("  [FAIL] Incomplete frontmatter: {0}" -f $sf.FullName)
        } else {
            Write-Host ("  [OK]   Valid frontmatter: {0}" -f $sf.FullName)
        }
    }
}

# 4. py_compile check for do_bo_test.py and gadskit.py
Write-Host "`n[4/6] Checking Python syntax (py_compile) for Python tools..."
$pythonTargets = @(
    (Join-Path (Join-Path (Join-Path (Join-Path $resolvedSystem '02_GLOBAL_SKILLS') 'kiem-thu-toan-dien') 'scripts') 'do_bo_test.py'),
    (Join-Path (Join-Path $gadsSuitePath 'tools') 'gadskit.py')
)

$pyCmd = Get-Command python -ErrorAction SilentlyContinue
if ($null -eq $pyCmd) {
    $pyCmd = Get-Command py -ErrorAction SilentlyContinue
}
if ($null -eq $pyCmd) {
    $failures += 'Python interpreter not found in PATH for py_compile check'
    Write-Host "  [FAIL] Python interpreter not found."
} else {
    foreach ($pyPath in $pythonTargets) {
        if (-not (Test-Path -LiteralPath $pyPath)) {
            $failures += ("Missing Python file: {0}" -f $pyPath)
            Write-Host ("  [FAIL] Missing: {0}" -f $pyPath)
            continue
        }
        $tempPyc = Join-Path $env:TEMP ("verify_py_" + $PID + "_" + ([IO.Path]::GetFileNameWithoutExtension($pyPath)) + ".pyc")
        try {
            $pyCode = "import py_compile; py_compile.compile(r'" + $pyPath.Replace("'", "\'") + "', cfile=r'" + $tempPyc.Replace("'", "\'") + "', doraise=True)"
            & $pyCmd.Source -B -c $pyCode
            if ($LASTEXITCODE -ne 0) {
                $failures += ("py_compile failed for {0}" -f $pyPath)
                Write-Host ("  [FAIL] py_compile exit code {0}: {1}" -f $LASTEXITCODE, $pyPath)
            } else {
                Write-Host ("  [OK]   py_compile passed: {0}" -f $pyPath)
            }
        } finally {
            if (Test-Path -LiteralPath $tempPyc) {
                Remove-Item -LiteralPath $tempPyc -Force -ErrorAction SilentlyContinue
            }
        }
    }
}

# 5. PowerShell 5.1 syntax parse check
Write-Host "`n[5/6] Checking PowerShell 5.1 syntax on all .ps1 scripts..."
$psFiles = @(Get-ChildItem -LiteralPath $resolvedRepo -Filter '*.ps1' -Recurse -File | Where-Object { $_.FullName -notmatch '[\\/]\.git([\\/]|$)' })
foreach ($psFile in $psFiles) {
    $tokens = $null
    $parseErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($psFile.FullName, [ref]$tokens, [ref]$parseErrors)
    if ($null -ne $parseErrors -and $parseErrors.Count -gt 0) {
        foreach ($err in $parseErrors) {
            $failures += ("PS1 parse error in {0} (Line {1}): {2}" -f $psFile.Name, $err.Extent.StartLineNumber, $err.Message)
            Write-Host ("  [FAIL] {0} Line {1}: {2}" -f $psFile.Name, $err.Extent.StartLineNumber, $err.Message)
        }
    } else {
        Write-Host ("  [OK]   Parsed cleanly: {0}" -f $psFile.FullName)
    }
}

# 6. Secret scan
Write-Host "`n[6/6] Running secret-scan.ps1..."
$secretScanScript = Join-Path $scriptDir 'secret-scan.ps1'
if (-not (Test-Path -LiteralPath $secretScanScript)) {
    $failures += ("Missing secret-scan.ps1: {0}" -f $secretScanScript)
    Write-Host ("  [FAIL] Missing: {0}" -f $secretScanScript)
} else {
    & $secretScanScript -RootPath $resolvedRepo
    if ($LASTEXITCODE -ne 0) {
        $failures += ("secret-scan.ps1 failed with exit code {0}" -f $LASTEXITCODE)
    }
}

Write-Host "`n=== Verification Summary ==="
if ($failures.Count -gt 0) {
    Write-Host ("[FAILED] {0} check(s) failed:" -f $failures.Count)
    foreach ($fail in $failures) {
        Write-Host ("  - {0}" -f $fail)
    }
    exit 1
}

Write-Host "[PASSED] All 6 verification gates succeeded 100%."
exit 0
