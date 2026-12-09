<#
.SYNOPSIS
    Verify structure, MANIFEST.json, SKILL.md frontmatter, Python syntax, PowerShell 5.1 syntax, and secrets.
.DESCRIPTION
    Windows PowerShell 5.1 compatible verification suite for GLOBAL_AI_KNOWLEDGE_SYSTEM.
    Checks:
      1. Required directories and core files exist
      2. MANIFEST.json is valid JSON and all declared files exist
      3. All SKILL.md files contain valid YAML frontmatter with name: and description:
      4. do_bo_test.py compiles cleanly with Python py_compile (compiled into TEMP)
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
    Write-Host "  1. Directory structure and required files check"
    Write-Host "  2. MANIFEST.json JSON parse & declared file path existence check"
    Write-Host "  3. SKILL.md YAML frontmatter (name:, description:) check"
    Write-Host "  4. Python py_compile check on 02_GLOBAL_SKILLS\kiem-thu-toan-dien\scripts\do_bo_test.py"
    Write-Host "  5. PowerShell 5.1 AST parse check on all *.ps1 files"
    Write-Host "  6. Secret scan via secret-scan.ps1"
    exit 0
}

$failures = @()

# 1. Directory & core file structure check
Write-Host "`n[1/6] Checking directory structure and required files..."
$requiredPaths = @(
    (Join-Path $resolvedRepo '.gitignore'),
    (Join-Path $resolvedRepo 'README.md'),
    (Join-Path $resolvedRepo 'MANIFEST.json'),
    (Join-Path $resolvedSystem 'README.md'),
    (Join-Path $resolvedSystem 'SOURCE_INVENTORY.md'),
    (Join-Path $resolvedSystem '01_GLOBAL_RULES'),
    (Join-Path $resolvedSystem '02_GLOBAL_SKILLS'),
    (Join-Path $resolvedSystem '03_WORKFLOWS_SOP'),
    (Join-Path $resolvedSystem '04_KNOWLEDGE_BASE'),
    (Join-Path $resolvedSystem '05_USER_PREFERENCES'),
    (Join-Path $resolvedSystem '06_PROJECT_SPECIFIC'),
    (Join-Path $resolvedSystem 'scripts')
)

foreach ($reqPath in $requiredPaths) {
    if (-not (Test-Path -LiteralPath $reqPath)) {
        $failures += ("Missing required path: {0}" -f $reqPath)
        Write-Host ("  [FAIL] Missing: {0}" -f $reqPath)
    } else {
        Write-Host ("  [OK]   Exists : {0}" -f $reqPath)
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

# 3. SKILL.md frontmatter check
Write-Host "`n[3/6] Checking SKILL.md YAML frontmatter (name:, description:)..."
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

# 4. py_compile check for do_bo_test.py
Write-Host "`n[4/6] Checking Python syntax (py_compile) for do_bo_test.py..."
$doBoTestPath = Join-Path (Join-Path (Join-Path (Join-Path $resolvedSystem '02_GLOBAL_SKILLS') 'kiem-thu-toan-dien') 'scripts') 'do_bo_test.py'
if (-not (Test-Path -LiteralPath $doBoTestPath)) {
    $failures += ("Missing do_bo_test.py: {0}" -f $doBoTestPath)
    Write-Host ("  [FAIL] Missing: {0}" -f $doBoTestPath)
} else {
    $pyCmd = Get-Command python -ErrorAction SilentlyContinue
    if ($null -eq $pyCmd) {
        $pyCmd = Get-Command py -ErrorAction SilentlyContinue
    }
    if ($null -eq $pyCmd) {
        $failures += 'Python interpreter not found in PATH for py_compile check'
        Write-Host "  [FAIL] Python interpreter not found."
    } else {
        $tempPyc = Join-Path $env:TEMP ("do_bo_test_verify_" + $PID + ".pyc")
        try {
            $pyCode = "import py_compile; py_compile.compile(r'" + $doBoTestPath.Replace("'", "\'") + "', cfile=r'" + $tempPyc.Replace("'", "\'") + "', doraise=True)"
            & $pyCmd.Source -B -c $pyCode
            if ($LASTEXITCODE -ne 0) {
                $failures += ("py_compile failed for {0}" -f $doBoTestPath)
                Write-Host ("  [FAIL] py_compile exit code: {0}" -f $LASTEXITCODE)
            } else {
                Write-Host ("  [OK]   py_compile passed: {0}" -f $doBoTestPath)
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
