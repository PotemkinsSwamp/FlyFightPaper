$ErrorActionPreference='Stop'
$studio=Get-Process RobloxStudioBeta | Select-Object -First 1
$cache=Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper\CursedPlush'
$key=python -B -c "from pathlib import Path;import sys;sys.path.insert(0,sys.argv[1]);from install import material_dir;print(material_dir(Path(sys.argv[1])))" $PSScriptRoot
if ($LASTEXITCODE -ne 0 -or $key -notmatch '^Felt-[a-f0-9]{12}$'){throw 'Plush cache key unavailable'}
$target=Join-Path $cache $key
New-Item -ItemType Directory -Force -Path $target | Out-Null
foreach($file in Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.mesh'){
    Copy-Item -LiteralPath $file.FullName -Destination $target -Force
}
foreach($name in 'Plush.png','Soft.png','Metal.png','Pile.png','Pulse.png','Icon.png','Card.png'){
    $dir=if($name -in 'Icon.png','Card.png'){$cache}else{$target}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $dir -Force
}
Write-Output $key