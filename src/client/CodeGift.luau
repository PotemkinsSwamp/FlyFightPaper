-- After a creator's code (Alan 2026-12-30: "it should immediately bring up the sticker chest for you to open"): the chest is
-- offered at once, Open now or Keep (X keeps it too), and a kept one says where it waits. Then the boost asks its own question
-- (BoostsScreen.ask; MenuController holds it back while this is up), and a kept boost says where it is the same way.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local UI = require(Root.Shared.UIAssets)
local Looks = require(Root.Shared.LooksRules)
local PaperUI = require(script.Parent.PaperUI)
local P = require(script.Parent.PaperPieces)
local Audio = require(script.Parent.Audio)
local Report = require(script.Parent.Report)
local Boosts = require(script.Parent.BoostsScreen)
local ChestOpening = require(script.Parent.ChestOpening)
local CodeGift = {}
local GIFT = require(Root.Generated.Economy).code_gift
local KIND = GIFT.chest
local TOLD = 5 -- seconds "where it waits" stays up by itself
local TEAL, PURPLE, ORANGE = Color3.fromRGB(60, 205, 255), Color3.fromRGB(170, 100, 255), Color3.fromRGB(255, 160, 50) -- the Codes page's own gift colours
local up, busy -- the note that is up: closes it; the chest's turn isn't over

function CodeGift.busy() return busy == true or up ~= nil end
function CodeGift.dismiss() if up then up("gone") end end -- (the match begins: it would cover the desk)

-- One note. draw(paper, close) puts the rest on it; done(answer) runs once, when it is gone.
local function note(playerGui, title, x1, draw, done)
	local cover, sheet = PaperUI.screen(playerGui, "CodeGiftNote", {})
	cover.Parent.DisplayOrder = 22 -- (the boost note's place)
	local close
	function close(answer)
		if up ~= close then return end
		up = nil
		cover.Parent:Destroy()
		done(answer)
	end
	up = close
	local behind = Boosts.blocker(cover)
	local paper = P.note(sheet, 366, 212, 1306, 729, function() close("keep") end)
	Boosts.title(paper, title, x1)
	draw(paper, close, behind)
	cover.Visible = true
	Audio.opened("paper")
end

-- The coloured paper the picture lies on.
local function ground(paper, colour)
	local card = P.card(paper, "Ground", 1, 60, 130, 880, 374)
	for _, part in card.Torn:GetChildren() do part.ImageColor3 = colour end
end

-- Where a kept thing waits: the main menu's own picture and strip. Gone by itself, or at a tap anywhere.
local function where(playerGui, title, strip, line, colour, picture, x1)
	note(playerGui, title, x1 or 640, function(paper, close, behind)
		ground(paper, colour)
		picture(paper)
		P.pic(paper, "Strip", UI.mainmenu.strip.yellow, 460, 190, 780, 300)
		P.say(paper, "StripWords", strip, 500, 190, 740, 300, 54, true)
		P.strip(paper, "Line", "cream3", 60, 396, 880, 468)
		P.say(paper.Line, "Words", line, 24, 0, 796, 72, 38, true)
		behind.Activated:Connect(function() close("told") end)
		task.delay(TOLD, close, "told")
	end, function() end)
end
function CodeGift.tellBoost(playerGui)
	where(playerGui, "Saved for later!", "Boosts", "Tap Boosts on the main menu to use it", PURPLE, function(paper)
		P.fit(P.pic(paper, "Icon", UI.shop.iconClockStar, 200, 148, 420, 356))
	end)
end

-- api = { profile() -> the newest one, open(chest id) }. Yields until the chest's turn is over.
function CodeGift.play(playerGui, api)
	if busy then return end
	busy = true
	local deadline = os.clock() + 6 -- (the save with the gift in it)
	while not (api.profile() and api.profile().codeUsed) and os.clock() < deadline do task.wait(0.1) end
	local profile, answer = api.profile(), nil
	if profile and profile.codeUsed and (profile.chests.stock[KIND] or 0) >= 1 then
		note(playerGui, "You got a Sticker chest!", 760, function(paper, close)
			ground(paper, TEAL)
			P.fit(P.pic(paper, "Rays", UI.shop.rays, 354, 136, 586, 368))
			ChestOpening.picture(P.fit(P.pic(paper, "Chest", UI.hangarShelf.chestAtlas, 355, 162, 585, 346)), Looks.chest(KIND))
			P.say(P.button(paper, "Open", "green", 60, 390, 460, 480, function() close("open") end), "Words", "Open now", 16, 0, 384, 90, 46, true)
			P.say(P.button(paper, "Keep", "cream2", 480, 390, 880, 480, function() close("keep") end), "Words", "Keep", 16, 0, 384, 90, 46, true)
		end, function(said) answer = said end)
		Report.offer("code chest", "seen")
		while up do task.wait() end
		Report.offer("code chest", answer == "open" and "tapped" or "no")
		if answer == "open" then
			api.open(KIND)
			deadline = os.clock() + 6
			while not ChestOpening.busy() and os.clock() < deadline do task.wait(0.1) end
			while ChestOpening.busy() do task.wait(0.1) end
		elseif answer == "keep" then
			where(playerGui, "Saved for later!", "Chests", "Tap the chest on the main menu to open it", TEAL, function(paper)
				local picture = P.fit(P.pic(paper, "Icon", UI.mainmenu.boardChest, 200, 148, 420, 356))
				picture.ImageRectSize = Vector2.new(512, 479)
			end)
			while up do task.wait() end
		end
	end
	-- Whoever has 2x XP forever was paid Paper for the boost (ProfileService keepBoost): said, or it looks forgotten (Alan 2026-12-30).
	if profile and profile.codeUsed and profile.boosts.permanentXP and answer ~= "gone" then
		local paper = require(Root.Shared.PlaytimeRules).boostPaper(GIFT.xp_seconds)
		where(playerGui, "You have 2x XP forever!", "+" .. paper .. " Paper", "So you got Paper instead of a boost", ORANGE, function(sheet)
			P.fit(P.pic(sheet, "Icon", UI.shop.iconPaperPile, 200, 148, 420, 356))
		end, 760)
		while up do task.wait() end
	end
	busy = false
end

return CodeGift
