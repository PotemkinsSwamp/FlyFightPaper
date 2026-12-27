-- A note over the main menu (Alan 2026-12-04): missions the game paid without a Claim! (a day or week ran out, or the
-- game closed first), and, once a visit, earned chests still waiting in the Hangar. The planner's yellow note paper.
local Assets = require(game.ReplicatedStorage.FlyFightPaper.Shared.UIAssets)
local Looks = require(game.ReplicatedStorage.FlyFightPaper.Shared.LooksRules)
local PaperUI = require(script.Parent.PaperUI)
local MissionsScreen = require(script.Parent.MissionsScreen)
local PartBuyNote = require(script.Parent.PartBuyNote)
local Capsule = require(game.ReplicatedStorage.FlyFightPaper.Shared.Capsule)

local RewardNotice = {}
local CHESTS = { "paper", "sticker", "blue_ribbon", "golden_star" } -- earned stock, cheapest first
local MISSION_CHESTS = { "sticker", "blue_ribbon" } -- a mission reward's chest keys ("paper" there is Paper, not a chest)

local kept, waitingTold, gui, note = {}, false, nil, nil
local creditTold = false
local capsuleTold -- the beta time capsule's goals already done or told this visit, by id (nil until the first save is seen)

-- The time capsule's goals done since the last look (Alan 2026-12-12: "reuse the small note"): the lines to show, or nil.
local function capsuleLines(profile)
	if not profile then return nil end
	local rows, done = Capsule.progress(profile.capsule)
	local fresh = {}
	local first = capsuleTold == nil
	capsuleTold = capsuleTold or {}
	for _, row in rows do
		if row.done and not capsuleTold[row.id] and not first then table.insert(fresh, row.text) end
		capsuleTold[row.id] = row.done or nil -- (a goal undone again, Studio's "Start over", can be told again)
	end
	if #fresh == 0 then return nil end
	local lines = { "Time capsule: " .. done .. " of " .. #rows .. " done!" }
	-- The note's paper holds three lines (never stretched): several goals from one match share the middle one.
	table.insert(lines, "Done: " .. fresh[1] .. (#fresh > 1 and (", and " .. #fresh - 1 .. " more") or ""))
	if done == #rows then
		table.insert(lines, "It's sealed in your hangar until the full game comes out.")
	else
		table.insert(lines, "See what is left: Hangar > Customize > Skins > Secret.")
	end
	return lines
end

-- "Sticker chest", "2 Sticker chests", "1 Sticker chest, 1 Blue Ribbon chest"; and how many chests in all.
local function chestWords(counts, numbered)
	local parts, total = {}, 0
	for _, base in CHESTS do total += counts[base] or 0 end
	for _, base in CHESTS do
		local n = counts[base] or 0
		if n > 0 then
			local name = Looks.chest(base).name:gsub(" Treasure Chest$", "")
			table.insert(parts, ((numbered or n ~= total) and (n .. " ") or (n > 1 and (n .. " ") or "")) .. name .. (n > 1 and " chests" or " chest"))
		end
	end
	return table.concat(parts, ", "), total
end

local function show(lines)
	if not gui then
		local playerGui = RewardNotice.playerGui or game.Players.LocalPlayer:WaitForChild("PlayerGui") -- (a stand-in: Studio renders)
		local cover, sheet = PaperUI.screen(playerGui, "RewardNotice", {})
		cover.Parent.DisplayOrder, cover.BackgroundTransparency = 20, 1 -- no dimming (Alan 2026-12-04), only a tap catcher
		local blocker = Instance.new("TextButton")
		blocker.Name, blocker.Text, blocker.BackgroundTransparency, blocker.AutoButtonColor = "Blocker", "", 1, false
		blocker.Size, blocker.ZIndex, blocker.Parent = UDim2.fromScale(1, 1), 0, cover -- (under the note: its OK takes taps)
		gui = { cover = cover, sheet = sheet }
	end
	if note then note:Destroy() end
	local h
	note, h = MissionsScreen.note(gui.sheet, 1300)
	-- A phone: the same note 1.4 times as big, so its words are a readable size (17 px tall before; the screen has the room).
	if PaperUI.isPhone() then
		note.AnchorPoint, note.Position = Vector2.new(0.5, 0.5), UDim2.fromOffset(PaperUI.W / 2, PaperUI.H / 2)
		Instance.new("UIScale", note).Scale = 1.4
	end
	local step = (h - 150) / #lines -- the lines spread evenly above the button
	for i, line in lines do
		local label = PaperUI.words(note, "Line" .. i, line, 50, 26 + (i - 1) * step, 1200, step, i == 1 and 64 or 50)
		label.TextXAlignment = Enum.TextXAlignment.Center
		if i == 1 then PaperUI.loud(label) end
	end
	PaperUI.button(note, "OK", Assets.hangar.buttonGreen, "OK", 500, h - 120, 300, 96, -1, function()
		gui.cover.Visible = false
	end, 60)
	gui.cover.Visible = true
	require(script.Parent.Audio).opened()
end

-- Missions paid without a Claim! (the profile's `kept`, sent once by the server): held until the main menu shows.
function RewardNotice.keep(rewards)
	for _, reward in rewards do table.insert(kept, reward) end
end

function RewardNotice.showing() return gui ~= nil and gui.cover.Visible or PartBuyNote.isOpen() end

-- Called when the main menu shows: the kept rewards first, then (once a visit) the chests waiting in the Hangar.
function RewardNotice.offer(profile)
	if RewardNotice.showing() then return end
	-- Plane parts became free: whoever had bought some is told once what they got back (PartUpgrades.credit).
	local credit = profile and profile.credit
	if credit and not creditTold and not profile.lessons.tipCredit then
		creditTold = true
		PartBuyNote.paidBack(credit, function() game.ReplicatedStorage.FlyFightPaper.RoundAction:FireServer("lessonDone", "tipCredit") end)
		return
	end
	if #kept > 0 then
		local paper, xp, chests = 0, 0, {}
		for _, reward in kept do
			paper += reward.paper or 0
			xp += reward.xp or 0
			for _, base in MISSION_CHESTS do chests[base] = (chests[base] or 0) + (reward[base] or 0) end
		end
		local parts = {}
		if paper > 0 then table.insert(parts, "+" .. PaperUI.commas(paper) .. " Paper") end
		if xp > 0 then table.insert(parts, "+" .. PaperUI.commas(xp) .. " XP") end
		local words, count = chestWords(chests)
		if count > 0 then table.insert(parts, words) end
		local many = #kept > 1
		local lines = { many and "You didn't claim some rewards, so we kept them for you." or "You didn't claim a reward, so we kept it for you.",
			"You received: " .. table.concat(parts, ", ") .. "." }
		if count > 0 then
			table.insert(lines, "Tap the chest on the main menu to open " .. (count > 1 and "them" or "it") .. ".")
			waitingTold = true
		end
		kept = {}
		show(lines)
		return
	end
	local capsule = capsuleLines(profile)
	if capsule then
		show(capsule)
	elseif not waitingTold and profile and profile.chests then
		waitingTold = true
		local words, count = chestWords(profile.chests.stock, true)
		if count == 0 then return end
		local one = count == 1
		show({ one and "You have a chest waiting!" or "You have chests waiting!", words,
			"Tap the chest on the main menu to open " .. (one and "it" or "them") .. "." })
	end
end

return RewardNotice
