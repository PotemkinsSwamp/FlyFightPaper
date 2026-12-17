-- Who besides the owner may use the test account (Alan 2026-12-17, docs/decisions/2026-12-15-live-test-account.md): Roblox
-- user IDs in the game's live settings (Creator Hub > Configs, key "testers"), written { "Their name": their ID }; the name
-- is only a label. The list changes without a publish, and only the server reads it. Anything wrong with it lets nobody in:
-- no list, one that can't be fetched, a name where the number should be.
local Testers = {}
local KEY = "testers"
local listed = {}

function Testers.read(value)
	local found = {}
	if type(value) ~= "table" then return found end
	for _, id in value do
		if type(id) == "number" and id > 0 and id % 1 == 0 and id < 2 ^ 53 then found[id] = true end
	end
	return found
end

function Testers.has(player) return listed[player.UserId] == true end

-- changed(): the list came in, or is another one now.
function Testers.start(changed)
	task.spawn(function()
		local Config = game:GetService("ConfigService")
		local ok, live = pcall(Config.GetConfigAsync, Config)
		while not ok do
			task.wait(60)
			ok, live = pcall(Config.GetConfigAsync, Config)
		end
		local function take()
			listed = Testers.read(live:GetValue(KEY))
			changed()
		end
		live.UpdateAvailable:Connect(function() live:Refresh() end)
		live:GetValueChangedSignal(KEY):Connect(take)
		take()
	end)
end

return Testers
