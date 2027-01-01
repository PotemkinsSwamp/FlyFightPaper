-- "Choose the next mode" for Robux (docs/plan/COME-BACK-TOMORROW-PLAN.md, "Pick the next mode for Robux"; .planning/beta-05/09):
-- a chalkboard over the hangar with the day modes pinned on it. The server opens Roblox's purchase window, never this.
-- VoteLine starts it, hands it the server's VoteView and closes nothing itself: step() does.
local Marketplace = game:GetService("MarketplaceService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Schedule = require(Root.Shared.ClassSchedule)
local Prices = require(Root.Shared.RobuxPrices)
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local P = require(script.Parent.PaperPieces)
local Guide = require(script.Parent.Guide)
local DayArt = require(script.Parent.DayArt)
local Overlay = require(script.Parent.Overlay)
local Audio = require(script.Parent.Audio)

local ChooseMode = {}

-- Every card's name, picture and paper colour (the clothesline's too).
local MODES = {
	FFA = { "Free-for-all", "modeFfa", Color3.fromRGB(44, 140, 255) }, TDM = { "Team dogfight", "modeTeam", Color3.fromRGB(240, 80, 70) },
	CONTROL = { "Airspace Control", "modeAirspace", Color3.fromRGB(70, 190, 90) }, CHOOSE = { "Choose for\nyourself", "modeFan", Color3.fromRGB(165, 90, 220) },
	GRAB = { Schedule.NAMES.GRAB, "ballRed", Color3.fromRGB(255, 190, 40) }, INK = { Schedule.NAMES.INK, "inkPlane", Color3.fromRGB(255, 190, 40) },
	HOMEWORK = { "Steal the\nHomework", "aPlus", Color3.fromRGB(255, 190, 40) }, GOLD = { Schedule.NAMES.GOLD, "crown", Color3.fromRGB(255, 190, 40) },
	LAST = { Schedule.NAMES.LAST, "bulb", Color3.fromRGB(255, 190, 40) }, BLIMP = { Schedule.NAMES.BLIMP, "blimp", Color3.fromRGB(255, 190, 40) },
}
ChooseMode.MODES = MODES
local PINS = { Assets.hud.pinBlue, Assets.hud.pinRed }
local WAIT = 60 -- seconds a purchase window is believed open when Roblox never says it closed (or the server opened none)

-- A mode's picture in a box (concept pixels); until it is uploaded, a stand-in: a paper plane, or "?" for choosing.
function ChooseMode.picture(parent, mode, x0, y0, x1, y1)
	local K = P.K
	local art = DayArt.put(parent, "Picture", MODES[mode] and MODES[mode][2], x0 * K, y0 * K, (x1 - x0) * K, (y1 - y0) * K)
	if art.Image ~= "" then return art end
	art:Destroy()
	if mode == "CHOOSE" then return P.say(parent, "Picture", "?", x0, y0, x1, y1, (y1 - y0) * 0.6, true) end
	local side = math.min(x1 - x0, y1 - y0) * K
	return Guide.picture(parent, "plane", (x0 + x1) / 2 * K - side / 2, (y0 + y1) / 2 * K - side / 2, side)
end

function ChooseMode.tint(card, color)
	for _, part in card.Torn:GetChildren() do part.ImageColor3 = color end
end

-- A round pin or dot, centred on x, y (concept pixels).
function ChooseMode.dot(parent, name, color, x, y, across)
	local dot = Instance.new("Frame")
	dot.Name, dot.AnchorPoint, dot.BackgroundColor3, dot.BorderSizePixel, dot.ZIndex = name, Vector2.new(0.5, 0.5), color, 0, 4
	dot.Position, dot.Size = UDim2.fromOffset(x * P.K, y * P.K), UDim2.fromOffset(across * P.K, across * P.K)
	Instance.new("UICorner", dot).CornerRadius = UDim.new(0.5, 0)
	dot.Parent = parent
	return dot
end

-- The Robux price as words, "?" until Roblox's product is known.
function ChooseMode.price()
	local price = Prices.robux("pick_mode")
	return price and PaperUI.commas(price) or "?", price ~= nil and Prices.selling
end

local function ordinal(n)
	local end_ = (n % 100 >= 11 and n % 100 <= 13) and "th" or ({ "st", "nd", "rd" })[n % 10] or "th"
	return n .. end_
end

-- The weekday a mode next has its day. ponytail: counts every mode as built, the client isn't told which are.
local function firstDay(mode)
	local all = {}
	for i = 1, 6 do all[Schedule.ORDER[i]] = true end
	for _, day in Schedule.week(workspace:GetServerTimeNow(), all) do
		if day.mode == mode then return "From " .. day.weekday end
	end
	return "Not yet"
end

function ChooseMode.start(playerGui)
	local action = Root:WaitForChild("RoundAction")
	local cover, sheet = PaperUI.screen(playerGui, "ChooseMode", {})
	cover.Parent.DisplayOrder = 12 -- over the Menu button and the desk
	local blocker = Instance.new("TextButton") -- takes every tap, so nothing behind can be pressed through the page
	blocker.Name, blocker.Text, blocker.BackgroundTransparency, blocker.AutoButtonColor = "Blocker", "", 1, false
	blocker.Size, blocker.ZIndex, blocker.Parent = UDim2.fromScale(1, 1), 0, cover

	local self = {}
	local body, drawn, seen, buying

	function self.isOpen() return cover.Visible end
	function self.close()
		if not cover.Visible then return end
		cover.Visible, buying = false, nil
		Overlay.set("chooseMode", false)
	end

	-- The chalkboard painted in the emote shop's room: its top half, and the same half turned round for the bottom.
	local function board(name, y0, y1, turned)
		local half = P.pic(body, name, Assets.emoteshop.room[1], 66, y0, 1606, y1, turned)
		half.ImageRectOffset, half.ImageRectSize = Vector2.new(20, 240), Vector2.new(583, 384)
		half.ScaleType, half.SliceCenter, half.SliceScale = Enum.ScaleType.Slice, Rect.new(26, 22, 557, 370), 1.6 * P.K
		return half
	end

	local function buy(mode)
		if buying and os.clock() - buying < WAIT then return end
		buying = (seen and seen.own or 0) == 0 and os.clock() or nil
		action:FireServer("pickMode", mode)
	end

	local function card(view, i, mode, x, y)
		local sell = table.find(view.sell or {}, mode) ~= nil
		local paper = P.card(body, "Card_" .. mode, i % 2 + 1, x, y, x + 330, y + 290)
		P.pic(body, "Pin", PINS[(i - 1) % 2 + 1], x + 145, y - 14, x + 185, y + 26).ZIndex = 4
		local art = ChooseMode.picture(paper, mode, 55, 24, 275, 130)
		P.say(paper, "Name", MODES[mode][1], 18, 128, 312, 208, MODES[mode][1]:find("\n") and 30 or 38, true)
		if not sell then
			ChooseMode.tint(paper, Color3.fromRGB(165, 165, 170))
			if art:IsA("ImageLabel") then art.ImageColor3 = Color3.fromRGB(120, 120, 125) end
			P.say(paper, "From", firstDay(mode), 24, 214, 306, 266, 32, true)
			return
		end
		local price, on = ChooseMode.price()
		local button = P.button(paper, "Buy", (on or (view.own or 0) > 0) and "green" or "cream3", 50, 208, 280, 272, function() buy(mode) end)
		button.Interactable = on or (view.own or 0) > 0
		if (view.own or 0) > 0 then P.say(button, "Yours", "Use your pick", 8, 0, 222, 64, 28, true);return end -- (paid and not played yet)
		P.row(button, "Price", 0, 0, 230, 64, { { picture = P.ROBUX, w = 38 }, { price, 34 } })
	end

	local function draw(view)
		local queue = #(view.queue or {})
		local price, on = ChooseMode.price()
		local key = table.concat(view.sell or {}, ",") .. "|" .. queue .. "|" .. price .. tostring(on) .. (view.own or 0)
		if key == drawn then return end
		drawn = key
		if body then body:Destroy() end
		body = Instance.new("Frame")
		body.Name, body.BackgroundTransparency, body.Size, body.Parent = "Body", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), sheet
		board("Bottom", 400, 921, 180)
		local fade = Instance.new("UIGradient") -- (the top half melts into it)
		fade.Rotation = 90
		fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.72, 0), NumberSequenceKeypoint.new(1, 1) })
		fade.Parent = board("Top", 20, 541)
		local title = P.say(body, "Title", "Choose the next mode", 330, 56, 1340, 140, 60, true)
		title.TextColor3 = Color3.fromRGB(240, 240, 232) -- chalk
		PaperUI.blackOutline(title)
		if queue > 0 then
			local waiting = P.strip(body, "Waiting", "cream", 486, 140, 1186, 192)
			P.say(waiting, "Words", "Waiting: " .. queue .. ". Yours would be " .. ordinal(queue + 1), 20, 0, 680, 52, 28, true)
		end
		for i = 1, 6 do
			local row = i <= 4
			card(view, i, Schedule.ORDER[i], row and 130 + (i - 1) * 362 or 473 + (i - 5) * 396, row and 210 or 530)
		end
		local close = P.button(body, "Close", "red", 1462, 56, 1566, 150, self.close)
		P.say(close, "X", "X", 0, 0, 104, 94, 50, true)
	end

	function self.open(view)
		if cover.Visible or not view then return end
		drawn, seen = nil, view
		draw(view)
		cover.Visible = true
		Overlay.set("chooseMode", true)
		Audio.opened("paper")
	end

	-- Every frame while open. here: still at the desk in the break.
	function self.step(view, here)
		if not cover.Visible then return end
		local waits = buying and os.clock() - buying < WAIT
		if not (view and view.open and here) and not waits then self.close() elseif view and view ~= seen then seen = view; draw(view) end
	end

	Marketplace.PromptProductPurchaseFinished:Connect(function(_, _, bought)
		if not buying then return end
		buying = nil
		if bought then self.close() end -- (the line shows what comes next)
	end)

	return self
end

return ChooseMode
