-- Who besides the owner may use the test account (Alan 2026-12-17, docs/decisions/2026-12-15-live-test-account.md): Roblox
-- user IDs in the game's live settings (Creator Hub > Configs, key "testers"), written { "Their name": their ID }; the name
-- is only a label. The list changes without a publish, and only the server reads it. Anything wrong with it lets nobody in:
-- no list, one that can't be fetched, a name where the number should be.
-- The key "creators" is a second list, written the same way: the video makers who get everything unlocked on their own save
-- (docs/decisions/2026-12-27-creators-get-everything-unlocked.md, ProfileRuntime:update).
local Testers = {}
local listed = { testers = {}, creators = {} }

function Testers.read(value)
	local found = {}
	if type(value) ~= "table" then return found end
	for _, id in value do
		if type(id) == "number" and id > 0 and id % 1 == 0 and id < 2 ^ 53 then found[id] = true end
	end
	return found
end

function Testers.has(player) return listed.testers[player.UserId] == true end
function Testers.creator(player) return listed.creators[player.UserId] == true end

-- changed(): a list came in, or is another one now.
function Testers.start(changed)
	task.spawn(function()
		local Config = game:GetService("ConfigService")
		local ok, live = pcall(Config.GetConfigAsync, Config)
		while not ok do
			task.wait(60)
			ok, live = pcall(Config.GetConfigAsync, Config)
		end
		local function take()
			for key in listed do listed[key] = Testers.read(live:GetValue(key)) end
			require(script.Parent.Codes).take(live:GetValue("codes")) -- (the same settings, one reader)
			require(script.Parent.Ballot).takeOff(live:GetValue("daysOff"))
			changed()
		end
		live.UpdateAvailable:Connect(function() live:Refresh() end)
		for key in listed do live:GetValueChangedSignal(key):Connect(take) end
		live:GetValueChangedSignal("codes"):Connect(take)
		live:GetValueChangedSignal("daysOff"):Connect(take)
		take()
	end)
end

return Testers
