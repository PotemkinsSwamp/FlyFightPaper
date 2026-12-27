-- Down, and straight back up (Alan 2026-12-22: "You were in and out in seconds"; docs/plan/HITS-AND-UPRIGHT-PLAN.md 3).
-- About a second after your plane goes down, folded or crashed, two buttons stand at the bottom middle: Launch (Space) puts
-- the same plane back in the air at once, Hangar brings your desk. Nothing pressed: the desk, as ever (4 s, 10 s on the
-- fold cam). In the second and third match Hangar wears a "More planes" tag (one stands on the workbench there: FirstVisit.bench).
-- And the break between two matches (Alan 2026-12-26): at your desk, one big Launch says "ready" for the next one. Your first chest
-- and the Crash Course stand beside it, never in its way. Pressed with others still getting ready, it says how many it waits for.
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
local Hand = require(script.Parent.Hand)
local Guide = require(script.Parent.Guide)

local BOTTOM, GAP = 14, 22 -- the row's place above the screen's edge, and between the two
local POP, DEAF = 0.18, 0.15 -- seconds: their pop-in; taps this soon after don't count (a thumb was still on its way)
local FLIGHT = 1.5 -- seconds: one takeoff of the little plane on Launch
local AGAIN = 2 -- seconds without an answer after a press: the buttons come back
local TAGGED = 3 -- "More planes" while a save has finished fewer matches than this
-- 1080p sizes: Launch and Hangar (the strips' own shape); a phone's are bigger to be 44 points tall and more.
local SIZES = {
	pc = { launch = Vector2.new(380, 99), hangar = Vector2.new(280, 73), course = Vector2.new(280, 73) },
	phone = { launch = Vector2.new(480, 125), hangar = Vector2.new(360, 104), course = Vector2.new(360, 104) },
}
local PLATE, CHARCOAL = 313 / 90, Color3.fromRGB(58, 54, 52) -- the tags: the fold cam's plate

local Quick = {}
Quick.busy = function() return false end -- the fold cam sets it: a buy note or a card is open over it

-- The Crash Course's own button (Alan 2026-12-26: "let's add the button after the second time after they go down"), left of the two: MenuController
-- says whether this player is still to be asked and starts it. DOWNS times down in this visit without a takedown.
local DOWNS = 2
Quick.course = function() return false end
Quick.startCourse = function() end
local downs = 0
local function offered() return (downs >= DOWNS or Root:GetAttribute("HangarBreak")) and Quick.course() end
-- The first match's chest waits here (MenuController), and the desk's open Pit stop sheet has the screen (DeskHangar).
Quick.gift = function() return false end
Quick.openGift = function() end
Quick.sheet = false

Quick.watching = function() return false end -- the fold cam sets it: somebody beat you, and you watch them

local player = Players.LocalPlayer
-- The row's width and height in 1080p sizes, for this screen.
function Quick.size()
	local s = SIZES[PaperUI.isPhone() and "phone" or "pc"]
	return s.launch.X + GAP + s.hangar.X + (offered() and s.course.X + GAP or 0), s.launch.Y
end

function Quick.start(getPlane, fly) -- `fly`: throw the plane from the desk
	local action = Root:WaitForChild("FlightAction")
	local matches = math.huge
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
		local stats = type(profile) == "table" and profile.statistics
		if type(stats) == "table" and type(stats.matches) == "number" then matches = stats.matches end
	end)
	local me = tostring(player.UserId)
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			if event.kind ~= "death" or event.practice then continue end
			if event.victimId == me then downs += 1 elseif event.killerId == me then downs = -math.huge end -- (one takedown: they know how)
		end
	end)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "QuickLaunch", true, false, 5, false
	gui.ZIndexBehavior, gui.Parent = Enum.ZIndexBehavior.Sibling, player:WaitForChild("PlayerGui")
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency, row.AnchorPoint, row.Position, row.Parent = "Row", 1, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -BOTTOM), gui
	local pop = Instance.new("UIScale")
	pop.Parent = row

	local waiting = 0 -- players here who haven't pressed Launch in this break
	Root:WaitForChild("RoundView").OnClientEvent:Connect(function(snap)
		waiting = snap.waiting or 0
		-- The next match is on: whoever was ready flies, unless they opened a menu meanwhile (nobody is taken out of the Hangar).
		if snap.phase == "ACTIVE" and player:GetAttribute("BreakReady") and Quick.keen then
			Quick.keen = nil
			local plane = getPlane()
			if plane and plane:GetAttribute("State") == "DESK" and not Root:GetAttribute("OverlayOpen") and not Quick.sheet then fly() end
		end
	end)
	-- Launch at the desk (the plane, a key, or the button here): the throw in a match, "ready" in the break.
	function Quick.launch()
		if not Root:GetAttribute("HangarBreak") then fly(); return end
		if Quick.keen then return end
		Quick.keen = true
		Audio.play("reactFly")
		action:FireServer("launch")
	end
	Root:GetAttributeChangedSignal("WinnersMoment"):Connect(function() if Root:GetAttribute("WinnersMoment") then Quick.keen = nil end end)

	local since, pressed, asked -- when the buttons came up; the plane a press was for, and when
	local function press(name)
		if not since or os.clock() - since < DEAF then return end
		if name == "launch" then Quick.launch(); return end
		if name == "gift" then Quick.openGift(); return end
		pressed, asked = getPlane(), os.clock()
		since, gui.Enabled = nil, false
		if name == "course" then Audio.opened("paper"); Quick.startCourse(); return end
		Audio.play(name == "hangar" and "service" or "reactFly")
		action:FireServer(name)
	end
	Input.InputBegan:Connect(function(input, taken)
		if taken or not since or Root:GetAttribute("HangarBreak") then return end -- (at the desk the desk has the keys: DeskHangar)
		local key = input.KeyCode
		if key == Enum.KeyCode.Space or key == Enum.KeyCode.Return or key == Enum.KeyCode.ButtonA then press("again")
		elseif key == Enum.KeyCode.ButtonB then press("hangar") end
	end)

	-- A small charcoal plate over a button's outer top corner (`x`), clear of the other button and of the fold cam's name.
	local function tag(button, text, x, w, turn, up)
		local h = w / PLATE
		local strip = PaperUI.image(button, "Tag", Assets.hangarShelf.statLabel, x, -h * (up or 0.5), w, h, turn)
		strip.ScaleType, strip.ImageColor3, strip.ZIndex = Enum.ScaleType.Stretch, CHARCOAL, 3
		local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(strip, "Words", text, 0, 0, w, h, math.round(h * 0.62))))
		words.Size, words.TextXAlignment, words.TextColor3, words.ZIndex = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, Color3.new(1, 1, 1), 3
		PaperUI.fitWords(words, w * 0.8)
	end
	local drawn, taking, present, pointer
	-- Until a first match is behind them (and at the break after it) the hand taps Launch: with the words covered nobody knew it was the
	-- thing to press, and most who leave do it here (docs/decisions/2026-12-26-learnable-with-the-words-covered.md, the test).
	local function point(launch, size)
		if matches > 1 then return end
		local hand = Hand.new(launch, 6)
		pointer = function()
			local lit = Root:GetAttribute("OneLitThing")
			if lit and lit ~= "plane" then hand.hide(); return end -- (the light is on the new gun: one thing at a time)
			hand.show("tap", Vector2.new(size.X * 0.8, size.Y * 0.42), size.Y * 1.25)
		end
	end
	-- The break's row: Launch in the middle of the screen, a third bigger; on its left the first chest, or with none waiting the
	-- Crash Course (one thing at a time; on its right the desk has Invite friends).
	local function drawBreak(s, phone, keys, gift)
		local size, side = s.launch * (phone and 1.15 or 1.35), s.course
		row.Size = UDim2.fromOffset(size.X + 2 * (side.X + GAP), size.Y)
		local x, y = side.X + GAP, (size.Y - side.Y) / 2
		local ready = Quick.keen == true
		local text = not ready and "Launch" or waiting > 0 and "Waiting for " .. waiting .. (waiting == 1 and " pilot" or " pilots") or "Here we go!"
		local launch = PaperUI.button(row, "Launch", ready and Assets.mainmenu.strip.green or Assets.mainmenu.strip.yellow, text, x, 0, size.X, size.Y, -1, function() press("launch") end, math.round(size.Y * (ready and 0.38 or 0.6)))
		if not ready then
			if keys then tag(launch, "Space", size.X - 130, 150, 3) end
			launch:FindFirstChildWhichIsA("TextLabel", true).Position += UDim2.fromOffset(size.Y * 0.36, 0)
			taking = Guide.picture(launch, "plane", 0, 0, size.Y * 0.8)
			taking.ZIndex = 4
			point(launch, size)
		end
		if gift then
			local button = PaperUI.button(row, "Gift", Assets.mainmenu.strip.blue, "Your gift", 0, y, side.X, side.Y, 1, function() press("gift") end, math.round(side.Y * 0.5))
			button:FindFirstChildWhichIsA("TextLabel", true).Position += UDim2.fromOffset(side.Y * 0.5, 0)
			local chest = PaperUI.image(button, "Chest", "", side.Y * 0.1, -side.Y * 0.35, side.Y * 1.35, side.Y * 1.35, -6)
			require(script.Parent.ChestArtwork).picture(chest, { id = "paper" })
			chest.ZIndex = 4
			present = Instance.new("UIScale")
			present.Parent = button
		end
		if offered() and not gift then
			local course = PaperUI.button(row, "Course", Assets.mainmenu.strip.green, "Crash Course", 0, y, side.X, side.Y, 1, function() press("course") end, math.round(side.Y * 0.5))
			tag(course, "Free chest", -20, phone and 240 or 180, -3, 0.72)
			require(script.Parent.Report).offer("crash course", "seen")
		end
	end
	local function draw()
		local phone, keys = PaperUI.isPhone(), Input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		local rest, gift = Root:GetAttribute("HangarBreak") == true, Quick.gift()
		local key = table.concat({ tostring(phone), tostring(keys), tostring(matches), tostring(offered()), tostring(rest), tostring(gift), tostring(Quick.keen), tostring(waiting) }, " ")
		if key == drawn then return end
		drawn, taking, present, pointer = key, nil, nil, nil
		for _, child in row:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
		local s = SIZES[phone and "phone" or "pc"]
		if rest then drawBreak(s, phone, keys, gift); return end
		local w, h = Quick.size()
		row.Size = UDim2.fromOffset(w, h)
		local from = offered() and s.course.X + GAP or 0
		if from > 0 then
			local course = PaperUI.button(row, "Course", Assets.mainmenu.strip.green, "Crash Course", 0, (h - s.course.Y) / 2, s.course.X, s.course.Y, -1, function() press("course") end, math.round(s.course.Y * 0.5))
			tag(course, "Free chest", -20, phone and 240 or 180, -3, 0.72)
			require(script.Parent.Report).offer("crash course down", "seen")
		end
		-- (the main menu's colours: yellow flies, blue is the Hangar)
		local size = s.launch
		local launch = PaperUI.button(row, "Launch", Assets.mainmenu.strip.yellow, "Launch", from + s.hangar.X + GAP, 0, size.X, size.Y, -1, function() press("again") end, math.round(size.Y * 0.6))
		if keys then tag(launch, "Space", size.X - 130, 150, 3) end
		-- Without its words (Alan 2026-12-26): a plane takes off across Launch, over and over; Hangar has your desk, and is still.
		launch.ClipsDescendants = false
		launch:FindFirstChildWhichIsA("TextLabel", true).Position += UDim2.fromOffset(size.Y * 0.36, 0)
		taking = Guide.picture(launch, "plane", 0, 0, size.Y * 0.8)
		taking.ZIndex = 4
		point(launch, size)
		local hangar = PaperUI.button(row, "Hangar", Assets.mainmenu.strip.blue, "Hangar", from, (h - s.hangar.Y) / 2, s.hangar.X, s.hangar.Y, 1, function() press("hangar") end, math.round(s.hangar.Y * 0.54))
		hangar:FindFirstChildWhichIsA("TextLabel", true).Position += UDim2.fromOffset(s.hangar.Y * 0.36, 0)
		Guide.picture(hangar, "desk", s.hangar.Y * 0.28, s.hangar.Y * 0.1, s.hangar.Y * 0.8).ZIndex = 4
		if matches > 0 and matches < TAGGED then tag(hangar, "More planes", -30, phone and 260 or 200, -3) end
	end

	RunService:BindToRenderStep("QuickLaunch", Enum.RenderPriority.Camera.Value + 3, function()
		local plane = getPlane()
		local from = plane and plane.Parent and plane:GetAttribute("State") == "DESTROYED" and plane:GetAttribute("LaunchFrom")
		local on = from and workspace:GetServerTimeNow() >= from and not Root:GetAttribute("WinnersMoment") and not Root:GetAttribute("OverlayOpen")
			and not Quick.busy() and not (pressed == plane and os.clock() - asked < AGAIN)
			or Root:GetAttribute("HangarBreak") and plane and plane:GetAttribute("State") == "DESK" and not Root:GetAttribute("OverlayOpen") and not Root:GetAttribute("Showroom")
				and not Quick.sheet
		if not on then
			if since then since, gui.Enabled = nil, false end
			return
		end
		since = since or os.clock()
		draw() -- (redraws only what changed)
		local u = math.clamp((os.clock() - since) / POP, 0, 1) - 1
		local grow = math.max(0.01, 1 + 2.7 * u * u * u + 1.7 * u * u)
		pop.Scale = Quick.scale() * grow
		if present then present.Scale = 1 + 0.06 * math.max(0, math.sin((os.clock() - since) * 5)) end
		if pointer then pointer() end
		if taking then -- rolls, lifts off to the upper right, and is back at the start
			local size, v = taking.Size.X.Offset, (os.clock() - since) % FLIGHT / FLIGHT
			local go = math.clamp((v - 0.45) / 0.45, 0, 1)
			taking.Position = UDim2.fromOffset(size * (0.85 + 0.9 * go * go), size * (0.68 - 1.1 * go * go))
			taking.ImageTransparency = math.max(0, (go - 0.75) / 0.25, 1 - v / 0.06)
			taking.Rotation = 14 - 14 * go
		end
		gui.Enabled = true
	end)
end

-- 1080p sizes to this screen's points (the fold cam's box too).
function Quick.scale()
	local view = ScreenFit.view()
	return math.min(view.Y / 1080, view.X / 1400)
end

return Quick
