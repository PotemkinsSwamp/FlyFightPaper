# Review sheets are local to the existing offline ThreeMaps session.
$ErrorActionPreference='Stop'
$studio=Get-Process RobloxStudioBeta | Where-Object { $_.MainWindowTitle -like '*ThreeMaps-FlightTest*' } | Select-Object -First 1
if (-not $studio) { throw 'Open the existing ThreeMaps FlightTest in Studio.' }
$folder=Join-Path (Split-Path -Parent $studio.Path) 'content\textures\looks_review'
[IO.Directory]::CreateDirectory($folder) | Out-Null
foreach ($name in 'FoldPrints','LookPrints') {
    $source=Join-Path $PSScriptRoot "$name.png"
    $hash=(Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash.ToLowerInvariant()
    $target=Join-Path $folder "$name-$($hash.Substring(0,12)).png"
    if (-not (Test-Path -LiteralPath $target)) {
        Copy-Item -LiteralPath $source -Destination $target
    }
    if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash -ne $hash) { throw "Check $target" }
    Write-Output $target
}
