param([switch]$NoBrowser)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$url = 'http://localhost:5270'

foreach ($name in 'CustomAfterMicrosoftCommonTargets', 'CustomAfterMicrosoftCommonCrossTargetingTargets', 'CSDEVKIT_PROJECTDATA_TASKS_ASSEMBLY') {
    Remove-Item "Env:$name" -ErrorAction SilentlyContinue
}

function Test-Server([string]$target) {
    try {
        Invoke-WebRequest -Uri $target -UseBasicParsing -TimeoutSec 2 | Out-Null
        return $true
    } catch {
        return $false
    }
}

if (Test-Server $url) {
    Write-Host "[run] Server is already running at $url" -ForegroundColor Yellow
    if (-not $NoBrowser) { Start-Process $url }
    exit 0
}

if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    Write-Host '[run] .NET SDK not found. Install .NET 8 SDK: https://dotnet.microsoft.com/download/dotnet/8.0' -ForegroundColor Red
    exit 1
}

Write-Host '[run] Building...' -ForegroundColor Cyan
dotnet build GpaDemo.sln --nologo -v q
if ($LASTEXITCODE -ne 0) {
    Write-Host '[run] Build failed' -ForegroundColor Red
    exit $LASTEXITCODE
}

$opener = $null
if (-not $NoBrowser) {
    $opener = Start-Job -ArgumentList $url -ScriptBlock {
        param($target)
        for ($i = 0; $i -lt 120; $i++) {
            try {
                Invoke-WebRequest -Uri $target -UseBasicParsing -TimeoutSec 2 | Out-Null
                Start-Process $target
                return
            } catch {
                Start-Sleep -Milliseconds 500
            }
        }
    }
}

Write-Host "[run] Starting $url (press Ctrl+C to stop)" -ForegroundColor Green
try {
    dotnet run --project src/GpaDemo.Server --launch-profile http --no-build
} finally {
    if ($opener) { Remove-Job $opener -Force }
}
