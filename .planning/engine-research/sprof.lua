-- Play client: which of our scripts takes the time (Roblox's script profiler), SECS seconds.
local SP = game:GetService("ScriptProfilerService")
local got
local con = SP.OnNewData:Connect(function(player, json) got = json end)
SP:ClientStart(game.Players.LocalPlayer, 1000)
task.wait(6)
SP:ClientStop(game.Players.LocalPlayer)
SP:ClientRequestData(game.Players.LocalPlayer)
local t0 = os.clock()
while not got and os.clock() - t0 < 10 do task.wait(0.1) end
con:Disconnect()
if not got then return "no data" end
_G.SP = got
return #got .. "\n" .. string.sub(got, 1, 3000)
