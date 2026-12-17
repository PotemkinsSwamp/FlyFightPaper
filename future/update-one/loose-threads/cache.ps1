$ErrorActionPreference='Stop'
$studio=Get-Process RobloxStudioBeta | Where-Object MainWindowTitle -like '*ThreeMaps*' | Select-Object -First 1
if(!$studio){throw 'Open ThreeMaps FlightTest before installing its local textures'}
$cache=Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper\LooseThreads'
New-Item -ItemType Directory -Force -Path $cache | Out-Null
foreach($name in 'Button.mesh','Polish1.png','Polish2.png','Polish3.png','Skein.png','Card.png'){
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $cache -Force
}
