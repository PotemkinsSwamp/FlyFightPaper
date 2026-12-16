# Offline assets for the existing FlightTest file. Reinstall after Studio updates.
$ErrorActionPreference='Stop'
$studio=Get-Process RobloxStudioBeta | Select-Object -First 1
$cache=Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper\WindUpRex'
New-Item -ItemType Directory -Force -Path $cache | Out-Null
$key=python -B -c "from pathlib import Path;import sys;sys.path.insert(0,sys.argv[1]);from flight_rex import material_dir;print(material_dir(Path(sys.argv[1])))" $PSScriptRoot
if($LASTEXITCODE -ne 0 -or $key -notmatch '^Tin-[a-f0-9]{12}$'){throw 'Missing Rex material set'}
$tin=Join-Path $cache $key
$cards=Join-Path $cache 'Stamped'
New-Item -ItemType Directory -Force -Path $cards | Out-Null
New-Item -ItemType Directory -Force -Path $tin | Out-Null
foreach($name in 'Body.mesh','Jaw.mesh','Key.mesh','Tin.png','Relief.png','Metal.png','Gloss.png','Icon.png','Card.png'){
    $target=if($name -in 'Icon.png','Card.png'){$cards}else{$tin}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $target -Force
}
