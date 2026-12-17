# Only the offline review. Never send unapproved audio to the cloud.
$ErrorActionPreference='Stop'
$studio=Get-Process RobloxStudioBeta | Where-Object MainWindowTitle -like '*ThreeMaps*' | Select-Object -First 1
if(!$studio){throw 'Open ThreeMaps FlightTest to install the local sound trial'}
$folder=Join-Path (Split-Path -Parent $studio.Path) 'content\sounds\ffp_plush'
New-Item -ItemType Directory -Force -Path $folder | Out-Null
foreach($name in 'pellet','popper','staple','thumbtack','spitball','rubber','paperclip','crayon','eraser','pencil','flight','wake'){
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "$name.wav") -Destination $folder -Force
}
