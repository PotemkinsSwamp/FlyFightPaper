# Render original layered UI art into the same local-only cache as the rank frames.
param([switch]$Clean, [switch]$PreviewOnly)
$ErrorActionPreference='Stop'
$studio=Get-Process RobloxStudioBeta | Select-Object -First 1
$cache=Join-Path (Split-Path -Parent $studio.Path) 'content\textures\firstfold_vault_paper'
# Keep the unapproved study separate from the registered pass sheets.
$preview=Join-Path (Split-Path -Parent $cache) 'flighttest_preview'
$photo=Join-Path $preview 'FlightLabWindow.jpg'
if ($Clean) {
    if (Test-Path -LiteralPath $photo) {Remove-Item -LiteralPath $photo}
} else {
    New-Item -ItemType Directory -Force -Path $preview | Out-Null
    Copy-Item -LiteralPath "$PSScriptRoot\FlightLabWindow.jpg" -Destination $photo -Force
}
if ($PreviewOnly) {return}
$vault=(Resolve-Path "$PSScriptRoot\..\..\..\Vault").Path
$sheet=([Uri](Resolve-Path "$PSScriptRoot\PassArt.html").Path).AbsoluteUri
if (!$Clean) {New-Item -ItemType Directory -Force -Path $cache | Out-Null}
foreach ($piece in 'Day','Chest','Castle','Train') {
    $file=Join-Path $cache "Flight$piece.png"
    if ($Clean) {
        if(Test-Path -LiteralPath $file){Remove-Item -LiteralPath $file}
    } else {
        Copy-Item -LiteralPath "$PSScriptRoot\toybox\$piece.png" -Destination $file -Force
    }
}
foreach ($piece in 'Toys','Book','Logo','Free','Plus') {
    $size=@{Toys='1024,1024';Book='1920,1080';Logo='1040,218';Free='470,428';Plus='470,428'}[$piece]
    $file=Join-Path $cache "Flight$piece.png"
    if ($Clean) {
        if(Test-Path -LiteralPath $file){Remove-Item -LiteralPath $file}
        continue
    }
    $png=Join-Path $vault "Flight$piece.png"
    $opts=@('--headless=new','--disable-gpu','--hide-scrollbars','--no-first-run','--no-default-browser-check',
        '--allow-file-access-from-files',"--user-data-dir=$vault\plan-browser",'--default-background-color=00000000',
        "--window-size=$size",'--force-device-scale-factor=1',"--screenshot=$png",'--virtual-time-budget=3000',($sheet+'?'+$piece))
    $run=Start-Process -FilePath 'C:\Program Files\Google\Chrome\Application\chrome.exe' -WindowStyle Hidden -Wait -PassThru -ArgumentList $opts
    if ($run.ExitCode -ne 0 -or (Get-Item $png).Length -lt 20000){throw "Missing artwork $piece"}
    Copy-Item -LiteralPath $png -Destination $file -Force
}
