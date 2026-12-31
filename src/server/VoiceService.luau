-- Who hears whose microphone (Alan 2026-12-16, docs/plan/PLAYER-INTERACTION-PLAN.md piece 1). Free-for-all and the break:
-- everyone in the match. A team round: your own team, and an enemy for 5 s after one of you folds the other, unless the one
-- speaking switched that off (Settings > Sound, the enemyVoice setting; no question: Alan 2026-12-22). Nobody hears a pilot they muted, or anybody at all while
-- they have no Mute button (the VoiceOn attribute lights those). Roblox carries the sound
-- and decides who may talk at all; the game only says who may hear each microphone (its access list). The client plays
-- them (src/client/VoiceOut.luau). The microphones are Roblox's own, one under each player it lets talk: the place must have
-- VoiceChatService.UseAudioApi and EnableDefaultVoice on. (Until 2026-12-21 the game made them itself with default voice off:
-- the mic button showed no sound and nobody was heard.) Roblox's own playing of them, which fades with distance, hangs on a
-- player's Character, and this game has none.
local Players = game:GetService("Players")
local Voice = {}
Voice.__index = Voice
local FOLD_SECONDS = 5
Voice.ASK_AGAIN_SECONDS = 30 -- Roblox said no or didn't answer: voice can be switched on mid-visit

-- One microphone, one pair of ears. speaker and listener: { here (in the match), team, enemies (not switched off), buttons (has Mute) }.
function Voice.hears(speaker, listener, teamRound, folded, muted)
	if speaker.boxed and not listener.boxed then return false end -- (out of Last Plane Flying: the pilots don't hear the glass box)
	if muted or not listener.buttons or not speaker.here or not listener.here then return false end
	if not teamRound or speaker.team ~= nil and speaker.team == listener.team then return true end
	return folded and speaker.enemies == true
end

function Voice.new()
	local weak = { __mode = "k" }
	return setmetatable({ microphones = setmetatable({}, weak), muted = setmetatable({}, weak), folds = {} }, Voice)
end

-- One of these two folded the other: they hear each other for a moment.
function Voice:fold(a, b, now)
	self.folds[a.UserId .. ":" .. b.UserId], self.folds[b.UserId .. ":" .. a.UserId] = now + FOLD_SECONDS, now + FOLD_SECONDS
end
-- id: a pilot's id (a bot's too: its card looks like a person's), or "all". The attributes light the buttons.
function Voice:mute(player, id, on)
	local mine = self.muted[player] or {}
	self.muted[player], mine[id] = mine, on or nil
	if id == "all" then player:SetAttribute("MutedAll", on or nil); return end
	local list = {}
	for key in mine do if key ~= "all" then table.insert(list, key) end end
	player:SetAttribute("Muted", #list > 0 and "," .. table.concat(list, ",") .. "," or nil)
end
-- A move to another room: this player's mutes go along in the move's teleport data (MatchmakingAdapter:send) and are put
-- back as they arrive. Bots stay behind: another room's bot with the same id is a different pilot.
function Voice.pack(player, data)
	data.muted, data.mutedAll = player:GetAttribute("Muted"), player:GetAttribute("MutedAll")
	return data
end
function Voice:unpack(player, data)
	if type(data) ~= "table" then return end
	if data.mutedAll == true then self:mute(player, "all", true) end
	if type(data.muted) ~= "string" then return end
	for id in data.muted:sub(1, 4000):gmatch("[^,]+") do if tonumber(id) then self:mute(player, id, true) end end
end

-- people: [player] = { here, team, enemies, buttons }, everyone on the server. The lists go out only when one changes.
function Voice:step(people, teamRound, now)
	for pair, ends in self.folds do if ends <= now then self.folds[pair] = nil end end
	for speaker, says in people do
		local mic = self.microphones[speaker] or { heard = "" }
		self.microphones[speaker] = mic
		-- (none yet: Roblox is still asking whether they may talk, or they may not; the PC version has none. It can come back as a new one)
		local device = speaker:FindFirstChildWhichIsA("AudioDeviceInput")
		if device ~= mic.device then
			mic.device, mic.heard = device, nil
			if device then device.AccessType = Enum.AccessModifierType.Allow end
		end
		local ids = {}
		for listener, ears in people do
			local muted = self.muted[listener]
			if listener ~= speaker and Voice.hears(says, ears, teamRound, self.folds[speaker.UserId .. ":" .. listener.UserId] ~= nil,
				muted and (muted.all or muted[tostring(speaker.UserId)])) then table.insert(ids, listener.UserId) end
		end
		table.sort(ids)
		local heard = table.concat(ids, ",")
		if heard ~= mic.heard then
			mic.heard = heard
			table.insert(ids, speaker.UserId) -- (their own mic button may listen to it too; VoiceOut never plays you yourself)
			if device then device:SetUserIdAccessList(ids) end
		end
	end
end

-- Has this player a microphone Roblox lets them use? Studio: yes, so the buttons can be seen.
function Voice.check(player)
	local ok, on = pcall(function() return game:GetService("VoiceChatService"):IsVoiceEnabledForUserIdAsync(player.UserId) end)
	on = game:GetService("RunService"):IsStudio() or ok and on == true
	if player.Parent == Players then player:SetAttribute("VoiceOn", on or nil) end
	return on
end

return Voice
