-- Fold It Up, a 1st-place emote (docs/workshop/emotes/fold-it-up.md; Alan's OK 2026-11-22, and his rework of
-- 2026-11-23: "it looked like it was actually taking the screen ... the screen goes dark as she's pulling the frame
-- ... zooming out ... then switch to a camera somewhere else ... she'll turn to that camera, crumple it up, and throw
-- it away"). Smug: the kid sizes you up, rubs their hands, reaches straight at the camera and pinches the picture.
-- The picture itself, still live, shrinks away into black; a beat of black; then the camera is round to the kid's
-- left, the kid holds a sheet, turns to this camera and shows it: only a crayon drawing of the winners. They crumple
-- it and toss it over the shoulder without looking. The body is the clip FoldItUp (tools/emote_cuts/fold-it-up.lua).
-- The hand at the lens (Alan: "you should really only see the hand coming towards you ... fast"): the real right hand
-- is hidden and a copy slides along the line from the lens to the real wrist: on the screen it never leaves the wrist,
-- only grows. No arm is stretched, so sleeves and 3D clothes never move; it works on any R15 body.
-- The picture shrinking, with no screenshot: a wider lens shows the old picture exactly, only smaller. From the pinch
-- the lens widens (`fov`, the scene's hook) while black bars at the lens, with a paper-white rim, cover everything
-- outside the old picture, and the camera rolls a little: a sheet pulled away, tilting. The big hand does not go back
-- with it: it holds the picture by its bottom edge, big, a part of it over the picture (Alan on the fourth run: "you
-- see her giant hand in the frame, but also wrapped around the frame", and no white rim: "it calls to the eye too
-- much"). Then that camera goes out: the black closes over it (FADE), stays (DARK) while the lens goes back to its own
-- angle and the camera swings SIDE degrees round 1st (`camera`), and lifts slowly on the new view (OPEN) (Alan: "a
-- smooth transition ... that camera went out, we're switching to this camera").
local RunService = game:GetService("RunService")

local FoldItUp = {}
-- The hands together, twice, with the elbows bent on every body (Alan 2026-11-24, on a body with long arms: "they're
-- not bending their elbows; they're keeping them straight", the hands down at the waist, "very inappropriate"; "they
-- bend their elbows to bring their hands up to their chest"). A clip turns joints by fixed angles, so each body's arm
-- lengths carried the hands somewhere else: after the clip has posed the arms they are bent again (the scene's
-- bendArm, as A+'s card and Good Game's clap) to a place worked out from the chest alone. Two different moves (Alan
-- the same day, on the first try, which gave both one quick rub: "way too fast ... confident is slow and measured",
-- and "the rubbing of hands motion before they grab the screen is like they're scheming ... after, when they throw it
-- away, it's supposed to be like they're brushing off their hands ... less close to the body and more of just like a
-- lax, like slow"):
-- * SCHEME, before the reach: the hands come up early (the clip's arms only hang until then) and rub close to the
--   chest, palm sliding along palm, two slow strokes;
-- * BRUSH, after the toss: lower and further out, the elbows loose at the sides, the right hand wiped down across
--   the left and back up; each pass is one of the two dust sounds.
-- Each: `at`, seconds after 1st's light { the arms start up, the hands are there, the strokes end, the arms are the
-- clip's again }; a stroke's seconds; how far a hand travels (winner heights); where the hands meet: up the chest
-- from its middle (of its height) and out in front of it (winner heights); the elbows: out past the chest's side and
-- down (winner heights).
local SCHEME = { at = { 1.1, 1.5, 2.9, 3.2 }, stroke = 0.7, far = 0.045, up = 0.15, out = 0.09, elbow = { 0.2, 0.6 } }
local BRUSH = { at = { 8.55, 8.85, 9.65, 9.9 }, stroke = 0.8, far = 0.07, up = -0.15, out = 0.13, elbow = { 0.08, 0.6 } }
local MARKS = { Pinch = 3.3, Back = 3.8, Show = 4.5, Crumple = 6.6, Ball = 7.6, Release = 8.15 } -- the clip's own (its draft's attributes win)
local REACH_FROM = 3.05 -- the copy hand leaves the kid's own hand (the reach is under way) and covers the picture at Pinch
local SHOT_FOV, WIDE = 50, 120 -- the scene's lens, and Roblox's widest: the picture a quarter of its size (0.27)
local SHRINK, FADE, DARK, OPEN = 0.6, 0.25, 0.35, 0.4 -- seconds: the picture shrinking; the black closing; all black; the black lifting on the new camera
local ROLL = 9 -- degrees the shrinking picture tilts
local HAND_AT = 2 -- studs from the lens where the hand holds the picture's corner (in front of the black, MASK)
local HOLD_TALL = { 0.4, 0.26 } -- the holding hand's size, of the screen's height: at the pinch and when the picture is smallest
local NEAREST, COVER = 0.3, 2 -- the reaching hand at the pinch: studs from the lens, and how many pictures its broad side is across, both ways (only its middle is on the screen)
local COVERED, GRIP_IN = 0.06, 0.4 -- seconds the picture stays covered after the pinch; seconds the hand then takes to pull back to the corner
local GRIP_OVER = 0.15 -- the share of the hand out past the corner it holds
local LAMP = 1 -- a small light at the lens while the hand is there (it is out of every spotlight)
local SIDE, FAR = 20, 1.15 -- the second camera: degrees round 1st, to the kid's left (the toss goes off to the far side), and how much further from 1st than the front one (at 30 degrees and the same distance the near runner-up sat low in the corner, its books at the picture's bottom edge: the fifth run)
local BACK_AT, BACK_FOR = 9.4, 0.9 -- the camera swings back to the front, the kid turning with it: the scene's glide home starts from the front (from the side it went through furniture: the third run)
local TURN_BY, TURN_AFTER = 0.6, 0.1 -- the kid turns to the second camera: seconds it takes, and after the black starts lifting
local MASK = 3 -- studs in front of the lens where the black bars sit (behind the holding hand, far in front of the winners)
local POSTER_TALL, POSTER_WIDE = 0.5, 0.5 * 4 / 3 -- winner heights (Alan: "poster size, about half")
local IN_FRONT = 0.04 -- the poster this many winner heights in front of the hands holding it
local BALL = 0.11 -- the ball's size, winner heights
local TOSS = Vector3.new(0.1, 1.8, 2.0) -- the ball's start speed, winner heights a second: { to the kid's right, up, back }
local FALL, GONE = 4, 1.1 -- winner heights a second each second; seconds after Release it is gone (into the dark)
local PAPER = Color3.fromRGB(246, 244, 238)
local CREASE = Color3.fromRGB(214, 212, 205)
-- On a duel's roof: the ball in the drawing's colours (white on the cream wall it was not seen), tossed further out to the side.
local ROOF_BALL, ROOF_TOSS = { Color3.fromRGB(120, 185, 245), Color3.fromRGB(235, 120, 70), Color3.fromRGB(246, 244, 238) }, Vector3.new(1.1, 1.9, 1.2)
local DRAWING = "rbxassetid://114077761748868" -- the crayon drawing Alan picked (2a), uploaded 2026-11-22 at 1024 x 768 (assets/ui/emotes/fold-it-up-drawing.png)
local DRAWING_SIZE = Vector2.new(1024, 768)
-- The sounds, cut from Alan's reference video (.planning/emotes/fold-it-up-gemini-api-2.mp4) into
-- assets/audio/emotes/fold-it-up-*.ogg, each starting 0.025 s before its first sound and raised 5 dB; the figure's own
-- "hmmm" (13.8 to 14.5 s of the video) left out (Alan). Seconds after 1st's light; played from `step`.
local LEAD = 0.025
FoldItUp.sounds = {
	{ "foldPeel", MARKS.Pinch - LEAD }, -- the picture pulled away: crinkle and peel (the video's 5.52 to 6.67 s)
	{ "foldFlap", MARKS.Pinch + SHRINK + FADE + DARK - LEAD }, -- the black lifts: the sheet in the hands (6.78 s)
	{ "foldScrunch", MARKS.Crumple - LEAD }, -- crumpled (9.51 to 10.58 s)
	{ "foldToss", MARKS.Release - LEAD }, -- the toss (11.24 s)
	-- the hands brushed off, one tap as the right hand passes the left each way (12.12 s)
	{ "foldDust", BRUSH.at[2] + BRUSH.stroke / 4 - LEAD }, { "foldDust", BRUSH.at[2] + BRUSH.stroke * 3 / 4 - LEAD },
}
FoldItUp.firstSound = MARKS.Pinch - LEAD
FoldItUp.hides = REACH_FROM -- the hand comes at the lens: the runner-ups are seen until then (kit.seenFor)

local function unseen(part) part.Transparency = 1; return part end

-- A flat colour at the lens that no light touches: an unseen part with a filled SurfaceGui (the scene's curtain's way).
local function flat(parent, color, name)
	local part = Instance.new("Part")
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Transparency = name, true, false, false, false, false, 1
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.LightInfluence, gui.SizingMode, gui.CanvasSize, gui.Enabled = Enum.NormalId.Back, 0, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(50, 50), false
	local fill = Instance.new("Frame")
	fill.Size, fill.BorderSizePixel, fill.BackgroundColor3, fill.Parent = UDim2.fromScale(1, 1), 0, color, gui
	gui.Parent, part.Parent = part, parent
	return { part = part, gui = gui, fill = fill }
end

-- On a duel's roof or the bell tower (kit.roof) the sheet shows that instead (Alan 2027-01-01: "it's a different image"): whoever won, one to three, arms up on the
-- tallest building, a big 1 over the first, in crayon strokes.
local function onRoof(kit, sheet)
	local V, ink = Vector2.new, Color3.fromRGB(45, 42, 55)
	local function pen(color, points, closed, thick) kit.pen(sheet, color, points, closed, thick) end
	local function scribble(color, x0, y0, x1, y1, thick) -- filled the way a crayon fills: to and fro
		local points, n = {}, math.ceil((y1 - y0) / (thick * 0.8))
		for i = 0, n do table.insert(points, V((i % 2 == 0 and x0 or x1) + 5 * math.sin(i * 2.7), y0 + (y1 - y0) * i / n)) end
		pen(color, points, false, thick)
	end
	scribble(Color3.fromRGB(150, 205, 250), 40, 40, 984, 500, 46)
	scribble(Color3.fromRGB(90, 185, 85), 40, 690, 984, 735, 40)
	scribble(Color3.fromRGB(235, 120, 70), 300, 480, 724, 735, 34)
	pen(ink, { V(290, 735), V(288, 600), V(290, 468), V(512, 464), V(734, 468), V(736, 600), V(734, 735) }, false, 12)
	for x = 360, 620, 130 do
		pen(Color3.fromRGB(255, 222, 70), { V(x, 560), V(x + 44, 558), V(x + 46, 624), V(x, 626) }, true, 24)
		pen(ink, { V(x - 12, 546), V(x + 58, 544), V(x + 60, 640), V(x - 12, 642) }, true, 8)
	end
	local sun = {}
	for i = 1, 10 do sun[i] = V(880, 130) + V(math.cos(i * 0.628), math.sin(i * 0.628)) * 40 end
	pen(Color3.fromRGB(255, 205, 30), sun, true, 46)
	local function kid(x, tall, color)
		local foot = 462
		local hip, neck, head = foot - tall * 0.34, foot - tall * 0.68, tall * 0.15
		local round = {}
		for i = 1, 12 do round[i] = V(x, neck - head) + V(math.cos(i * 0.5236), math.sin(i * 0.5236)) * head * (1 + 0.05 * math.sin(i * 2.3)) end
		pen(Color3.fromRGB(255, 226, 190), { V(x - head * 0.4, neck - head), V(x + head * 0.4, neck - head) }, false, head * 1.5)
		pen(ink, round, true, 11)
		pen(ink, { V(x - head * 0.4, neck - head * 0.8), V(x, neck - head * 0.5), V(x + head * 0.4, neck - head * 0.8) }, false, 7)
		for side = -1, 1, 2 do
			pen(ink, { V(x + side * head * 0.35, neck - head * 1.3), V(x + side * head * 0.35, neck - head * 1.1) }, false, 9)
			pen(ink, { V(x, hip), V(x + side * tall * 0.07, hip + tall * 0.17), V(x + side * tall * 0.11, foot) }, false, 14)
			pen(color, { V(x, neck + tall * 0.05), V(x + side * tall * 0.17, neck - tall * 0.08), V(x + side * tall * 0.25, neck - tall * 0.26) }, false, 15)
		end
		pen(color, { V(x, neck), V(x + 2, (neck + hip) / 2), V(x, hip) }, false, 34)
	end
	local two, three = kit.roof.winners == 2, kit.roof.winners == 3
	local first = two and 590 or 512
	if two then kid(415, 230, Color3.fromRGB(50, 110, 230)) end
	if three then kid(668, 230, Color3.fromRGB(50, 110, 230)); kid(356, 205, Color3.fromRGB(70, 160, 70)) end
	kid(first, 290, Color3.fromRGB(225, 50, 45))
	local one = Color3.fromRGB(235, 150, 10)
	pen(one, { V(first - 26, 92), V(first - 4, 74), V(first + 10, 52), V(first + 10, 110), V(first + 10, 158) }, false, 20)
end

-- The poster's face: the drawing (plain paper if there is none).
local function face(part, side, kit)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.CanvasSize, gui.LightInfluence = side, Enum.SurfaceGuiSizingMode.FixedSize, DRAWING_SIZE, 0.6
	local back = Instance.new("Frame")
	back.Size, back.BackgroundColor3, back.BorderSizePixel, back.Parent = UDim2.fromScale(1, 1), PAPER, 0, gui
	if kit.roof then
		if side == Enum.NormalId.Front then onRoof(kit, back) end
	elseif DRAWING ~= "" and side == Enum.NormalId.Front then
		local image = Instance.new("ImageLabel")
		image.Size, image.BackgroundTransparency, image.Image, image.Parent = UDim2.fromScale(1, 1), 1, DRAWING, back
	end
	gui.Parent = part
	return gui
end

-- From RunService.PreSimulation (the clip has posed the body for this frame; `at`: where a part is by that pose):
-- both hands to their meeting point, each half a hand's thickness to its own side.
local function rubArms(st, joints, at)
	if not st.who.model:IsDescendantOf(game) then st.bent:Disconnect(); return end
	local t, ease = st.since or -1, st.kit.ease
	for _, move in { SCHEME, BRUSH } do
		local a = move.at
		local weight = ease((t - a[1]) / (a[2] - a[1])) * (1 - ease((t - a[3]) / (a[4] - a[3])))
		if weight > 0 then
			local chest, torso, kid = at(st.chest), st.chest.Size, st.kid
			local middle = chest * Vector3.new(0, move.up * torso.Y, -torso.Z / 2 - move.out * kid)
			local turn = math.clamp((t - a[2]) / move.stroke, 0, (a[3] - a[2]) / move.stroke) * 2 * math.pi
			-- the scheme: each palm up the other and back, opposite ways; the brush: the right hand from up and back,
			-- down and forward across the left and up again, the left giving a little the other way
			local right, left
			if move == SCHEME then
				right = chest.UpVector * (1 - math.cos(turn)) / 2 * move.far * kid
				left = -right
			else
				right = (chest.UpVector * 0.8 - chest.LookVector * 0.6) * math.cos(turn) * move.far * kid
				left = -right * 0.3
			end
			for side, arm in st.arms do
				local size = arm.hand.Size
				local aside = chest.RightVector * arm.sign * math.min(size.X, size.Y, size.Z) / 2
				local elbow = chest * Vector3.new(arm.sign * (torso.X / 2 + move.elbow[1] * kid), -move.elbow[2] * kid, 0.12 * kid)
				st.kit.bendArm(joints, at, arm.upper, arm.lower, arm.hand, middle + aside + (side == "Right" and right or left), elbow, weight)
			end
		end
	end
end

function FoldItUp.start(kit, who)
	local id, draft = kit.ourClip("FoldItUp")
	local marks = draft and draft:GetAttributes() or kit.Rounds.fold_it_up or MARKS
	local st = { kit = kit, who = who, marks = {}, heard = {} }
	for name, at in MARKS do st.marks[name] = marks[name] or at end
	st.cutAt = st.marks.Pinch + SHRINK -- the picture is at its smallest: the black starts closing
	st.darkAt = st.cutAt + FADE -- all black: the second camera from here
	st.openAt = st.darkAt + DARK -- the black starts lifting
	if id then
		local animation = Instance.new("Animation"); animation.AnimationId = id
		st.track = who.animator:LoadAnimation(animation)
		st.track.Looped, st.track.Priority = false, Enum.AnimationPriority.Action
		st.track:Play(0, 1, 0) -- its first pose from the dark on
		st.held = true
	else
		st.track = { Play = function() end, AdjustSpeed = function() end }
	end
	st.kid = kit.Avatars.standing_height_studs / who.scale -- a winner's height, in the small winner's studs
	local cast = who.cast
	-- the arms, for the rub and the dusting (rubArms)
	st.chest, st.arms = who.model:FindFirstChild("UpperTorso"), {}
	for side, sign in { Right = 1, Left = -1 } do
		local upper, lower, hand = who.model:FindFirstChild(side .. "UpperArm"), who.model:FindFirstChild(side .. "LowerArm"), who.model:FindFirstChild(side .. "Hand")
		if upper and lower and hand then st.arms[side] = { upper = upper, lower = lower, hand = hand, sign = sign } end
	end
	if kit.rig and kit.bendArm and st.chest then
		local joints, at = kit.rig(who.model)
		st.bent = RunService.PreSimulation:Connect(function() rubArms(st, joints, at) end)
	end
	-- the copy of the right hand that comes at the lens
	local hand = who.model:FindFirstChild("RightHand")
	if hand then
		local copy = hand:Clone()
		for _, item in copy:GetDescendants() do
			if not (item:IsA("SurfaceAppearance") or item:IsA("SpecialMesh") or item:IsA("Decal") or item:IsA("Texture")) then item:Destroy() end
		end
		copy.Name, copy.Anchored, copy.CanCollide, copy.CanQuery, copy.CanTouch, copy.CastShadow = "FoldItUpHand", true, false, false, false, false
		copy.LocalTransparencyModifier, copy.Transparency = 0, 1
		copy.Parent = cast
		st.hand, st.realHand, st.handSize = copy, hand, hand.Size
	end
	-- at the lens: four black bars round the old picture, one black over everything, and a small light for the hand
	st.bars = {}
	for i = 1, 4 do st.bars[i] = flat(cast, Color3.new(), "FoldItUpBar") end
	st.black = flat(cast, Color3.new(), "FoldItUpBlack")
	st.lamp = unseen(kit.paper(cast, PAPER))
	st.lamp.Name = "FoldItUpLamp"
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Shadows, light.Enabled, light.Parent = 8, LAMP, false, false, st.lamp
	st.light = light
	-- the poster: the drawing on its front, plain paper behind
	local poster = unseen(kit.paper(cast, PAPER))
	poster.Name, poster.Size = "FoldItUpPoster", Vector3.new(POSTER_WIDE * st.kid, POSTER_TALL * st.kid, 0.004 * st.kid)
	st.poster, st.front, st.back = poster, face(poster, Enum.NormalId.Front, kit), face(poster, Enum.NormalId.Back, kit)
	st.front.Enabled, st.back.Enabled = false, false
	-- the ball: three lumps, so it is not a perfect sphere
	st.ball = {}
	for i = 1, 3 do st.ball[i] = unseen(kit.paper(cast, kit.roof and ROOF_BALL[i] or i == 2 and CREASE or PAPER, Enum.PartType.Ball)) end
	return st
end

-- How small the old picture is on the screen `t` seconds after 1st's light (1: whole; fast at first: a yank).
local function shrunk(st, t)
	local s = math.clamp((t - st.marks.Pinch) / SHRINK, 0, 1)
	local least = math.tan(math.rad(SHOT_FOV / 2)) / math.tan(math.rad(WIDE / 2))
	return 1 - (1 - least) * (1 - (1 - s) ^ 2)
end

-- The lens angle (the scene's hook): wider while the picture shrinks, its own again from the black on.
function FoldItUp.fov(st, t)
	if t < st.marks.Pinch or t >= st.darkAt then return SHOT_FOV end
	return 2 * math.deg(math.atan(math.tan(math.rad(SHOT_FOV / 2)) / shrunk(st, t)))
end

-- How far round the camera is (1: the second camera's place; back to 0 before the scene leaves), and how far the kid
-- has turned to it.
-- (A duel's roof: the camera stays where it is. Swung round one or two kids on a roof it looked past them: Alan 2027-01-01.)
local function round(st, t) return (st.kit.roof or t < st.darkAt) and 0 or 1 - st.kit.ease(math.clamp((t - BACK_AT) / BACK_FOR, 0, 1)) end
local function turned(st, t) return st.kit.ease(math.clamp((t - st.openAt - TURN_AFTER) / TURN_BY, 0, 1)) * round(st, t) end

-- The camera: the scene's own, rolling as the picture shrinks; from the black on, swung SIDE degrees round 1st.
function FoldItUp.camera(st, steady, t)
	if t < st.marks.Pinch then return steady end
	if t < st.darkAt then return steady * CFrame.Angles(0, 0, math.rad(ROLL) * (1 - shrunk(st, t)) / (1 - shrunk(st, st.cutAt))) end
	local spot = st.spot or st.who.desk.Position
	local r = round(st, t)
	local view = CFrame.new(spot) * CFrame.Angles(0, math.rad(SIDE) * r, 0) * CFrame.new(-spot) * steady
	view += (view.Position - spot) * Vector3.new(1, 0, 1) * (FAR - 1) * r
	-- turned so 2nd and 3rd are as far from the picture's middle as each other (aimed at 1st, the near runner-up
	-- was out of the picture: the third run)
	if st.others and not st.kit.roof then
		local function flatTo(point) local v = point - view.Position; return Vector3.new(v.X, 0, v.Z).Unit end
		local a, b, look = flatTo(st.others[1]), flatTo(st.others[2]), Vector3.new(view.LookVector.X, 0, view.LookVector.Z).Unit
		local mid = (a + b).Unit
		local by = math.atan2(look:Cross(mid).Y, look:Dot(mid))
		view = CFrame.new(view.Position) * CFrame.Angles(0, by, 0) * view.Rotation
	end
	return view
end

-- A flat colour's part put `depth` studs in front of `view`, its middle at (x, y) there, w by h.
local function put(piece, view, depth, x, y, w, h, clear)
	piece.part.Size, piece.part.CFrame = Vector3.new(w, h, 0.01), view * CFrame.new(x, y, -depth)
	piece.gui.Enabled, piece.fill.BackgroundTransparency = true, clear or 0
end

-- Where the poster is: both hands' middle, just in front of them, its drawing the way the kid faces.
local function posterAt(st, t, facing)
	local model = st.who.model
	local right, left = model:FindFirstChild("RightHand"), model:FindFirstChild("LeftHand")
	if not right or not left then return nil end
	local middle = (right.Position + left.Position) / 2 + facing * IN_FRONT * st.kid
	return CFrame.lookAt(middle, middle + facing, Vector3.yAxis)
end

function FoldItUp.step(st, since, shot, steady, winners, fov)
	st.since = since -- for `rubArms`
	if since < 0 then return end
	-- the sounds, each once at its time (not if the frame is long past it); nothing seen changes
	for i, s in FoldItUp.sounds do
		if not st.heard[i] and since >= s[2] then
			st.heard[i] = true
			if since < s[2] + 0.3 then st.kit.Audio.play(s[1]) end
		end
	end
	local marks, kid, who = st.marks, st.kid, st.who
	local me = winners and winners[1]
	if me and me.spot then st.spot = me.spot end -- where 1st really stands: what the second camera swings round
	if winners and winners[2] and winners[3] and winners[2].spot and winners[3].spot then st.others = { winners[2].spot, winners[3].spot } end
	-- the kid turns to the second camera (the scene has just put them at their spot, facing the room)
	local turn = turned(st, since)
	local stand = who.desk * CFrame.Angles(0, math.rad(SIDE) * turn, 0)
	if me and me.shift and since >= st.darkAt then who.model:PivotTo(stand + me.shift) end
	local facing = stand.LookVector
	local screen = workspace.CurrentCamera.ViewportSize
	local aspect = screen.X / math.max(screen.Y, 1)
	-- the hand at the lens: out along the line to the wrist as it reaches (on the screen it stays on the wrist and
	-- grows); from the pinch it holds the picture's bottom edge, in the unrolled camera's frame like the picture, and
	-- stays big while the picture shrinks; gone with the black
	if st.hand then
		local out = since >= REACH_FROM and since < st.darkAt
		st.realHand.LocalTransparencyModifier = out and 1 or 0
		st.light.Enabled = out
		if out then
			-- forced perspective (Alan on the seventh run: "the hand takes up the whole camera", no arm seen): the copy
			-- comes from the kid's own hand at the lens, growing by the same share each moment (it rushes in, it does
			-- not pop), turning its broadest side square to the lens, until at the pinch it is so big and near that only
			-- its middle is on the screen (COVER pictures across both ways): solid on any body, with no outline (the
			-- eighth run's colour flat showed the scene through and the hand's edge inside it). Behind it the picture
			-- starts to shrink. After COVERED it pulls back to the picture's top left corner (his mark on the fifth
			-- run), smaller by the same share each moment over GRIP_IN, so it is seen going there; it holds the corner,
			-- big, fingertips over it, as the picture is pulled away
			local tanNow = math.tan(math.rad((fov or SHOT_FOV) / 2))
			local own = steady:ToObjectSpace(st.realHand.CFrame)
			local far = math.max(-own.Position.Z, NEAREST)
			-- covering: its thin way at the lens, its long way across the picture
			local dims = { st.handSize.X, st.handSize.Y, st.handSize.Z }
			local thin, long = 1, 1
			for i = 2, 3 do
				if dims[i] < dims[thin] then thin = i end
				if dims[i] > dims[long] then long = i end
			end
			if long == thin then long = thin % 3 + 1 end
			local third = 6 - thin - long
			local way = {}
			way[thin], way[long], way[third] = Vector3.zAxis, Vector3.xAxis, Vector3.yAxis
			if way[1]:Cross(way[2]):Dot(way[3]) < 0 then way[third] = -Vector3.yAxis end
			local square = CFrame.fromMatrix(Vector3.zero, way[1], way[2], way[3])
			local cover = COVER * 2 * NEAREST * tanNow * math.max(aspect / dims[long], 1 / dims[third]) -- how many times its own size
			-- holding the corner
			local held = math.clamp((since - marks.Pinch) / SHRINK, 0, 1)
			local tall = (HOLD_TALL[1] + (HOLD_TALL[2] - HOLD_TALL[1]) * held) * 2 * HAND_AT * tanNow
			local hy = HAND_AT * math.tan(math.rad(SHOT_FOV / 2)) -- the old picture's half height, HAND_AT from the lens
			local d = Vector3.new(-1, 1, 0).Unit -- up and to the left: the way the fingertips point, out over the corner
			local middle = Vector3.new(-hy * aspect, hy, -HAND_AT) - d * tall * (0.5 - GRIP_OVER)
			-- palm to us (a right hand's palm is its own left side), its own down (the fingertips) along d
			local grip = CFrame.fromMatrix(Vector3.zero, -Vector3.zAxis, -d, Vector3.new(-d.Y, d.X, 0))
			local hold = tall / math.max(dims[1], dims[2], dims[3])
			local at, size
			if since < marks.Pinch then
				local near = math.min(st.kit.ease((since - REACH_FROM) / (marks.Pinch - REACH_FROM)) ^ 1.5, 1) -- speeding up
				local depth = far * (NEAREST / far) ^ near
				local aside = own.Position * (depth / far) * (1 - near * near) -- on the kid's hand at first, the picture's middle at the pinch
				at = steady * (own.Rotation:Lerp(square, near) + Vector3.new(aside.X, aside.Y, -depth))
				size = st.handSize * cover ^ near
			else
				local g = math.clamp((since - marks.Pinch - COVERED) / GRIP_IN, 0, 1)
				local depth = NEAREST * (HAND_AT / NEAREST) ^ g
				local s = st.kit.ease(g)
				at = steady * (square:Lerp(grip, s) + Vector3.new(middle.X / HAND_AT * depth * s, middle.Y / HAND_AT * depth * s, -depth))
				size = st.handSize * cover * (hold / cover) ^ g
			end
			st.hand.Size, st.hand.CFrame, st.hand.Transparency = size, at, 0
			st.lamp.CFrame = shot
		else
			st.hand.Transparency = 1
		end
	end
	-- the black bars round the old picture: it sits where the scene's own lens saw it, in the unrolled camera's frame
	if since >= marks.Pinch and since < st.darkAt then
		local hy = MASK * math.tan(math.rad(SHOT_FOV / 2))
		local hx, big = hy * aspect, MASK * 30
		for i, at in { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } } do
			local x, y = at[1], at[2]
			put(st.bars[i], steady, MASK, x * (hx + big / 2), y * (hy + big / 2), x ~= 0 and big or 3 * big, y ~= 0 and big or 3 * big)
		end
	else
		for i = 1, 4 do st.bars[i].gui.Enabled = false end
	end
	-- that camera goes out: the black closes over everything (the hand too), stays, and lifts on the second camera
	local dark = since < st.cutAt and 0 or since < st.darkAt and (since - st.cutAt) / FADE or since < st.openAt and 1 or 1 - (since - st.openAt) / OPEN
	if dark > 0 then
		local near = 0.15 -- studs: nearer than the hand
		local hy = near * math.tan(math.rad(math.max(fov or SHOT_FOV, SHOT_FOV) / 2)) * 1.3
		put(st.black, shot, near, 0, 0, 2 * hy * aspect, 2 * hy, 1 - st.kit.ease(dark))
	else
		st.black.gui.Enabled = false
	end
	-- the poster: in the hands from the black on, until it is crumpled away
	local crumpled = (since - marks.Crumple) / (marks.Ball - marks.Crumple)
	if since >= st.darkAt and crumpled < 1 then
		local at = posterAt(st, since, facing)
		if at then
			local squash = math.clamp(crumpled, 0, 1)
			local shrink = 1 - squash * 0.95
			local wobble = squash > 0 and CFrame.Angles(math.sin(since * 23) * 0.5 * squash, math.sin(since * 17) * 0.6 * squash, math.sin(since * 19) * 0.4 * squash) or CFrame.identity
			st.poster.Size = Vector3.new(POSTER_WIDE * kid * shrink, POSTER_TALL * kid * shrink, 0.004 * kid)
			st.poster.CFrame = at * wobble
			st.poster.Transparency, st.front.Enabled, st.back.Enabled = 0, true, true
		end
	else
		st.poster.Transparency, st.front.Enabled, st.back.Enabled = 1, false, false
	end
	-- the ball: grows in the hands as the poster goes, rides the right hand, flies back over the shoulder at Release
	local size = BALL * kid * st.kit.ease(math.clamp(crumpled * 1.4 - 0.4, 0, 1))
	local flown = since - marks.Release
	local right = who.model:FindFirstChild("RightHand")
	local where
	if flown < 0 then
		if right and since >= marks.Crumple then
			local left = who.model:FindFirstChild("LeftHand")
			where = since < marks.Ball and left and (right.Position + left.Position) / 2 or right.Position
			st.thrown, st.thrownShift = right.Position, me and me.shift or Vector3.zero
		end
	elseif flown < GONE and st.thrown then
		local toss = st.kit.roof and ROOF_TOSS or TOSS
		local v = (stand.RightVector * toss.X + Vector3.yAxis * toss.Y - facing * toss.Z) * kid
		-- from where it left the hand, carried with the kid's place this frame (the scene slides them with the camera)
		where = st.thrown + ((me and me.shift or Vector3.zero) - st.thrownShift) + v * flown - Vector3.yAxis * FALL * kid * flown * flown / 2
	end
	for i, lump in st.ball do
		if where and size > 0 then
			local off = Vector3.new(math.cos(i * 2.1), math.sin(i * 1.3), math.sin(i * 2.9)) * size * 0.18
			lump.Size = Vector3.one * size * (0.8 + i * 0.08)
			lump.CFrame = CFrame.new(where + off) * CFrame.Angles(i, since * 3 * i, 0)
			lump.Transparency = 0
		else
			lump.Transparency = 1
		end
	end
end

-- The name plates and the Menu tag are on the screen, not in the picture: they go from the pinch (they would not
-- shrink with it) until the black has lifted on the second camera.
function FoldItUp.covered(st, t)
	return t >= REACH_FROM and t < st.openAt + OPEN
end

function FoldItUp.stop(st)
	if st.bent then st.bent:Disconnect() end
	if st.realHand and st.realHand.Parent then st.realHand.LocalTransparencyModifier = 0 end
end

return FoldItUp
