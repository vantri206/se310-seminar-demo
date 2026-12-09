param(
    [ValidateSet('start', 'add', 'reset', 'open', 'stop')][string]$Action,
    [switch]$NoBrowser
)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
Add-Type -AssemblyName System.Net.Http

$BASE_URL = 'http://localhost:5270'
$PORT = 5270
$STATE_DIR = Join-Path $PSScriptRoot '.demo'
$TEST_CODE = 'IT003'
$TEST_COURSE = '{"code":"IT003","name":"C\u1ea5u tr\u00fac d\u1eef li\u1ec7u v\u00e0 gi\u1ea3i thu\u1eadt","semester":"HK2 2024-2025","credits":4,"score":9.5}'

foreach ($name in 'CustomAfterMicrosoftCommonTargets', 'CustomAfterMicrosoftCommonCrossTargetingTargets', 'CSDEVKIT_PROJECTDATA_TASKS_ASSEMBLY') {
    Remove-Item "Env:$name" -ErrorAction SilentlyContinue
}

$script:http = [System.Net.Http.HttpClient]::new()
$script:http.Timeout = [TimeSpan]::FromSeconds(5)
$script:browserOpened = $false
$script:checkCount = 0
$originalEncoding = [Console]::OutputEncoding

function Write-Step([string]$text) { Write-Host "[demo] $text" -ForegroundColor Cyan }
function Write-Fail([string]$text) { Write-Host "[demo] $text" -ForegroundColor Red }

function Invoke-Api([string]$method, [string]$path, [string]$body) {
    $request = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::new($method), "$BASE_URL$path")
    if ($body) { $request.Content = [System.Net.Http.StringContent]::new($body, [System.Text.Encoding]::UTF8, 'application/json') }
    try {
        $response = $script:http.SendAsync($request).GetAwaiter().GetResult()
        $text = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
        $json = $null
        if ($text) { $json = $text | ConvertFrom-Json }
        return [pscustomobject]@{ Status = [int]$response.StatusCode; Body = $json }
    }
    catch { return $null }
}

function Get-ServerProcessIds {
    Get-NetTCPConnection -LocalPort $PORT -State Listen -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique
}

function Test-AppRunning { return [bool](Get-ServerProcessIds) }

function Stop-App([switch]$Quiet) {
    $ids = Get-ServerProcessIds
    if (-not $ids) { if (-not $Quiet) { Write-Step 'App is not running' }; return }
    foreach ($id in $ids) { Stop-Process -Id $id -Force -ErrorAction SilentlyContinue }
    for ($i = 0; $i -lt 40 -and (Test-AppRunning); $i++) { Start-Sleep -Milliseconds 250 }
    if (-not $Quiet) { Write-Step 'App stopped' }
}

function Start-App {
    $wasRunning = Test-AppRunning
    if ($wasRunning) { Write-Step 'Stopping the running app...'; Stop-App -Quiet }

    Write-Step 'Building...'
    dotnet build GpaDemo.sln --nologo -v q -clp:NoSummary
    if ($LASTEXITCODE -ne 0) { Write-Fail 'Build failed. Fix the code, then press 1 again'; return }

    New-Item -ItemType Directory -Force -Path $STATE_DIR | Out-Null
    $arguments = 'run --project src/GpaDemo.Server --launch-profile http --no-build'
    Start-Process -FilePath 'dotnet' -ArgumentList $arguments -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $STATE_DIR 'server.log') `
        -RedirectStandardError (Join-Path $STATE_DIR 'server-error.log') | Out-Null

    Write-Step 'Starting server...'
    for ($i = 0; $i -lt 120; $i++) {
        if (Invoke-Api 'GET' '/api/courses/summary') {
            Write-Host "[demo] App is running at $BASE_URL" -ForegroundColor Green
            if ($NoBrowser) { return }
            if ($wasRunning -or $script:browserOpened) {
                Write-Host '[demo] Press F5 in the browser to load the new build' -ForegroundColor Yellow
            }
            else {
                Start-Process $BASE_URL
                $script:browserOpened = $true
            }
            return
        }
        Start-Sleep -Milliseconds 500
    }
    Write-Fail "Server did not start. See $STATE_DIR\server.log"
}

function Format-Gpa($summary) {
    $culture = [System.Globalization.CultureInfo]::InvariantCulture
    return [string]::Format($culture, '{0:0.00} / 10   {1:0.00} / 4   {2}', [double]$summary.gpa10, [double]$summary.gpa4, $summary.classification)
}

function Add-TestCourse {
    $before = Invoke-Api 'GET' '/api/courses/summary'
    if (-not $before) { Write-Fail 'App is not running. Press 1 first'; return }

    $existing = (Invoke-Api 'GET' '/api/courses').Body | Where-Object { $_.code -eq $TEST_CODE }
    foreach ($course in $existing) { Invoke-Api 'DELETE' "/api/courses/$($course.id)" | Out-Null }
    if ($existing) { $before = Invoke-Api 'GET' '/api/courses/summary' }

    $result = Invoke-Api 'POST' '/api/courses' $TEST_COURSE
    if (-not $result -or $result.Status -ne 200) { Write-Fail "Server did not add $TEST_CODE"; return }
    $after = Invoke-Api 'GET' '/api/courses/summary'
    $course = $result.Body

    $script:checkCount++
    Write-Host ''
    Write-Host "---------- Test #$($script:checkCount)  $(Get-Date -Format 'HH:mm:ss') ----------" -ForegroundColor White
    Write-Host ('  Server GPA before : {0}' -f (Format-Gpa $before.Body))
    Write-Host ('  Added course      : {0} {1}, {2} credits, score {3}' -f $course.code, $course.name, $course.credits, $course.score)
    Write-Host ('  Server GPA after  : {0}' -f (Format-Gpa $after.Body)) -ForegroundColor Green
    Write-Host '  Press F5 in the browser and compare' -ForegroundColor Yellow
    Write-Host '------------------------------------------' -ForegroundColor White
}

function Reset-Data {
    $result = Invoke-Api 'POST' '/api/courses/reset'
    if (-not $result) { Write-Fail 'App is not running. Press 1 first'; return }
    Write-Step 'Sample data restored. Press F5 in the browser'
}

function Open-Web {
    if (-not (Test-AppRunning)) { Write-Fail 'App is not running. Press 1 first'; return }
    Start-Process $BASE_URL
    $script:browserOpened = $true
}

function Invoke-Action([string]$name) {
    switch ($name) {
        'start' { Start-App }
        'add' { Add-TestCourse }
        'reset' { Reset-Data }
        'open' { Open-Web }
        'stop' { Stop-App }
    }
}

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
try {
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        Write-Fail '.NET SDK not found. Install .NET 8 SDK: https://dotnet.microsoft.com/download/dotnet/8.0'
        exit 1
    }

    if ($Action) { Invoke-Action $Action; exit 0 }

    $actions = @{ '1' = 'start'; '2' = 'add'; '3' = 'reset'; '4' = 'open'; '5' = 'stop' }
    Write-Host ''
    Write-Host '  GPA demo' -ForegroundColor White
    Write-Host '  [1] Build and start app'
    Write-Host '  [2] Add IT003 through the API and show server GPA'
    Write-Host '  [3] Reset sample data'
    Write-Host '  [4] Open web'
    Write-Host '  [5] Stop app'
    Write-Host '  [Q] Stop app and quit'

    while ($true) {
        $state = if (Test-AppRunning) { 'running' } else { 'stopped' }
        Write-Host ''
        Write-Host "Choose [1 Start] [2 Add IT003] [3 Reset] [4 Web] [5 Stop] [Q Quit]  app: $state > " -NoNewline -ForegroundColor Magenta
        $key = [string][Console]::ReadKey($true).KeyChar
        Write-Host $key
        if ($key -in 'q', 'Q') { break }
        if ($actions.ContainsKey($key)) { Invoke-Action $actions[$key] }
    }
    Stop-App -Quiet
    Write-Step 'Bye'
}
finally {
    if (-not $Action) { Stop-App -Quiet }
    [Console]::OutputEncoding = $originalEncoding
    $script:http.Dispose()
}
