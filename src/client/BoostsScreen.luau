-- Your boosts (Alan 2026-12-19, docs/decisions/2026-12-19-boosts-wait-until-you-use-them.md): a boost you get is kept until
-- you press Use. Here: the page (the main menu's Boosts, or the Menu's in a match) with what is running and every boost you
-- have, and the note a new one brings, "Use now" or "Keep". The papers are the shop's (client/PaperPieces), in the same
-- concept pixels (1672 x 941).
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets).shop
local Commerce = require(Root.Shared.CommerceRules)
local PaperUI = require(script.Parent.PaperUI)
local P = require(script.Parent.PaperPieces)
local Audio = require(script.Parent.Audio)
local Report = require(script.Parent.Report)

local Boosts = {}
local KINDS = {
	xp = { name = "XP", icon = Art.iconClockStar, left = "xpSeconds", forever = "permanentXP" },
	paper = { name = "Paper", icon = Art.iconClockPaper, left = "paperSeconds", forever = "permanentPaper" },
}
local A_ROW, A_PAGE = 5, 10
local me = game.Players.LocalPlayer

-- A save's kept boosts as a list: XP before Paper, short before long.
-- times: a boost on top of a "2x forever" pass makes 3x (Alan 2026-12-30).
function Boosts.list(kept, boosts)
	local list = {}
	for key, n in kept or {} do
		local resource, seconds = Commerce.boostOf(key)
		if resource then table.insert(list, { key = key, resource = resource, seconds = seconds, n = n, times = boosts and boosts[KINDS[resource].forever] and 3 or 2 }) end
	end
	table.sort(list, function(a, b)
		if a.resource ~= b.resource then return a.resource == "xp" end
		return a.seconds < b.seconds
	end)
	return list
end

-- How many boosts wait, in a green circle on a Boosts button (green: ready to use; the red marks are things to collect).
function Boosts.count(strip, size, phoneSize)
	local mark = PaperUI.bang(strip, size, phoneSize)
	mark.BackgroundColor3 = Color3.fromRGB(44, 128, 62)
	local function show()
		local n = me:GetAttribute("KeptBoosts") or 0
		mark.Visible, mark.Bang.Text = n > 0, n > 9 and "9+" or tostring(n)
	end
	me:GetAttributeChangedSignal("KeptBoosts"):Connect(show)
	show()
end

local function clock(seconds)
	seconds = math.max(0, math.ceil(seconds))
	if seconds >= 3600 then return string.format("%d:%02d:%02d", seconds // 3600, seconds % 3600 // 60, seconds % 60) end
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end
local function blocker(cover) -- takes every tap, so nothing behind can be pressed through the page
	local button = Instance.new("TextButton")
	button.Name, button.Text, button.BackgroundTransparency, button.AutoButtonColor = "Blocker", "", 1, false
	button.Size, button.ZIndex, button.Parent = UDim2.fromScale(1, 1), 0, cover
	return button
end
local function title(paper, text, x1)
	P.strip(paper, "Title", "tan", 54, 36, x1, 118, -1)
	P.say(paper.Title, "Words", text, 20, 0, x1 - 74, 82, 50, true)
end
Boosts.blocker, Boosts.title = blocker, title -- (CodeGift's notes are this one's twins)
-- One boost's card, 244 x 206: its clock, what it is, how long it lasts, how many you have.
local function boostCard(parent, boost, i, x, y, tall)
	local kind = KINDS[boost.resource]
	local card = P.card(parent, "Boost_" .. boost.key, i % 2 + 1, x, y, x + 244, y + tall)
	P.fit(P.pic(card, "Icon", kind.icon, 16, 14, 102, 104))
	P.say(card, "Name", boost.times .. "x " .. kind.name, 100, 18, 234, 64, 36, true)
	P.say(card, "Time", Commerce.boostLength(boost.seconds), 100, 62, 234, 106, 33, true)
	if boost.n > 1 then
		local paper = P.strip(card, "Count", "rare", 180, -25, 258, 13, 5)
		local words = P.say(paper, "Words", "x" .. boost.n, 6, 0, 72, 38, 31, true)
		words.TextColor3 = Color3.new(1, 1, 1)
		PaperUI.blackOutline(words)
		paper.ZIndex, words.ZIndex, card.CountShadow.ZIndex = 3, 3, 3
	end
	return card
end

-- api = { use(key), back(), shop() or nil }
function Boosts.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "BoostsScreen", {})
	cover.Parent.DisplayOrder = 12 -- over the Menu's clipboard (11)
	blocker(cover)
	local self = { frame = cover }
	local profile, heard, paper, drawn = nil, 0, nil, nil
	local turned, pressed, ticking = 1, {}, {} -- the page; boost key -> when Use was pressed; a kind -> its running time's words

	local function rest(resource) -- seconds left, counted on from the server's last word
		local boosts = profile and profile.boosts or {}
		local left = boosts[KINDS[resource].left] or 0
		if profile and profile.trying and profile.trying[resource] and not boosts[KINDS[resource].forever] then return left end -- (a free try of the pass: it stands still)
		return left > 0 and math.max(0, left - (os.clock() - heard)) or 0
	end
	local draw
	local pages = 1
	local function turn(by) turned = (turned - 1 + by) % pages + 1; Audio.opened("paper"); draw() end
	require(script.Parent.PageTurn).on(sheet, function() return pages end, turn)
	local function use(boost, button)
		if pressed[boost.key] then return end
		local at = os.clock()
		pressed[boost.key] = at
		button.Words.Text = "Starting"
		api.use(boost.key)
		task.delay(4, function() -- (no answer: Use can be pressed again)
			if pressed[boost.key] == at then pressed[boost.key] = nil; draw() end
		end)
	end
	function draw()
		local list = Boosts.list(profile and profile.keptBoosts, profile and profile.boosts)
		pages = math.max(1, math.ceil(#list / A_PAGE))
		turned = math.min(turned, pages)
		local tall = #list > A_ROW and 846 or 624 -- the paper is as tall as what is on it
		local top = (941 - tall) / 2
		if paper then paper:Destroy() end
		ticking = {}
		paper = P.note(sheet, 130, top, 1542, top + tall, api.back)
		title(paper, "Boosts", 354)
		if api.shop then
			local more = P.button(paper, "GetMore", "yellow", 1000, 36, 1268, 114, api.shop)
			P.say(more, "Words", "Get more", 14, 0, 254, 78, 40, true)
		end
		for i, resource in { "xp", "paper" } do
			local kind, x = KINDS[resource], 54 + (i - 1) * 660
			local card = P.card(paper, "Running_" .. resource, i + 2, x, 136, x + 644, 268)
			P.fit(P.pic(card, "Icon", kind.icon, 22, 14, 128, 118))
			local forever = profile and profile.boosts and profile.boosts[kind.forever]
			local on = rest(resource) > 0
			P.say(card, "Name", (forever and on and "3x " or "2x ") .. kind.name, 136, 16, 350, 116, 48, true)
			P.strip(card, "State", (on or forever) and "green" or "cream", 366, 26, 620, 106)
			local words = P.say(card.State, "Words", on and clock(rest(resource)) .. " left" or forever and "Forever" or "Not running", 16, 0, 238, 80, 40, true)
			if on then ticking[resource] = words end
		end
		P.strip(paper, "Yours", "tan", 54, 290, 340, 350)
		P.say(paper.Yours, "Words", "Your boosts", 18, 0, 268, 60, 38, true)
		local many = pages > 1
		P.strip(paper, "Aside", "cream3", 356, 291, many and 1160 or 1358, 349)
		local said = me:GetAttribute("MenuMessage") or "" -- (the server's answer to a press of Use)
		P.say(paper.Aside, "Words", said ~= "" and said or "Time only runs while you're in the game", 24, 0, many and 780 or 978, 58, 33, true)
		if many then
			local button = P.button(paper, "Turn", "cream2", 1176, 288, 1358, 352, function() turn(1) end)
			P.say(button, "Words", "Page " .. turned .. " of " .. pages, 10, 0, 172, 64, 32, true)
		end
		if #list == 0 then
			P.card(paper, "Empty", 3, 54, 376, 1358, 576)
			P.say(paper.Empty, "Line1", "No boosts waiting", 40, 26, 1264, 98, 46, true)
			P.say(paper.Empty, "Line2", "You get them from the Gift Calendar, the Treasure Map and the shop", 40, 98, 1264, 168, 36, true)
		end
		for i = 1, math.min(A_PAGE, #list - (turned - 1) * A_PAGE) do
			local boost = list[i + (turned - 1) * A_PAGE]
			local card = boostCard(paper, boost, i, 54 + (i - 1) % A_ROW * 265, 376 + (i - 1) // A_ROW * 224, 206)
			local button
			button = P.button(card, "Use", "green", 16, 116, 228, 190, function() use(boost, button) end)
			P.say(button, "Words", pressed[boost.key] and "Starting" or "Use", 10, 0, 202, 74, 42, true)
		end
	end

	-- What is drawn now; the page is laid again only when this changes.
	local function look()
		local parts = { turned, me:GetAttribute("MenuMessage") or "" }
		for _, boost in Boosts.list(profile and profile.keptBoosts, profile and profile.boosts) do table.insert(parts, boost.key .. "x" .. boost.n) end
		for _, resource in { "xp", "paper" } do
			table.insert(parts, tostring(profile and profile.boosts and profile.boosts[KINDS[resource].forever]) .. tostring(rest(resource) > 0))
		end
		return table.concat(parts, "|")
	end
	function self.update(_, new)
		local grew
		if new ~= profile then
			local was = profile and profile.keptBoosts or {}
			for _, resource in { "xp", "paper" } do
				if profile and new and new.boosts and (new.boosts[KINDS[resource].left] or 0) > rest(resource) + 30 then grew = resource end
			end
			profile, heard = new, os.clock()
			for key in pressed do if (new and new.keptBoosts or {})[key] ~= was[key] then pressed[key] = nil end end
		end
		local now = look()
		if now == drawn and not grew then return end
		drawn = now
		draw()
		if grew and cover.Visible then -- one just started: its card swells and settles, with the ding
			Audio.play("ding")
			local scale = Instance.new("UIScale")
			scale.Parent = paper["Running_" .. grew]
			PaperUI.popUp(function(k) scale.Scale = 1 + (k - 1) * 2.5 end)
		end
	end
	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		if not cover.Visible then turned, pressed = 1, {}; return end
		while cover.Visible and cover.Parent do
			for resource, words in ticking do
				if rest(resource) > 0 then words.Text = clock(rest(resource)) .. " left" else self.update(nil, profile); break end
			end
			task.wait(0.25)
		end
	end)
	return self
end

-- ===== "You got a boost!" =====
local asking -- closes the note that is up
function Boosts.asking() return asking ~= nil end
function Boosts.dismiss() if asking then asking("kept") end end -- (the match begins: it would cover the desk)
-- list: Boosts.list's, only the new ones. api = { use(key, or a list of keys), kept() or nil: they pressed Keep or X }
function Boosts.ask(playerGui, list, api)
	if asking or #list == 0 then return end
	local cover, sheet = PaperUI.screen(playerGui, "BoostNote", {})
	cover.Parent.DisplayOrder = 22 -- over the menus and their pop-ups
	blocker(cover)
	local total, shown = 0, math.min(#list, 3) -- (the title counts them all)
	for _, boost in list do total += boost.n end
	local close
	function close(step)
		if asking ~= close then return end
		asking = nil
		Report.offer("boost note", step)
		cover.Parent:Destroy()
	end
	asking = close
	local function keep()
		close("kept")
		if api.kept then api.kept() end
	end
	local paper = P.note(sheet, 366, 212, 1306, 729, keep)
	title(paper, total == 1 and "You got a boost!" or "You got " .. total .. " boosts!", 640)
	local x = (940 - shown * 244 - (shown - 1) * 21) / 2
	for i = 1, shown do boostCard(paper, list[i], i, x + (i - 1) * 265, 154, 124) end
	P.strip(paper, "Line", "cream3", 60, 304, 880, 362)
	P.say(paper.Line, "Words", "Keep " .. (total == 1 and "it" or "them") .. " for later: Boosts on the main menu", 24, 0, 796, 58, 33, true)
	local now = P.button(paper, "UseNow", "green", 60, 384, 460, 474, function()
		local all = {}
		for _, boost in list do for _ = 1, boost.n do if #all < 20 then table.insert(all, boost.key) end end end -- (the server takes 20 at once)
		api.use(#all == 1 and all[1] or all)
		Audio.play("ding")
		close("used")
	end)
	P.say(now, "Words", total == 1 and "Use now" or "Use all now", 16, 0, 384, 90, 46, true)
	local later = P.button(paper, "Keep", "cream2", 480, 384, 880, 474, keep)
	P.say(later, "Words", "Keep", 16, 0, 384, 90, 46, true)
	cover.Visible = true
	Audio.opened("paper")
	Report.offer("boost note", "seen")
end
return Boosts
