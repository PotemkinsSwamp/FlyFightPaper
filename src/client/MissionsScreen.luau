-- Missions, the "Mission Planner" (Alan 2026-12-04, docs/decisions/2026-12-04-missions-redo-and-overlays.md): an open
-- spiral planner over the dimmed main menu (or over the live game from the desk), Today on the left page (the three
-- daily missions, a free or paid Swap on each), This week on the right (the day calendar, three weekly missions with a
-- Swap each, the fixed "Finish 15 daily missions"). Built from the approved concept's pieces
-- (.planning/missions/planner/planner-1-swaps.png; places from preview.py, in the concept's pixels; pieces packed by
-- pack.py into assets/ui/planner/ready/, shadows baked in).
-- The missions themselves are made and checked on the server (src/shared/Missions.luau); this only draws them.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Looks = require(Root.Shared.LooksRules)
local Catalog = require(Root.Generated.Catalog)
local PaperUI = require(script.Parent.PaperUI)
local Opening = require(script.Parent.ChestOpening)
local Report = require(script.Parent.Report)
local Rules = require(Root.Shared.Missions)
local MissionsScreen = {}

local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local Config = require(Root.Generated.Missions)
local TIME = Config.time
-- The concept's pixels to the 1920 x 1080 sheet, and a preview word size (Kalam-Bold.ttf in PIL) to a TextSize: Roblox
-- sizes Kalam by its whole line, 1.594 times its letters (docs/workshop/lessons.md).
local K = PaperUI.W / 1672
local function T(size) return size * K * 1.594 end
local PAD = 20 -- shadow room round the shadowed pieces (PlannerLayout.txt)
local PIECES = { -- name = { picture, x, y, w, h, shadowed } (assets/ui/planner/ready/PlannerLayout.txt)
	rowA = { "pieces1", 0, 0, 802, 249, true }, rowB = { "pieces1", 0, 255, 802, 252, true },
	rowC = { "pieces1", 0, 513, 808, 251, true }, daysGrid = { "pieces1", 0, 770, 772, 144 },
	labelGreen = { "pieces2", 0, 0, 439, 191, true }, labelCream = { "pieces2", 445, 0, 460, 135, true },
	swapTab = { "pieces2", 0, 197, 285, 193, true }, claimPaper = { "pieces2", 291, 197, 290, 193, true },
	tickBox = { "pieces2", 587, 197, 147, 149 }, tick = { "pieces2", 740, 197, 149, 146 }, circle = { "pieces2", 0, 396, 210, 137 },
}
local BAR = { empty = { 18, 18, 640, 62 }, outline = { 0, 104, 640, 62 }, fill = { 0, 172, 626, 59 } } -- profile pieces2
local MODES = { FFA = "Free-for-all", TDM = "Team", CONTROL = "Airspace Control" }
local DAYS = { "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun" }
-- Each tier's reward in words, from what the server pays ("100 Paper + 150 XP", "Sticker chest + 1,000 Paper"): written
-- out by hand, two weekly lines went on promising 2,000 Paper after the pay was halved (found 2026-12-18).
local function rewardWords(reward)
	local units = {}
	if reward.sticker then table.insert(units, "Sticker chest") end
	if reward.blue_ribbon then table.insert(units, "Blue Ribbon chest") end
	if reward.paper then table.insert(units, PaperUI.commas(reward.paper) .. " Paper") end
	if reward.xp then table.insert(units, PaperUI.commas(reward.xp) .. " XP") end
	return table.concat(units, " + ")
end
local REWARDS = { fixed = rewardWords(Config.fixed.reward) }
for tier, each in Config.tiers do REWARDS[tier] = rewardWords(each.reward) end
local CHEST = { three_day = "sticker", five_day = "sticker", fixed = "blue_ribbon" }
local PAPER_ONLY = { two_day = true } -- a Paper reward shows the Paper picture, not a chest (Alan 2026-12-04)

local names = {}
for _, list in { Catalog.structures, Catalog.weapons, Catalog.utilities } do
	for _, item in list do names[item.id] = item end
end
local function gearWords(id)
	local item = names[id]
	if not item then return "" end
	return (item.slot and " flying the " or " with the ") .. item.name -- parts are flown, weapons and boosters are used
end
local function count(n, one, many) return n == 1 and one or (PaperUI.commas(n) .. " " .. many) end

-- One mission in plain words: "Fold 12 planes with the Thumbtack Shooter", "In 5 matches, fold 3 before you're folded".
function MissionsScreen.describe(m)
	local n, k = m.count, m.threshold
	local mode = m.mode and m.action ~= "zone_points" and m.action ~= "zone_folds" and (" in " .. MODES[m.mode] .. " matches") or ""
	local gear = m.gear and gearWords(m.gear) or ""
	if m.kind == "feat" then
		local feat = m.feat == "best_life" and ("fold " .. k .. " planes before you're folded")
			or m.feat == "deaths" and ("finish a match folded " .. k .. " times or fewer")
			or ({ folds = "fold %s planes", assists = "get %s assists", damage = "deal %s damage", paper = "earn %s Paper",
				boosts = "collect %s speed boosts", targets = "hit %s paper targets", minutes = "fly for %s minutes",
				matches = "play %s matches", wins = "win %s matches", top3 = "place in the top 3 %s times",
				zone_points = "earn %s zone points", zone_folds = "fold %s planes in the zone" })[m.action]:format(PaperUI.commas(k)) .. " in one match"
		local text = n == 1 and feat or ("In " .. n .. " matches, " .. feat:gsub(" in one match$", ""))
		return (text:gsub("^%l", string.upper)) .. gear .. mode
	end
	local base = ({
		folds = "Fold " .. count(n, "a plane", "planes"), assists = "Get " .. count(n, "an assist", "assists"),
		damage = "Deal " .. PaperUI.commas(n) .. " damage", paper = "Earn " .. PaperUI.commas(n) .. " Paper",
		minutes = "Fly " .. count(n, "a minute", "minutes"), matches = "Play " .. count(n, "a match", "matches"),
		wins = "Win " .. count(n, "a match", "matches"), top3 = n == 1 and "Finish in the top 3" or ("Finish in the top 3 " .. n .. " times"),
		targets = "Hit " .. count(n, "a paper target", "paper targets"), boosts = "Collect " .. count(n, "a speed boost", "speed boosts"),
		zone_points = "Earn " .. PaperUI.commas(n) .. " zone points in Airspace Control",
		zone_folds = "Fold " .. count(n, "a plane", "planes") .. " in the zone",
	})[m.action] or m.action
	return base .. gear .. mode
end

local function goalOf(m) return m.action == "minutes" and m.kind == "total" and m.count * 60 or m.count end
local function finished(m) return m.progress >= goalOf(m) end
-- A mission waiting to be claimed (the desk strip's red "!").
-- How many missions wait to be claimed (the Menu button's red count, MenuController).
function MissionsScreen.waiting(missions)
	if not missions or not missions.daily then return 0 end
	local count = 0
	for _, list in { missions.daily, missions.weekly or {} } do
		for _, m in list do if not m.claimed and finished(m) then count += 1 end end
	end
	return count + (((missions.dailiesDone or 0) >= 15 and not missions.fixedClaimed) and 1 or 0)
end
-- Where a mission stands as the player reads it: done so far, the number to reach, and the bar's fill. Minutes read in
-- minutes; while a match is played a one-match goal shows that match's running count, "5 / 9" (Alan 2026-11-18).
function MissionsScreen.counts(m)
	if m.kind == "feat" and m.count == 1 and m.match and m.progress < 1 then
		return math.floor(m.match), m.threshold, m.match / m.threshold
	end
	local minutes = m.action == "minutes" and m.kind == "total"
	return math.min(minutes and m.progress // 60 or m.progress, m.count), m.count, m.progress / (minutes and m.count * 60 or m.count)
end
local function progressWords(m)
	local now, target = MissionsScreen.counts(m)
	return PaperUI.commas(now) .. " / " .. PaperUI.commas(target) .. (m.kind == "feat" and m.count > 1 and " matches" or "")
end
local function left(seconds)
	local d, h, mins = seconds // 86400, seconds % 86400 // 3600, seconds % 3600 // 60
	if d > 0 then return d .. (d == 1 and " day " or " days ") .. h .. " h" end
	return h > 0 and (h .. " h " .. mins .. " m") or (math.max(1, mins) .. " m")
end

-- A note in prize yellow, w wide, in the middle of a 1920 x 1080 sheet: a mission row's torn paper at its own shape
-- (never stretched), lifted out of the planner. Its words and buttons go on the returned frame (the paper's box).
function MissionsScreen.note(parent, w)
	local row = PIECES.rowA
	local s = w / (row[4] - 2 * PAD)
	local h = (row[5] - 2 * PAD) * s
	local note = Instance.new("Frame")
	note.Name, note.BackgroundTransparency, note.Size = "Note", 1, UDim2.fromOffset(w, h)
	note.Position, note.Parent = UDim2.fromOffset((PaperUI.W - w) / 2, (PaperUI.H - h) / 2), parent
	local paper = Instance.new("ImageLabel")
	paper.Name, paper.BackgroundTransparency, paper.Image, paper.ImageColor3 = "Paper", 1, Assets.planner[row[1]], Color3.fromRGB(255, 236, 150)
	paper.ImageRectOffset, paper.ImageRectSize = Vector2.new(row[2], row[3]), Vector2.new(row[4], row[5])
	paper.Position, paper.Size, paper.Parent = UDim2.fromOffset(-PAD * s, -PAD * s), UDim2.fromOffset(row[4] * s, row[5] * s), note
	return note, h
end

-- api = { claim(list, index), claimAll(), swap(list, index), swapPrice(missions, list, index) -> Paper or nil, openChest(id), back() }
function MissionsScreen.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "MissionsScreen", {}) -- an overlay: the main menu stays behind, dimmed
	cover.Parent.DisplayOrder = 11
	-- It catches every tap, so the menu's buttons behind can't be pressed through it; only its X goes back.
	local blocker = Instance.new("TextButton")
	blocker.Name, blocker.Text, blocker.BackgroundTransparency, blocker.AutoButtonColor = "Blocker", "", 1, false
	blocker.Size, blocker.ZIndex, blocker.Parent = UDim2.fromScale(1, 1), 0, cover
	local art = Assets.planner
	local self = { frame = cover }
	local missions, message = nil, ""
	local layer, z
	-- Claim all is counted as seen once each time the planner is shown with the button on it (Telemetry: "claim all").
	local allShown, allSeen = false, false
	local function countSeen()
		if allShown and cover.Visible and not allSeen then allSeen = true; Report.offer("claim all", "seen") end
	end
	cover:GetPropertyChangedSignal("Visible"):Connect(function() allSeen = false; countSeen() end)

	-- A planner piece at concept (x, y) = its paper's top-left, w wide (concept pixels), keeping its shape. With h: the
	-- paper made shorter by leaving out a band across its middle (its torn top and bottom kept, never squashed). Returns
	-- the paper's box in concept pixels, for centring words on it.
	local function piece(name, x, y, w, h, class)
		local at = PIECES[name]
		local pad = at[6] and PAD or 0
		local s = w / (at[4] - 2 * pad) -- concept pixels per picture pixel
		local full = at[5] - 2 * pad
		local keep = h and math.min(full, h / s) or full
		local parts = keep < full and { { 0, math.floor((keep + 2 * pad) / 2) }, { at[5] - (keep + 2 * pad - math.floor((keep + 2 * pad) / 2)), at[5] } }
			or { { 0, at[5] } }
		local first
		local top = y - pad * s
		z += 1
		for _, rows in parts do
			local label = Instance.new(first and "ImageLabel" or (class or "ImageLabel"))
			label.Name, label.BackgroundTransparency, label.Image, label.ZIndex = name, 1, art[at[1]], z
			label.ImageRectOffset, label.ImageRectSize = Vector2.new(at[2], at[3] + rows[1]), Vector2.new(at[4], rows[2] - rows[1])
			label.Position = UDim2.fromOffset((x - pad * s) * K, top * K)
			label.Size = UDim2.fromOffset(at[4] * s * K, (rows[2] - rows[1]) * s * K)
			label.Parent = first or layer
			if first then label.Position = UDim2.fromOffset(0, (top - (y - pad * s)) * K) end
			first = first or label
			top += (rows[2] - rows[1]) * s
		end
		return { x, y, x + w, y + keep * s }, first
	end
	local function image(name, id, x, y, w, h)
		z += 1
		local label = PaperUI.image(layer, name, id, x * K, y * K, w * K, (h or w) * K)
		label.ZIndex = z
		return label
	end
	-- Words in a box (concept pixels), as big as `size` (a preview size), smaller when they don't fit across.
	-- loud: the cream edge (titles, buttons); quiet words are plain crayon, as the concept writes them.
	local function words(name, text, box, size, align, loud)
		z += 1
		local x0, y0, x1, y1 = box[1] * K, box[2] * K, box[3] * K, box[4] * K
		local label
		if loud then
			label = PaperUI.loud(PaperUI.words(layer, name, text, x0, y0, x1 - x0, y1 - y0, T(size)))
			label.TextXAlignment = Enum.TextXAlignment[align or "Center"]
		else
			label = PaperUI.ink(layer, name, text, x0, y0, x1 - x0, y1 - y0, T(size), Enum.TextXAlignment[align or "Center"])
		end
		label.ZIndex = z
		task.spawn(function()
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = text, PaperUI.font, T(size), 100000
			local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
			if ok and bounds.X > x1 - x0 and label.Parent then label.TextSize = math.floor(T(size) * (x1 - x0) / bounds.X) end
		end)
		return label
	end
	local function inset(b, dx, top, bottom) return { b[1] + dx, b[2] + top, b[3] - dx, b[4] - (bottom or top) } end
	-- The profile card's crayon bar (cream inside, green fill, ink outline), its rounded ends kept at any length.
	local function bar(name, x, y, w, h, fraction)
		local k = h / 62
		for _, layerName in { "empty", "fill", "outline" } do
			local r = BAR[layerName]
			z += 1
			local label = Instance.new("ImageLabel")
			label.Name, label.BackgroundTransparency, label.Image, label.ZIndex = name .. layerName, 1, Assets.profile.pieces2, z
			label.ImageRectOffset, label.ImageRectSize = Vector2.new(r[1], r[2]), Vector2.new(r[3], r[4])
			if layerName == "fill" then
				local share = math.clamp(fraction, 0, 1)
				label.ImageRectSize = Vector2.new(math.max(1, r[3] * share), r[4])
				label.Position = UDim2.fromOffset((x + 7 * w / 640) * K, (y + 2 * k) * K)
				label.Size = UDim2.fromOffset(626 * w / 640 * share * K, 59 * k * K)
				label.Visible = share > 0
				label.Parent = layer
			else
				-- the two rounded ends at their own shape, the middle stretched between them (a Slice reads its
				-- SliceCenter on the whole sheet, not this piece's rect: it drew the wrong rows)
				local e, ew = 68, 68 * k
				for part, cut in { { 0, e, 0, ew }, { e, r[3] - 2 * e, ew, w - 2 * ew }, { r[3] - e, e, w - ew, ew } } do
					local bit = part == 1 and label or label:Clone()
					bit.ImageRectOffset, bit.ImageRectSize = Vector2.new(r[1] + cut[1], r[2]), Vector2.new(cut[2], r[4])
					bit.Position, bit.Size = UDim2.fromOffset((x + cut[3]) * K, y * K), UDim2.fromOffset(cut[4] * K, h * K)
					bit.Parent = layer
				end
			end
		end
	end
	local function button(name, paper, x, y, w, lines, size, loud, callback)
		local box, hit = piece(paper, x, y, w, nil, "ImageButton")
		if callback then
			hit.Activated:Connect(callback)
			PaperUI.tapArea(hit).Activated:Connect(callback)
		else -- switched off: the same paper greyed, its words say why
			hit.ImageColor3, hit.AutoButtonColor = Color3.fromRGB(175, 170, 165), false
		end
		local b = paper == "swapTab" and inset(box, 12, 15, 5) or inset(box, 12, 14)
		for i, line in lines do
			local step = (b[4] - b[2]) / #lines
			words(name .. i, line, { b[1], b[2] + step * (i - 1), b[3], b[2] + step * i }, size, "Center", loud)
		end
	end

	-- One mission line: goal, bar and count, reward; its button (Claim! when done, Swap while open) beside it.
	-- A chest mission's Claim! asks "Skin chest or Trail chest?" and opens it right here, over the planner; no "Later": the
	-- chest is opened there (Alan 2026-12-04).
	local pending -- the chest mission whose Claim! was tapped: { list, index, chest base }
	-- (no dimming of its own: drawn on the sheet, a dimmer showed as a dark box on wide screens; Alan 2026-12-04)
	local choice = Instance.new("TextButton") -- catches the planner's taps while the note is up
	choice.Name, choice.Text, choice.AutoButtonColor, choice.BackgroundTransparency = "ChestChoice", "", false, 1
	choice.Size, choice.ZIndex, choice.Visible, choice.Parent = UDim2.fromOffset(PaperUI.W, PaperUI.H), 2, false, sheet
	local choicePop = PaperUI.mover(choice).scale -- the note pops in like every pop-up
	local note = MissionsScreen.note(choice, 1000)
	local chestPicture = PaperUI.image(note, "Chest", Assets.hangarShelf.chestAtlas, 50, 52, 170, 170)
	local chestName = PaperUI.loud(PaperUI.words(note, "ChestName", "", 250, 18, 700, 78, 72))
	chestName.TextXAlignment = Enum.TextXAlignment.Center
	PaperUI.words(note, "Ask", "Skin chest or Trail chest?", 250, 94, 700, 52, 46).TextXAlignment = Enum.TextXAlignment.Center
	local base
	local function pick(id)
		choice.Visible = false
		api.openChest(id)
	end
	PaperUI.button(note, "Skin", Assets.hangar.buttonGreen, "Skin", 290, 156, 280, 84, -1, function() pick(base) end, 54)
	PaperUI.button(note, "Trail", Assets.hangar.buttonGreen, "Trail", 630, 156, 280, 84, 1, function() pick("trail_" .. base) end, 54)
	local function ask(chest)
		base = chest
		Opening.picture(chestPicture, Looks.chest(chest))
		chestName.Text = Looks.chest(chest).name:gsub(" Treasure Chest$", "") .. " chest!"
		choice.Visible = true
		PaperUI.popUp(function(k) choicePop.Scale = k end)
	end
	self.askChest = ask -- (Studio renders)

	local function action(name, m, list, index, done, claimed, x, y, w, size)
		if claimed then
			words(name .. "Claimed", "Claimed", { x, y + 30, x + w, y + 70 }, size, "Center")
		elseif done then
			local chest = CHEST[list == "fixed" and "fixed" or m and m.tier]
			button(name .. "Claim", "claimPaper", x, y + 2, w, { "Claim!" }, 30, true, function()
				pending = chest and { list, index, chest } or nil
				api.claim(list, index)
			end)
		else
			local price, why
			if m then price, why = api.swapPrice(missions, list, index) end
			if price then
				button(name .. "Swap", "swapTab", x, y, w, { "Swap", price == 0 and "free" or (PaperUI.commas(price) .. " Paper") }, size, false,
					function() api.swap(list, index) end)
			elseif why == "swap_limit" then -- the swaps are used up: the tab stays, greyed, and says so (Alan's list 2026-12-12)
				button(name .. "Swap", "swapTab", x, y, w, { "No swaps", list == "daily" and "left today" or "left this week" }, size, false)
			end
		end
	end

	local function dailyLeft(now) return left(math.max(0, math.floor((missions.day + 1) * 86400 - now))) end
	local function weeklyLeft(now) return left(math.max(0, math.floor(((missions.week + 1) * 7 - 3) * 86400 - now))) end
	local drawn -- everything the page last showed, as update saw it

	local function draw()
		if layer then layer:Destroy() end
		layer, z = Instance.new("Frame"), 1
		layer.Name, layer.BackgroundTransparency, layer.Size, layer.ZIndex = "Planner", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), 1
		layer.Parent = sheet
		-- the open book in its two pictures (split down the spiral), and the title strip
		local bs = 1475 / 1493
		image("BookLeft", art.bookLeft, 125 - PAD * bs, 100 - PAD * bs, 766 * bs, 887 * bs).ScaleType = Enum.ScaleType.Stretch
		image("BookRight", art.bookRight, 125 + (766 - PAD) * bs, 100 - PAD * bs, 767 * bs, 887 * bs).ScaleType = Enum.ScaleType.Stretch
		local ts = 870 / 2067
		image("Title", art.title, 398 - PAD * ts, -8 - PAD * ts, 2107 * ts, 2107 * ts * 211 / 1024).ScaleType = Enum.ScaleType.Stretch
		local box
		local xb = image("CloseBox", Assets.mainmenu.boxRed, 1466, 70, 86, 86 * 184 / 187)
		local x = Instance.new("ImageButton")
		x.Name, x.BackgroundTransparency, x.Image, x.Size, x.ZIndex = "Close", 1, "", UDim2.fromScale(1, 1), xb.ZIndex
		x.Parent = xb
		x.Activated:Connect(function() api.back() end)
		PaperUI.tapArea(x).Activated:Connect(function() api.back() end)
		words("CloseX", "X", { 1480, 84, 1538, 142 }, 60, "Center", true)

		-- Today
		box = piece("labelGreen", 188, 154, 258, 94)
		words("Today", "Today", inset(box, 22, 12), 64, "Center", true)
		local now = workspace:GetServerTimeNow()
		if missions then
			box = piece("labelCream", 454, 178, 344, 76)
			words("DailyTimer", "New missions in " .. dailyLeft(now), inset(box, 20, 10), 36)
			for i, m in missions.daily do
				local y = ({ 292, 486, 652 })[i] or 652
				local done = finished(m)
				piece(({ "rowA", "rowB", "rowC" })[i] or "rowA", 188, y, 610)
				piece("tickBox", 208, y + 40, 48)
				if done then piece("tick", 206, y + 30, 62) end
				words("Daily" .. i .. "Goal", MissionsScreen.describe(m), { 276, y + 20, 656, y + 64 }, 34, "Left", true)
				local now_, target, fraction = MissionsScreen.counts(m)
				local bw = done and 250 or 276
				bar("Daily" .. i, 275, y + 78, bw, 34, fraction)
				words("Daily" .. i .. "Count", PaperUI.commas(now_) .. " / " .. PaperUI.commas(target) .. (m.kind == "feat" and m.count > 1 and " matches" or ""),
					{ 275 + bw + 10, y + 78, 670, y + 112 }, 26, "Left")
				if not done then words("Daily" .. i .. "Reward", REWARDS[m.tier], { 280, y + 118, 670, y + 152 }, 27, "Left") end
				action("Daily" .. i, m, "daily", i, done, m.claimed, done and 666 or 664, y + (done and 40 or 46), done and 118 or 116, 25)
			end
		end

		-- This week
		box = piece("labelGreen", 883, 150, 312, 94)
		words("ThisWeek", "This week", inset(box, 22, 12), 60, "Center", true)
		-- Claim all (Alan 2026-12-18), beside "This week" while a finished goal that pays at once waits: it takes them
		-- all; a goal whose chest asks Skin or Trail keeps its own Claim! (the rule: Missions.payNow).
		allShown = missions ~= nil and #Rules.payNow(missions) > 0
		if allShown then
			button("ClaimAll", "claimPaper", 1222, 154, 150, { "Claim all" }, 30, true, function()
				Report.offer("claim all", "tapped")
				api.claimAll()
			end)
			countSeen()
		end
		local GX, GY, GW = 892, 248, 612
		local grid = piece("daysGrid", GX, GY, GW)
		local LINES = { 10, 124, 230, 334, 437, 544, 648, 761 } -- the drawn grid's own lines (of 772): cells follow them
		local edge = {}
		for i, v in LINES do edge[i] = GX + v * GW / 772 end
		local today = missions and (missions.day + TIME.monday_offset) % TIME.days_per_week + 1
		for i, day in DAYS do
			words("Day" .. i, day, { edge[i] + 6, grid[2] + 8, edge[i + 1] - 6, grid[2] + 50 }, 32)
			if missions and missions.calendar:sub(i, i) == "1" then
				image("Star" .. i, Assets.results.goldStar, (edge[i] + edge[i + 1]) / 2 - 20, grid[2] + 54, 40)
			end
		end
		if today then
			local cw = edge[today + 1] - edge[today] - 14
			piece("circle", edge[today] + 7, grid[2] + 29 - cw * 137 / 210 / 2, cw)
		end
		if missions then
			local top = grid[4] + 4
			local rows = table.clone(missions.weekly)
			table.insert(rows, false) -- the fixed "Finish 15 daily missions"
			for i, m in rows do
				local y = top + (i - 1) * 122
				local fixed = m == false
				local tier = fixed and "fixed" or m.tier
				local done = fixed and missions.dailiesDone >= 15 or not fixed and finished(m)
				local claimed = fixed and missions.fixedClaimed or not fixed and m.claimed
				piece(({ "rowA", "rowB", "rowC" })[(i - 1) % 3 + 1], 883, y, 659, 119)
				words("Weekly" .. i .. "Goal", fixed and "Finish 15 daily missions" or MissionsScreen.describe(m),
					{ 917, y + 20, 1350, y + 48 }, 27, "Left", true) -- (always clear of Claim!/Swap/Claimed; long goals shrink)
				local fraction = fixed and math.min(missions.dailiesDone, 15) / 15 or select(3, MissionsScreen.counts(m))
				bar("Weekly" .. i, 919, y + 54, 277, 20, fraction)
				words("Weekly" .. i .. "Count", fixed and (math.min(missions.dailiesDone, 15) .. " / 15") or progressWords(m),
					{ 1206, y + 53, 1362, y + 79 }, 23, "Left")
				if PAPER_ONLY[tier] then
					image("Weekly" .. i .. "Paper", Assets.shop.iconPaperSmall, 919, y + 76, 38)
				elseif CHEST[tier] then
					Opening.picture(image("Weekly" .. i .. "Chest", Assets.hangarShelf.chestAtlas, 919, y + 77, 36), Looks.chest(CHEST[tier]))
				end
				words("Weekly" .. i .. "Reward", REWARDS[tier], { 965, y + 79, 1362, y + 105 }, 24, "Left")
				action("Weekly" .. i, (not fixed) and m, fixed and "fixed" or "weekly", fixed and 1 or i, done, claimed, 1374, y + 20, 128, 24)
			end
			box = piece("labelCream", 1018, top + 4 * 122, 390, 54)
			words("WeeklyTimer", "New missions in " .. weeklyLeft(now), inset(box, 20, 8), 27)
		end
		if message ~= "" then words("MissionMessage", message, { 220, 838, 790, 876 }, 24) end
	end

	function self.update(player, profile)
		missions = profile and profile.missions
		message = player:GetAttribute("MenuMessage") or ""
		if pending and missions then -- its claim went through: ask which chest
			local list, index, chest = table.unpack(pending)
			if list == "fixed" and missions.fixedClaimed or list ~= "fixed" and missions[list][index] and missions[list][index].claimed then
				pending = nil
				ask(chest)
			end
		end
		-- An answer comes every few seconds: rebuild only when the page would read differently (countdowns included).
		local now = workspace:GetServerTimeNow()
		local key = HttpService:JSONEncode({ missions or false, message, missions and dailyLeft(now) or "", missions and weeklyLeft(now) or "" })
		if key ~= drawn then drawn = key; draw() end
	end
	function self.open() draw() end
	-- Opened from the desk (Alan 2026-12-04): over the live game, no dimming.
	function self.float(on) cover.BackgroundTransparency = on and 1 or 0.45 end
	draw()
	return self
end

return MissionsScreen
