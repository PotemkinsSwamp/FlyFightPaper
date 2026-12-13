# Render the approved layered badges straight from the vault workshop.
# Run before opening the combined local test. No Roblox account or uploads.
param([switch]$Clean)
$ErrorActionPreference = 'Stop'
$studio = Get-Process RobloxStudioBeta | Select-Object -First 1
$dir = Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper'
$vault = (Resolve-Path "$PSScriptRoot\..\..\..\Vault").Path
$sheet = ([Uri](Resolve-Path "$PSScriptRoot\frames\ShapeStudy.html").Path).AbsoluteUri
if (!$Clean) {New-Item -ItemType Directory -Force -Path $dir | Out-Null}
foreach ($tier in 1..10) {
    $file = Join-Path $dir "RaisedRank$tier.png"
    if ($Clean) {
        if (Test-Path -LiteralPath $file) {Remove-Item -LiteralPath $file}
        continue
    }
    $png = Join-Path $vault "RaisedRank$tier.png"
    $url = $sheet + "?mode=atlas&still=1&tier=$tier"
    $argsList = @('--headless','--disable-gpu','--hide-scrollbars','--no-first-run','--no-default-browser-check',
        "--user-data-dir=$vault\plan-browser",'--default-background-color=00000000','--window-size=1024,768',
        '--force-device-scale-factor=1',"--screenshot=$png",'--virtual-time-budget=2000',$url)
    $process = Start-Process -WindowStyle Hidden -FilePath 'C:\Program Files\Google\Chrome\Application\chrome.exe' -ArgumentList $argsList -Wait -PassThru
    if ($process.ExitCode -ne 0 -or (Get-Item $png).Length -lt 60000) {throw "Render failed at $tier"}
    Copy-Item -LiteralPath $png -Destination $file -Force
}
