# Install only these five offline trial textures. Never creates a Roblox asset.
$ErrorActionPreference='Stop'
$studio=Get-Process RobloxStudioBeta | Select-Object -First 1
$cache=Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper\Playmat'
New-Item -ItemType Directory -Force -Path $cache | Out-Null
foreach($name in 'Playmat','Red','Blue','Icon','Card'){
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "$name.png") -Destination $cache -Force
}
