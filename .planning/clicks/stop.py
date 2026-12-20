# Ends a Play that clicks.py left running (only one of its own: muted) and puts Studio back as it was.
import clicks
k = clicks.Link()
if "true" in k.lua('return tostring(workspace:GetAttribute("DevMute"))'): k.tool("start_stop_play", {"is_start": False}); import time; time.sleep(2)
print(k.lua('workspace:SetAttribute("DevMute", nil) workspace:SetAttribute("DevAccountLevel", nil) pcall(function() game:GetService("StudioDeviceSimulatorService"):StopSimulationAsync() end) return "Studio is back as it was"', "Edit")); k.p.kill()
