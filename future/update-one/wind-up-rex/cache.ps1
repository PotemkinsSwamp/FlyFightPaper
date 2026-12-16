# Offline assets for the existing FlightTest file. Reinstall after Studio updates.
$ErrorActionPreference='Stop'
$studio=Get-Process RobloxStudioBeta | Select-Object -First 1
$cache=Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper\WindUpRex'
New-Item -ItemType Directory -Force -Path $cache | Out-Null
$tin=Join-Path $cache 'Enamel'
New-Item -ItemType Directory -Force -Path $tin | Out-Null
foreach($name in 'Body.mesh','Jaw.mesh','Key.mesh','Tin.png','Relief.png','Metal.png','Gloss.png','Icon.png','Card.png'){
    $target=if($name -in 'Icon.png','Card.png'){$cache}else{$tin}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $target -Force
}
