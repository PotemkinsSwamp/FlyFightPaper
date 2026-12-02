-- The daily gift's week (docs/plan/DAILY-GIFT-PLAN.md), on Rewards: the Missions' notebook paper over the board, the
-- week's seven days as construction-paper cards (opened ones ticked, today's yellow, the chest day drawn bigger),
-- what today's gift needs or what tomorrow brings, the time left today, the free save and what a missed day costs.
-- "Save your streak?" is a note over it when missed days wait on an answer: the row it would save stays in view behind.
-- Claim (or Save / No thanks) asks the server to open today's gift (HangarService claimDailyGift); this only draws it.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Looks = require(Root.Shared.LooksRules)
local Rules = require(Root.Shared.CommerceRules)
local Economy = require(Root.Generated.Economy)
local Clock = require(Root.Shared.DevClock)
local PaperUI = require(script.Parent.PaperUI)
local Widgets = require(script.Parent.HangarWidgets)
local Artwork = require(script.Parent.ChestArtwork)
local Art = Assets.shop
local DailyGiftScreen = {}

local GIFT = Economy.daily_gift
-- Card paper: the Missions' white construction paper, tinted. Calm cream for days to come, the Missions' yellow for
-- today (the one loud thing, and it says "Today"), greyed and ticked for days opened (the Save button keeps green).
local CREAM, YELLOW, DONE = Color3.fromRGB(255, 244, 222), Color3.fromRGB(255, 215, 13), Color3.fromRGB(226, 222, 208)
-- Sheet pixels: between the paper's red margin (x 297) and its right edge, as the Missions sheet.
local LEFT, TOP, CARD_W, CHEST_W, CARD_H, GAP = 357, 262, 166, 240, 390, 20
local LEVEL = -1.3 -- the notebook picture's ruled lines run downhill; turned back level (MissionsScreen)

local function clock(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d:%02d", seconds // 3600, seconds % 3600 // 60, seconds % 60)
end
-- A day's gift in two lines, as the wheel writes its prizes: "450" / "Paper", "30 min" / "2x XP", "Sticker" / "chest".
function DailyGiftScreen.lines(reward)
	if reward.chest then return { (Looks.chest(reward.chest).name:gsub(" Treasure Chest$", "")), "chest" } end
	if reward.paper then return { PaperUI.commas(reward.paper), "Paper" } end
	return { (reward.xp_seconds or reward.paper_seconds) // 60 .. " min", reward.xp_seconds and "2x XP" or "2x Paper" }
end
-- The wide card picture cut into nine (Reviewer 2026-12-02: stretched tall, its edges smeared into grey bands): its
-- cut edges keep their size, only the plain middle stretches.
local function paperCard(image)
	image.ScaleType, image.SliceCenter, image.SliceScale = Enum.ScaleType.Slice, Rect.new(30, 30, 974, 124), 0.5
	return image
end
local function icon(reward)
	if reward.xp_seconds then return Art.iconClockStar elseif reward.paper_seconds then return Art.iconClockPaper end
	return reward.paper < 500 and Art.iconPaperSmall or Art.iconPaperPile
end

-- api = { back(), claim(), save(), drop() }
function DailyGiftScreen.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "DailyGiftScreen", Assets.mainmenu.bg)
	local ui = Widgets.new()
	local self = { frame = cover }
	local state -- { gift, today, prestige, now }
	local message = "" -- the server's answer to Save / No thanks (MenuMessage), shown on the note

	local function card(layer, day, reward, x, w, look)
		local name = "Day" .. day
		local paper = ui.image(layer, name, Assets.mainmenu.cardWhite, x, TOP, w, CARD_H, (day % 3 - 1) * 0.8)
		paperCard(paper).ZIndex = 1
		local done = look == "done" or look == "openedToday"
		paper.ImageColor3 = look == "today" and YELLOW or done and DONE or CREAM
		local title = PaperUI.loud(ui.words(layer, name .. "Title", (look == "today" or look == "openedToday") and "Today" or "Day " .. day, x, TOP + 30, w, 54, 44))
		title.TextXAlignment, title.ZIndex = Enum.TextXAlignment.Center, 2
		local size = reward.chest and 210 or 150
		local picture = ui.image(layer, name .. "Picture", reward.chest and Assets.hangarShelf.chestAtlas or icon(reward),
			x + (w - size) / 2, TOP + 178 - size / 2, size, size)
		picture.ZIndex = 3
		if reward.chest then
			Artwork.picture(picture, Looks.chest(reward.chest))
			local rays = ui.image(layer, name .. "Rays", Art.rays, x + w / 2 - 95, TOP + 178 - 95, 190, 190)
			rays.ZIndex, rays.ImageTransparency = 2, 0.35
		end
		picture.ImageTransparency = done and 0.55 or 0
		local lines = DailyGiftScreen.lines(reward)
		for i, line in lines do
			local words = PaperUI.loud(ui.words(layer, name .. "Gift" .. i, line, x, TOP + 270 + (i - 1) * 50, w, 54, 44))
			words.TextXAlignment, words.ZIndex = Enum.TextXAlignment.Center, 2
		end
		local tick = ui.image(layer, name .. "Tick", Assets.trainingboard.tick, x + w / 2 - 60, TOP + 126, 120, 106)
		tick.Visible, tick.ZIndex = done, 4
	end

	local function draw()
		ui.begin()
		local paper = ui.image(sheet, "GiftSheet", Assets.hangarShelf.statsWide, 102, 13, 1716, 1054, LEVEL)
		paper.ScaleType = Enum.ScaleType.Stretch
		local layer = ui.instance(sheet, "GiftLayer", "Frame")
		layer.BackgroundTransparency, layer.Size, layer.ZIndex = 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), 2
		PaperUI.loud(ui.words(layer, "Title", "Daily gift", LEFT, 84, 420, 86, 66))
		ui.button(layer, "Close", Assets.mainmenu.boxRed, "X", 1633, 144, 87, 87, 1, function() api.back() end, 50)
		if state then
			local gift, today = state.gift, state.today
			local opened = gift.lastDay == today
			local day = Rules.dailyGiftDay(gift, today) -- today's day of the row (opened or not)
			local first = (day - 1) // 7 * 7 + 1
			-- The streak and the week, under the title: what's been put in (P9) and how far the chest is (P10).
			PaperUI.loud(ui.words(layer, "Streak", string.format("Day %d  ·  Week %d of 4", day, (first - 1) // 7 + 1), LEFT, 176, 600, 60, 46))
			local timer = ui.words(layer, "Timer", "New gift in " .. clock((today + 1) * 86400 - state.now), 990, 182, 620, 48, 36)
			timer.TextXAlignment = Enum.TextXAlignment.Right
			local x = LEFT
			for d = first, first + 6 do
				local reward = Rules.dailyGiftReward(d)
				local w = reward.chest and CHEST_W or CARD_W
				card(layer, d, reward, x, w, d < day and "done" or d == day and (opened and "openedToday" or "today") or "ahead")
				x += w + GAP
			end
			if Rules.giftSaveCost(gift, today) then
				self.saveNote(layer, day)
			else
				-- What today needs, or what tomorrow brings: the one big line under the row.
				local nextDay = day + 1 > #GIFT.rewards and GIFT.loop_from_day or day + 1
				local line = "Back tomorrow for Day " .. nextDay .. ": " .. table.concat(DailyGiftScreen.lines(Rules.dailyGiftReward(nextDay)), " ")
				if opened then
					local status = PaperUI.loud(ui.words(layer, "Status", line, LEFT, TOP + CARD_H + 36, 1356, 76, 60))
					status.TextXAlignment = Enum.TextXAlignment.Center
				else -- today's gift, opened by a press (Alan 2026-12-02: on joining, as other games do)
					ui.button(layer, "Claim", Assets.hangar.buttonGreen, "Claim!", LEFT + 468, TOP + CARD_H + 22, 420, 104, -1, function() api.claim() end, 64)
				end
				-- The free save and what a missed day costs (the prestige ladder's row).
				local waits = gift.freeSaveDay - today
				local save = waits <= 0 and "Free streak save ready: it covers one missed day."
					or ("Next free streak save in " .. waits .. (waits == 1 and " day." or " days."))
				local back = math.max(1, day - Rules.giftLadder(state.prestige).back_days)
				for i, text in { save, "Miss a day without saving it: back to Day " .. back .. "." } do
					ui.words(layer, i == 1 and "FreeSave" or "Missed", text, LEFT, 800 + (i - 1) * 68, 1356, 56, 46).TextXAlignment = Enum.TextXAlignment.Center
				end
			end
		end
		ui.finish()
	end

	-- "Save your streak?" (Alan 2026-12-01: up to 7 missed days, all or none): a note under the row it would save, so the
	-- streak and the week's chest stay in view (P2: a streak holds by what you'd lose). Real price, a plain "No thanks".
	function self.saveNote(layer, day)
		local gift, today = state.gift, state.today
		local missed = Rules.giftMissed(gift, today)
		local paid, free = Rules.giftSaveCost(gift, today)
		local paper = paperCard(ui.image(layer, "SaveNote", Assets.mainmenu.cardWhite, LEFT, 668, 1356, 292, 0.6))
		paper.ZIndex, paper.ImageColor3 = 1, Color3.fromRGB(255, 236, 200)
		local function line(name, text, y, size)
			local words = ui.words(layer, name, text, LEFT + 50, y, 760, size + 18, size)
			words.ZIndex = 2
			return words
		end
		PaperUI.loud(line("NoteMissed", "You missed " .. missed .. (missed == 1 and " day!" or " days!"), 690, 62))
		line("NoteAsk", "Save your streak and keep Day " .. day .. "?", 772, 46)
		local dropped = Rules.giftDropped(gift, today, state.prestige)
		line("NoteLose", "If not, you go back to Day " .. (dropped and Rules.dailyGiftDay(dropped, today) or 1) .. ".", 834, 46)
		if message ~= "" then line("NoteMessage", message, 896, 38).TextColor3 = Color3.fromRGB(190, 30, 30) end -- the server's answer
		local cost, each = paid * GIFT.save_robux_per_day, GIFT.save_robux_per_day
		local right = LEFT + 1356 - 60 - 500
		if paid == 0 then
			ui.button(layer, "Save", Assets.hangar.buttonGreen, "Save for free", right, 696, 500, 104, -1, function() api.save() end, 56).ZIndex = 3
		else
			ui.robuxButton(layer, "Save", right, 696, 500, 104, "Save", cost, 56, function() api.save() end).ZIndex = 3
		end
		local sum = free == 1 and (paid == 0 and "Your free streak save covers it" or string.format("1 day free + %d x %d Robux", paid, each))
			or string.format("%d days x %d Robux", paid, each)
		local words = ui.words(layer, "Sum", sum, right - 20, 806, 540, 44, 34)
		words.TextXAlignment, words.ZIndex = Enum.TextXAlignment.Center, 2
		ui.button(layer, "Drop", Assets.unlock.buttonCream, "No thanks", right + 70, 856, 360, 86, 1, function() api.drop() end, 44).ZIndex = 3
	end

	-- state = { gift = profile.dailyGift, today = UTC day, prestige, now = server time }
	function self.show(newState)
		state = newState
		draw()
	end
	-- MenuController's redraw: the gift from the profile, the day and the clock from the server's time.
	function self.update(player, profile)
		message = player:GetAttribute("MenuMessage") or ""
		if not (profile and profile.dailyGift) then return end
		local now = Clock.now()
		self.show({ gift = profile.dailyGift, today = now // 86400, prestige = player:GetAttribute("Prestige") or 0, now = now })
	end
	-- The clock ticks while the page shows (a new day redraws the row with it).
	task.spawn(function()
		while cover.Parent do
			task.wait(1)
			if cover.Visible and state then
				state.now = Clock.now()
				state.today = state.now // 86400
				draw()
			end
		end
	end)
	draw()
	return self
end

return DailyGiftScreen
