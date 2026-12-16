$ErrorActionPreference='Stop'
$studio=Get-Process RobloxStudioBeta | Select-Object -First 1
$cache=Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper\SnapAttack'
New-Item -ItemType Directory -Force -Path $cache | Out-Null
foreach($name in 'Spring.mesh','Cog.mesh','Brass.png','Card.png'){
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $cache -Force
}
