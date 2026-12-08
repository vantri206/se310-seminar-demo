# [render.ps1] Renders every src/*.html illustration to a 3840x2160 PNG with headless Edge or Chrome.
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$browsers = @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe"
)
$browser = $browsers | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browser) { throw '[render.ps1] Edge or Chrome not found' }

Get-ChildItem "$root\src\*.html" | ForEach-Object {
    $out = Join-Path $root ($_.BaseName + '.png')
    $url = 'file:///' + ($_.FullName -replace '\\', '/')
    & $browser --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 `
        --window-size=1920,1080 --screenshot="$out" $url 2>$null | Out-Null
    Write-Host "[render.ps1] $($_.Name) -> $(Split-Path $out -Leaf)"
}
