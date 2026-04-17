# Verify that this machine is ready for the JavaDay 2026 OpenCode workshop.
# Runs 7 checks, prints [OK] / [FAIL] per check, exits 1 on any failure.

$ErrorActionPreference = 'Continue'
$script:PassCount = 0
$script:FailCount = 0

function Write-CheckResult {
    param(
        [Parameter(Mandatory)] [string]$Label,
        [Parameter(Mandatory)] [bool]$Ok,
        [string]$Detail = ''
    )
    $labelPadded = $Label.PadRight(22)
    if ($Ok) {
        Write-Host -NoNewline '[OK]   ' -ForegroundColor Green
        $script:PassCount++
    } else {
        Write-Host -NoNewline '[FAIL] ' -ForegroundColor Red
        $script:FailCount++
    }
    Write-Host "$labelPadded $Detail"
}

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSCommandPath)

# 1. Node.js >= 18
try {
    $nodeVer = (& node --version 2>$null | Out-String).Trim().TrimStart('v')
    if ($LASTEXITCODE -eq 0 -and $nodeVer) {
        $major = [int]($nodeVer.Split('.')[0])
        if ($major -ge 18) {
            Write-CheckResult 'Node.js 18+' $true "v$nodeVer"
        } else {
            Write-CheckResult 'Node.js 18+' $false "found v$nodeVer, need v18+"
        }
    } else {
        Write-CheckResult 'Node.js 18+' $false 'node not found on PATH'
    }
} catch {
    Write-CheckResult 'Node.js 18+' $false 'node not found on PATH'
}

# 2. Java >= 21
try {
    $javaOut = (& java -version 2>&1 | Out-String)
    if ($javaOut -match 'version "([^"]+)"') {
        $javaVer = $Matches[1]
        $major = [int]($javaVer.Split('.')[0])
        if ($major -eq 1) { $major = [int]($javaVer.Split('.')[1]) }
        if ($major -ge 21) {
            Write-CheckResult 'Java 21+' $true $javaVer
        } else {
            Write-CheckResult 'Java 21+' $false "found $javaVer, need 21+"
        }
    } else {
        Write-CheckResult 'Java 21+' $false 'java not found on PATH'
    }
} catch {
    Write-CheckResult 'Java 21+' $false 'java not found on PATH'
}

# 3. Git
try {
    $gitVer = (& git --version 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $gitVer) {
        Write-CheckResult 'Git' $true $gitVer
    } else {
        Write-CheckResult 'Git' $false 'git not found on PATH'
    }
} catch {
    Write-CheckResult 'Git' $false 'git not found on PATH'
}

# 4. OpenCode
try {
    $ocVer = (& opencode --version 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $ocVer) {
        Write-CheckResult 'OpenCode' $true $ocVer
    } else {
        Write-CheckResult 'OpenCode' $false 'opencode not found — run `npm i -g opencode-ai@latest`'
    }
} catch {
    Write-CheckResult 'OpenCode' $false 'opencode not found — run `npm i -g opencode-ai@latest`'
}

# 5. OpenAI credential — env var OR opencode auth.json (either works at runtime)
$oaiEnv = -not [string]::IsNullOrWhiteSpace($env:OPENAI_API_KEY)
$oaiAuth = $false
try {
    $authList = (& opencode auth list 2>$null | Out-String)
    if ($LASTEXITCODE -eq 0 -and $authList -match '(?i)openai') {
        $oaiAuth = $true
    }
} catch { }

if ($oaiEnv) {
    Write-CheckResult 'OpenAI credential' $true 'OPENAI_API_KEY set'
} elseif ($oaiAuth) {
    Write-CheckResult 'OpenAI credential' $true 'stored via opencode auth login'
} else {
    Write-CheckResult 'OpenAI credential' $false 'set OPENAI_API_KEY or run `opencode auth login`'
}

# 6. Playwright installed (package + chromium browser)
$pwBin = Join-Path $repoRoot 'playwright\node_modules\.bin\playwright.cmd'
$pwOk = Test-Path -LiteralPath $pwBin

$chromeDir = Join-Path $env:LOCALAPPDATA 'ms-playwright'
$chromeOk = $false
if (Test-Path -LiteralPath $chromeDir) {
    $dirs = Get-ChildItem -Path $chromeDir -Directory -Filter 'chromium-*' -ErrorAction SilentlyContinue
    if ($dirs -and $dirs.Count -gt 0) { $chromeOk = $true }
}

if ($pwOk -and $chromeOk) {
    Write-CheckResult 'Playwright' $true 'lib + chromium OK'
} elseif (-not $pwOk) {
    Write-CheckResult 'Playwright' $false 'run `cd playwright; npm install`'
} else {
    Write-CheckResult 'Playwright' $false 'chromium missing — run `cd playwright; npx playwright install chromium`'
}

# 7. Spring app compiles
$mvnwCmd = Join-Path $repoRoot 'mvnw.cmd'
Push-Location $repoRoot
try {
    & $mvnwCmd -q -DskipTests compile 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-CheckResult 'Spring app compiles' $true
    } else {
        Write-CheckResult 'Spring app compiles' $false '`mvnw compile` failed — check Java version or pom.xml'
    }
} finally {
    Pop-Location
}

Write-Host ''
if ($script:FailCount -eq 0) {
    Write-Host "All $($script:PassCount) checks passed. You're ready for the workshop." -ForegroundColor Green
    exit 0
} else {
    $total = $script:PassCount + $script:FailCount
    Write-Host "$($script:FailCount) of $total checks failed. See docs\troubleshooting.md." -ForegroundColor Red
    exit 1
}
