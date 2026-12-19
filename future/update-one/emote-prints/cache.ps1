# FlightTest only. Retire this local copy after approval.
param([switch]$Clean)
$ErrorActionPreference='Stop'
$studio=Get-Process RobloxStudioBeta | Select-Object -First 1
$cache=Join-Path (Split-Path -Parent $studio.Path) 'content\textures\flighttest_preview'
$photo=Join-Path $cache 'EmoteProps.png'
if ($Clean) {
    if (Test-Path -LiteralPath $photo) {Remove-Item -LiteralPath $photo}
} else {
    New-Item -ItemType Directory -Force -Path $cache | Out-Null
    Copy-Item -LiteralPath "$PSScriptRoot\Props.png" -Destination $photo -Force
}
