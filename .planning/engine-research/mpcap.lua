-- Keeps one MicroProfiler recording (about 200 frames) in _G.MP under the tag in workspace attribute MPTag, with Stats.
local LibMP = require("@rbx/LibMP")
local FRAMES
local C = LibMP.Control
C:SetFrameLimit(200); C:EnableProfiler(true); C:EnableCapture(true)
C:ShowUI(true); task.wait(0.3); C:ShowUI(false) -- in Play it records nothing until its window has been shown once
local S, RS = game:GetService("Stats"), game:GetService("RunService")
local keys = { "FrameTime", "RenderCPUFrameTime", "RenderGPUFrameTime", "HeartbeatTime", "PhysicsStepTime", "SceneDrawcallCount", "SceneTriangleCount", "ShadowsDrawcallCount", "ShadowsTriangleCount", "UI2DDrawcallCount", "UI3DDrawcallCount", "MovingPrimitivesCount" }
local sum, n, t0 = {}, 0, os.clock()
while os.clock() - t0 < (workspace:GetAttribute("MPWait") or 3) do
	RS.Heartbeat:Wait(); n += 1
	for _, k in keys do local ok, v = pcall(function() return S[k] end); sum[k] = (sum[k] or 0) + (ok and v or 0) end
end
local buf = C:CaptureToBufferSync()
C:EnableProfiler(false)
do local s = LibMP.Session.OpenFromBuffer(buf); FRAMES = s:GetFrameIdMax() - s:GetFrameIdMin(); s:Dispose() end
local stat = {}
for _, k in keys do table.insert(stat, k .. " " .. string.format(string.find(k, "Time") and "%.2f ms" or "%.0f", sum[k] / n * (string.find(k, "Time") and 1000 or 1))) end
_G.MP = _G.MP or {}
local tag = TAG or tostring(workspace:GetAttribute("ClaudeAt"))
table.insert(_G.MP, { tag = tag, buf = buf, stat = table.concat(stat, " | "), flying = (function() local f = 0; for _, p in workspace:FindFirstChild("Planes") and workspace.Planes:GetChildren() or {} do if p:GetAttribute("State") == "FLYING" then f += 1 end end return f end)() })
return FRAMES .. " frames, " .. #_G.MP .. " " .. tag .. " " .. buffer.len(buf) .. " " .. table.concat(stat, " | ")
