-- The match scoreboard (Alan's pick 2026-12-16: .planning/scoreboard/c.png, docs/decisions/2026-12-16-scoreboard-of-its-own.md):
-- one cream board, every pilot on a torn strip of their own in two columns of six; a team round has a team per column. Tab,
-- the match strip or "Tap for standings" opens it (Root's StandingsOpen). While it is open the mouse is free and the
-- triggers are off (FlightController, CombatController), the plane flies on and can be hit. Click a pilot: Duel, Bounty
-- and Mute open under their strip, and the strips close up to make room. Between matches it opens too, with the last match's
-- numbers and only Mute and Mute all (Alan 2026-12-16: everyone hears everyone then, and the report card has no buttons).
-- ScoreRows says who stands where and what each button may do. Every paper is one the game already had, recoloured and
-- pieced together (Alan 2026-12-16: "they just need to be recolored and rearranged"); pins only on the title.
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Ranks = require(Root.Shared.Ranks)
local ScoreRows = require(Root.Shared.ScoreRows)
local MatchRules = require(Root.Shared.MatchRules)
local Economy = require(Root.Generated.Economy)
local PaperUI = require(script.Parent.PaperUI)
local PilotCard = require(script.Parent.PilotCard)
local Audio = require(script.Parent.Audio)
local Report = require(script.Parent.Report)
local Touch = require(script.Parent.TouchControls)
local DuelScreens = require(script.Parent.DuelScreens)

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
	tag = { 170, 54, 44 }, beside = 6, plate = { 380, 62, 54 }, muteAll = { 1444, 32, 262, 110, 76 }, close = { 1732, 34, 104 }, foot = { 84, 160, 272, 62, 46 } } -- (nothing to press at the top left: Roblox's own buttons lie there, and Mute all was under them, 2026-12-20)
local TEAMS = { { "Red team", "red", "team:1" }, { "Blue team", "blue", "team:2" } }
local LOOK = { duel = "green", bounty = "yellow", mute = "red" }
local dress = require(script.Parent.TornPaper).dress -- (every paper one the game already had, recoloured)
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

-- A day's mode once decided: the server's places say who stands where (Gold Rush: the winner may have fewer points).
local function byPlace(pilots, results)
	local places, came = {}, {}
	for _, p in results do places[p.actorId] = p.place end
	local list = ScoreRows.sorted(pilots)
	for i, p in list do came[p] = i end
	table.sort(list, function(a, b)
		local x, y = places[a.actorId] or 99, places[b.actorId] or 99
		if x ~= y then return x < y end
		return came[a] < came[b]
	end)
	local columns = { {}, {} }
	for i, p in list do
		local column = columns[i > ROWS and 2 or 1]
		if #column < ROWS then table.insert(column, { pilot = p, place = i }) end
	end
	return columns
end

function Scoreboard.start()
	local me = tostring(player.UserId)
	local cover, sheet = PaperUI.screen(player:WaitForChild("PlayerGui"), "Scoreboard", {})
	cover.Parent.DisplayOrder, cover.BackgroundTransparency = 8, 0.6 -- over the Menu button, under the menus and the notices
	frame(cover, "Catch", 0, 0, 0, 0, "TextButton").Size = UDim2.fromScale(1, 1) -- (a tap beside the board does nothing: only the X, Tab and the match strip close it)
	cover.Catch.ZIndex = 0

	local M, ui, render -- the sizes in use, and the pieces drawn with them
	local onPhone, rows = nil, ROWS
	local state = { snap = nil, picked = nil }
	local function close() Root:SetAttribute("StandingsOpen", nil) end
	local function planeOf(id) local planes = workspace:FindFirstChild("Planes"); return planes and planes:FindFirstChild(id) end
	local function muted(id) return (player:GetAttribute("Muted") or ""):find("," .. id .. ",", 1, true) ~= nil end

	-- What a pilot wears beside their name: the first that fits (FlightHUD's marks over the planes, the same order).
	local function tagOf(id)
		local plane = planeOf(id)
		local bounty = plane and plane:GetAttribute("Bounty") or 0
		if plane and plane:GetAttribute("Wanted") == true then return "tagRed", "WANTED" end
		if bounty > 0 then return "tagGold", "BOUNTY " .. PaperUI.commas(bounty) end
		if player:GetAttribute("DuelWith") == id then return "tagGreen", "DUEL" end
		if player:GetAttribute("RivalId") == id then return "tagPurple", "RIVAL" end
		if muted(id) then return "tagGrey", "MUTED" end
		return nil
	end

	local function makeRow(parent, i)
		local it = { turn = (i + (i - 1) // ROWS) % 4 } -- (two strips with the same tear are never neighbours)
		it.hit = frame(parent, "Row" .. i, 0, 0, M.w, M.h, "TextButton")
		local strip = frame(it.hit, "Strip", M.w / 2, 0, M.w, M.h)
		strip.AnchorPoint, strip.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		it.strip = strip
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
			if not id or id == me or rows < ROWS then return end
			state.picked = state.picked ~= id and id or nil
			if state.picked then Audio.opened(); Report.offer("pilot card", "seen") end
			render()
		end)
		return it
	end

	-- The board for this kind of screen (a window can cross into phone size, so it can be drawn again).
	-- `each`: how many strips a side has room for: a duel's own board (one or two a side) is cut short under them.
	local function build(phone, each)
		onPhone, rows = phone, each or ROWS
		M = table.clone(phone and PHONE or PC)
		local less = (M.bottom - M.top) / ROWS * (ROWS - rows)
		M.bottom -= less
		M.board = { M.board[1], M.board[2], M.board[3], M.board[4] - less - (rows < ROWS and not phone and 60 or 0) } -- (no foot in a duel)
		for _, old in sheet:GetChildren() do if not old:IsA("UIScale") then old:Destroy() end end
		local page = frame(sheet, "Page", 0, phone and 0 or less / 2, 1920, 1080)
		-- (a duel's is too low for one sheet that wide: a sheet a side, under one title)
		for i = 1, rows < ROWS and 2 or 1 do
			local wide = rows < ROWS and M.board[3] / 2 + 8 or M.board[3]
			dress(frame(page, "Board", M.board[1] + (i - 1) * (M.board[3] - wide), M.board[2], wide, M.board[4]), "board", i - 1)
		end
		ui = { rows = {}, plates = {} }
		if not phone then
			local title = frame(page, "Title", 555, 98, 810, 130)
			dress(title, "blue")
			for k, x in { 16, 752 } do PaperUI.image(title, "Pin" .. k, Assets.hud.pinBlue, x, 6, 42, 42) end
			local words = white(say(title, "Words", "SCOREBOARD", 0, 4, 810, 130, 100))
			words.AnchorPoint, words.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 4)
			Instance.new("UIScale", words).Scale = 1.28 -- (letters stop growing at 100)
		end
		for c, x in M.x do
			for _, head in { { "Folds", M.folds }, { "Crashes", M.crashes }, { rows < ROWS and "Damage" or "Points", M.points - (rows < ROWS and 34 or 46) } } do
				say(page, head[1] .. c, head[1], x + head[2] - 70, M.head - 30, 140, 60, M.headSize, nil, 110)
			end
			local plate = frame(page, TEAMS[c][1], x + 8, M.head - M.plate[2] / 2, M.plate[1], M.plate[2])
			dress(plate, TEAMS[c][2])
			ui.plates[c] = { box = plate, words = white(say(plate, "Words", "", 0, 3, M.plate[1], M.plate[2], M.plate[3], nil, M.plate[1] - 50)) }
		end
		for i = 1, rows * 2 do ui.rows[i] = makeRow(page, i) end
		local foot = frame(page, "Foot", M.foot[1], M.foot[2], M.foot[3], M.foot[4])
		dress(foot, "cream")
		foot.Visible = rows == ROWS -- (nobody to pick in a duel)
		say(foot, "Words", Touch.active() and "Tap a pilot" or "Click a pilot", 0, 0, M.foot[3], M.foot[4], M.foot[5], nil, M.foot[3] - 70)
		ui.muteAll = button(page, "MuteAll", "red", "Mute all", M.muteAll[1], M.muteAll[2], M.muteAll[3], M.muteAll[4], function()
			Root.RoundAction:FireServer("mute", { id = "all", on = not player:GetAttribute("MutedAll") })
		end, M.muteAll[5])
		white(ui.muteAll.Label)
		local x = PaperUI.button(page, "Close", Assets.mainmenu.boxRed, "X", M.close[1], M.close[2], M.close[3], M.close[3], 2, close, M.close[3] * 0.9)
		white(x.Label)
		-- The small sheet under the picked pilot.
		ui.under = frame(page, "Under", 0, 0, M.under[1], M.under[2])
		dress(ui.under, "cream")
		ui.nothing = say(ui.under, "Nothing", "On your team", 0, 0, M.under[1], M.under[2], M.name[2])
		ui.buttons = {}
		for _, kind in { "duel", "bounty", "mute" } do
			ui.buttons[kind] = button(ui.under, kind, LOOK[kind], "", 0, (M.under[2] - M.button[2]) / 2, M.button[1], M.button[2], function()
				local who = ui.who
				if not who or ui.off[kind] then return end
				if kind == "duel" then PilotCard.duel(who)
				elseif kind == "bounty" then PilotCard.bounty(who)
				else Root.RoundAction:FireServer("mute", { id = who.id, on = not muted(who.id) }) end
			end, M.button[2] * 0.6)
		end
	end

	-- A duel's own board (Alan 2027-01-01: "you shouldn't see the main match scoreboard"): your side left, as on the strip, with the rounds won.
	local function duelSnap(view)
		local pilots = {}
		for _, p in view.planes do
			table.insert(pilots, { actorId = p.id, displayName = p.bot and "Bot" or p.name, level = p.level, rank = p.rank, prestige = p.prestige,
				kills = p.folds, deaths = p.crashes, contribution = p.damage, teamId = p.side == view.side and "team:1" or "team:2" })
		end
		return { phase = (view.phase == "FIGHT" or view.phase == "SHOWN") and "ACTIVE" or "REST", mode = "TDM", pilots = pilots, size = view.size,
			teams = { ["team:1"] = view.wins[view.side], ["team:2"] = view.wins[3 - view.side] } }
	end

	local function drawRow(it, entry, mine)
		local p = entry.pilot
		it.id = p.actorId
		dress(it.strip, mine and "yellow" or "row", it.turn)
		it.place.Text = tostring(entry.place)
		it.badge.Visible = p.level ~= nil
		if p.level then Ranks.set(it.badge, p.rank, p.prestige) end
		local look, words = tagOf(p.actorId)
		local name = mine and "You" or p.displayName
		local where = not look and "Alone" or (utf8.len(name) or #name) <= M.beside and "Beside" or "Over"
		for _, key in { "Alone", "Beside", "Over" } do
			it[key].Visible = key == where
			if key == where then it[key].Text = name end
		end
		it.tag.Visible = look ~= nil
		if look then
			dress(it.tag, look)
			it.tagWords.Text = words
			it.tagScale.Scale = where == "Over" and 0.9 or 1
			if where == "Over" then it.tag.Position = UDim2.fromOffset(M.name[1], M.h * 0.98 - M.tag[2] * 0.9) else it.besideName() end
		end
		it.kills.Text, it.deaths.Text = tostring(p.kills or 0), tostring(p.deaths or 0)
		it.points.Text = PaperUI.commas(math.floor(p.contribution or 0))
	end

	local function drawUnder(p, mine, teamRound)
		local plane = planeOf(p.actorId)
		local over = state.snap.phase ~= "ACTIVE"
		local actions = ScoreRows.actions({
			over = over, teammate = teamRound and mine ~= nil and mine.teamId == p.teamId, voice = player:GetAttribute("VoiceOn") == true,
			muted = muted(p.actorId), mutedAll = player:GetAttribute("MutedAll") == true,
			duelOk = player:GetAttribute("DuelOk") == true,
			duelWith = player:GetAttribute("DuelWith") == p.actorId, asked = player:GetAttribute("DuelAsked") == p.actorId, saidNo = PilotCard.saidNo(p.actorId),
			bountyOk = player:GetAttribute("BountyOk") == true, bountySet = player:GetAttribute("BountySet") == true,
			theirBounty = plane ~= nil and plane:GetAttribute("Bounty") ~= nil,
			paper = player:GetAttribute("Paper") or 0, least = Economy.bounty.min,
		})
		ui.who, ui.off = { id = p.actorId, name = p.displayName, level = p.level, rank = p.rank, prestige = p.prestige }, {}
		ui.nothing.Visible, ui.nothing.Text = #actions == 0, over and "Match over" or "On your team"
		for _, strip in ui.buttons do strip.Visible = false end
		local w, gap = M.button[1], M.button[3]
		local x = (M.under[1] - #actions * w - (#actions - 1) * gap) / 2 + w / 2
		for _, action in actions do
			local strip = ui.buttons[action.kind]
			ui.off[action.kind] = action.off
			strip.Visible, strip.Label.Text = true, action.words
			strip.Position = UDim2.new(0, x, 0.5, 0)
			dress(strip, action.off and "grey" or action.words == "Unmute" and "blue" or LOOK[action.kind])
			x += w + gap
		end
	end

	function render()
		local snap = state.duel or state.snap
		if not cover.Visible or not snap or not snap.pilots then return end
		local teamRound = MatchRules.teams(snap.mode) and snap.teams ~= nil
		local columns = MatchRules.SPECIAL[snap.mode] and not teamRound and snap.result and byPlace(snap.pilots, snap.result.participants)
			or ScoreRows.columns(snap.pilots, teamRound, me)
		local mine
		for _, p in snap.pilots do if p.actorId == me then mine = p end end
		ui.under.Visible = false
		for c, column in columns do
			local open = false
			for _, entry in column do open = open or entry.pilot.actorId == state.picked end
			local pitch = (M.bottom - M.top - (open and M.under[2] or 0)) / rows
			local y = M.top
			for i = 1, rows do
				local it, entry = ui.rows[(c - 1) * rows + i], column[i]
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
			if state.duel then dress(ui.plates[c].box, c == 1 and "blue" or "red") end
			ui.plates[c].words.Text = (state.duel and (c == 1 and (snap.size > 1 and "Us" or "You") or "Them") or TEAMS[c][1]) .. "  " .. PaperUI.commas(math.floor(teamRound and snap.teams[TEAMS[c][3]] or 0))
		end
		if not ui.under.Visible then state.picked = nil end -- (they left)
		local all = player:GetAttribute("MutedAll") == true
		ui.muteAll.Visible, ui.muteAll.Label.Text = player:GetAttribute("VoiceOn") == true, all and "Unmute all" or "Mute all"
		dress(ui.muteAll, all and "blue" or "red")
	end

	-- Open in a running round, and from the report card until the next one starts (not over the winners' scene), with no menu
	-- or lesson up; anything else puts it away, so the mouse is never left free.
	local OPEN = { ACTIVE = true, RESULTS = true, HANGAR = true }
	local function update()
		state.duel = DuelScreens.view and duelSnap(DuelScreens.view)
		local snap = state.duel or state.snap
		local each = state.duel and snap.size or ROWS
		if each ~= rows then build(onPhone, each) end
		local asked = Root:GetAttribute("StandingsOpen") == true
		local open = asked and player:GetAttribute("InMatch") and snap ~= nil and OPEN[snap.phase] and snap.pilots ~= nil
			and Root:GetAttribute("Cutscene") ~= true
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
	PaperUI.onPhone(function(phone) build(phone, rows); render() end)
	DuelScreens.changed.Event:Connect(update)
	Root:WaitForChild("RoundView").OnClientEvent:Connect(function(snap)
		if state.snap and snap.phase ~= state.snap.phase and (snap.phase == "ACTIVE" or state.snap.phase == "ACTIVE") then close() end -- each round starts and ends with it closed
		state.snap = snap
		update()
	end)
	for _, name in { "StandingsOpen", "OverlayOpen", "TutorialOpen", "Cutscene" } do Root:GetAttributeChangedSignal(name):Connect(update) end
	for _, name in { "VoiceOn", "MutedAll", "Muted", "DuelOk", "DuelWith", "DuelAsked", "DuelNo", "BountySet", "BountyOk", "Paper", "RivalId" } do
		player:GetAttributeChangedSignal(name):Connect(function() render() end)
	end
end

return Scoreboard
