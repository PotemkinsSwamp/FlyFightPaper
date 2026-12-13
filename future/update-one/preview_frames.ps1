# Only the standalone Update 1 preview uses these local art files.
param([switch]$Clean)
$ErrorActionPreference = 'Stop'
$studio = Get-Process RobloxStudioBeta | Select-Object -First 1
$dir = Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper'
if (!$Clean) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
foreach ($name in 'materials.png','cool.png') {
    $source = Join-Path $PSScriptRoot "frames\$name"
    $dest = Join-Path $dir $name
    if (Test-Path -LiteralPath $dest) {
        if ((Get-FileHash $dest).Hash -ne (Get-FileHash $source).Hash) { throw "Different file already present at $dest" }
        if ($Clean) { Remove-Item -LiteralPath $dest }
    } elseif (!$Clean) {
        Copy-Item -LiteralPath $source -Destination $dest
    }
}
if ($Clean -and (Test-Path -LiteralPath $dir) -and !(Get-ChildItem -LiteralPath $dir -Force)) {
    Remove-Item -LiteralPath $dir
}
