# Copies the Look button's Studio plugin into Studio's local plugins folder. Studio picks it up on its next start.
Copy-Item -Force "$PSScriptRoot\LookStyle.plugin.lua" "$env:LOCALAPPDATA\Roblox\Plugins\FFPLookStyle.lua"
Get-Item "$env:LOCALAPPDATA\Roblox\Plugins\FFPLookStyle.lua"
