# Local texture for the existing ThreeMaps Studio rehearsal only.
$ErrorActionPreference = 'Stop'
$studio = Get-Process RobloxStudioBeta | Select-Object -First 1
$cache = Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper'
New-Item -ItemType Directory -Path $cache -Force | Out-Null
Copy-Item -LiteralPath "$PSScriptRoot\DeskBallot.png" -Destination (Join-Path $cache 'DeskBallot.png') -Force
