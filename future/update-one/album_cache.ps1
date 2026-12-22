# Studio-only texture cache. No upload or place API.
param([switch]$Clean)
$ErrorActionPreference='Stop'
if(!$Clean){
    python -B "$PSScriptRoot\flight_album.py"
    if($LASTEXITCODE -ne 0){ throw 'Check album/CARD-CHECKLIST.md before installing the art.' }
}
$studio=Get-Process RobloxStudioBeta | Select-Object -First 1
$cache=Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper'
if(!$Clean){ New-Item -ItemType Directory -Force -Path $cache | Out-Null }
function Install-AlbumImage($from,$name) {
    $target=Join-Path $cache ("Album"+$name)
    if($Clean) {
        if(Test-Path -LiteralPath $target){Remove-Item -LiteralPath $target}
    } else {
        Copy-Item -LiteralPath $from -Destination $target -Force
    }
}
foreach($world in Get-ChildItem -LiteralPath "$PSScriptRoot\album\worlds" -File -Filter '*.png'){
    Install-AlbumImage $world.FullName ('Profile_'+$world.Name)
    Install-AlbumImage (Join-Path "$PSScriptRoot\album\banners" $world.Name) ('Banner_'+$world.Name)
}
foreach($name in 'Weather.png','Crayons.png','Toybox.png','CardsAtlas.png','StampsAtlas.png','Desk.png','Paper.png','Milestones.png'){
    Install-AlbumImage "$PSScriptRoot\album\$name" $name
}
foreach($key in 'hangarshelf/binder-left','hangarshelf/binder-right','hangar/tab','hangar/tab-selected','ingame/tape-label','results/gold-star','shop/tab-cream'){
    $dir,$name=$key.Split('/')
    Install-AlbumImage "$PSScriptRoot\..\..\assets\ui\$dir\ready\$name.png" "$name.png"
}
