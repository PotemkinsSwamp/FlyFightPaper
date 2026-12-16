-- A pilot's card (Alan 2026-12-16, docs/plan/PLAYER-INTERACTION-PLAN.md piece 3): tap a name on the report card or the
-- standings. It shows their mini profile (rank, level, this match) and what you can do to them: Challenge and Bounty. The
-- fold cam's two buttons open the same things for the pilot who folded you. The buy note's paper (PartBuyNote): a cream
-- sheet, the name on a pinned blue strip, each line on a pinned notebook slip, the buttons on paper strips.
-- who = { id, name, level, prestige, kills, assists, deaths }: id is the plane's name in workspace.Planes.
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Ranks = require(Root.Shared.Ranks)
local Economy = require(Root.Generated.Economy)
local PaperUI = require(script.Parent.PaperUI)
local NameLine = require(script.Parent.NameLine)
local Audio = require(script.Parent.Audio)
local Report = require(script.Parent.Report)

local PilotCard = {}
local player = Players.LocalPlayer
local W, SLIP, GAP, TOP = 1100, 92, 22, 140 -- the sheet's width; a slip's height, the gap between them, the first one's top
local WHITE, RED = Color3.new(1, 1, 1), Color3.fromRGB(170, 30, 30)
local cover, sheet, note

local function paper(name, id, x, y, w, h, turn)
	local shade = PaperUI.image(note, name .. "Shadow", id, x + 4, y + 6, w, h, turn)
	shade.ScaleType, shade.ImageColor3, shade.ImageTransparency = Enum.ScaleType.Stretch, Color3.new(0, 0, 0), 0.8
	local piece = PaperUI.image(note, name, id, x, y, w, h, turn)
	piece.ScaleType = Enum.ScaleType.Stretch
	return piece
end

function PilotCard.isOpen() return cover ~= nil and cover.Visible end
function PilotCard.close() if cover then cover.Visible = false end end

-- A fresh sheet h tall, the title (NameLine parts) on the blue strip, the X in its usual corner.
local function open(h, title)
	if not cover then
		cover, sheet = PaperUI.screen(player:WaitForChild("PlayerGui"), "PilotCard", {})
		cover.Parent.DisplayOrder = 19 -- over the report card and the fold cam, under the buy note
		local catch = Instance.new("TextButton") -- (an overlay catches every tap: only its own buttons leave it)
		catch.Name, catch.Text, catch.AutoButtonColor, catch.BackgroundTransparency = "Catch", "", false, 1
		catch.Size, catch.ZIndex, catch.Parent = UDim2.fromScale(1, 1), 0, cover
	end
	if note then note:Destroy() end
	note = PaperUI.image(sheet, "Note", Assets.ingame.prizePaper, (PaperUI.W - W) / 2, (PaperUI.H - h) / 2, W, h)
	note.ScaleType, note.SliceCenter, note.SliceScale = Enum.ScaleType.Slice, Rect.new(93, 93, 931, 379), W / 1024
	Instance.new("UIScale", note).Scale = PaperUI.isPhone() and 1.35 or 1
	local plate = paper("Plate", Assets.mainmenu.strip.blue, (W - 760) / 2, -34, 760, 118, -1.5)
	local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(plate, "Name", "", 70, 10, 620, 92, 62)))
	words.TextColor3, words.TextXAlignment = WHITE, Enum.TextXAlignment.Center
	NameLine.draw(words, title, 600)
	PaperUI.button(note, "Close", Assets.mainmenu.boxRed, "X", W - 120, 40, 68, 68, 2, PilotCard.close, 42)
	cover.Visible = true
	Audio.opened()
end
local function slip(i, text, colour)
	local y = TOP + (i - 1) * (SLIP + GAP)
	local piece = paper("Slip" .. i, Assets.hud.slip, (W - 820) / 2 + (i % 2 == 1 and -6 or 6), y, 820, SLIP, i % 2 == 1 and -0.8 or 0.7)
	PaperUI.image(piece, "Pin", Assets.hud.pinRed, 14, -10, 42, 42)
	local words = PaperUI.loud(PaperUI.words(piece, "Words", text, 90, 8, 690, SLIP - 16, 50))
	words.TextXAlignment, words.TextColor3 = Enum.TextXAlignment.Center, colour or PaperUI.INK
	PaperUI.fitWords(words, 690)
	return words, y + SLIP + GAP
end
local function strip(name, colour, text, x, y, w, press, size)
	return PaperUI.button(note, name, Assets.mainmenu.strip[colour], text, x, y, w, 100, 0, press, size or 50)
end
local function count(n, one, many) return string.format("%d %s", n, n == 1 and one or many) end

-- What the local player may do to this pilot right now. The server decides again (RoundRuntime).
local function rivalTo(id)
	if Root:GetAttribute("WinnersMoment") or Root:GetAttribute("VoteOpen") then return nil end -- (the round is over)
	local planes = workspace:FindFirstChild("Planes")
	local mine, theirs = planes and planes:FindFirstChild(tostring(player.UserId)), planes and planes:FindFirstChild(id)
	if not mine or not theirs or mine == theirs then return nil end
	local team = mine:GetAttribute("Team") or ""
	return (team == "" or theirs:GetAttribute("Team") ~= team) and theirs or nil
end
function PilotCard.canBounty(id)
	local plane = rivalTo(id)
	return plane ~= nil and not plane:GetAttribute("Bounty") and player:GetAttribute("BountyOk") == true and not player:GetAttribute("BountySet")
		and (player:GetAttribute("Paper") or 0) >= Economy.bounty.min
end
-- (ChallengeOk: the server says you may invite somebody now: in a running round, with no challenge of your own.)
function PilotCard.canChallenge(id) return rivalTo(id) ~= nil and player:GetAttribute("ChallengeOk") == true and player:GetAttribute("ChallengeId") == nil end

function PilotCard.challenge(who)
	PilotCard.close()
	Report.offer("challenge", "tapped")
	Root.RoundAction:FireServer("challenge", who.id)
end

-- Put a bounty on them: steps of 100 with - and +, never typed (Alan: nobody puts down a pile by accident).
function PilotCard.bounty(who)
	local rules = Economy.bounty
	local most = math.min(rules.max, (player:GetAttribute("Paper") or 0) // rules.step * rules.step)
	local amount = math.clamp(300, rules.min, math.max(rules.min, most))
	open(TOP + 2 * (SLIP + GAP) + 150 + 100 + 70, { "Bounty on " .. (who.name or "?") })
	slip(1, "Whoever folds them gets all of it.")
	local _, y = slip(2, "Nobody does? You get it back.")
	local plate = paper("Amount", Assets.hangarShelf.statLabel, (W - 420) / 2, y + 4, 420, 420 * 90 / 313, -1)
	plate.ImageColor3 = Color3.fromRGB(58, 54, 52)
	local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(plate, "Words", "", 0, 0, 420, 420 * 90 / 313, 64)))
	words.Size, words.TextXAlignment, words.TextColor3 = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, Color3.fromRGB(255, 222, 40)
	local function say() words.Text = PaperUI.commas(amount) .. " Paper" end
	local function step(by) amount = math.clamp(amount + by, rules.min, math.max(rules.min, most)); say() end
	PaperUI.button(note, "Less", Assets.mainmenu.boxRed, "-", (W - 420) / 2 - 130, y + 14, 100, 100, -2, function() step(-rules.step) end, 70)
	PaperUI.button(note, "More", Assets.mainmenu.boxRed, "+", (W + 420) / 2 + 30, y + 14, 100, 100, 2, function() step(rules.step) end, 70)
	say()
	strip("Put", "green", "Put it up!", W / 2 - 400, y + 152, 400, function()
		PilotCard.close()
		Root.RoundAction:FireServer("bounty", { target = who.id, amount = amount })
	end)
	strip("Cancel", "red", "Cancel", W / 2 + 60, y + 152, 320, PilotCard.close)
	Report.offer("bounty", "seen")
end

function PilotCard.show(who)
	local rows, me = {}, who.id == tostring(player.UserId)
	if who.level then table.insert(rows, string.format("%s, level %d", Ranks.name(who.level), who.level)) end
	if who.kills then
		table.insert(rows, string.format("This match: %s, %s", count(who.kills, "fold", "folds"), count(who.assists or 0, "assist", "assists")))
	end
	local bounty, challenge = PilotCard.canBounty(who.id), PilotCard.canChallenge(who.id)
	local plane = not me and workspace.Planes:FindFirstChild(who.id)
	local on = plane and plane:GetAttribute("Bounty")
	if on then table.insert(rows, "Bounty on them: " .. PaperUI.commas(on) .. " Paper") end
	local voice = not me and who.id ~= nil and player:GetAttribute("VoiceOn") == true
	local buttons = (bounty or challenge or voice) and 130 or 0
	open(TOP + #rows * (SLIP + GAP) + buttons + 50, { who.level and { level = who.level, prestige = who.prestige } or "", " " .. (who.name or "?") })
	local y = TOP
	for i, text in rows do local _; _, y = slip(i, text, text:find("^Bounty") and RED or nil) end
	local row = {}
	if challenge then table.insert(row, { "Challenge", "green", "Challenge", function() PilotCard.challenge(who) end }) end
	if bounty then table.insert(row, { "Bounty", "yellow", "Bounty", function() PilotCard.bounty(who) end }) end
	-- (the server keeps the list: RoundRuntime, VoiceService. A bot's card has it too, or it would show who is a bot)
	if voice then
		local muted = (player:GetAttribute("Muted") or ""):find("," .. who.id .. ",", 1, true) ~= nil
		table.insert(row, { "Mute", muted and "blue" or "red", muted and "Unmute" or "Mute", function()
			PilotCard.close()
			Root.RoundAction:FireServer("mute", { id = who.id, on = not muted })
		end })
	end
	local w, gap = #row == 3 and 300 or 360, #row == 3 and 20 or 40
	for i, each in row do strip(each[1], each[2], each[3], (W - #row * w - (#row - 1) * gap) / 2 + (i - 1) * (w + gap), y + 10, w, each[4]) end
	Report.offer("pilot card", "seen")
end

return PilotCard
