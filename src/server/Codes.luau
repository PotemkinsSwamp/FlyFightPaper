-- Creator codes (Alan 2026-12-30, docs/systems/economy-and-shop.md "Creator codes"): the shop's Codes page. One code per
-- player, ever, whoever's it is (the save's extensions.code). The codes are in the game's live settings (Creator Hub > Configs,
-- key "codes"), written { "THECODE": true }; false: made, but not on. They change without a publish, only the server reads them,
-- and none is ever written in this repo. A code lasts three weeks from the first time a real player uses it.
local RunService = game:GetService("RunService")
local Codes = {}
local LASTS = 21 * 86400
local TRIES, WINDOW = 5, 60 -- tries a player gets in this many seconds
local listed -- (nil until the live settings have come in)
local tries = setmetatable({}, { __mode = "k" })

-- Capital letters, spaces and dashes don't matter.
function Codes.clean(text)
	return type(text) == "string" and #text <= 60 and (text:upper():gsub("[^%w]", "")) or ""
end
function Codes.read(value)
	local found = {}
	if type(value) ~= "table" then return found end
	for code, on in value do
		if type(on) == "boolean" and Codes.clean(code) ~= "" then found[Codes.clean(code)] = on end
	end
	return found
end
function Codes.take(value)
	listed = Codes.read(value)
	if RunService:IsStudio() then listed.TEST = true end -- (a practice code, Studio only)
end

local ok, store = pcall(function() return not RunService:IsStudio() and game:GetService("DataStoreService"):GetDataStore("CreatorCodes") or nil end)
Codes.store = ok and store or nil
-- When the code was first used; begin: it begins now if it hasn't.
local function firstUse(code, begin, now)
	if not Codes.store then return now end
	if not begin then return Codes.store:GetAsync(code) or now end
	return Codes.store:UpdateAsync(code, function(old) return old or now end)
end

-- used: this player's code from their save. begin: false for the owner, testers and creators, whose tries don't start the weeks.
-- Returns the code when the player may have the gift, or nil and what to tell them. Yields.
function Codes.check(player, text, used, begin, now)
	if used then return nil, "You've already gotten your creator code gift." end
	local mine = tries[player] or {}
	while mine[1] and now - mine[1] >= WINDOW do table.remove(mine, 1) end
	if #mine >= TRIES then return nil, "Too many tries. Wait a minute." end
	table.insert(mine, now)
	tries[player] = mine
	if not listed then return nil, "Codes are busy. Try again soon." end
	local code = Codes.clean(text)
	if listed[code] == nil then return nil, "No such code. Check the spelling." end
	if listed[code] == false then return nil, "This code isn't on right now." end
	local fine, first = pcall(firstUse, code, begin, now)
	if not fine or type(first) ~= "number" then return nil, "Codes are busy. Try again soon." end
	if now - first >= LASTS then return nil, "This code has ended." end
	return code
end

return Codes
