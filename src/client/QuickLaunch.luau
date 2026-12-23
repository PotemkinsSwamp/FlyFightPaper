-- Down, and straight back up (Alan 2026-12-22: "You were in and out in seconds"; docs/plan/HITS-AND-UPRIGHT-PLAN.md 3).
-- About a second after your plane goes down, folded or crashed, two buttons stand at the bottom middle: Launch (Space) puts
-- the same plane back in the air at once, Hangar brings your desk. Nothing pressed: the desk, as ever (4 s, 10 s on the
-- fold cam). In the first three matches Hangar wears a "More planes" tag. A free weapon just won stands beside them until it is put on
-- (Unlock.prize; Alan 2026-12-23, docs/plan/FIRST-LOOP-PLAN.md): one press puts it on your own plane and flies it.
-- The server says when (`LaunchFrom` on the plane: FlightService) and does both. The fold cam keeps its name line and its
-- small buttons clear of them (`Quick.size`).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local Audio = require(script.Parent.Audio)
local TryPlanes = require(script.Parent.TryPlanes)
local Unlock = require(script.Parent.UnlockMoment)

local BOTTOM, GAP = 14, 22 -- the row's place above the screen's edge, and between the two
local POP, DEAF = 0.18, 0.15 -- seconds: their pop-in; taps this soon after don't count (a thumb was still on its way)
local AGAIN = 2 -- seconds without an answer after a press: the buttons come back
local TAGGED = 3 -- "More planes" while a save has finished fewer matches than this
local HOLD, PATIENCE = 0.5, 20 -- "Try a different plane!" holds the desk: how often it says so, and how long at most (nobody there?)
-- 1080p sizes: Launch and Hangar (the strips' own shape); a phone's are bigger to be 44 points tall and more.
local SIZES = {
	pc = { launch = Vector2.new(380, 99), hangar = Vector2.new(280, 73), prize = Vector2.new(340, 89) },
	phone = { launch = Vector2.new(480, 125), hangar = Vector2.new(400, 104), prize = Vector2.new(440, 115) },
}
local PLATE, CHARCOAL = 313 / 90, Color3.fromRGB(58, 54, 52) -- the tags: the fold cam's plate

local Quick = {}
Quick.busy = function() return false end -- the fold cam sets it: a buy note or a card is open over it

Quick.watching = function() return false end -- the fold cam sets it: somebody beat you, and you watch them
Quick.instead = function() return false end -- MenuController: something comes in their place this once (the welcome chest)

local player = Players.LocalPlayer
-- The row's width and height in 1080p sizes, for this screen (with a new weapon's button, unless the presets' sheet is up).
function Quick.size()
	local s = SIZES[PaperUI.isPhone() and "phone" or "pc"]
	return s.launch.X + GAP + s.hangar.X + (Unlock.prize() and not TryPlanes.up() and GAP + s.prize.X or 0), s.launch.Y
end

function Quick.start(getPlane)
	local action = Root:WaitForChild("FlightAction")
	local matches = math.huge
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
		local stats = type(profile) == "table" and profile.statistics
		if type(stats) == "table" and type(stats.matches) == "number" then matches = stats.matches end
	end)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "QuickLaunch", true, false, 5, false
	gui.ZIndexBehavior, gui.Parent = Enum.ZIndexBehavior.Sibling, player:WaitForChild("PlayerGui")
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency, row.AnchorPoint, row.Position, row.Parent = "Row", 1, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -BOTTOM), gui
	local pop = Instance.new("UIScale")
	pop.Parent = row

	local offered, downs = nil, 0 -- the plane `instead` was asked about; times down this visit
	local held = 0 -- when the desk was last asked to wait
	local since, pressed, asked -- when the buttons came up; the plane a press was for, and when
	local function press(name)
		if not since or os.clock() - since < DEAF then return end
		local prize = name == "prize" and Unlock.prize()
		if name == "prize" and not prize then return end
		pressed, asked = getPlane(), os.clock()
		since, gui.Enabled = nil, false
		TryPlanes.close()
		Audio.play(name == "hangar" and "service" or "reactFly")
		if prize then
			Unlock.took(prize)
			Root.RoundAction:FireServer("savePreset", { slot = prize.slot, loadout = prize.loadout, again = true }) -- (saved, then up: HangarService)
		else action:FireServer(name) end
	end
	Input.InputBegan:Connect(function(input, taken)
		if taken or not since then return end
		local key = input.KeyCode
		if key == Enum.KeyCode.Space or key == Enum.KeyCode.Return or key == Enum.KeyCode.ButtonA then press("again")
		elseif key == Enum.KeyCode.ButtonB then press("hangar")
		elseif key == Enum.KeyCode.ButtonY then press("prize") end
	end)

	-- "Try a different plane!": a preset flies at once, as Launch does; its X (or nobody there) leaves the two buttons and the usual wait.
	local function shut() TryPlanes.close(); action:FireServer("refold") end
	local function fly(id)
		Root.RoundAction:FireServer("selectClass", id)
		press("again")
	end

	-- A small charcoal plate over a button's outer top corner (`x`), clear of the other button and of the fold cam's name.
	local function tag(button, text, x, w, turn, up)
		local h = w / PLATE
		local strip = PaperUI.image(button, "Tag", Assets.hangarShelf.statLabel, x, -h * (up or 0.5), w, h, turn)
		strip.ScaleType, strip.ImageColor3, strip.ZIndex = Enum.ScaleType.Stretch, CHARCOAL, 3
		local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(strip, "Words", text, 0, 0, w, h, math.round(h * 0.62))))
		words.Size, words.TextXAlignment, words.TextColor3, words.ZIndex = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, Color3.new(1, 1, 1), 3
		PaperUI.fitWords(words, w * 0.8)
	end
	local drawn
	local function draw()
		local prize = not TryPlanes.up() and Unlock.prize()
		local phone, keys = PaperUI.isPhone(), Input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		local key = table.concat({ tostring(phone), tostring(keys), tostring(matches < TAGGED), prize and prize.item.part.id or "" }, " ")
		if key == drawn then return end
		drawn = key
		for _, child in row:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
		local s = SIZES[phone and "phone" or "pc"]
		local w, h = Quick.size()
		row.Size = UDim2.fromOffset(w, h)
		-- (the main menu's colours: yellow flies, blue is the Hangar)
		local size = s.launch
		local launch = PaperUI.button(row, "Launch", Assets.mainmenu.strip.yellow, "Launch", s.hangar.X + GAP, 0, size.X, size.Y, -1, function() press("again") end, math.round(size.Y * 0.6))
		if keys then tag(launch, "Space", size.X - 130, 150, 3) end
		local hangar = PaperUI.button(row, "Hangar", Assets.mainmenu.strip.blue, "Hangar", 0, (h - s.hangar.Y) / 2, s.hangar.X, s.hangar.Y, 1, function() press("hangar") end, math.round(s.hangar.Y * 0.6))
		if matches < TAGGED then tag(hangar, "More planes", -30, phone and 260 or 200, -3) end
		if prize then
			-- Green: the weapon's picture on a pale disc, "Put it on"; its name on the tag.
			local size, x = s.prize, w - s.prize.X
			local on = PaperUI.button(row, "Prize", Assets.mainmenu.strip.green, "Put it on", x, (h - size.Y) / 2, size.X, size.Y, 1, function() press("prize") end, math.round(size.Y * 0.5))
			PaperUI.blackOutline(on.Label).TextColor3 = Color3.new(1, 1, 1)
			local disc = size.Y * 0.92
			PaperUI.image(on, "Disc", Assets.shop.circlePale, size.X * 0.05, (size.Y - disc) / 2, disc, disc).ZIndex = 3
			local picture = Unlock.view(on, prize.item, size.X * 0.05 + disc * 0.1, (size.Y - disc * 0.8) / 2, disc * 0.8, disc * 0.8)
			picture.ZIndex = 4
			on.Label.Position, on.Label.Size = UDim2.fromOffset(size.X * 0.05 + disc, 0), UDim2.fromOffset(size.X * 0.91 - disc, size.Y)
			tag(on, "New: " .. prize.item.part.name, size.X - (phone and 330 or 260) + 20, phone and 330 or 260, 2, 0.8)
		end
	end

	RunService:BindToRenderStep("QuickLaunch", Enum.RenderPriority.Camera.Value + 3, function()
		local plane = getPlane()
		local from = plane and plane.Parent and plane:GetAttribute("State") == "DESTROYED" and plane:GetAttribute("LaunchFrom")
		local on = from and workspace:GetServerTimeNow() >= from and not Root:GetAttribute("WinnersMoment") and not Root:GetAttribute("OverlayOpen")
			and not Quick.busy() and not (pressed == plane and os.clock() - asked < AGAIN)
		if not on then
			if since then since, gui.Enabled = nil, false end
			TryPlanes.close()
			return
		end
		if offered ~= plane then
			offered = plane
			downs += 1
			if Quick.instead() then
				pressed, asked = plane, math.huge -- (no buttons this time: the desk comes at once, under it)
				action:FireServer("hangar")
				return
			end
		end
		if not since then
			since = os.clock()
			if not Quick.watching() and TryPlanes.due(downs) then TryPlanes.open(fly, shut) end
		end
		draw() -- (redraws only what changed: the sheet closed, a weapon was won a moment ago)
		local up = TryPlanes.up()
		if up and up > PATIENCE then shut()
		elseif up and os.clock() - held > HOLD then held = os.clock(); action:FireServer("foldHold") end
		local u = math.clamp((os.clock() - since) / POP, 0, 1) - 1
		local grow = math.max(0.01, 1 + 2.7 * u * u * u + 1.7 * u * u)
		pop.Scale = Quick.scale() * grow
		TryPlanes.place(Quick.scale(), row.Size.Y.Offset + BOTTOM, grow)
		gui.Enabled = true
	end)
end

-- 1080p sizes to this screen's points (the fold cam's box too).
function Quick.scale()
	local view = ScreenFit.view()
	return math.min(view.Y / 1080, view.X / 1400)
end

return Quick
