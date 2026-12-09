<#
.SYNOPSIS
    Scan the repository for leaked API keys, tokens, private keys, auth query parameters, and real Google Sheet IDs.
.DESCRIPTION
    Windows PowerShell 5.1 compatible secret scanner.
    Returns exit code 1 if any violation is detected, or 0 if 100% clean.
    Supports -DryRun to preview scan scope and rule definitions without executing content matching.
.EXAMPLE
    .\secret-scan.ps1
.EXAMPLE
    .\secret-scan.ps1 -RootPath "D:\path\to\repo"
.EXAMPLE
    .\secret-scan.ps1 -DryRun
#>
[CmdletBinding()]
param(
    [Parameter()]
    [string]$RootPath,

    [Parameter()]
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($RootPath)) {
    $systemRoot = Split-Path -Parent $PSScriptRoot
    $RootPath = Split-Path -Parent $systemRoot
}

if (-not (Test-Path -LiteralPath $RootPath)) {
    Write-Error ("RootPath does not exist: {0}" -f $RootPath)
    exit 1
}

$resolvedRoot = (Resolve-Path -LiteralPath $RootPath).Path

# Patterns are assembled dynamically where needed so this scanner never triggers on itself.
$rules = @(
    [PSCustomObject]@{ Name = 'Google_API_Key';        Pattern = ('AIza' + '[0-9A-Za-z\-_]{35}') },
    [PSCustomObject]@{ Name = 'SK_API_Key';            Pattern = ('\bsk-' + '(?:proj-|ant-api\d+-|live_|test_)?[A-Za-z0-9\-_]{20,}\b') },
    [PSCustomObject]@{ Name = 'GitHub_Token';          Pattern = ('\bgh[pousr]_' + '[A-Za-z0-9]{20,}\b') },
    [PSCustomObject]@{ Name = 'Slack_Bot_Token';       Pattern = ('\bxox[baprs]-' + '[0-9A-Za-z\-]{10,}\b') },
    [PSCustomObject]@{ Name = 'Telegram_Bot_Token';    Pattern = ('\b\d{8,10}:' + '[A-Za-z0-9_\-]{35}\b') },
    [PSCustomObject]@{ Name = 'Private_Key_Header';    Pattern = ('BEGIN\s+(?:[A-Z0-9]+\s+)?' + 'PRIVATE\s+KEY') },
    [PSCustomObject]@{ Name = 'Auth_Param_euid';       Pattern = ('\beuid=' + '\d+\b') },
    [PSCustomObject]@{ Name = 'Auth_Param___u';        Pattern = ('(?:^|[^\w])__u=' + '\d+\b') },
    [PSCustomObject]@{ Name = 'Auth_Param_ocid';       Pattern = ('\bocid=' + '\d+\b') },
    [PSCustomObject]@{ Name = 'Google_Sheet_URL_ID';   Pattern = ('spreadsheets/d/' + '([A-Za-z0-9_\-]{25,60})') },
    [PSCustomObject]@{ Name = 'Google_Sheet_Var_ID';   Pattern = ('(?:GOOGLE_SHEET_ID|SPREADSHEET_ID|SHEET_ID)\s*[:=]\s*["'']?([A-Za-z0-9_\-]{25,60})["'']?') },
    [PSCustomObject]@{ Name = 'Google_Sheet_Raw_ID';   Pattern = ('\b1' + '[A-Za-z0-9_\-]{43}\b') }
)

$excludedDirRegex = '[\\/](\.git|node_modules|backups|__pycache__|\.ruff_cache)([\\/]|$)'
$binaryExtensions = @(
    '.png', '.jpg', '.jpeg', '.gif', '.bmp', '.ico', '.webp',
    '.pdf', '.docx', '.doc', '.xlsx', '.xls', '.zip', '.7z',
    '.exe', '.dll', '.so', '.pyc', '.db', '.db-wal', '.db-shm', '.pb', '.mp3', '.mp4'
)

$candidateFiles = @(Get-ChildItem -LiteralPath $resolvedRoot -Recurse -File -Force | Where-Object {
    $full = $_.FullName
    if ($full -match $excludedDirRegex) {
        return $false
    }
    $ext = $_.Extension.ToLowerInvariant()
    if ($binaryExtensions -contains $ext) {
        return $false
    }
    return $true
})

function Test-IsPlaceholderToken {
    param([string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) {
        return $true
    }
    $lower = $Value.ToLowerInvariant()
    if ($lower -match 'your_|example|redacted|placeholder|dummy|sample|test_only|xxxx|0000') {
        return $true
    }
    return $false
}

function Test-LooksLikeRealSheetId {
    param([string]$Candidate)
    if (Test-IsPlaceholderToken -Value $Candidate) {
        return $false
    }
    $hasUpper = $Candidate -cmatch '[A-Z]'
    $hasLower = $Candidate -cmatch '[a-z]'
    $hasDigit = $Candidate -match '[0-9]'
    return ($hasUpper -and $hasLower -and $hasDigit)
}

function Mask-SecretMatch {
    param([string]$Value)
    if ([string]::IsNullOrEmpty($Value)) {
        return '***'
    }
    if ($Value.Length -le 8) {
        return ($Value.Substring(0, [Math]::Min(3, $Value.Length)) + '***')
    }
    return ($Value.Substring(0, 6) + '***' + $Value.Substring($Value.Length - 2))
}

Write-Host "=== Repository Secret Scan ==="
Write-Host ("RootPath : {0}" -f $resolvedRoot)
Write-Host ("Files    : {0}" -f $candidateFiles.Count)
Write-Host ("Rules    : {0}" -f $rules.Count)

if ($DryRun) {
    Write-Host "[DRY-RUN] Rules that would be checked:"
    foreach ($r in $rules) {
        Write-Host ("  - {0}" -f $r.Name)
    }
    Write-Host ("[DRY-RUN] Would scan {0} file(s). No content checks executed." -f $candidateFiles.Count)
    exit 0
}

$findings = @()

foreach ($file in $candidateFiles) {
    $relPath = $file.FullName.Substring($resolvedRoot.Length).TrimStart('\', '/')
    $lines = [System.IO.File]::ReadAllLines($file.FullName, [System.Text.Encoding]::UTF8)

    for ($idx = 0; $idx -lt $lines.Count; $idx++) {
        $lineNum = $idx + 1
        $lineText = $lines[$idx]
        if ([string]::IsNullOrEmpty($lineText)) {
            continue
        }

        foreach ($rule in $rules) {
            $matches = [regex]::Matches($lineText, $rule.Pattern)
            foreach ($m in $matches) {
                $matchedText = $m.Value

                if ($rule.Name -eq 'Google_Sheet_URL_ID' -or $rule.Name -eq 'Google_Sheet_Var_ID') {
                    $capturedId = $m.Groups[1].Value
                    if (Test-IsPlaceholderToken -Value $capturedId) {
                        continue
                    }
                }

                if ($rule.Name -eq 'Google_Sheet_Raw_ID') {
                    if (-not (Test-LooksLikeRealSheetId -Candidate $matchedText)) {
                        continue
                    }
                }

                $findings += [PSCustomObject]@{
                    File    = $relPath
                    Line    = $lineNum
                    Rule    = $rule.Name
                    Preview = (Mask-SecretMatch -Value $matchedText)
                }
            }
        }
    }
}

if ($findings.Count -gt 0) {
    Write-Host ("[FAIL] Detected {0} potential secret/credential violation(s):" -f $findings.Count)
    foreach ($f in $findings) {
        Write-Host ("  - [{0}] {1}:{2} ({3})" -f $f.Rule, $f.File, $f.Line, $f.Preview)
    }
    exit 1
}

Write-Host ("[PASS] Clean 100%: 0 secrets or sensitive identifiers detected across {0} file(s)." -f $candidateFiles.Count)
exit 0
