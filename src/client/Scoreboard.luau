-- The match scoreboard (Alan's pick 2026-12-16: .planning/scoreboard/c.png, docs/decisions/2026-12-16-scoreboard-of-its-own.md):
-- one cream board, every pilot on a torn strip of their own in two columns of six; a team round has a team per column. Tab,
-- the match strip or "Tap for standings" opens it (Root's StandingsOpen). While it is open the mouse is free and the
-- triggers are off (FlightController, CombatController), the plane flies on and can be hit. Click a pilot: Challenge, Bounty
-- and Mute open under their strip, and the strips close up to make room.
-- ScoreRows says who stands where and what each button may do; ScoreboardLayout where each piece is on its picture.
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Ranks = require(Root.Shared.Ranks)
local ScoreRows = require(Root.Shared.ScoreRows)
local Economy = require(Root.Generated.Economy)
local PaperUI = require(script.Parent.PaperUI)
local PilotCard = require(script.Parent.PilotCard)
local Layout = require(script.Parent.ScoreboardLayout)
local Audio = require(script.Parent.Audio)
local Report = require(script.Parent.Report)
local Touch = require(script.Parent.TouchControls)
local MARK = require(script.Parent.MatchBoard).COLOURS

local Scoreboard = {}
local player = Players.LocalPlayer
local WHITE = Color3.new(1, 1, 1)
local ROWS = ScoreRows.ROWS

-- Sheet pixels (1920 x 1080). x: each column's left; w: a strip's width; the strips stand between top and bottom; h: a strip;
-- under: the sheet with the buttons. Along a strip: badge, name (left), folds and crashes (middle), points (right end).
-- beside: the longest name (letters) with its tag to the right; a longer one would shrink too far, so its tag goes under it.
-- A phone has no title (the match strip lies there) and no foot, so a strip is a finger high.
local PC = { board = { 101, 118, 1718, 944 }, x = { 148, 976 }, w = 796, top = 284, bottom = 972, h = 88, under = { 742, 112 }, button = { 212, 90, 20 },
	head = 252, headSize = 42, badge = { 122, 64 }, name = { 176, 70 }, folds = 520, crashes = 618, points = 768, number = 62,
	tag = { 140, 44, 36 }, beside = 10, plate = { 330, 52, 46 }, muteAll = { 156, 140, 206, 86, 56 }, close = { 1706, 146, 76 }, foot = { 804, 978, 312, 68, 52 } }
local PHONE = { board = { 48, 10, 1824, 1064 }, x = { 84, 972 }, w = 864, top = 226, bottom = 1040, h = 104, under = { 850, 140 }, button = { 262, 110, 14 },
	head = 192, headSize = 52, badge = { 128, 74 }, name = { 178, 82 }, folds = 560, crashes = 672, points = 836, number = 72,
	tag = { 170, 54, 44 }, beside = 6, plate = { 380, 62, 54 }, muteAll = { 92, 36, 262, 110, 76 }, close = { 1732, 34, 104 }, foot = { 1440, 54, 272, 62, 46 } }
-- (a team's plate is the cream sheet in the team papers' colours)
local TEAMS = { { "Red team", Color3.fromRGB(222, 84, 84), "team:1" }, { "Blue team", Color3.fromRGB(76, 146, 255), "team:2" } }
local LOOK = { challenge = "buttonGreen", bounty = "buttonYellow", mute = "buttonRed" }

-- A paper piece laid over the whole of `holder`; its soft shadow is in the picture, so the picture reaches a little past it.
local function dress(holder, name)
	local at = Layout[name]
	local paper = holder:FindFirstChild("Paper")
	if not paper then
		paper = Instance.new("ImageLabel")
		paper.Name, paper.BackgroundTransparency, paper.ZIndex = "Paper", 1, 0
		paper.AnchorPoint, paper.Position, paper.Parent = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), holder
	end
	paper.Image = Assets.scoreboard[at.sheet]
	paper.ImageRectOffset, paper.ImageRectSize = Vector2.new(at.x, at.y), Vector2.new(at.w, at.h)
	paper.Size = UDim2.fromScale(at.w / (at.w - 2 * at.pad), at.h / (at.h - 2 * at.pad))
	return paper
end
local function frame(parent, name, x, y, w, h, class)
	local box = Instance.new(class or "Frame")
	box.Name, box.BackgroundTransparency, box.BorderSizePixel = name, 1, 0
	box.Position, box.Size, box.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), parent
	if class == "TextButton" then box.Text, box.AutoButtonColor = "", false end
	return box
end
-- Words in a box, centred unless `align`, smaller when they would not fit `room`.
local function say(parent, name, text, x, y, w, h, size, align, room)
	local label = PaperUI.words(parent, name, text, x, y, w, h, size)
	label.TextXAlignment = align or Enum.TextXAlignment.Center
	PaperUI.fitWords(label, room or w)
	return label
end
local function white(label)
	label.TextColor3 = WHITE
	return PaperUI.blackOutline(PaperUI.loud(label))
end
local function button(parent, name, look, text, x, y, w, h, press, size)
	local strip = PaperUI.button(parent, name, "", text, x, y, w, h, 0, press, size)
	dress(strip, look)
	return strip
end

function Scoreboard.start()
	local me = tostring(player.UserId)
	local cover, sheet = PaperUI.screen(player:WaitForChild("PlayerGui"), "Scoreboard", {})
	cover.Parent.DisplayOrder, cover.BackgroundTransparency = 8, 0.6 -- over the Menu button, under the menus and the notices
	frame(cover, "Catch", 0, 0, 0, 0, "TextButton").Size = UDim2.fromScale(1, 1) -- (a tap beside the board does nothing: only the X, Tab and the match strip close it)
	cover.Catch.ZIndex = 0

	local M, ui, render -- the sizes in use, and the pieces drawn with them
	local state = { snap = nil, picked = nil, asked = {}, matchId = nil }
	local function close() Root:SetAttribute("StandingsOpen", nil) end
	local function planeOf(id) local planes = workspace:FindFirstChild("Planes"); return planes and planes:FindFirstChild(id) end
	local function muted(id) return (player:GetAttribute("Muted") or ""):find("," .. id .. ",", 1, true) ~= nil end

	-- What a pilot wears beside their name: the first that fits (FlightHUD's marks over the planes, the same order).
	local function tagOf(id)
		local plane = planeOf(id)
		local bounty = plane and plane:GetAttribute("Bounty") or 0
		if plane and plane:GetAttribute("Wanted") == true then return "tagRed", "WANTED" end
		if bounty > 0 then return "tagGold", "BOUNTY " .. PaperUI.commas(bounty) end
		if player:GetAttribute("ChallengeId") == id then return "tagGrey", "CHALLENGE", MARK.challenge:Lerp(WHITE, 0.25) end
		if player:GetAttribute("RivalId") == id then return "tagPurple", "RIVAL" end
		if muted(id) then return "tagGrey", "MUTED" end
		return nil
	end

	local function makeRow(parent, i)
		local it = { paper = "row" .. ((i * 2 + i // 7) % 5 + 1) } -- (two strips with the same tear are never neighbours)
		it.hit = frame(parent, "Row" .. i, 0, 0, M.w, M.h, "TextButton")
		local strip = frame(it.hit, "Strip", M.w / 2, 0, M.w, M.h)
		strip.AnchorPoint, strip.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		it.strip = strip
		local pin = M.h * 0.3
		PaperUI.image(strip, "Pin", Assets.hud.pinRed, 4, -4, pin, pin)
		it.place = PaperUI.loud(say(strip, "Place", "", 16, 0, M.badge[1] - M.badge[2] / 2 - 20, M.h, M.number))
		it.badge = Ranks.badge(1, 0)
		it.badge.AnchorPoint, it.badge.Position, it.badge.Size, it.badge.Parent = Vector2.new(0.5, 0.5), UDim2.new(0, M.badge[1], 0.5, 0), UDim2.fromOffset(M.badge[2], M.badge[2]), strip
		-- Three places a name can stand: alone, with a tag to its right, and (a long one) over its tag. fitWords keeps a label's
		-- room for good, so each has a label of its own.
		local x, room = M.name[1], M.folds - 44 - M.name[1]
		local function name(key, y, h, size, w) it[key] = PaperUI.loud(say(strip, key, "", x, y, w, h, size, Enum.TextXAlignment.Left)) end
		name("Alone", 0, M.h, M.name[2], room)
		name("Beside", 0, M.h, M.name[2], room - M.tag[1] - 10)
		name("Over", 0, M.h * 0.56, M.name[2] * 0.74, room)
		it.tag = frame(strip, "Tag", 0, 0, M.tag[1], M.tag[2])
		it.tagScale = Instance.new("UIScale", it.tag)
		it.tagWords = PaperUI.loud(say(it.tag, "Words", "", 0, 0, M.tag[1], M.tag[2], M.tag[3], nil, M.tag[1] - 20))
		-- The tag stands right after the name (a label's size on screen is known a moment after its words change).
		it.besideName = function()
			if it.Beside.AbsoluteSize.Y == 0 then return end
			local wide = it.Beside.TextBounds.X * it.Beside.Size.Y.Offset / it.Beside.AbsoluteSize.Y
			it.tag.Position = UDim2.fromOffset(x + math.min(wide, room - M.tag[1] - 10) + 10, (M.h - M.tag[2]) / 2)
		end
		it.Beside:GetPropertyChangedSignal("TextBounds"):Connect(function() if it.Beside.Visible then it.besideName() end end)
		it.kills = PaperUI.loud(say(strip, "Folds", "", M.folds - 40, 0, 80, M.h, M.number))
		it.deaths = PaperUI.loud(say(strip, "Crashes", "", M.crashes - 40, 0, 80, M.h, M.number))
		it.points = PaperUI.loud(say(strip, "Points", "", M.points - 130, 0, 130, M.h, M.number, Enum.TextXAlignment.Right, 112))
		it.hit.Activated:Connect(function()
			local id = it.id
			if not id or id == me then return end
			state.picked = state.picked ~= id and id or nil
			if state.picked then Audio.opened(); Report.offer("pilot card", "seen") end
			render()
		end)
		return it
	end

	-- The board for this kind of screen (a window can cross into phone size, so it can be drawn again).
	local function build(phone)
		M = phone and PHONE or PC
		for _, old in sheet:GetChildren() do if not old:IsA("UIScale") then old:Destroy() end end
		local board = frame(sheet, "Board", M.board[1], M.board[2], M.board[3], M.board[4])
		-- The board's picture is two tiles; each reaches past the paper by the shadow's room, like every piece.
		local left, right = Layout.board1, Layout.board2
		local wide, tall = left.w + right.w - 2 * left.pad, left.h - 2 * left.pad -- (the paper itself)
		for k, at in { left, right } do
			local tile = Instance.new("ImageLabel")
			tile.Name, tile.BackgroundTransparency, tile.ZIndex, tile.Image = "Tile" .. k, 1, 0, Assets.scoreboard[at.sheet]
			tile.ImageRectOffset, tile.ImageRectSize = Vector2.new(at.x, at.y), Vector2.new(at.w, at.h)
			tile.Position = UDim2.fromScale((k == 1 and -left.pad or left.w - left.pad) / wide, -left.pad / tall)
			tile.Size, tile.Parent = UDim2.fromScale(at.w / wide, at.h / tall), board
		end
		ui = { rows = {}, plates = {} }
		if not phone then
			local title = frame(sheet, "Title", 555, 98, 810, 130)
			dress(title, "title")
			local words = white(say(title, "Words", "SCOREBOARD", 0, 4, 810, 130, 100))
			words.AnchorPoint, words.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 4)
			Instance.new("UIScale", words).Scale = 1.28 -- (letters stop growing at 100)
		end
		for c, x in M.x do
			for _, head in { { "Folds", M.folds }, { "Crashes", M.crashes }, { "Points", M.points - 46 } } do
				say(sheet, head[1] .. c, head[1], x + head[2] - 70, M.head - 30, 140, 60, M.headSize, nil, 110)
			end
			local plate = frame(sheet, TEAMS[c][1], x + 8, M.head - M.plate[2] / 2, M.plate[1], M.plate[2])
			dress(plate, "under").ImageColor3 = TEAMS[c][2]
			ui.plates[c] = { box = plate, words = white(say(plate, "Words", "", 0, 3, M.plate[1], M.plate[2], M.plate[3], nil, M.plate[1] - 50)) }
		end
		for i = 1, ROWS * 2 do ui.rows[i] = makeRow(sheet, i) end
		local foot = frame(sheet, "Foot", M.foot[1], M.foot[2], M.foot[3], M.foot[4])
		dress(foot, "foot")
		say(foot, "Words", Touch.active() and "Tap a pilot" or "Click a pilot", 0, 0, M.foot[3], M.foot[4], M.foot[5], nil, M.foot[3] - 70)
		ui.muteAll = button(sheet, "MuteAll", "buttonRed", "Mute all", M.muteAll[1], M.muteAll[2], M.muteAll[3], M.muteAll[4], function()
			Root.RoundAction:FireServer("mute", { id = "all", on = not player:GetAttribute("MutedAll") })
		end, M.muteAll[5])
		white(ui.muteAll.Label)
		ui.muteAll.Label.Position = UDim2.fromOffset(M.muteAll[3] * 0.04, 4) -- (clear of its pin)
		local x = PaperUI.button(sheet, "Close", Assets.mainmenu.boxRed, "X", M.close[1], M.close[2], M.close[3], M.close[3], 2, close, M.close[3] * 0.9)
		white(x.Label)
		-- The small sheet under the picked pilot.
		ui.under = frame(sheet, "Under", 0, 0, M.under[1], M.under[2])
		dress(ui.under, "under")
		ui.nothing = say(ui.under, "Nothing", "On your team", 0, 0, M.under[1], M.under[2], M.name[2])
		ui.buttons = {}
		for _, kind in { "challenge", "bounty", "mute" } do
			ui.buttons[kind] = button(ui.under, kind, LOOK[kind], "", 0, (M.under[2] - M.button[2]) / 2, M.button[1], M.button[2], function()
				local who = ui.who
				if not who or ui.off[kind] then return end
				if kind == "challenge" then
					state.asked[who.id] = true
					PilotCard.challenge(who)
					render()
				elseif kind == "bounty" then PilotCard.bounty(who)
				else Root.RoundAction:FireServer("mute", { id = who.id, on = not muted(who.id) }) end
			end, M.button[2] * 0.6)
		end
	end

	local function drawRow(it, entry, mine)
		local p = entry.pilot
		it.id = p.actorId
		dress(it.strip, mine and "rowMine" or it.paper)
		it.place.Text = tostring(entry.place)
		it.badge.Visible = p.level ~= nil
		if p.level then Ranks.set(it.badge, p.level, p.prestige) end
		local look, words, tint = tagOf(p.actorId)
		local name = mine and "You" or p.displayName
		local where = not look and "Alone" or (utf8.len(name) or #name) <= M.beside and "Beside" or "Over"
		for _, key in { "Alone", "Beside", "Over" } do
			it[key].Visible = key == where
			if key == where then it[key].Text = name end
		end
		it.tag.Visible = look ~= nil
		if look then
			dress(it.tag, look).ImageColor3 = tint or WHITE
			it.tagWords.Text = words
			it.tagScale.Scale = where == "Over" and 0.9 or 1
			if where == "Over" then it.tag.Position = UDim2.fromOffset(M.name[1], M.h * 0.98 - M.tag[2] * 0.9) else it.besideName() end
		end
		it.kills.Text, it.deaths.Text = tostring(p.kills or 0), tostring(p.deaths or 0)
		it.points.Text = PaperUI.commas(math.floor(p.contribution or 0))
	end

	local function drawUnder(p, mine, teamRound)
		local plane = planeOf(p.actorId)
		local actions = ScoreRows.actions({
			teammate = teamRound and mine ~= nil and mine.teamId == p.teamId, voice = player:GetAttribute("VoiceOn") == true,
			muted = muted(p.actorId), mutedAll = player:GetAttribute("MutedAll") == true,
			challengeOk = player:GetAttribute("ChallengeOk") == true and player:GetAttribute("ChallengeId") == nil,
			challengedBy = player:GetAttribute("ChallengeId") == p.actorId, asked = state.asked[p.actorId],
			bountyOk = player:GetAttribute("BountyOk") == true, bountySet = player:GetAttribute("BountySet") == true,
			theirBounty = plane ~= nil and plane:GetAttribute("Bounty") ~= nil,
			paper = player:GetAttribute("Paper") or 0, least = Economy.bounty.min,
		})
		ui.who, ui.off = { id = p.actorId, name = p.displayName, level = p.level, prestige = p.prestige }, {}
		ui.nothing.Visible = #actions == 0
		for _, strip in ui.buttons do strip.Visible = false end
		local w, gap = M.button[1], M.button[3]
		local x = (M.under[1] - #actions * w - (#actions - 1) * gap) / 2 + w / 2
		for _, action in actions do
			local strip = ui.buttons[action.kind]
			ui.off[action.kind] = action.off
			strip.Visible, strip.Label.Text = true, action.words
			strip.Position = UDim2.new(0, x, 0.5, 0)
			dress(strip, action.off and "buttonGrey" or action.words == "Unmute" and "buttonBlue" or LOOK[action.kind])
			x += w + gap
		end
	end

	function render()
		local snap = state.snap
		if not cover.Visible or not snap or not snap.pilots then return end
		local teamRound = snap.mode ~= "FFA" and snap.teams ~= nil
		local columns = ScoreRows.columns(snap.pilots, teamRound, me)
		local mine
		for _, p in snap.pilots do if p.actorId == me then mine = p end end
		ui.under.Visible = false
		for c, column in columns do
			local open = false
			for _, entry in column do open = open or entry.pilot.actorId == state.picked end
			local pitch = (M.bottom - M.top - (open and M.under[2] or 0)) / ROWS
			local y = M.top
			for i = 1, ROWS do
				local it, entry = ui.rows[(c - 1) * ROWS + i], column[i]
				it.hit.Visible = entry ~= nil
				if entry then
					drawRow(it, entry, entry.pilot.actorId == me)
					it.hit.Position, it.hit.Size = UDim2.fromOffset(M.x[c], y), UDim2.fromOffset(M.w, pitch)
					local picked = entry.pilot.actorId == state.picked
					it.strip.Size = UDim2.fromOffset(M.w + (picked and 14 or 0), M.h) -- (pulled out a little)
					y += pitch
					if picked then
						ui.under.Visible, ui.under.Position = true, UDim2.fromOffset(M.x[c] + (M.w - M.under[1]) / 2, y)
						drawUnder(entry.pilot, mine, teamRound)
						y += M.under[2]
					end
				end
			end
			ui.plates[c].box.Visible = teamRound
			ui.plates[c].words.Text = TEAMS[c][1] .. "  " .. PaperUI.commas(math.floor(teamRound and snap.teams[TEAMS[c][3]] or 0))
		end
		if not ui.under.Visible then state.picked = nil end -- (they left)
		local all = player:GetAttribute("MutedAll") == true
		ui.muteAll.Visible, ui.muteAll.Label.Text = player:GetAttribute("VoiceOn") == true, all and "Unmute all" or "Mute all"
		dress(ui.muteAll, all and "buttonBlue" or "buttonRed")
	end

	-- Open only in a running round with no menu or lesson up; anything else puts it away, so the mouse is never left free.
	local function update()
		local snap = state.snap
		local asked = Root:GetAttribute("StandingsOpen") == true
		local open = asked and player:GetAttribute("InMatch") and snap ~= nil and snap.phase == "ACTIVE" and snap.pilots ~= nil
			and not Root:GetAttribute("TutorialOpen") and not Root:GetAttribute("OverlayOpen")
		if asked and not open then close(); return end -- (that change comes back here)
		if open and not cover.Visible then
			state.picked = nil
			cover.Visible = true
			Audio.opened()
		elseif not open and cover.Visible then
			cover.Visible = false
			PilotCard.close()
		end
		render()
	end
	PaperUI.onPhone(function(phone) build(phone); render() end)
	Root:WaitForChild("RoundView").OnClientEvent:Connect(function(snap)
		if snap.matchId ~= state.matchId then state.matchId, state.asked = snap.matchId, {} end
		if state.snap and snap.phase ~= state.snap.phase then close() end -- each round starts with it closed
		state.snap = snap
		update()
	end)
	for _, name in { "StandingsOpen", "OverlayOpen", "TutorialOpen" } do Root:GetAttributeChangedSignal(name):Connect(update) end
	for _, name in { "VoiceOn", "MutedAll", "Muted", "ChallengeOk", "ChallengeId", "BountySet", "BountyOk", "Paper", "RivalId" } do
		player:GetAttributeChangedSignal(name):Connect(function() render() end)
	end
end

return Scoreboard
