-- The welcome chest (docs/plan/PROGRESS-EVERY-DAY-PLAN.md item 1; stills OK'd by Alan 2026-12-07,
-- .planning/welcome-chest/storyboard.jpg: "as long as there is animations and sounds and overall liveliness").
-- At the end of a first visit's first match, in the Gift Calendar's place (MenuController), over the game: the main
-- menu's paper plane swoops in from the left carrying the Paper chest on a string, lets it go mid-swoop and zooms off
-- up and away; the chest arcs down to the middle and lands with a squash and a bounce, sparkles puff out, light rays
-- open behind it, the crayon banner "Welcome, pilot!" unrolls above it and "Open your gift!" slides up under it and
-- breathes. While it waits the chest hops and wiggles now and then. A tap on the button or the chest: the chest
-- squeezes and shakes, the banner and button go, and the normal chest opening (ChestOpening) plays the prize.
-- The server gave the chest at the match's end (ProfileService welcomeChest); opening it is an ordinary earned chest.
-- The chest swings on its string as a real pendulum hung from the plane: worked out from the time alone (stepped from
-- 0 each frame), so the same moment always looks the same.
-- Sounds are the game's own: the whoosh as the plane passes, the thump as the chest lands, a shine as the rays open, a
-- rustle as the banner unrolls. The music is turned down while it shows (Audio.quiet).
-- Big on the screen (Alan 2026-12-07: "all kind of small"): about half again the stills' size. The chest is carried a
-- little smaller (further off) and comes at you as it falls, tossed up off the string before it drops.
-- Studio: the dev menu's Rewards > Welcome chest gives a chest and plays it all, the prize included.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Looks = require(Root.Shared.LooksRules)
local PaperUI = require(script.Parent.PaperUI)
local ChestArtwork = require(script.Parent.ChestArtwork)
local ChestOpening = require(script.Parent.ChestOpening)
local Audio = require(script.Parent.Audio)
local curves = require(script.Parent.GiftMoment).curves
local lerp, unit, smooth, back, bounce, along, place = curves.lerp, curves.unit, curves.smooth, curves.back, curves.bounce, curves.along, curves.place
local WelcomeChest = {}

-- Seconds. The plane starts in at START and is gone by START + FLY, at one steady speed all the way (Alan 2026-12-07:
-- "one continuous motion"); the chest lets go at DROP (worked out below: as the plane passes RELEASE_X), first touches
-- down at TOUCH and has stopped bouncing by LAND. The banner opens over UNROLL from TOUCH (Alan: "like a banner", not
-- near instant), and the button comes up once it's open.
local START, FLY, FALL, RELEASE_X, UNROLL = 0.4, 3.4, 0.75, 720, 1.4
local DROP, TOUCH, LAND -- (set once the path is measured)
-- Sheet units (1920 x 1080). The plane at size 1 is the main menu board's (226 x 195); its nose points NOSE degrees
-- above "to the right". The string hangs ROPE below the plane's belly. The chest at rest; the banner; the button.
local PLANE_W, PLANE_H, NOSE, ROPE = 226, 195, 40, 150
local CHEST, CHEST_X, CHEST_Y, CARRY, TOSS = 330, 960, 560, 0.72, 160 -- (CARRY: its size on the string; TOSS: how high it's thrown)
-- As in the stills Alan OK'd (.planning/welcome-chest/storyboard.py), scaled up: the banner just above the chest, its
-- words in its flat middle band (the left and right fifths are its folded ends); the button just below.
local BANNER_W, BANNER_H = 1200, 188 -- (the banner picture is 1363 x 213)
local BANNER_Y = CHEST_Y - CHEST / 2 - 30 - BANNER_H / 2
local BUTTON_W, BUTTON_H = 500, 185 -- (the shop's green Claim paper, 1024 x 378)
local BUTTON_Y = CHEST_Y + CHEST / 2 + 20 + BUTTON_H / 2
-- The plane's way across: { x, y, size }, in from the left, a shallow dip, then up and off the top right. It starts
-- well past the sheet's left edge: a wide screen shows the game further out than the sheet (1920 x 726 shows x -470).
local PATH = { { -1150, 230, 1.6 }, { -500, 235, 1.65 }, { 200, 220, 1.7 }, { 560, 210, 1.75 }, { 900, 195, 1.75 }, { 1280, 100, 1.7 }, { 1750, -80, 1.6 }, { 2450, -460, 1.5 } }
local GRAVITY, DAMP, MAX_SWING = 2500, 2.2, 1 -- the pendulum's pull (sheet units a second squared) and how fast its swing dies down

-- The path measured by distance, so the plane goes at one speed: LENGTHS[i] is how far along it is at q = (i - 1) / 50.
local LENGTHS = { 0 }
do
	local px, py = along(PATH, 0)
	for i = 1, (#PATH - 1) * 50 do
		local x, y = along(PATH, i / 50)
		LENGTHS[i + 1], px, py = LENGTHS[i] + math.sqrt((x - px) ^ 2 + (y - py) ^ 2), x, y
	end
end
local function qAt(d) -- the path's q at distance d along it
	for i = 2, #LENGTHS do
		if LENGTHS[i] >= d then return (i - 2 + (d - LENGTHS[i - 1]) / math.max(LENGTHS[i] - LENGTHS[i - 1], 1e-6)) / 50 end
	end
	return #PATH - 1
end
for i = 1, #LENGTHS do
	if along(PATH, (i - 1) / 50) >= RELEASE_X then DROP = START + FLY * LENGTHS[i] / LENGTHS[#LENGTHS]; break end
end
TOUCH, LAND = DROP + 0.55 * FALL, DROP + FALL
-- Where the plane is at time t: x, y, size, and its heading in degrees.
local function planeAt(t)
	local q = qAt(unit((t - START) / FLY) * LENGTHS[#LENGTHS])
	local x, y, s = along(PATH, q)
	local x1, y1 = along(PATH, math.max(q - 0.02, 0))
	local x2, y2 = along(PATH, math.min(q + 0.02, #PATH - 1))
	return x, y, s, math.deg(math.atan2(y2 - y1, x2 - x1))
end
-- The point the string hangs from (the plane's belly).
local function hook(t)
	local x, y, s = planeAt(t)
	return x, y + 50 * s
end
-- The string's angle from straight down (radians, positive swings the chest to the left) at time t <= DROP: a pendulum
-- whose top moves with the plane, stepped from the start (y is down the screen).
local STEP = 1 / 120
local function swing(t)
	local a, w, at = -0.35, 0, START + 2 * STEP -- (it comes in trailing a little; not from before the plane moves)
	local function accel(tt)
		local x0, y0 = hook(tt - STEP)
		local x1, y1 = hook(tt)
		local x2, y2 = hook(tt + STEP)
		return (x2 - 2 * x1 + x0) / STEP ^ 2, (y2 - 2 * y1 + y0) / STEP ^ 2
	end
	while at < t do
		local ax, ay = accel(at)
		w += (-(GRAVITY - ay) * math.sin(a) - ax * math.cos(a)) / ROPE * STEP - DAMP * w * STEP
		a = math.clamp(a + w * STEP, -MAX_SWING, MAX_SWING) -- (never swings up past the plane)
		if math.abs(a) == MAX_SWING then w = 0 end
		at += STEP
	end
	return a
end
-- The chest on its string: its middle and its turn in degrees.
local function hanging(t)
	local hx, hy = hook(t)
	local a = swing(t)
	local reach = ROPE + CHEST * CARRY * 0.42 -- (the string ties on at the chest's lid)
	return hx + math.sin(a) * reach, hy + math.cos(a) * reach, -math.deg(a), hx, hy, a
end

-- api = { hold(on): frees the mouse and pauses the controls; open(): opens the earned Paper chest (server) }.
-- Yields until the moment and the prize it opened are both over.
-- api.chest and api.title: another chest's id and words (the Crash Course's prize: "Crash Course done!").
function WelcomeChest.play(api)
	local player = Players.LocalPlayer
	local cover, sheet = PaperUI.screen(player:WaitForChild("PlayerGui"), "WelcomeChest", {})
	-- Over the game and its menus, under the chest opening (28); nothing behind takes taps.
	cover.Parent.DisplayOrder, cover.Active, cover.BackgroundTransparency = 24, true, 1
	local dim = Instance.new("Frame")
	dim.Name, dim.Size, dim.BackgroundColor3, dim.BorderSizePixel, dim.ZIndex = "Dim", UDim2.fromScale(1, 1), Color3.new(0, 0, 0), 0, 0
	dim.BackgroundTransparency, dim.Parent, sheet.ZIndex, cover.Visible = 1, cover, 1, true
	local image = PaperUI.image
	-- Back to front: rays, sparkles, string, chest, banner, button, the plane's shadow, the plane.
	local rays = image(sheet, "Rays", Assets.shop.rays, 0, 0, 1, 1)
	local sparkles = {}
	for i = 1, 7 do sparkles[i] = image(sheet, "Sparkle" .. i, Assets.shop.sparkle, 0, 0, 1, 1) end
	local rope = Instance.new("Frame")
	rope.Name, rope.AnchorPoint, rope.BorderSizePixel, rope.BackgroundColor3 = "String", Vector2.new(0.5, 0.5), 0, Color3.fromRGB(74, 54, 38)
	rope.Parent = sheet
	local chest = ChestArtwork.picture(image(sheet, "Chest", "", 0, 0, CHEST, CHEST), Looks.chest(api.chest or "paper"))
	chest.ScaleType = Enum.ScaleType.Stretch -- (it squashes as it lands)
	local banner = image(sheet, "Banner", Assets.ingame.welcomeBanner, 0, 0, BANNER_W, BANNER_H)
	banner.ScaleType = Enum.ScaleType.Stretch -- (it unrolls)
	local welcome = PaperUI.loud(PaperUI.words(banner, "Title", api.title or "Welcome, pilot!", 0, 0, 1, 1, 94))
	welcome.AnchorPoint, welcome.Position, welcome.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.4), UDim2.fromScale(0.62, 0.6)
	welcome.TextXAlignment = Enum.TextXAlignment.Center
	-- White lettering with a dark edge, as in the stills (and the button's).
	local function white(label) label.TextColor3 = Color3.new(1, 1, 1); return PaperUI.blackOutline(label) end
	white(welcome)
	local shadow = image(sheet, "PlaneShadow", Assets.mainmenu.plane, 0, 0, PLANE_W, PLANE_H)
	shadow.ImageColor3 = Color3.new(0, 0, 0)
	local plane = image(sheet, "Plane", Assets.mainmenu.plane, 0, 0, PLANE_W, PLANE_H)
	rays.ZIndex, rope.ZIndex, chest.ZIndex, banner.ZIndex, shadow.ZIndex, plane.ZIndex = 2, 3, 4, 5, 7, 8
	for _, sparkle in sparkles do sparkle.ZIndex = 3 end

	local started, tapped, opened, closing, seenPrize = os.clock(), nil, nil, nil, false
	local function now() return os.clock() - started end
	-- Open your gift! (or the chest itself) once it has landed; a second tap does nothing.
	local function press()
		local t = now()
		if not tapped and t > TOUCH + UNROLL then tapped = t end
	end
	local button = PaperUI.button(sheet, "Open", Assets.shop.claimGreen, "Open your gift!", 0, 0, BUTTON_W, BUTTON_H, -1, press, 62)
	button.ZIndex = 6
	white(button.Label)
	local breathe = Instance.new("UIScale")
	breathe.Parent = button
	local chestHit = Instance.new("TextButton")
	chestHit.Name, chestHit.Text, chestHit.BackgroundTransparency, chestHit.AnchorPoint = "ChestHit", "", 1, Vector2.new(0.5, 0.5)
	chestHit.Position, chestHit.Size, chestHit.ZIndex, chestHit.Parent = UDim2.fromOffset(CHEST_X, CHEST_Y), UDim2.fromOffset(CHEST + 80, CHEST + 40), 6, sheet
	chestHit.Activated:Connect(press)

	local function draw(t)
		local away = closing and t - closing or nil -- seconds since the banner and button started to go
		dim.BackgroundTransparency = 1 - 0.55 * smooth(t / 0.5)

		-- The plane and its shadow (further off the nearer it is: the bigger it is).
		local px, py, ps, heading = planeAt(t)
		plane.Visible = t >= START and t < START + FLY
		shadow.Visible = plane.Visible
		local wobble = 3 * math.sin(t * 9)
		place(plane, px, py, PLANE_W * ps, PLANE_H * ps, heading + NOSE + wobble)
		local fall = 70 * (ps - 1) + 20
		place(shadow, px + fall * 0.5, py + fall * 0.9, PLANE_W * ps, PLANE_H * ps, heading + NOSE + wobble)
		shadow.ImageTransparency = 0.6

		-- The chest: hangs and swings; let go, it arcs to the middle, lands with a squash and two bounces, then waits
		-- with a hop and a wiggle now and then; tapped, it squeezes and shakes.
		local cx, cy, turn, hx, hy, a = hanging(math.min(t, DROP))
		local squash, k = 0, CARRY
		if t >= DROP then
			local u = (t - DROP) / FALL
			local x0, y0, r0 = cx, cy, turn
			cx = lerp(x0, CHEST_X, 1 - (1 - unit(u)) ^ 1.6)
			cy = lerp(y0, CHEST_Y, bounce(u)) - TOSS * math.sin(math.pi * unit(u / 0.55))
			k = lerp(CARRY, 1, smooth(u / 0.55))
			turn = lerp(r0, 0, smooth(u / 0.55)) + 4 * math.sin(unit(u) * math.pi * 3) * (1 - unit(u))
			squash = 0.18 * math.exp(-((u - 0.55) / 0.07) ^ 2) + 0.07 * math.exp(-((u - 0.85) / 0.05) ^ 2)
			local idle = (t - LAND - 1) % 1.8
			if tapped and t >= tapped then
				local k = t - tapped
				squash, turn = 0.14 * math.sin(unit(k / 0.35) * math.pi), 6 * math.sin(t * 60) * (1 - unit(k / 0.5))
			elseif t > LAND + 1 and idle < 0.55 then
				turn, cy = 7 * math.sin(idle * 38) * (1 - idle / 0.55), cy - 22 * math.sin(idle / 0.55 * math.pi)
			end
		end
		chest.Visible = t >= START and not seenPrize
		place(chest, cx, cy + CHEST * k * squash / 2, CHEST * k * (1 + squash), CHEST * k * (1 - squash), turn)
		chestHit.Visible = t >= LAND and not tapped

		-- The string: taut to the chest until it lets go, then flaps behind the plane and is gone.
		local free = t >= DROP and t - DROP or nil
		local ra, length = a, ROPE
		if free then
			hx, hy = hook(t)
			ra, length = lerp(a, -1.1, smooth(free / 0.4)), ROPE * (1 - 0.5 * smooth(free / 0.5))
		end
		local ex, ey = hx + math.sin(ra) * length, hy + math.cos(ra) * length
		rope.Visible = t >= START and (not free or free < 0.5)
		place(rope, (hx + ex) / 2, (hy + ey) / 2, 7, length, -math.deg(ra))
		rope.BackgroundTransparency = free and smooth(free / 0.5) or 0

		-- Sparkles puff out as it lands; the rays open behind it and turn.
		local puff = t - TOUCH
		for i, sparkle in sparkles do
			local angle = math.rad(-90 + (i - 4) * 28)
			local u = unit(puff / 0.7)
			local far = 175 + 130 * (1 - (1 - u) ^ 2)
			local size = 80 * math.sin(u * math.pi) * (i % 2 == 0 and 0.75 or 1)
			sparkle.Visible = puff >= 0 and u < 1
			place(sparkle, CHEST_X + math.cos(angle) * far * 1.3, CHEST_Y + 60 + math.sin(angle) * far, size, size, u * 90)
		end
		local open = back((t - LAND) / 0.5) * (away and 1 - smooth(away / 0.35) or 1)
		rays.Visible = open > 0.02
		local size = 620 * open * (1 + 0.04 * math.sin(t * 2.2))
		place(rays, CHEST_X, CHEST_Y, size, size, t * 18)
		rays.ImageTransparency = 0.2

		-- The banner unrolls from the middle out, then sways; the button slides up and breathes.
		-- (going, it fades as one piece with its words rather than rolling up: rolled, its words would leave first)
		local u = unit((t - TOUCH) / UNROLL)
		local roll = (1 - (1 - u) ^ 3 + 0.03 * math.sin(u * math.pi)) * (away and 1 - 0.1 * smooth(away / 0.3) or 1)
		local gone = away and smooth(away / 0.3) or 0
		banner.Visible = roll > 0.02 and gone < 1
		banner.ImageTransparency = gone
		welcome.TextTransparency = math.max(1 - smooth((roll - 0.85) / 0.15), gone) -- (the words show once it's open)
		place(banner, 960, BANNER_Y + 5 * math.sin(t * 1.7), BANNER_W * roll, BANNER_H * (0.6 + 0.4 * unit(roll)), 1.2 * math.sin(t * 1.3))
		local by = lerp(1250, BUTTON_Y, back((t - TOUCH - UNROLL + 0.2) / 0.45))
		if away then by = lerp(BUTTON_Y, 1250, smooth(away / 0.3)) end
		button.Position = UDim2.fromOffset(960, by)
		breathe.Scale = 1 + 0.035 * math.sin(t * 4) * unit((t - TOUCH - UNROLL - 0.3) / 0.3)
	end

	local heard = 0
	local function sounds(t)
		local function at(when, name, loud)
			if heard < when and t >= when then
				local sound = Audio.play(name)
				if sound and loud then sound.Volume *= loud end
			end
		end
		-- (the shine at a third: Alan 2026-12-07, "way too loud")
		at(START + 0.55, "flight"); at(TOUCH, "land"); at(LAND, "shine", 1 / 3); at(TOUCH + 0.05, "rustle")
		heard = t
	end

	api.hold(true)
	Audio.quiet("welcome", true)
	local openedAt = nil
	local done = Instance.new("BindableEvent")
	local frame = RunService.RenderStepped:Connect(function()
		local t = now()
		-- The squeeze, then the server opens it; the banner and button go as the prize comes up.
		if tapped and not opened and t >= tapped + 0.3 then opened, closing, openedAt = t, t, os.clock(); api.open() end
		if ChestOpening.busy() then seenPrize = true end
		-- Over once the prize has been looked at (or if it never came in 5 s: the chest stays in the Hangar).
		if openedAt and not ChestOpening.busy() and (seenPrize or os.clock() - openedAt > 5) then done:Fire(); return end
		draw(t)
		sounds(t)
	end)
	done.Event:Wait()
	frame:Disconnect()
	cover.Parent:Destroy()
	Audio.quiet("welcome", false)
	api.hold(false)
end

return WelcomeChest
