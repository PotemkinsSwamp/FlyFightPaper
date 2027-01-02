-- The winners' moment after a class match (Alan 2027-01-02, docs/plan/WINNERS-CIRCLE-PLAN.md): "Pencils down!", then the top three on the bell
-- tower, each dropping in front of the bell with a ring of it, a thud and dust, each with a name plate (place, name, points) and their emote,
-- while the camera circles them; then the results card. The emotes themselves are here too, for the duel's roof (DuelRoof) and the emote shop's TV.
-- It all happens on this screen only.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Rounds, Avatars = Gameplay.rounds, Gameplay.avatar_display
local UIArt = require(Root.Shared.UIAssets).mainmenu
local Ranks = require(Root.Shared.Ranks)
local PaperUI = require(script.Parent.PaperUI)
local Audio = require(script.Parent.Audio)
local Light = require(script.Parent.LightMode)
local Rooms = require(Root.Shared.Rooms)

local PLACES = { "1st", "2nd", "3rd" }
local COLORS = { Color3.fromRGB(255, 205, 40), Color3.fromRGB(220, 225, 235), Color3.fromRGB(230, 140, 70) }
local STRIPS = { UIArt.strip.yellow, UIArt.strip.blue, UIArt.strip.red } -- the main menu's paper strips, as plates
-- Roblox's own emotes (catalog items made by Roblox; Roblox's animations play in any game). All of these load and
-- keep the feet on the desk on our big avatars (tested 2026-10-18, 24 tried). 1st does a winner's move, 2nd and 3rd
-- each a different dance.
local EMOTES = {
	{ "rbxassetid://10714347256", "rbxassetid://10714016223", "rbxassetid://5895324424", "rbxassetid://10714349037" }, -- Godlike, Celebrate, Jumping Cheer, Greatest
	{ "rbxassetid://10714340543", "rbxassetid://10714403700", "rbxassetid://10714386947", "rbxassetid://6862001787",
		"rbxassetid://10714068222", "rbxassetid://10714352626", "rbxassetid://10714366910", "rbxassetid://10713988674" }, -- Floss, Rock On, Samba, Cha Cha, Dolphin, Happy, Side to Side, Block Partier
}
-- The bell tower (Alan 2027-01-02, docs/plan/WINNERS-CIRCLE-PLAN.md): "Pencils down!" over the room, then the camera rushes up the tower from the
-- street and the three drop in front of the bell, 3rd, 2nd, 1st, each with a ring of it, a thud, dust and a shake. Then it circles slowly round
-- them while they do their emotes, and the report card slams down. No spotlights, no dark. The duel's roof (DuelRoof) is the model for it.
-- Seconds: the banner, the way up; after arriving 3rd's turn at LIGHT_AT, 2nd's and 1st's TURN apart (they land LANDS before it: the emote starts).
local BANNER, CLIMB = 2.2, 1.8
local ARRIVE = BANNER + CLIMB -- (WinnersSound rings the bell on the same clock)
local LIGHT_AT, TURN, LANDS = 0.6, 1.0, 0.1
local CARD = 10 -- the results card's seconds at the end of the winners' moment (Alan 2026-10-18: about 10)
local AWAY = 2 -- the tower stays alive behind the card, out of focus, this long: what ends on the lens goes on (Alan 2026-11-25: Bubblegum's gum was never scraped off the glass); then the room is back
-- The belfry (workspace.Arena.CityToys "bell-tower/..."): a deck level with its parapet, so nobody stands behind a wall to their knees; the side
-- with nothing in front of it down to the street and the sun on it (west). How tall the winners are up there, how far out 1st and the others stand
-- (well back from the edge, 1st a little before the others), and how far apart (Alan 2027-01-02: smaller and further in, they looked forced in).
local DECK, DEEP, OPEN, BACK = 329.1, 148.6, 89, -Vector3.xAxis -- its height, how deep it is, the opening between the pillars, out towards the camera
local KID, OUT_FIRST, OUT_SIDE, APART = 23, 45, 34, 29
local BELL_TOP = Vector3.new(0, 425, 0) -- it swings from here
-- The picture, in the winners' own heights as they look up there: how tall it is, its middle over the deck, the room beside the
-- outside ones (the crowd's buttons and names go there). Tall enough for Book Kicker, who stands on the book stack. How far round the camera goes, to each side.
local TALL, MID, SIDE_ROOM = 3.5, 1.25, 1.15
local ROUND, SWING, LOW = math.rad(9), math.rad(12), 25
local DROP, HIGH = 0.3, 2.6 -- they fall: seconds, from how high up
local SHOT_FOV, RUSH = 50, 82 -- the lens; and on the way up
local GROUP_TILT = 8 -- degrees it looks down at them
local BAR = 0.085 -- the black strips over and under the picture until 1st has landed, of its height
-- The winners are real models at their NORMAL small size right in front of the camera: every point of the one on the tower is moved towards the
-- camera, which gives exactly the same picture at full sharpness, in the room's own light (in ViewportFrames they came out pixelated: Alan
-- 2026-11-20). At normal size animations also move the hips the right distance: on a scaled-up avatar Roblox scales that movement twice
-- (measured 2026-10-17). The emotes work in a space of their own where everybody is Avatars.standing_height_studs tall.
local IDLE = { [Enum.HumanoidRigType.R15] = "rbxassetid://507766666", [Enum.HumanoidRigType.R6] = "rbxassetid://180435571" } -- Roblox's standing idles
local Cutscene = {}
Cutscene.tv = {} -- the emote shop's TV: one winner alone, seen through a hole in the menu (at the end of this file)
do -- every sound played while the TV is on belongs to that showing, so TV.stop can cut it off (Audio.hush; Alan 2026-11-25)
	local all = Audio
	Audio = setmetatable({ play = function(name, position, reach) return all.play(name, position, reach, Cutscene.tv.state) end }, { __index = all })
end
local active

local function ease(t) t = math.clamp(t, 0, 1); return t * t * (3 - 2 * t) end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end

-- What would hang in the picture beside the winners is put away on this screen while it shows: the planes that hold still in the air and
-- everybody's name tags. No building ever goes.
local function putAway(state, item)
	if state.cleared[item] ~= nil or state.set:IsAncestorOf(item) then return end
	if item:IsA("BasePart") or item:IsA("Decal") then
		state.cleared[item] = item.LocalTransparencyModifier
		item.LocalTransparencyModifier = 1
	elseif (item:IsA("LayerCollector") or item:IsA("Beam") or item:IsA("Trail") or item:IsA("ParticleEmitter") or item:IsA("Highlight")) and item.Enabled then
		state.cleared[item] = true
		item.Enabled = false
	end
end

-- 1st's emote: playing with their plane (Alan 2026-10-18, docs/decisions/2026-10-18-emotes-and-bot-looks.md). A
-- full-body animation from Meshy text-to-motion (tools/meshy_to_r15.py) moves the body; a copy of their own plane
-- sits in the right hand, nose turning the way the hand moves. Studio tests set a temporary id on DevWinnerEmote.
-- Toy Pilot (ours, docs/workshop/emote-making.md) is played this way when the Dev panel's "end: pilot" button asked
-- for it: Studio only, from its draft clip, until it is uploaded.
local PLANE_LENGTH, PLANE_TURN = 0.3, 0.15 -- plane length as a share of the winner's height; how fast the nose turns
local function holdPlane(model, actorId, height, shrink)
	local planes = workspace:FindFirstChild("Planes")
	-- (the emote shop's TV brings its own: at the menu the player has no plane in the room)
	-- A duel's roof builds them (`planeOf`): as a duel ends every plane is swapped for a fresh one, and none stood there yet, so Toy Pilot
	-- came out as a Roblox dance (Alan 2027-01-01: "levitating landing the levitating again").
	local tv = Cutscene.tv.state
	local source = tv and (tv.plane or tv.planeOf and tv.planeOf(actorId)) or planes and planes:FindFirstChild(tostring(actorId))
	local hand = model:FindFirstChild("RightHand")
	if not source or not hand then return nil end
	source.Archivable = true
	local plane = source:Clone()
	for _, item in plane:GetDescendants() do
		-- Highlight: the HUD's coloured outline round other planes came along with the copy and showed through the dark
		-- (Alan in Play 2026-11-20).
		if item:IsA("LuaSourceContainer") or item:IsA("BillboardGui") or item:IsA("JointInstance") or item:IsA("WeldConstraint") or item:IsA("Highlight") then item:Destroy()
		elseif item:IsA("BasePart") then
			item.Anchored, item.CanCollide, item.CanQuery, item.CanTouch, item.LocalTransparencyModifier = true, false, false, false, item:GetAttribute("SkinHidden") and 1 or 0 -- (under a skin that is a shape of its own)
		end
	end
	-- `height`: the winner's height its sizes are worked out for; `shrink`: how many times smaller the model itself is
	-- (Camera Flick works in the big winner's studs and places the small plane: see flickPlane).
	height = height or model:GetScale() * 5 -- an R15 avatar is about 5 studs tall at scale 1
	shrink = shrink or 1
	plane:ScaleTo(plane:GetScale() * height * PLANE_LENGTH / shrink / plane:GetExtentsSize().Z)
	plane.Name = "WinnerPlane"
	local box, size = plane:GetBoundingBox()
	return { plane = plane, hand = hand, grip = hand:FindFirstChild("RightGripAttachment"), length = height * PLANE_LENGTH, span = plane:GetExtentsSize().X * shrink,
		-- from its middle down to its underside (see flickPlane)
		belly = math.min(0.6 * shrink * (size.Y / 2 - plane:GetPivot():ToObjectSpace(box).Position.Y), 0.05 * height * PLANE_LENGTH),
		-- until the hand moves: side on to the room, nose out to the winner's right and a little up (pointing at the camera it was a sliver)
		heading = (model:GetPivot().RightVector * 0.8 + model:GetPivot().LookVector * 0.5 + Vector3.yAxis * 0.2).Unit }
end
local function flyPlane(w)
	local prop = w.prop
	local at = prop.hand.Position
	local here = at - w.shift -- without the slide that keeps the small winner in front of the camera: only the hand's own movement turns the nose
	local moved = here - (prop.last or here)
	prop.last = here
	if moved.Magnitude > prop.length * 0.002 then prop.heading = prop.heading:Lerp(moved.Unit, PLANE_TURN).Unit end
	local grip = at + prop.heading * prop.length * 0.3 -- held by the tail
	local up = math.abs(prop.heading.Y) > 0.97 and w.desk.LookVector or Vector3.yAxis
	prop.plane:PivotTo(CFrame.lookAt(grip, grip + prop.heading, up))
end
-- Toy Pilot's sounds: a whoosh as the plane swoops down and out, and one as it comes back up (seconds after 1st's
-- light, which are the clip's own). A quiet whoosh, in time with the plane's moves, and nothing else (Alan
-- 2026-11-21: "this is practically it").
local PILOT_SOUNDS = { 3.0, 4.5 }
local function pilotSounds(w, t)
	for index, at in PILOT_SOUNDS do
		if (w.heard or 0) < index and t >= at then
			w.heard = index
			Audio.play("pilotWhoosh")
		end
	end
end

-- Camera Flick, a 1st-place emote (Alan 2026-11-19; recipe and numbers: docs/workshop/emote-making.md): 1st throws
-- their plane at the camera; it fills the picture, the camera is knocked back, tips over forward, and the plane
-- slides down the lens; the scene moves on from there. First they look down and admire the plane, then up at the
-- camera (Alan 2026-11-19: the throw came too soon). The plane is held the way Roblox holds a tool (Alan
-- 2026-11-20: snugly in the hand on every body, nothing tuned per body): fixed to the hand's own grip point
-- (RightGripAttachment, which every avatar has where a tool sits in its hand) with the clip's one "Grip", so it only
-- ever moves with the hand, and the clip turns the wrist to show its bottom, its top, then to aim it at the camera.
-- At the clip's "Release" (seconds after 1st's light) it leaves the hand and flies FLICK_FLIGHT to the lens; the
-- camera's fall takes FLICK_FALL; the scene leaves FLICK_AFTER after the release.
-- Its clip is uploaded (Alan's go 2026-11-21); it still plays in Studio only, when the Dev panel's "end: flick"
-- button asked for it, until who gets which emote is decided.
local FLICK_FLIGHT, FLICK_FALL, FLICK_AFTER = 0.42, 0.65, 1.73
local FLICK_FLAT = CFrame.Angles(0, 0, math.rad(15)) * CFrame.Angles(math.rad(90), 0, 0) -- on the lens: top to it, nose up, a little askew
-- Our own emote clips (docs/workshop/emote-making.md) are uploaded animations, their ids in the config
-- (rounds.emote_clips). One still being worked on sits in Assets as "<name>Clip" (tools/emote_clips.lua and
-- tools/emote_preview.lua bake it there) and is played instead, registered for the Studio session: `ourClip` gives
-- the id to play and that draft, which carries its own moments as attributes (an uploaded clip's are in the config).
local function ourClip(name)
	local draft = RunService:IsStudio() and Root.Assets:FindFirstChild(name .. "Clip") or nil
	if draft then return game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(draft), draft end
	return Rounds.emote_clips[name], nil
end
local function flickClip()
	if Cutscene.emoteName(1) ~= "CameraFlick" then return nil end
	local id, draft = ourClip("CameraFlick")
	return id, { release = draft and draft:GetAttribute("Release") or Rounds.camera_flick_release,
		grip = draft and draft:GetAttribute("Grip") or CFrame.new(table.unpack(Rounds.camera_flick_grip)) }
end
local function bounce(v)
	if v < 1 / 2.75 then return 7.5625 * v * v
	elseif v < 2 / 2.75 then v -= 1.5 / 2.75; return 7.5625 * v * v + 0.75
	elseif v < 2.5 / 2.75 then v -= 2.25 / 2.75; return 7.5625 * v * v + 0.9375 end
	v -= 2.625 / 2.75
	return 7.5625 * v * v + 0.984375
end
-- The camera `u` seconds after the plane hits it: knocked back and shaken, then it tips over forward and lands with
-- a bounce. `steady`: where it would be otherwise; sizes in winner heights.
local function knocked(steady, u, height)
	if u <= 0 then return steady end
	local jolt = 0.11 * height * math.exp(-u * 9) * math.sin(math.min(u / 0.05, 1) * math.pi / 2)
	local shake = Vector3.new(math.sin(u * 95), math.cos(u * 80), 0) * 0.016 * height * math.exp(-u * 10)
	local fall = bounce(math.clamp((u - 0.1) / FLICK_FALL, 0, 1))
	return CFrame.new(steady.Position - steady.LookVector * jolt + steady:VectorToWorldSpace(shake) - Vector3.yAxis * 0.34 * height * fall)
		* steady.Rotation * CFrame.Angles(math.rad(-68) * fall, 0, 0) * CFrame.Angles(0, 0, math.rad(10) * fall)
end
-- Camera Flick's sounds, each once, `t` seconds after 1st's light: the throw at the release, the smack as the plane
-- reaches the lens, the camera hitting the ground at its fall's first bounce (see `knocked` and `bounce`).
local FLICK_SOUNDS = { { "flickThrow", 0 }, { "flickSmack", FLICK_FLIGHT }, { "flickFall", FLICK_FLIGHT + 0.1 + FLICK_FALL / 2.75 } }
local function flickSounds(w, t)
	for index, cue in FLICK_SOUNDS do
		if (w.heard or 0) < index and t >= w.flick.release + cue[2] then
			w.heard = index
			Audio.play(cue[1])
		end
	end
end
-- The plane `t` seconds after 1st's light: in the hand, then straight to the lens (fast off the hand, slower as it
-- fills the picture) turning flat as it arrives, then stuck on the lens and sliding down it. `view`: the camera this
-- frame; `steady`: without the knock. Worked out in the big winner's studs; the small plane is then put where it
-- looks the same (`put`).
local function flickPlane(w, t, view, steady, height)
	local prop, flick = w.prop, w.flick
	-- how far in front of the lens it ends, so its wings fill the picture (no nearer: the small plane would be cut off)
	local pressed = prop.span * 0.55
	local function put(at) prop.plane:PivotTo(at.Rotation + (view.Position + (at.Position - view.Position) / w.scale)) end
	if t < flick.release or not prop.held then
		-- Fixed to the hand's grip point, its middle a little ahead of the fingers, and lifted off the grip point until
		-- its underside clears this avatar's own hand: in the hand, never through it. (Its underside is 0.6 of the
		-- way to its lowest point and at most 0.05 of its length: what hangs under the wings may touch the fingers;
		-- with all of it the plane floated over the hand.)
		local grip = prop.hand.CFrame * (prop.grip and prop.grip.CFrame or CFrame.identity)
		local function room(point) return w.spot + (point - w.shift - w.spot) * w.scale end -- where that point of the small winner seems to be
		local under = CFrame.new(room(grip.Position)) * (grip.Rotation * flick.grip) * CFrame.new(0, 0, -prop.length * 0.05)
		local top = 0
		for i = 0, 7 do
			local corner = prop.hand.CFrame * (prop.hand.Size * Vector3.new(i % 2 - 0.5, (i // 2) % 2 - 0.5, i // 4 - 0.5))
			top = math.max(top, under:PointToObjectSpace(room(corner)).Y)
		end
		prop.held = under * CFrame.new(0, top + prop.belly, 0)
		put(prop.held)
	elseif t < flick.release + FLICK_FLIGHT then
		local s = 1 - (1 - (t - flick.release) / FLICK_FLIGHT) ^ 2
		local from, to = prop.held.Position, (steady * CFrame.new(0, 0, -pressed)).Position
		local at = from:Lerp(to, s)
		local flying = CFrame.lookAt(at, at + (to - from).Unit) * CFrame.Angles(0, 0, math.rad(40) * s)
		put(flying:Lerp(CFrame.new(at) * (steady.Rotation * FLICK_FLAT), math.clamp((s - 0.8) / 0.2, 0, 1)))
	else
		local slide = math.max(t - flick.release - FLICK_FLIGHT - 0.45, 0)
		put(view * CFrame.new(0, -slide * slide * 3.7 * height, -pressed) * FLICK_FLAT)
	end
end

-- Book Kicker, a 1st-place emote (Alan 2026-11-21; docs/workshop/emote-making.md): 1st jumps down off their book
-- stack, landing a little to its side, still facing the camera, and kicks it at the camera. The clip keeps the kid
-- at one height and moves them sideways; here they are dropped by their own stack's height between the clip's
-- HopFrom and HopTo (rising HopUp winner heights first), and at its Kick the books burst towards the camera. The
-- top one opens on the way, slaps flat on the lens KICK_FLIGHT later (the camera jolts), covers the picture for
-- KICK_STUCK and slides down it while the scene leaves (KICK_AFTER after the kick): what it uncovers is the way
-- back to your desk. The others pass beside the lens. Studio only, from its draft clip, behind the Dev panel's
-- "end: kicker" button, until it is uploaded and who gets which emote is decided.
local KICK_FLIGHT, KICK_STUCK, KICK_AFTER = 0.45, 0.45, 0.95
local KICK_PAGES, KICK_COVER = Color3.fromRGB(244, 236, 214), Color3.fromRGB(40, 60, 120)
-- On the lens: the pages to it, but not square on (Alan 2026-11-21: "for it to land perfect like that would be
-- insane ... tilted, not so vertical and symmetrical"): turned KICK_ROLL degrees in the picture, one side KICK_LEAN
-- degrees nearer than the other, its spine KICK_OFF of the book's width and height off the middle; and close enough
-- (KICK_FILL of the distance at which the pages just fill the picture) that turned like that it still covers it.
-- And out of focus, as a book held against a lens is ("it would be hard to read what was in it"): the whole
-- picture is blurred (a BlurEffect; name plates and other screen pieces stay sharp), more the nearer the book is
-- (Alan 2026-11-21: "it should get blurrier as it gets closer to the camera", from sharp to the heaviest of three
-- strengths he was shown, "C", once it is on the lens: KICK_BLUR of the screen's height), as a real lens does: by
-- how much nearer than the winners it is, counted in 1 / distance, so most of it comes in the last part of the
-- flight (the book ends KICK_NEAR of the winners' distance from the lens). It clears as the book slides off: the
-- room it uncovers comes back into focus. (The focus effect's near blur was tried first and left the pages sharp
-- in Play, 2026-11-21.)
local KICK_ROLL, KICK_LEAN, KICK_OFF, KICK_FILL, KICK_BLUR, KICK_NEAR = -11, 5, Vector2.new(0.09, 0.05), 0.68, 0.025, 0.1
local KICK_FLAT = CFrame.Angles(0, 0, math.rad(KICK_ROLL)) * CFrame.Angles(0, math.rad(KICK_LEAN), 0) * CFrame.Angles(math.rad(90), 0, 0)
-- Where they land, in winner heights from the stack's middle: to their own left and back (Alan 2026-11-21 on the
-- first run, where they landed 0.65 out: "landing outside the spotlight ... landing closer to the book ... you can't
-- see the tip of her foot because it's behind the box. Right now, it looks like she's kicking the air"). From the
-- clip, measured on the test kid (tools/emote_clips.lua): at the kick the foot's tip is 0.43 to the right of their
-- middle and 0.25 in front of it, and their trunk is 0.11 deep; the stack's side is 0.26 out, its back 0.28 behind.
-- So the tip ends 0.12 behind the stack's side (0.14 = 0.26 - 0.12) and reaches its back as the books go, and the
-- trunk stays behind the stack's back; never further out than 0.45, the edge of the bright part of the beam (a
-- standard kid's foot then goes 0.24 behind the stack). `legs`: their hip height against a standard kid's
-- (KICK_HIPS winner heights): short legs reach less far, so they land closer.
local KICK_HIPS = 0.423
local function kickLanding(legs)
	return math.min(0.45, 0.14 + 0.43 * legs), 0.3 + 0.17 * legs
end
-- A page's writing (Alan 2026-11-21: "fake scribbles to make it look like it's filled with stuff, but nothing
-- actually legible"): rows of joined-up handwriting that says nothing, in ink: words of uneven length, their strokes
-- up from the line and back with a tall or a hanging one now and then, a row left empty here and there as between
-- paragraphs; the same every time. Path2D strokes (as UnlockMoment's ink) on the page's `face`, off until the kick.
-- On a top or bottom face the canvas's x runs along the part's z, here the spine (seen in Play 2026-11-21, where a
-- first try's rows ran up the page, and were three times too big): so the rows run down the canvas, side by side
-- along it. Margins and rows are the same from both ends, so it does not matter which way up a page's canvas is.
local KICK_INK, KICK_CANVAS = Color3.fromRGB(40, 30, 24), 600
local function scribbled(page, face, seed)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.Enabled = face, Enum.SurfaceGuiSizingMode.FixedSize, false
	gui.CanvasSize = Vector2.new(math.round(KICK_CANVAS * page.Size.Z / page.Size.X), KICK_CANVAS)
	local sheet = Instance.new("Frame")
	sheet.BackgroundTransparency, sheet.Size, sheet.Parent = 1, UDim2.fromScale(1, 1), gui
	local random = Random.new(seed)
	for row = 44, gui.CanvasSize.X - 44, 24 do
		if random:NextNumber() < 0.12 then continue end
		local at = 40
		while at < KICK_CANVAS - 60 do
			local points, to, up = {}, math.min(at + random:NextNumber(22, 75), KICK_CANVAS - 40), false
			while at < to do
				local step = random:NextNumber(4, 6.5)
				local off = if up then -(random:NextNumber() < 0.14 and random:NextNumber(13, 15) or random:NextNumber(5, 8)) else random:NextNumber() < 0.08 and 5 or 0
				table.insert(points, Path2DControlPoint.new(UDim2.fromOffset(row + 4 + off, at), UDim2.fromOffset(0, -step / 2), UDim2.fromOffset(0, step / 2)))
				at += step
				up = not up
			end
			if #points > 1 then
				local path = Instance.new("Path2D")
				path.Color3, path.Thickness, path.Parent = KICK_INK, 2, sheet
				path:SetControlPoints(points)
			end
			at += random:NextNumber(9, 14)
		end
	end
	gui.Parent = page
	return gui
end
local function kickClip()
	if Cutscene.emoteName(1) ~= "BookKicker" then return nil end
	local id, draft = ourClip("BookKicker")
	local marks = draft and draft:GetAttributes() or Rounds.book_kicker
	if not id or not marks or not marks.Kick then return nil end
	return id, marks
end
-- What the kick needs: the stack's books, and the book that opens: two halves hinged on a spine, covers in the top
-- book's colour and cream pages, as big as that book, unseen until it takes the top book's place at the kick.
-- Each piece's place is from the spine's middle, the pages up; `rise`: the stack's height in the big winner's studs;
-- `legs`: see kickLanding.
local function kickProps(stack, cast, rise, marks, legs)
	local top = stack[#stack]
	if not top then return nil end
	local box, size = top:GetBoundingBox()
	local colour, most = KICK_COVER, 0
	for _, part in top:GetDescendants() do -- its biggest coloured face
		if part:IsA("BasePart") then
			local _, saturation = part.Color:ToHSV()
			local face = part.Size.X * part.Size.Z
			if saturation > 0.15 and face > most then most, colour = face, part.Color end
		end
	end
	local model, halves, pages = Instance.new("Model"), {}, {}
	model.Name = "KickedBook"
	for half = 1, 2 do
		local side = half == 1 and -1 or 1 -- the lower half under the spine's level, the upper one over it
		halves[half] = {}
		for index, piece in { { size.X, size.Y * 0.08, size.Z, side * size.Y * 0.46, colour }, { size.X * 0.94, size.Y * 0.4, size.Z * 0.94, side * size.Y * 0.21, KICK_PAGES } } do
			local part = Instance.new("Part")
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
			part.Size, part.Color, part.Material, part.Transparency = Vector3.new(piece[1], piece[2], piece[3]), piece[5], Enum.Material.SmoothPlastic, 1
			part.Parent = model
			table.insert(halves[half], { part = part, at = CFrame.new(size.X / 2, piece[4], 0) })
			-- the pages' open side: the lower half's top, the upper half's underside
			if index == 2 then pages[half] = scribbled(part, half == 1 and Enum.NormalId.Top or Enum.NormalId.Bottom, half) end
		end
	end
	model.Parent = cast
	local side, back = kickLanding(math.clamp(legs, 0.3, 1.5))
	return { marks = marks, rise = rise, side = side, back = back, stack = stack, top = top, halves = halves, pages = pages, wide = size.X, deep = size.Z, lies = top:GetPivot():ToObjectSpace(box) }
end
-- The camera `u` seconds after the book hits it: knocked back and shaken (Camera Flick's knock without the fall).
local function jolted(steady, u, height)
	if u <= 0 then return steady end
	local jolt = 0.11 * height * math.exp(-u * 9) * math.sin(math.min(u / 0.05, 1) * math.pi / 2)
	local shake = Vector3.new(math.sin(u * 95), math.cos(u * 80), 0) * 0.016 * height * math.exp(-u * 10)
	return steady + (steady:VectorToWorldSpace(shake) - steady.LookVector * jolt)
end
-- The kid's drop and the books `t` seconds after 1st's light. `view`: the camera this frame; `steady`: without the
-- jolt. Worked out in the big winner's studs; each small book is then put where it looks the same (`put`).
local function kickBooks(w, t, view, steady, height)
	local kick = w.kick
	local marks = kick.marks
	local hop = math.clamp((t - marks.HopFrom) / (marks.HopTo - marks.HopFrom), 0, 1)
	if hop > 0 then -- out sideways first, then down: the feet pass the stack's back corner above it
		local out = (1 - (1 - hop) ^ 3) * height / w.scale
		w.model:PivotTo((w.desk + w.shift) * CFrame.new(-kick.side * out, (4 * marks.HopUp * height * hop * (1 - hop) - kick.rise * hop * hop) / w.scale, kick.back * out))
		if hop >= 1 and not kick.landed then -- the feet reach the floor: a soft thump
			kick.landed = true
			Audio.play("kickLand")
		end
	end
	local flown = t - marks.Kick
	if flown < 0 then return end
	local function small(at) return at.Rotation + (view.Position + (at.Position - view.Position) / w.scale) end
	if not kick.from then -- the kick: where each book was, as the big winner's; the top one makes way for the one that opens
		kick.from = {}
		Audio.play("kickThud") -- the foot on the books; the book on the lens follows in the same sound
		for i, book in kick.stack do
			local at = book:GetPivot()
			kick.from[i] = at.Rotation + (w.spot + (at.Position - w.shift - w.spot) * w.scale)
		end
		for _, part in kick.top:GetDescendants() do if part:IsA("BasePart") then part.Transparency = 1 end end
		for _, pieces in kick.halves do for _, piece in pieces do piece.part.Transparency = 0 end end
		for _, page in kick.pages do page.Enabled = true end
		-- where the open book ends, from the lens: near enough that its pages cover the picture
		local screen = workspace.CurrentCamera.ViewportSize
		local tanHalf = math.tan(math.rad(SHOT_FOV / 2))
		local pressed = KICK_FILL * math.min(kick.wide / (tanHalf * screen.X / math.max(screen.Y, 1)), kick.deep / (2 * tanHalf))
		kick.lands = Vector3.new(KICK_OFF.X * kick.wide, KICK_OFF.Y * kick.deep, -pressed) * w.scale
	end
	for i = 1, #kick.stack - 1 do -- past the lens on both sides, tumbling; gone once behind it
		local book, from = kick.stack[i], kick.from[i]
		local s = flown / (KICK_FLIGHT * (1.1 + 0.12 * i))
		if s < 1.15 then
			local side = i % 2 == 0 and 1 or -1
			local aim = steady * Vector3.new(side * (0.9 + 0.25 * (i % 3)) * height, (0.15 * i - 0.2) * height, 0)
			local at = from.Position:Lerp(aim, s) + Vector3.yAxis * 0.1 * height * math.sin(math.min(s, 1) * math.pi)
			book:PivotTo(small(CFrame.new(at) * CFrame.fromAxisAngle(Vector3.new(side, 0.3 * i, 0.6).Unit, flown * (7 + i)) * from.Rotation))
		elseif not kick.gone or kick.gone < i then
			kick.gone = i
			for _, part in book:GetDescendants() do if part:IsA("BasePart") then part.Transparency = 1 end end
		end
	end
	local spine, opened -- the book's middle shut, its spine open
	if flown < KICK_FLIGHT then
		local s = 1 - (1 - flown / KICK_FLIGHT) ^ 2
		local from = kick.from[#kick.stack] * (kick.lies.Rotation + kick.lies.Position * w.scale) -- its middle, not its pivot
		local at = from.Position:Lerp(steady * kick.lands, s)
		local tumbling = CFrame.new(at) * CFrame.fromAxisAngle(Vector3.new(1, 0.2, 0.3).Unit, (1 - s) * 9) * from.Rotation
		spine, opened = tumbling:Lerp(CFrame.new(at) * (steady.Rotation * KICK_FLAT), math.clamp((s - 0.6) / 0.4, 0, 1)), math.clamp((s - 0.3) / 0.6, 0, 1)
	else
		local slide = math.max(flown - KICK_FLIGHT - KICK_STUCK, 0)
		spine, opened = view * CFrame.new(kick.lands - Vector3.yAxis * slide * slide * 3.7 * height) * KICK_FLAT, 1
	end
	spine = small(spine) * CFrame.new(-kick.wide / 2 * (1 - opened), 0, 0)
	for half, pieces in kick.halves do
		local hinge = half == 2 and CFrame.Angles(0, 0, math.pi * opened) or CFrame.identity
		for _, piece in pieces do piece.part.CFrame = spine * hinge * piece.at end
	end
end

-- 1st's emote comes from the first list; 2nd and 3rd each get a different one from the second.
local picked = {}
local function emoteFor(place)
	local list, id = EMOTES[place == 1 and 1 or 2], nil
	repeat id = list[math.random(#list)] until place == 1 or id ~= picked[5 - place]
	picked[place] = id
	return id
end

-- Who does which of our emotes (docs/decisions/2026-11-24-bots-do-a-random-one-of-our-emotes.md; Alan's OK on the
-- plan, 2026-11-24). A bot that places does a random one of ours: 1st any of FIRSTS, 2nd and 3rd each a different
-- one of RUNNER_UPS. The dice are the match's id, so every player in the server sees the same ones (a dice roll on
-- each screen would show each player something else). A person who places does the one they have on for that slot
-- (the Emotes page, EmoteShop: their EmoteLeader / EmoteRunnerUp attribute), which is the free one (FREE) until they
-- buy another (Alan 2026-11-24: "Everyone starts with the free one ... They have to buy the others"). A bot runner-up beside a person never does the same one as them. Roblox's dances
-- (EMOTES) are only what is left for a body our emotes cannot play on (not R15). In Studio the Dev panel's buttons
-- name them for everyone instead: DevFirstEmote for 1st; DevRunnerUp, one name for both or "A,B", 2nd's and 3rd's
-- (the "end: real" button clears both).
Cutscene.FIRSTS = { "ToyPilot", "CameraFlick", "BookKicker", "Bubblegum", "Magician", "APlus", "SkeetShoot", "FoldItUp" }
Cutscene.RUNNER_UPS = { "GoodGame", "Nap", "NextOne", "SoClose", "SneakyToss", "SoreLoser", "TestFlight", "Doodler" }
Cutscene.FREE = { "ToyPilot", "GoodGame", "GoodGame" } -- by place
Cutscene.chosen = {}
-- `human(actorId)`: whether that winner is a person (a test passes its own).
function Cutscene.choose(winners, seed, human)
	human = human or function(actorId) return game:GetService("Players"):GetPlayerByUserId(tonumber(actorId) or 0) ~= nil end
	local n = 7
	for i = 1, #tostring(seed or "") do n = (n * 31 + tostring(seed):byte(i)) % 2147483647 end
	local dice, firsts, ups = Random.new(n), Cutscene.FIRSTS, Cutscene.RUNNER_UPS
	local a = dice:NextInteger(1, #ups)
	local names = { firsts[dice:NextInteger(1, #firsts)], ups[a], ups[(a + dice:NextInteger(1, #ups - 1) - 1) % #ups + 1] }
	Cutscene.chosen = {}
	for place, entry in winners do
		if place <= 3 and human(entry.actorId) then
			-- a person does the one they have on (the Emotes page; their Player attribute, the same on every screen),
			-- or the free one
			local person = Players:GetPlayerByUserId(tonumber(entry.actorId) or 0)
			local pick = person and person:GetAttribute(place == 1 and "EmoteLeader" or "EmoteRunnerUp")
			Cutscene.chosen[place] = pick and table.find(place == 1 and firsts or ups, pick) and pick or Cutscene.FREE[place]
		elseif place <= 3 then
			Cutscene.chosen[place] = names[place]
		end
	end
	for place = 2, 3 do -- (two bots never roll the same one: this is a bot beside a person)
		local me, other = winners[place], winners[5 - place]
		if me and other and not human(me.actorId) and Cutscene.chosen[place] == Cutscene.chosen[5 - place] then
			Cutscene.chosen[place] = ups[table.find(ups, Cutscene.chosen[place]) % #ups + 1]
		end
	end
	return Cutscene.chosen
end
function Cutscene.emoteName(place)
	if Cutscene.tv.state then return Cutscene.tv.state.names[place] end -- the emote shop's TV names its own (below)
	local dev = RunService:IsStudio() and Root:GetAttribute(place == 1 and "DevFirstEmote" or "DevRunnerUp")
	if dev and place > 1 then
		local second, third = dev:match("^([^,]+),([^,]+)$")
		dev = second and (place == 2 and second or third) or dev
	end
	return dev or Cutscene.chosen[place]
end

-- The runner-up emotes (Alan's OK 2026-11-20: Good Game, Nap, Next One), for 2nd and 3rd: small, calm loops. Studio
-- only until who gets which is decided (all three approved by him in Play, their clips uploaded 2026-11-21): the Dev
-- panel's "2nd/3rd" button names one (DevRunnerUp).
-- DevRunnerUp is one name for both, or "A,B": 2nd's and 3rd's (the Dev buttons show two at once: Alan 2026-11-22).
function Cutscene.runnerUpName(place)
	return place > 1 and Cutscene.emoteName(place) or nil
end
local function runnerUpClip(place)
	local name = Cutscene.runnerUpName(place)
	return name and (ourClip(name))
end

-- Good Game, the free one (Alan's OK on the remake 2026-11-20; he found arms typed in by numbers stiff and too
-- fast): real body moves, round and round, timed to show a runner-up's feelings (Alan 2026-11-20: the face can't
-- show it, so the movement must). A dramatic slow clap, in his words "1, 2, 3", a second between claps, "never
-- waiting ... one smooth rhythm" (his "the slow clap is good now"): Roblox's Applaud emote (a clap every half
-- second) at half speed for three claps. Then the wave he described: the arms drop to the sides, the right forearm
-- comes up into a low V, elbow down, hand beside the head, and sways five times, lazy, 0.8 s a wave
-- (the GoodGameWave clip, cut from a generated clip whose sway is 0.6 s: played at 0.75). Then the kid stands. (Tried and rejected by him: holding the hands apart and striking fast;
-- resting them together with a quick swing, 0.65 s a clap, from Fortnite's Slow Clap, "still too fast"; Roblox's
-- own wave, slowed and half raised, "too enthusiastic".)
-- Each step: { clip (Roblox's id or the name of one of ours), the clip's seconds played before the next step
-- starts, speed, weight } or { false, seconds }. What goodGame returns stands in for an AnimationTrack: Play only.
local GOOD_GAME = { { "rbxassetid://10713966026", 1.5, 0.5, 1 }, { "GoodGameWave", 5.6, 0.75, 1 }, { false, 2 } }
local GOOD_GAME_BLEND = 0.7
-- The hands by each body's own shape (Alan 2026-11-21, on two bots: "the hands dont connect and the waving is to
-- close to the body almost inside"). A clip turns joints by fixed angles, so each body's shoulders and arm lengths
-- carry the hands somewhere else: measured on the 12 bots, the wave's hand was beside the head on 4 and on the face
-- or chest on 7 (docs/workshop/emote-making.md). So after the clips have posed the arms they are bent again
-- (goodGameArms, with bendArm), from that pose and keeping each elbow on its own side:
-- * The clap: both hands go to the middle between where the clip has them, each stopping where the two hand boxes
--   touch along the line between them, times CLAP_PRESS (under 1: the boxes are a little bigger than the hands);
--   fully at each clap (every CLAP_EVERY seconds of the clip, from its start) and for CLAP_HOLD of its seconds around
--   it (0.2 s on screen at half speed: the contact is seen), not at all while the hands are open.
-- * The wave: once the wave has the arm, the raised hand is moved out sideways, by one distance for the whole wave
--   (the most it has needed so far), so that its middle is never nearer the body's middle than the chest's side,
--   nor than the head's side plus WAVE_PAST of the hand's width: exactly where the clip has it on a plain body, which
--   is left as it was. The sway, the low elbow and the wrist stay the clip's own; a hanging hand is left alone
--   (`raised`).
local CLAP_EVERY, CLAP_PRESS, CLAP_HOLD, WAVE_PAST = 0.5, 0.8, 0.1, 0.28
local goodGameArms -- below, after the arm bending it uses
-- 1st's emote owns the sound once its own effects begin (Alan 2026-11-21: the runner-ups' sounds "have to stop before
-- that ... naturally", and "shouldn't have existed" after): a runner-up's sound plays only if it will be over by
-- then, and never after. `firstSoundAt`: that moment on os.clock() in this scene; nil while 1st's emote has no sounds.
local firstSoundAt
local function runnerSound(name)
	if Cutscene.tv.state and Cutscene.tv.state.over then return nil end -- (a duel's card is up: DuelRoof)
	if firstSoundAt and os.clock() + Audio.seconds(name) > firstSoundAt then return nil end
	return Audio.play(name)
end
local function goodGame(animator, model)
	local tracks = {}
	for i, step in GOOD_GAME do
		local id = step[1] and (step[1]:find("^rbxassetid") and step[1] or (ourClip(step[1])))
		if id then
			local animation = Instance.new("Animation"); animation.AnimationId = id
			tracks[i] = animator:LoadAnimation(animation); tracks[i].Looped, tracks[i].Priority = true, Enum.AnimationPriority.Action
		end
	end
	goodGameArms(model, tracks[1], tracks[2])
	-- The stance (the GoodGameStance clip): the weight on the right leg, the left foot out to the side, the hips
	-- tilted, from the dark on. It holds only the hips and legs, one priority above the clap and wave, which keep the
	-- chest, head and arms.
	local stance = ourClip("GoodGameStance")
	if stance then
		local animation = Instance.new("Animation"); animation.AnimationId = stance
		local hold = animator:LoadAnimation(animation); hold.Looped, hold.Priority = true, Enum.AnimationPriority.Action2
		hold:Play(0)
	end
	return { IsPlaying = false, Play = function()
		task.spawn(function()
			while model:IsDescendantOf(game) do -- the scene destroys the winners when it ends
				for i, step in GOOD_GAME do
					local track = tracks[i]
					if track then
						track:Play(GOOD_GAME_BLEND, step[4], step[3])
						track.TimePosition = 0
						local began = os.clock() -- a clip that never loads never gets there: move on after 12 s
						repeat task.wait() until track.TimePosition >= step[2] or os.clock() - began > 12 or not model:IsDescendantOf(game)
						track:Stop(GOOD_GAME_BLEND)
					else
						task.wait(step[2])
					end
				end
			end
		end)
	end }
end

-- Sitting emotes: the kid rests on the top book whatever their body (Alan in Play 2026-11-20: "the models are not
-- always sitting on the books. They're kind of floating": a clip drops every body's hips the same distance). Each
-- frame the kid is moved up or down so the lowest point of their hips and legs, taken as rounded limbs, is at
-- `seat` (an unseen part at the top of their stack, which moves with the stage).
-- The bottom touches the book (Alan 2026-11-25: "the character's bottom is supposed to be touching the book, not
-- their shoes"), and that is the pose's job: Nap's clips are cut with the legs crossed in front at the bottom's
-- height, so the thighs under the bottom carry the kid. The hips themselves are not measured: their part's box (and
-- collision shape) can reach far under what is drawn (measured in Play 2026-11-25 on his avatar: 0.45 studs, the kid
-- floated that much over the books). ponytail: a body whose drawn bottom hangs under its thighs sinks into the top
-- book by that much; a per-body measure of the drawn mesh if one ever shows.
local SEAT = { "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot" }
local function sit(model, seat)
	local low = math.huge
	for _, name in SEAT do
		local part = model:FindFirstChild(name)
		if part then
			local at, half = part.CFrame, part.Size / 2
			low = math.min(low, at.Position.Y - math.sqrt((at.XVector.Y * half.X) ^ 2 + (at.YVector.Y * half.Y) ^ 2 + (at.ZVector.Y * half.Z) ^ 2))
		end
	end
	if low < math.huge then model:PivotTo(model:GetPivot() + Vector3.yAxis * (seat.Position.Y - low)) end
end

-- A hand put on a point, on every body: ArmBend (shared with RoomLife).
local ArmBend = require(script.Parent.ArmBend)
local rig, bendArm = ArmBend.rig, ArmBend.bendArm

local function thick(size, at, along) -- half a hand box's thickness along a direction
	return (math.abs(along:Dot(at.XVector)) * size.X + math.abs(along:Dot(at.YVector)) * size.Y + math.abs(along:Dot(at.ZVector)) * size.Z) / 2
end
-- Good Game's arms on this body (see CLAP_EVERY): `applaud` and `wave` are its two tracks (`wave` may be missing).
function goodGameArms(model, applaud, wave)
	local part = {}
	for _, name in { "UpperTorso", "Head", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand" } do
		part[name] = model:FindFirstChild(name)
		if not part[name] then return end
	end
	local chest, head = part.UpperTorso, part.Head
	local rUpper, rLower, rHand, lUpper, lLower, lHand = part.RightUpperArm, part.RightLowerArm, part.RightHand, part.LeftUpperArm, part.LeftLowerArm, part.LeftHand
	local joints, at = rig(model)
	for _, arm in { rUpper, rLower, rHand, lUpper, lLower, lHand } do if not joints[arm] then return end end
	local shoulder = joints[rUpper].c0.Position.Y -- in the chest's own frame
	local reach = (joints[rLower].c0.Position - joints[rUpper].c1.Position).Magnitude + (joints[rHand].c0.Position - joints[rLower].c1.Position).Magnitude
	local clapped
	local out = 0 -- how far the waving hand is moved out, this wave
	local beat
	beat = RunService.PreSimulation:Connect(function()
		if not model:IsDescendantOf(game) then beat:Disconnect(); return end
		local clap = math.floor(applaud.TimePosition / CLAP_EVERY) -- the sound, as the hands meet
		if clap ~= clapped then
			clapped = clap
			if clap > 0 and applaud.WeightCurrent > 0.5 then runnerSound("ggClap") end
		end
		local press = applaud.WeightCurrent * math.min(1, math.max(0, math.cos(applaud.TimePosition / CLAP_EVERY * 2 * math.pi)) / math.cos(CLAP_HOLD / CLAP_EVERY * math.pi))
		if press > 0 then
			local right, left = at(rHand), at(lHand)
			local apart = left.Position - right.Position
			if apart.Magnitude > 1e-3 then
				local along, middle = apart.Unit, (left.Position + right.Position) / 2
				local rElbow, lElbow = (at(rUpper) * joints[rLower].c0).Position, (at(lUpper) * joints[lLower].c0).Position
				bendArm(joints, at, rUpper, rLower, rHand, middle - along * thick(rHand.Size, right, along) * CLAP_PRESS, rElbow, press)
				bendArm(joints, at, lUpper, lLower, lHand, middle + along * thick(lHand.Size, left, along) * CLAP_PRESS, lElbow, press)
			end
		end
		local waving = wave and wave.WeightCurrent or 0
		if waving <= 0 then out = 0; return end
		local frame, hand = at(chest), at(rHand)
		local where = frame:PointToObjectSpace(hand.Position)
		local raised = math.clamp((where.Y - shoulder + 0.6 * reach) / (0.5 * reach), 0, 1)
		raised = raised * raised * (3 - 2 * raised)
		if raised <= 0 then return end
		if waving > 0.99 then -- the wave alone has the arm: the clap's pose must not count
			local clear = math.max(frame:PointToObjectSpace(at(head).Position).X + head.Size.X / 2 + WAVE_PAST * rHand.Size.X, chest.Size.X / 2)
			out = math.max(out, clear - where.X)
		end
		if out > 0 then
			local move = frame.XVector * out * raised
			bendArm(joints, at, rUpper, rLower, rHand, hand.Position + move, (at(rUpper) * joints[rLower].c0).Position + move, waving)
		end
	end)
end

-- Nap (Alan's own version 2026-11-20; the napper is bored and done, asleep at the back of the class): sitting
-- cross-legged, the right elbow on the thigh and the head hanging limp, face to the lap, held by the brow on the
-- hand (his second look: "their head needs to be more down ... it makes them look awake, if you can see their
-- faces"), asleep from the dark on
-- (the NapSleep clip, a loop: a breath every 4 s, a small nod). When 1st's light clicks on they jolt awake, sit
-- stiff, look right, left, right and forward, and sink back onto the hand in a dip, a catch and a sink
-- (the NapWake clip, once, one priority higher; it starts and ends in the loop's first pose). Both are cut by
-- tools/emote_clips.lua. The right arm is bent so the hand is on the brow on every body, the elbow towards the knee
-- (bendArm); from the jolt on that is let go (NAP_OFF seconds) and the clip alone leaves the hand in the air about
-- where the brow was; it comes back over the last NAP_ON seconds, as the head lands.
-- Two props, plain parts made here (sizes in head heights), in the kid's own frame so they keep their place on the
-- stage: three paper Z's, each three thin white strips, leave the head on the kid's right one every Z_EVERY seconds,
-- rise, drift, sway, grow and fade over Z_LIFE; a snore bubble at the mouth, out to the kid's left and towards the
-- camera so it shows under the lowered face, grows over
-- BUBBLE_GROW seconds, swelling and shrinking with the breath, and pops at the jolt (POP seconds, five small strips
-- flying off); a new one starts when they are asleep again. No Z's leave while they are awake.
local Z_EVERY, Z_LIFE, Z_RISE, Z_DRIFT, Z_SMALL, Z_BIG = 4 / 3, 4, 1.5, 0.6, 0.3, 0.9
local BUBBLE_SMALL, BUBBLE_BIG, BUBBLE_GROW, BUBBLE_BREATH, BUBBLE_CLEAR, POP, POP_BITS = 0.06, 0.25, 6, 0.03, 0.45, 0.1, 0.3
local NAP_BREATH, NAP_OFF, NAP_ON = 4, 0.15, 0.4 -- seconds a breath in the sleeping clip; the hand let go and taken back
local function paper(parent, color, shape) -- `shape`: a Part's shape, or "WedgePart" for a triangle
	local part = Instance.new(shape == "WedgePart" and "WedgePart" or "Part")
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Material, part.Color, part.Size = Enum.Material.SmoothPlastic, color, Vector3.one * 0.01
	if shape and shape ~= "WedgePart" then part.Shape = shape end
	part.Parent = parent
	return part
end
local function seatOn(cast, top) -- the unseen part at the top of a kid's stack that `sit` rests them on
	local seat = Instance.new("Part")
	seat.Name, seat.Anchored, seat.CanCollide, seat.CanQuery, seat.CanTouch, seat.Transparency = "Seat", true, false, false, false, 1
	seat.Size, seat.CFrame, seat.Parent = Vector3.one * 0.05, CFrame.new(top), cast
	return seat
end
local function nap(animator, model, place, cast, top)
	local head, hand, root = model:FindFirstChild("Head"), model:FindFirstChild("RightHand"), model:FindFirstChild("HumanoidRootPart")
	local upper, shin = model:FindFirstChild("RightUpperArm"), model:FindFirstChild("RightLowerLeg")
	local function track(name, looped, priority)
		local id = (ourClip(name))
		if not id then return nil end
		local animation = Instance.new("Animation"); animation.AnimationId = id
		local made = animator:LoadAnimation(animation); made.Looped, made.Priority = looped, priority
		return made
	end
	local sleep, wake = track("NapSleep", true, Enum.AnimationPriority.Action), track("NapWake", false, Enum.AnimationPriority.Action2)
	if not (sleep and wake and head and hand and root and upper and shin) then return { IsPlaying = false, Play = function() end } end
	sleep:Play(0)
	local seat = seatOn(cast, top)
	-- the hand against the right side of the brow (the same point the clips were cut for)
	local browAt = Vector3.new(0.22 * head.Size.X, -0.05 * head.Size.Y, -0.5 * head.Size.Z - 0.3 * hand.Size.Y)
	local joints, at = rig(model)
	local lower = model:FindFirstChild("RightLowerArm")
	local bent
	bent = RunService.PreSimulation:Connect(function()
		if not model:IsDescendantOf(game) then bent:Disconnect(); return end
		local weight = 1
		if wake.IsPlaying then weight = math.max(1 - wake.TimePosition / NAP_OFF, 1 - (wake.Length - wake.TimePosition) / NAP_ON, 0) end
		if lower then bendArm(joints, at, upper, lower, hand, at(head) * browAt, at(shin) * Vector3.new(0, shin.Size.Y / 2, 0), weight) end
	end)

	local size, white = head.Size.Y, Color3.new(1, 1, 1)
	local thin = 0.03 * size
	local zs = {}
	for i = 1, 3 do zs[i] = { paper(cast, white), paper(cast, white), paper(cast, white) } end -- top, slash, bottom
	local ball, glint, bits = paper(cast, Color3.fromRGB(190, 225, 255), Enum.PartType.Ball), paper(cast, white), {}
	for i = 1, 5 do bits[i] = paper(cast, white) end
	local nextZ = os.clock()
	local began = os.clock() - 0.75 * BUBBLE_GROW -- when this bubble started: the first is already big in the dark
	local popped, burst -- when the bubble popped; where and how big it was (the kid's frame)
	local lit, breath, snore -- in their light; the breath last snored on; that snore's sound (cut off by the pop)
	wake.Stopped:Connect(function() sleep.TimePosition = 0; began = os.clock() end)
	local beat
	beat = RunService.RenderStepped:Connect(function()
		if not model:IsDescendantOf(game) then beat:Disconnect(); return end
		sit(model, seat)
		local now, awake, stage = os.clock(), wake.IsPlaying, root.CFrame
		-- a snore on every breath asleep, once their light is on; the first as it comes on and as they doze off again
		if awake then
			breath = nil
		elseif lit and breath ~= math.floor(sleep.TimePosition / NAP_BREATH) then
			breath = math.floor(sleep.TimePosition / NAP_BREATH)
			snore = runnerSound("napSnore")
		end
		-- the Z's
		if not awake and now >= nextZ then
			for _, z in zs do
				if not z.born then
					z.born, z.from, nextZ = now, stage:PointToObjectSpace(head.Position) + Vector3.new(0.3, 0.45, 0) * size, now + Z_EVERY
					break
				end
			end
		end
		for i, z in zs do
			local age = z.born and now - z.born
			if age and age < Z_LIFE then
				local u = age / Z_LIFE
				local tall = size * (Z_SMALL + (Z_BIG - Z_SMALL) * u ^ 0.7)
				local wide, bar = tall * 0.8, tall * 0.16
				local at = stage * CFrame.new(z.from + Vector3.new(Z_DRIFT * u + 0.1 * math.sin(age * 2.2 + i), Z_RISE * u, 0) * size)
					* CFrame.Angles(0, math.rad(20) * math.sin(age * 1.3 + i), math.rad(10) * math.sin(age * 1.7 + i))
				local clear = math.max(1 - age / 0.3, (u - 0.65) / 0.35, 0)
				z[1].Size, z[1].CFrame = Vector3.new(wide, bar, thin), at * CFrame.new(0, (tall - bar) / 2, 0)
				z[3].Size, z[3].CFrame = Vector3.new(wide, bar, thin), at * CFrame.new(0, (bar - tall) / 2, 0)
				-- the slash: from the top bar's end on the viewer's right (the kid's left) down to the bottom bar's other end
				z[2].Size, z[2].CFrame = Vector3.new(math.sqrt((wide - bar) ^ 2 + (tall - bar) ^ 2), bar, thin), at * CFrame.Angles(0, 0, -math.atan2(tall - bar, wide - bar))
				for _, strip in ipairs(z) do strip.Transparency = clear end
			else
				z.born = nil
				for _, strip in ipairs(z) do strip.Transparency = 1 end
			end
		end
		-- the bubble
		local since = popped and now - popped
		if not awake then
			local grown = math.min((now - began) / BUBBLE_GROW, 1)
			local r = size * (BUBBLE_SMALL + (BUBBLE_BIG - BUBBLE_SMALL) * grown + BUBBLE_BREATH * math.sin(sleep.TimePosition / NAP_BREATH * 2 * math.pi))
			local mouth = head.CFrame * (Vector3.new(-0.2, -0.2, -0.5) * head.Size)
			local middle = mouth + (head.CFrame.LookVector * 0.4 + stage.LookVector * 0.6 - stage.RightVector * 0.6).Unit * r
			ball.Size, ball.CFrame, ball.Transparency = Vector3.one * 2 * r, CFrame.new(middle), BUBBLE_CLEAR
			burst = { at = stage:PointToObjectSpace(middle), r = r }
		elseif burst and since and since < POP then -- it puffs up and is gone
			local k = since / POP
			ball.Size, ball.CFrame, ball.Transparency = Vector3.one * 2 * burst.r * (1 + 0.35 * k), stage * CFrame.new(burst.at), BUBBLE_CLEAR + (1 - BUBBLE_CLEAR) * k
		else
			ball.Transparency = 1
		end
		local r = ball.Size.X / 2
		glint.Size, glint.Transparency = Vector3.new(0.4, 0.12, 0.02) * r, ball.Transparency < 1 and (ball.Transparency - BUBBLE_CLEAR) / (1 - BUBBLE_CLEAR) or 1
		glint.CFrame = stage.Rotation * CFrame.Angles(0, 0, math.rad(35)) + ball.Position + (stage.LookVector * 0.8 + stage.UpVector * 0.45 + stage.RightVector * 0.35) * r
		for i, bit in bits do
			if awake and burst and since and since < POP_BITS then
				local k, angle = since / POP_BITS, math.rad(i * 72 + 15)
				bit.Size, bit.Transparency = Vector3.new(0.45 * burst.r, 0.05 * size, thin), k
				bit.CFrame = stage * CFrame.new(burst.at + Vector3.new(math.cos(angle), math.sin(angle), 0) * burst.r * (1.1 + 1.4 * k)) * CFrame.Angles(0, 0, angle)
			else
				bit.Transparency = 1
			end
		end
	end)
	-- What nap returns stands in for an AnimationTrack (Play only): their own light changes nothing, 1st's wakes them.
	return { IsPlaying = false, Play = function()
		lit = true
		task.delay((place - 1) * TURN, function()
			if not model:IsDescendantOf(game) then return end
			wake:Play(0.05); popped = os.clock()
			if snore then snore:Stop() end
			runnerSound("napPop")
		end)
	end }
end

-- Next One (plan approved by Alan in words 2026-11-20: "fine, you got this one, the next one is mine"; already over
-- it and planning the rematch, busy, head down on the work): sitting cross-legged with a white sheet on the right
-- hand from the dark on; at their light the left hand runs over it four times, a still moment after each (RUNS),
-- and every run changes the paper once (Alan's first look in Play 2026-11-20: "they run their hands over it more
-- than the paper changes ... run their hand over it, it's flat, then ... again, then there's a fold, ... again,
-- there's another fold, ... again, and then it's done, and they pick it up"; a first build also ran the hand along
-- each new crease): the first smooths the flat sheet, the others fold it in half, fold the nose, fold the wings.
-- The paper really folds: ten thin white pieces, the two halves of a
-- sheet each cut along its folds, swung about the fold lines (`hinges`). Then the right hand raises the finished
-- plane to eye level and rocks it slowly, the kid looking at it, until the scene ends (no sighting along it: his
-- "leave the sighting out"). The body is the NextOne clip (tools/emote_clips.lua; the config has the moments of the
-- raise), held on its first pose until the light and going round its last seconds after the raise.
-- The paper does the acting (the generator cannot do hand work, and he found arms typed in by numbers stiff): it is
-- fixed to the right hand the way a tool is (its nose along the fingers, lying on the hand's thumb side), and the
-- left hand is put on it with bendArm: on the edge of the flap being folded, so its path is the fold's own arc,
-- then still, with a short hop to the next flap's edge just before its run. The clip holds the right hand in front
-- of the belly, fingers to the kid's left: the sheet lies across the body, its nose to their left, and each fold
-- goes away from or towards them. Sizes come from this avatar's own arm (his OK: a plane about a forearm long;
-- an avatar's two arms together only reach about a quarter of its height, so a bigger sheet cannot be folded).
-- The sheet's length in forearm parts; its width and thickness in lengths (letter paper); the keel's depth in
-- widths; where along it, from the nose, the right hand is.
local SHEET_LONG, SHEET_WIDE, SHEET_THIN, KEEL, HELD_AT = 0.9, 0.77, 0.012, 0.125, 0.7
-- Seconds after the kid's light: when each of the left hand's four runs starts and ends (the first over the flat
-- sheet, then the three folds), and how long before a run the hand hops to where it starts.
local RUNS, HOP = { { 0.15, 0.7 }, { 1.2, 1.75 }, { 2.25, 2.8 }, { 3.3, 3.85 } }, 0.25
-- The left hand's middle rides PRESS of its own half-thickness over the paper, and ARC more at the top of a fold
-- (the fold's arc alone is too small to see from the camera); it lets go over LET_GO seconds as the plane goes up;
-- the wings end WINGS_UP degrees above level.
local PRESS, ARC, LET_GO, WINGS_UP = 0.9, 0.6, 0.6, 10
local function nextOne(animator, model, cast, top)
	local hand, left, root = model:FindFirstChild("RightHand"), model:FindFirstChild("LeftHand"), model:FindFirstChild("HumanoidRootPart")
	local forearm, upper, lower = model:FindFirstChild("RightLowerArm"), model:FindFirstChild("LeftUpperArm"), model:FindFirstChild("LeftLowerArm")
	local id, draft = ourClip("NextOne")
	if not (id and hand and left and root and forearm and upper and lower) then return { IsPlaying = false, Play = function() end } end
	local animation = Instance.new("Animation"); animation.AnimationId = id
	local track = animator:LoadAnimation(animation); track.Looped, track.Priority = false, Enum.AnimationPriority.Action
	track:Play(0, 1, 0) -- its first pose, held: already at work in the dark
	local marks = Rounds.next_one
	local raise, raised, round = draft and draft:GetAttribute("Raise") or marks.raise, draft and draft:GetAttribute("Raised") or marks.raised, draft and draft:GetAttribute("Turn") or marks.turn
	local seat = seatOn(cast, top)
	local long = forearm.Size.Y * SHEET_LONG
	local wide, thin = long * SHEET_WIDE, long * SHEET_THIN
	local half, keel = wide / 2, wide * KEEL
	-- The paper's own frame: x to the plane's right, y up out of the sheet, the nose towards -z; its middle is the
	-- point of the wings' fold line that is on the right hand. `pt`: a point of the flat sheet, `u` to the right of
	-- its middle line and `v` back from its front edge.
	local function pt(u, v, y) return Vector3.new(u - keel, y or 0, v - HELD_AT * long) end
	-- The fold lines, each a point and a direction: a piece swung about one goes up and over.
	local back = Vector3.zAxis
	local hinges = { { at = pt(0, 0, thin / 2), axis = -back }, -- in half: the left half over onto the right
		{ at = pt(0, 0, 1.5 * thin), axis = Vector3.new(1, 0, 1).Unit }, -- the nose: the front outer corner, both layers
		{ at = pt(keel, 0, 1.5 * thin), axis = back }, -- the wings: the upper layer back over to the left
		{ at = pt(keel, 0, -thin / 2), axis = back }, -- as it is picked up: the keel down,
		{ at = pt(keel, 0, -thin / 2), axis = back }, { at = pt(keel, 0, 1.5 * thin), axis = -back } } -- the right and left wings tipped up
	local function swung(i, angle) return CFrame.new(hinges[i].at) * CFrame.fromAxisAngle(hinges[i].axis, angle) * CFrame.new(-hinges[i].at) end
	-- The pieces: each where it lies in the flat sheet, and the fold lines it swings about, in order.
	local pieces, white = {}, Color3.new(1, 1, 1)
	local function strip(side, folds, u0, v0, u1, v1) -- a rectangle
		local part = paper(cast, white)
		part.Size = Vector3.new(u1 - u0, thin, v1 - v0)
		table.insert(pieces, { part = part, at = CFrame.new(pt(side * (u0 + u1) / 2, (v0 + v1) / 2)), folds = folds })
	end
	local function corner(side, folds, ru, rv, au, av, bu, bv) -- a triangle: its right angle, then its other two corners
		local r, a, b = pt(side * ru, rv), pt(side * au, av), pt(side * bu, bv)
		local part = paper(cast, white, "WedgePart")
		part.Size = Vector3.new(thin, (a - r).Magnitude, (b - r).Magnitude)
		local y, z = (a - r).Unit, (r - b).Unit
		table.insert(pieces, { part = part, at = CFrame.fromMatrix((a + b) / 2, y:Cross(z), y, z), folds = folds })
	end
	for side, folds in { [1] = { nose = { 2 }, keel = { 4 }, wing = { 5 } }, [-1] = { nose = { 1, 2 }, keel = { 1, 4 }, wing = { 1, 3, 6 } } } do
		corner(side, folds.nose, half, 0, 0, 0, half, half)
		pieces[#pieces].tucked = true -- once folded it lies flat on the rest, white on white: not drawn from then on
		corner(side, folds.keel, 0, keel, 0, 0, keel, keel)
		strip(side, folds.keel, 0, keel, keel, long)
		corner(side, folds.wing, keel, half, keel, keel, half, half)
		strip(side, folds.wing, keel, half, half, long)
	end
	-- How far each fold line is turned `t` seconds in, and how far the plane is taken into the fingers (0 to 1).
	local function folded(t)
		local turned = {}
		for i = 1, 3 do turned[i] = math.pi * ease((t - RUNS[i + 1][1]) / (RUNS[i + 1][2] - RUNS[i + 1][1])) end
		local taken = ease((t - raise) / (raised / 2))
		turned[4], turned[5], turned[6] = taken * math.pi / 2, taken * math.rad(WINGS_UP), taken * math.rad(WINGS_UP)
		return turned, taken
	end
	-- The paper's frame on the right hand at `grip`: on its thumb side, the nose along the fingers; taken into the
	-- fingers, the keel goes half into the hand.
	local function paperAt(grip, taken)
		local up = grip.LookVector
		local from = grip.Position + up * (hand.Size.Z / 2 + thin / 2 + taken * (keel - thin) / 2)
		return CFrame.lookAt(from, from - grip.UpVector, up)
	end
	-- Where the left hand's middle is `t` seconds in, in the paper's frame. `grabs`: the point of each flap's edge it
	-- folds by, picked so one run ends near where the next starts. The first run crosses the flat sheet from its far
	-- side to the near edge, where the first fold starts.
	local grabs = { pt(-0.8 * half, 0.3 * long), pt(0.8 * half, 0.2 * half, thin), pt(0.85 * half, 0.45 * long, thin) }
	local clear = (left.Size.X + left.Size.Y + left.Size.Z) / 6 -- about half the hand's thickness, whichever way it is turned
	local function pinch(i, angle) return swung(i, angle) * grabs[i] + Vector3.yAxis * clear * (PRESS + ARC * math.sin(angle)) end
	local far = pt(0.7 * half, 0.3 * long) + Vector3.yAxis * clear * PRESS
	local function leftAt(t)
		if t < RUNS[1][2] then return far:Lerp(pinch(1, 0), ease((t - RUNS[1][1]) / (RUNS[1][2] - RUNS[1][1]))) end
		for i = 1, 3 do
			local run = RUNS[i + 1]
			if t < run[1] then return i == 1 and pinch(1, 0) or pinch(i - 1, math.pi):Lerp(pinch(i, 0), ease((t - run[1] + HOP) / HOP)) end
			if t < run[2] then return pinch(i, math.pi * ease((t - run[1]) / (run[2] - run[1]))) end
		end
		return pinch(3, math.pi)
	end
	local joints, at = rig(model)
	local started = false
	local creased = 0 -- how many of the three folds have sounded
	local bent
	bent = RunService.PreSimulation:Connect(function()
		if not model:IsDescendantOf(game) then bent:Disconnect(); return end
		local t = track.TimePosition
		local _, taken = folded(t)
		local sheet = paperAt(at(hand), taken)
		-- the elbow stays on the side the clip has it
		bendArm(joints, at, upper, lower, left, sheet * leftAt(t), (at(upper) * joints[lower].c0).Position, 1 - ease((t - raise) / LET_GO))
	end)
	local beat
	beat = RunService.RenderStepped:Connect(function()
		if not model:IsDescendantOf(game) then beat:Disconnect(); return end
		sit(model, seat)
		local t = track.TimePosition
		if started and not track.IsPlaying then track:Play(0, 1, 1); t = raise + raised; track.TimePosition = t end -- a long hitch ran it out
		if started and creased < 3 and t >= RUNS[creased + 2][1] then -- a fold begins
			creased += 1
			runnerSound("fold")
		end
		if t >= raise + raised + round then t -= round; track.TimePosition = t end -- round the rocking again
		local turned, taken = folded(t)
		local sheet = paperAt(hand.CFrame, taken)
		for _, piece in pieces do
			local lies = piece.at
			for _, i in piece.folds do lies = swung(i, turned[i]) * lies end
			piece.part.CFrame = sheet * lies
			piece.part.Transparency = piece.tucked and t >= RUNS[3][2] and 1 or 0
		end
	end)
	-- What nextOne returns stands in for an AnimationTrack (Play only): their own light starts the folding.
	return { IsPlaying = false, Play = function() started = true; track:AdjustSpeed(1) end }
end

-- Bubblegum, a 1st-place emote (Alan 2026-11-22: sassy from start to finish; docs/workshop/emote-making.md): the
-- kid stands on their stack, weight on one leg, and blows a small bubble that snaps, then a big one that grows until
-- it reaches the lens, pops on it and leaves one sheet of gum over the whole picture; the sheet is torn off, and what it
-- uncovers is the way back to your desk. The body is the Bubblegum clip (tools/emote_clips.lua); its marks say when:
-- Small to Snap the first bubble, Blow the second one's start, Pop. The camera does not move in (Alan 2026-11-20:
-- "No zoom in on 1st"; a first card of mine had it creep in to meet a kid-sized bubble): the bubble does the
-- travelling. Plain parts made here, no pictures.
-- The bubbles hang on the mouth, sizes (radius) in a standard kid's heights: the first grows to `fist`; the second
-- to `head` in `headBy` seconds, steadily to `kid` until `swell` seconds before the pop, then swells until its skin
-- is `lens` of the way from the mouth to the camera (more than the whole picture) and hangs still for the last
-- `still` seconds. Nearly solid (`skin`, Alan 2026-11-22: only the kid's shape behind it, never the face: a face
-- seen through it is seen not blowing; he saw 0.1 and said it looked fine); thick gum pink while
-- small, paler the bigger it gets.
-- On the lens, `near` studs from it (Alan 2026-11-22: one layer, ripped off as sticky gum is; the first build's rows
-- of lumps read as a pile of gum): one flat sheet, `side` half pictures to each side and as far below, its top edge
-- `top` over the middle, there `snap` seconds after the pop (the camera jolts), with soft pale streaks for a shine
-- (`shine`: x, y from its middle, length, width). It sticks for `stuck` seconds, creeping down `sag`.
-- Then it is torn off downward (Alan on the second run: pulled down whole with strands on a straight top edge, "it
-- just comes out as a flat sheet"; it must stretch, "very asymmetric, very broken up", as gum scraped off something).
-- Its edge comes down faster and faster (`pull`: half pictures a second, squared), the left first and the right up
-- to `lead` seconds later. The gum stays stuck at `pins` (each: x, height, how far below it the edge is when it lets
-- go, and how much of the way up to it the gum is dragged): the edge is drawn up into a curved tent at each, with a
-- strand from the tent's point to the pin (a hair of a thread and on it a spike, `thread` wide at its foot, thinner
-- the longer), and at a pin inside the picture a dab left on the glass (`dab` across, drawn down to a point: a drop;
-- a plain disc on a plain thread drew a lollipop); between pins the edge sags to where nothing holds it. A pin that lets go springs back into the
-- sheet in `recoil` seconds. The edge is drawn in straight pieces, `cuts` between neighbouring pins. All of it is
-- gone `gone` seconds into the tear. Sized to the camera's angle that frame (it widens on the way home: sized to the
-- shot's, the sheet's sides came into the picture).
-- The scene leaves `after` seconds after the pop. From the swell on the name plates and the "Menu" tag are put away
-- (Book Kicker's rule: nothing sharp on top of what covers the lens).
-- Studio only, from its draft clip, behind the Dev panel's "end: gum" button, until it is uploaded and who gets which
-- emote is decided. Its sounds (Audio: gumSnap at the mark Snap, gumPop at Pop, gumPeel `peel` seconds into the tear,
-- when the edge first shows).
local GUM = { fist = 0.07, head = 0.12, kid = 0.5, lens = 0.45, headBy = 1.6, swell = 1.0, still = 0.3, skin = 0.1,
	near = 0.75, snap = 0.08, stuck = 0.9, after = 1.0, side = 1.15, top = 1.25, sag = 0.05, pull = 2.6, lead = 0.3, gone = 1.25, peel = 0.38,
	recoil = 0.15, thread = 0.06, dab = 0.11, cuts = 6, pins = { { -0.98, 1.15, 0.9, 0.8 }, { -0.6, 0.45, 0.8, 0.9 }, { -0.3, 1.15, 0.3, 0.7 },
		{ 0.05, 0.8, 1.5, 0.85 }, { 0.42, 1.15, 0.6, 0.75 }, { 0.62, 0.1, 0.7, 0.9 }, { 0.97, 1.15, 1.7, 0.8 } },
	shine = { { -0.5, 0.45, 0.9, 0.11 }, { -0.2, 0.18, 0.3, 0.07 } }, pink = Color3.fromRGB(255, 120, 175), pale = Color3.fromRGB(255, 176, 208) }
-- A right-angled triangle on the lens, `deep` studs in front of the camera `view`: its right angle at (x, foot), its
-- point straight above or below it at `peak`, its third corner at (to, foot).
function GUM.wedge(part, view, deep, x, peak, foot, to)
	local side, up = to < x and 1 or -1, peak < foot and -1 or 1
	part.Size = Vector3.new(0.002, math.max((peak - foot) * up, 0.001), math.max((x - to) * side, 0.001))
	part.CFrame = view * CFrame.fromMatrix(Vector3.new((x + to) / 2, (peak + foot) / 2, -deep), Vector3.new(0, 0, -up * side), Vector3.new(0, up, 0), Vector3.new(side, 0, 0))
end
local function gumClip()
	if Cutscene.emoteName(1) ~= "Bubblegum" then return nil end
	local id, draft = ourClip("Bubblegum")
	local marks = draft and draft:GetAttributes() or Rounds.bubblegum
	if not id or not marks or not marks.Pop then return nil end
	return id, marks
end
-- What it needs: the bubble with its glint and the first one's five scraps, and for the lens the sheet and its
-- shine, and for the tear the pins (each with its strand, its dab, and `lets`: the second of the tear it lets go)
-- and the pieces of the torn edge (each from one post, a pin or a side of the sheet, `u0` to `u1` of the way to the
-- next: a block up to its lower end and a triangle on it). All unseen until their moment.
local function gumProps(model, cast, marks)
	local head, root = model:FindFirstChild("Head"), model:FindFirstChild("HumanoidRootPart")
	if not head or not root then return nil end
	local function unseen(part) part.Transparency = 1; return part end
	local gum = { marks = marks, head = head, root = root, bits = {}, shine = {}, pins = {}, edge = {}, sheet = unseen(paper(cast, GUM.pink)),
		ball = unseen(paper(cast, GUM.pink, Enum.PartType.Ball)), glint = unseen(paper(cast, Color3.new(1, 1, 1))) }
	for i = 1, 5 do gum.bits[i] = unseen(paper(cast, GUM.pink)) end
	for i = 1, #GUM.shine do
		gum.shine[i] = unseen(paper(cast, GUM.pale))
		local mesh = Instance.new("SpecialMesh") -- rounded ends
		mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, gum.shine[i]
	end
	local posts = { { x = -GUM.side, lift = 0 } }
	for _, pin in GUM.pins do
		local x, anchor, reach, hold = table.unpack(pin)
		local function wedges() return { unseen(paper(cast, GUM.pink, "WedgePart")), unseen(paper(cast, GUM.pink, "WedgePart")) } end
		table.insert(gum.pins, { x = x, anchor = anchor, hold = hold, lift = 0, thread = unseen(paper(cast, GUM.pink)), spike = wedges(),
			blob = anchor < 1 and unseen(paper(cast, GUM.pink, Enum.PartType.Cylinder)) or nil, neck = anchor < 1 and wedges() or nil,
			lets = math.sqrt((GUM.top - GUM.sag - anchor + reach) / GUM.pull) + GUM.lead * (x + GUM.side) / (2 * GUM.side) })
		table.insert(posts, gum.pins[#gum.pins])
	end
	table.insert(posts, { x = GUM.side, lift = 0 })
	for i = 1, #posts - 1 do
		for cut = 1, GUM.cuts do
			table.insert(gum.edge, { from = posts[i], to = posts[i + 1], u0 = (cut - 1) / GUM.cuts, u1 = cut / GUM.cuts,
				block = unseen(paper(cast, GUM.pink)), wedge = unseen(paper(cast, GUM.pink, "WedgePart")) })
		end
	end
	return gum
end
-- The bubbles and the gum `t` seconds after 1st's light. `view`, `fov`: the camera this frame (with the pop's jolt): what
-- is on the lens moves with it. The small winner stands where they look big, so the bubble is made on them as they are.
local function gumBubble(w, t, view, height, fov)
	local gum = w.gum
	local marks, head, stage, ball = gum.marks, gum.head, gum.root.CFrame, gum.ball
	local size = height / w.scale -- a standard kid's height here
	local mouth = head.CFrame * (Vector3.new(0, -0.22, -0.5) * head.Size)
	local toLens = view.Position - mouth
	local popped = t - marks.Pop
	if t >= marks.Snap and not gum.snapped then gum.snapped = true; Audio.play("gumSnap") end
	if popped >= 0 and not gum.burstLoud then gum.burstLoud = true; Audio.play("gumPop") end
	local r, clear = 0, 1
	if t >= marks.Small and t < marks.Snap then
		r, clear = size * GUM.fist * ((t - marks.Small) / (marks.Snap - marks.Small)) ^ 0.7, GUM.skin
	elseif t >= marks.Blow and popped < 0 then
		local steady, swell, still = marks.Blow + GUM.headBy, marks.Pop - GUM.swell, marks.Pop - GUM.still
		if t < steady then r = size * GUM.head * (1 - (1 - (t - marks.Blow) / GUM.headBy) ^ 2)
		elseif t < swell then r = size * (GUM.head + (GUM.kid - GUM.head) * (t - steady) / (swell - steady))
		else r = size * GUM.kid + (GUM.lens * toLens.Magnitude - size * GUM.kid) * ease((t - swell) / (still - swell)) end
		r *= 1 + 0.02 * math.sin(t * 14) * math.clamp((still - t) / 0.3, 0, 1) -- it wobbles as it grows; still at the end
		clear = GUM.skin
	end
	if r > 0 then
		local grown = math.clamp(r / (size * GUM.kid), 0, 1)
		-- out of the mouth, and the bigger it is the straighter at the lens
		local middle = mouth + (head.CFrame.LookVector * 0.4 + stage.LookVector * 0.6).Unit:Lerp(toLens.Unit, grown).Unit * r
		ball.Size, ball.CFrame, ball.Transparency, ball.Color = Vector3.one * 2 * r, CFrame.new(middle), clear, GUM.pink:Lerp(GUM.pale, grown)
		gum.glint.Size, gum.glint.Transparency = Vector3.new(0.4, 0.12, 0.02) * math.min(r, size * GUM.kid), 0.2 + 0.8 * math.clamp((r / size - GUM.kid) / 0.3, 0, 1)
		gum.glint.CFrame = stage.Rotation * CFrame.Angles(0, 0, math.rad(35)) + middle + (toLens.Unit * 0.8 + stage.UpVector * 0.45 + stage.RightVector * 0.35) * r
		gum.burst = t < marks.Snap and { at = stage:PointToObjectSpace(middle), r = r } or nil
	else
		-- the first bubble's snap: it puffs up and is gone, five scraps fly off (Nap's pop)
		local since, burst = t - marks.Snap, gum.burst
		if burst and since >= 0 and since < POP then
			local k = since / POP
			ball.Size, ball.CFrame, ball.Transparency = Vector3.one * 2 * burst.r * (1 + 0.35 * k), stage * CFrame.new(burst.at), GUM.skin + (1 - GUM.skin) * k
		else
			ball.Transparency = 1
		end
		gum.glint.Transparency = 1
		for i, bit in gum.bits do
			if burst and since >= 0 and since < POP_BITS then
				local k, angle = since / POP_BITS, math.rad(i * 72 + 15)
				bit.Size, bit.Transparency = Vector3.new(0.45 * burst.r, 0.012 * size, 0.004 * size), k
				bit.CFrame = stage * CFrame.new(burst.at + Vector3.new(math.cos(angle), math.sin(angle), 0) * burst.r * (1.1 + 1.4 * k)) * CFrame.Angles(0, 0, angle)
			else
				bit.Transparency = 1
			end
		end
	end
	if popped < 0 then return end
	-- on the lens: places in half pictures from its middle
	local screen = workspace.CurrentCamera.ViewportSize
	local tall = GUM.near * math.tan(math.rad(fov / 2))
	local wide = tall * screen.X / math.max(screen.Y, 1)
	local landed = 0.6 + 0.4 * math.min(popped / GUM.snap, 1) ^ 0.5
	local pulled = math.max(popped - GUM.snap - GUM.stuck, 0) -- seconds into the tear
	if pulled >= GUM.peel and not gum.peeled then gum.peeled = true; Audio.play("gumPeel") end
	local whole, torn = pulled == 0, pulled > 0 and pulled < GUM.gone
	local rest = GUM.top - GUM.sag * math.min(popped / (GUM.snap + GUM.stuck), 1)
	local function loose(x) -- the gum's top edge where nothing holds it: the left comes away first
		local late = math.max(pulled - GUM.lead * (x + GUM.side) / (2 * GUM.side), 0)
		return rest - GUM.pull * late * late
	end
	local high, bottom = GUM.top + GUM.side, -GUM.side - 0.1
	gum.sheet.Transparency = whole and 0 or 1
	gum.sheet.Size = Vector3.new(2 * GUM.side * wide, high * tall, 0.004) * landed
	gum.sheet.CFrame = view * CFrame.new(0, (rest - high / 2) * tall, -GUM.near)
	for i, streak in gum.shine do
		local x, y, long, thick = table.unpack(GUM.shine[i])
		streak.Transparency = (whole or torn) and 0.5 or 1
		streak.Size = Vector3.new(long, thick, 0.002) * tall * landed
		streak.CFrame = view * CFrame.new(x * wide * landed, (loose(x) - high / 2 + y * landed) * tall, -GUM.near + 0.006) * CFrame.Angles(0, 0, math.rad(30))
	end
	for _, pin in gum.pins do
		local back = math.clamp((pulled - pin.lets) / GUM.recoil, 0, 1) -- let go: how far it has sprung back
		local floor = loose(pin.x)
		pin.lift = math.max(pin.anchor - floor, 0) * pin.hold * (1 - back)
		local peak = floor + pin.lift
		local tip = pin.anchor + (peak - pin.anchor) * back
		local shown = torn and tip - peak > 0.01
		pin.thread.Transparency = shown and 0 or 1
		pin.spike[1].Transparency, pin.spike[2].Transparency = pin.thread.Transparency, pin.thread.Transparency
		if shown then -- from a little inside the tent's point: fat at the sheet, thin at the pin
			local foot, half = peak - 0.04, GUM.thread / (1 + 3 * (tip - peak)) / 2
			pin.thread.Size = Vector3.new(0.006 * wide, (tip - foot) * tall, 0.002)
			pin.thread.CFrame = view * CFrame.new(pin.x * wide, (tip + foot) / 2 * tall, -GUM.near)
			for n, to in { pin.x - half, pin.x + half } do GUM.wedge(pin.spike[n], view, GUM.near, pin.x * wide, tip * tall, foot * tall, to * wide) end
		end
		if pin.blob then -- it goes with its strand
			local across = GUM.dab * tall * (1 - back)
			pin.blob.Transparency = torn and back < 1 and 0 or 1
			pin.neck[1].Transparency, pin.neck[2].Transparency = pin.blob.Transparency, pin.blob.Transparency
			pin.blob.Size = Vector3.new(0.002, across, across)
			pin.blob.CFrame = view * CFrame.new(pin.x * wide, tip * tall, -GUM.near) * CFrame.Angles(0, math.rad(90), 0)
			for n, to in { -across / 2, across / 2 } do GUM.wedge(pin.neck[n], view, GUM.near, pin.x * wide, tip * tall - 1.3 * across, tip * tall, pin.x * wide + to) end
		end
	end
	for _, cut in gum.edge do
		local function at(u)
			local x = cut.from.x + (cut.to.x - cut.from.x) * u
			return x, loose(x) + cut.from.lift * (1 - u) ^ 3 + cut.to.lift * u ^ 3
		end
		local x0, h0 = at(cut.u0)
		local x1, h1 = at(cut.u1)
		local low, top = math.min(h0, h1), math.max(h0, h1)
		cut.block.Transparency, cut.wedge.Transparency = torn and low > bottom and 0 or 1, torn and top > bottom and 0 or 1
		if torn and low > bottom then -- a hair wider than its piece: no crack between neighbours
			cut.block.Size = Vector3.new((x1 - x0 + 0.004) * wide, (low - bottom) * tall, 0.004)
			cut.block.CFrame = view * CFrame.new((x0 + x1) / 2 * wide, (low + bottom) / 2 * tall, -GUM.near)
		end
		if torn and top > bottom then
			local under, far = h0 > h1 and x0 - 0.002 or x1 + 0.002, h0 > h1 and x1 or x0 -- its point over the higher end
			GUM.wedge(cut.wedge, view, GUM.near, under * wide, top * tall, (low - 0.01) * tall, far * wide)
		end
	end
end

-- Magician, a 1st-place emote (Alan 2026-11-22, docs/decisions/2026-11-22-magician.md): the kid goes into Roblox's
-- Godlike emote and floats up off the books, paper planes come down from above and circle them, and as the kid
-- comes back down the planes leave in a line over the camera, which trembles as each goes over (Alan on the first
-- recording: "cooler if they followed in a line and flew past the camera"; on the second, which passed them below
-- and right of the lens: "flew over the camera becoming large on screen and shaking the camera slightly like if an
-- actual plane flew over"). Both body clips are
-- Roblox's own, played by id (nothing bought): Godlike (`clip`, at `speed`: its 7.1 s fill the scene) and, from
-- `bowAt` seconds after 1st's light, Curtsy over it (`bow`, blended in over `bowFade`). It is a curtsy, legs crossed
-- and hands out, not the bow its keys had read like; Alan, having seen it: "Keep the curtsy". Sizes in a standard
-- kid's heights.
-- The scene lifts the kid `lift` more than the emote's own sixth of a height, up over `up` and down over `down`.
-- `planes` white paper planes `long` (Next One's finished shape and its SHEET numbers: a keel and two wings). The
-- first comes at `first`, the others `every` apart: each from `drop` over the ring, down in `fall` seconds, spiralling
-- in from `wide` rings out. The ring: `ring` around the kid's chest (it follows the body), a turn every `turn`
-- seconds, each plane rising and sinking `bob` and banked `bank` degrees into the turn, the whole ring tipped `tilt`
-- degrees towards the camera (the camera is at about chest height: a level ring of level planes is six thin lines).
-- From `out` the ring unwinds: it turns up to `spin` times as fast (reached over `ramp` seconds) and each plane
-- leaves it at the spot where the ring's own way points at the camera (`peel` of a turn: the kid's left, screen
-- right), so they go one behind the other, a sixth of a turn apart. `out` is a moment a plane is at that spot. A plane
-- that has left flies one curve, the same for all, in `passIn` seconds: on along the ring's way for `reach`, then
-- round onto a straight last stretch that starts `back` from its end and climbs a little, to `pass`: over the lens
-- (x right of it, y above it, in the camera's own frame), and on behind the camera. `pass` is as low as the whole
-- plane, fold included, stays above the lens's own line (lower, the fold sweeps down the picture as a white blade);
-- `back` comes in from the right far enough that no plane covers the kid. At its biggest a plane is about six
-- tenths of the picture wide, a sixth of its area, in its upper right. As each goes over, the camera trembles
-- (`shake`: Book Kicker's shake without its knock back; the planes keep their place in the picture, so none comes
-- nearer the lens for it). Its sounds (`sounds`: seconds after 1st's light and the name in Audio): the bass as the
-- kid leaves the books, the flutter as the planes circle, the whoosh as the line reaches the camera. Studio only,
-- behind the Dev panel's "end: magic" button, until who gets which emote is decided.
local MAGIC = { clip = "rbxassetid://10714347256", speed = 0.7, bow = "rbxassetid://10714061912", bowAt = 8.5, bowFade = 0.5,
	lift = 0.34, up = { 0.9, 4.2 }, down = { 8.3, 10 }, planes = 6, long = 0.36, first = 3.3, every = 0.3, fall = 1.4, drop = 2.6,
	wide = 1.5, ring = 1, turn = 2.4, bob = 0.07, bank = 40, tilt = 12, out = 8, spin = 2, ramp = 0.3, peel = 0.5,
	reach = 1.4, back = Vector3.new(0.315, 0.049, -0.7), pass = Vector3.new(0.02, 0.038, 0), passIn = 0.8, shake = 0.016,
	sounds = { { 0.9, "magicBass" }, { 3.9, "magicFlutter" }, { 8.25, "magicWhoosh" } } }
local function magicClip()
	return Cutscene.emoteName(1) == "Magician" and MAGIC.clip or nil
end
-- The camera `t` seconds after 1st's light: a small fast shake, fading in a quarter second, from the moment each
-- plane is over the lens.
function MAGIC.trembling(steady, t, height)
	local shake = Vector3.zero
	for i = 1, MAGIC.planes do
		local u = t - MAGIC.leaves(i) - MAGIC.passIn
		if u > 0 then shake += Vector3.new(math.sin(u * 95), math.sin(u * 80 + 1), 0) * (MAGIC.shake * height * math.exp(-u * 10) * math.min(u / 0.03, 1)) end
	end
	return steady + steady:VectorToWorldSpace(shake)
end
-- The ring's own clock `t` seconds after 1st's light: from `out` it runs faster.
function MAGIC.clock(t)
	local u = math.max(t - MAGIC.out, 0)
	return t + (MAGIC.spin - 1) * (u < MAGIC.ramp and u * u / (2 * MAGIC.ramp) or u - MAGIC.ramp / 2)
end
-- Plane `i`'s place on the ring, in the ring's own frame (x to the kid's right, z away from the camera), `t` seconds
-- after 1st's light.
function MAGIC.path(i, t)
	local s = math.clamp((t - MAGIC.first - (i - 1) * MAGIC.every) / MAGIC.fall, 0, 1)
	local angle = 2 * math.pi * (MAGIC.clock(t) / MAGIC.turn + i / MAGIC.planes)
	local r = MAGIC.ring * (MAGIC.wide + (1 - MAGIC.wide) * ease(s))
	return Vector3.new(r * math.cos(angle), MAGIC.drop * (1 - s) ^ 2 + MAGIC.bob * math.sin(3.1 * t + 2 * i), r * math.sin(angle))
end
-- When plane `i` leaves the ring: the first time from `out` on that it is at `peel`.
function MAGIC.leaves(i)
	local due = (MAGIC.peel - MAGIC.out / MAGIC.turn - i / MAGIC.planes + 1e-6) % 1 * MAGIC.turn -- seconds of the ring's clock
	local gain = MAGIC.spin - 1
	if due < MAGIC.ramp * (MAGIC.spin + 1) / 2 then return MAGIC.out + (math.sqrt(1 + 2 * gain * due / MAGIC.ramp) - 1) * MAGIC.ramp / gain end
	return MAGIC.out + (due + gain * MAGIC.ramp / 2) / MAGIC.spin
end
-- The curtsy's track and the planes, unseen: each plane's pieces with where they lie in it (nose to -z), at the small
-- winner's size (`scale` times smaller), and when each leaves the ring.
local function magicProps(model, cast, animator, scale)
	local animation = Instance.new("Animation"); animation.AnimationId = MAGIC.bow
	local bow = animator:LoadAnimation(animation); bow.Looped, bow.Priority = false, Enum.AnimationPriority.Action2
	local magic = { bow = bow, chest = model:FindFirstChild("UpperTorso") or model:FindFirstChild("HumanoidRootPart"), planes = {}, shown = {}, leaves = {}, heard = {} }
	local long = MAGIC.long * Avatars.standing_height_studs / scale
	local half, thin = long * SHEET_WIDE / 2, long * SHEET_THIN
	local keel = 2 * half * KEEL
	local wing, white = half - keel, Color3.new(1, 1, 1)
	local function pt(x, y, back) return Vector3.new(x, y, back - long / 2) end -- `back` from the nose
	for i = 1, MAGIC.planes do
		local pieces = {}
		local function block(size, at) -- a rectangle
			local part = paper(cast, white)
			part.Size, part.Transparency = size, 1
			table.insert(pieces, { part = part, at = at })
		end
		local function corner(tip, r, a, b) -- a triangle (Next One's): its right angle, then its other two corners
			local part = paper(cast, white, "WedgePart")
			part.Size, part.Transparency = Vector3.new(thin, (a - r).Magnitude, (b - r).Magnitude), 1
			local y, z = (a - r).Unit, (r - b).Unit
			table.insert(pieces, { part = part, at = tip * CFrame.fromMatrix((a + b) / 2, y:Cross(z), y, z) })
		end
		corner(CFrame.identity, pt(0, -keel, keel), pt(0, 0, keel), pt(0, -keel, 0)) -- the keel: its lower edge runs to the nose
		block(Vector3.new(thin, keel, long - keel), CFrame.new(pt(0, -keel / 2, (keel + long) / 2)))
		for _, side in { 1, -1 } do
			local tip = CFrame.Angles(0, 0, side * math.rad(WINGS_UP))
			corner(tip, pt(0, 0, half), pt(0, 0, keel), pt(side * wing, 0, half))
			block(Vector3.new(wing, thin, long - half), tip * CFrame.new(pt(side * wing / 2, 0, (half + long) / 2)))
		end
		magic.planes[i], magic.leaves[i] = pieces, MAGIC.leaves(i)
	end
	return magic
end
-- The kid's extra lift, the curtsy and the planes `t` seconds after 1st's light. `view`: the camera this frame. Worked
-- out in the big winner's studs; each small plane is then put where it looks the same.
local function magicPlanes(w, t, view, height)
	local magic = w.magic
	local lift = MAGIC.lift * height * (ease((t - MAGIC.up[1]) / (MAGIC.up[2] - MAGIC.up[1])) - ease((t - MAGIC.down[1]) / (MAGIC.down[2] - MAGIC.down[1])))
	w.model:PivotTo((w.desk + w.shift) * CFrame.new(0, lift / w.scale, 0))
	if t >= MAGIC.bowAt and not magic.bowed then magic.bowed = true; magic.bow:Play(MAGIC.bowFade) end
	for i, sound in MAGIC.sounds do
		if t >= sound[1] and not magic.heard[i] then magic.heard[i] = true; Audio.play(sound[2]) end
	end
	-- the ring around the chest, where the big winner's is
	local ring = w.desk.Rotation * CFrame.Angles(-math.rad(MAGIC.tilt), 0, 0) + (view.Position + (magic.chest.Position - view.Position) * w.scale)
	local to = view * (MAGIC.pass * height)
	local last = view * ((MAGIC.pass + MAGIC.back) * height) -- from here straight on, over the camera
	local function where(i, at) -- plane i, `at` seconds after the light, in the big winner's studs
		local left = magic.leaves[i]
		if at <= left then return ring * (MAGIC.path(i, at) * height) end
		local from = ring * (MAGIC.path(i, left) * height)
		local on = from + ring.LookVector * MAGIC.reach * height
		local e = (at - left) / MAGIC.passIn
		if e >= 1 then return to + (to - last) * 3 * (e - 1) end
		local f = 1 - e
		return from * f ^ 3 + on * (3 * f * f * e) + last * (3 * f * e * e) + to * e ^ 3
	end
	for i, pieces in magic.planes do
		local gone = t - magic.leaves[i] -- seconds since it left the ring
		local shown = t >= MAGIC.first + (i - 1) * MAGIC.every and gone < 1.3 * MAGIC.passIn -- by then it is behind the camera
		if shown then
			local at, ahead = where(i, t), where(i, t + 0.02)
			local level = 1 - math.clamp(gone / 0.3, 0, 1) -- out of the turn: wings level
			local lies = CFrame.lookAt(at, ahead) * CFrame.Angles(0, 0, -math.rad(MAGIC.bank) * level)
			lies = lies.Rotation + (view.Position + (at - view.Position) / w.scale)
			for _, piece in pieces do piece.part.CFrame = lies * piece.at end
		end
		if shown ~= magic.shown[i] then
			magic.shown[i] = shown
			for _, piece in pieces do piece.part.Transparency = shown and 0 or 1 end
		end
	end
end

-- The book podiums (Alan 2026-11-19): each winner stands on a stack of single books (Assets.WinnerBooks: eight
-- free Creator Store books, each its own model lying flat, 10 studs on its longer side, its thickness in "Thick"),
-- in clear steps (Alan 2026-11-19: on four, three and two books 1st's did not look taller than 2nd's): about 0.78,
-- 0.41 and 0.2 of a winner's height. Which books, bottom to top, under 1st, 2nd and 3rd; and a book's longer side in winner heights:
-- wider than a winner's stance, so they stand on it comfortably.
local STACKS = { { 1, 7, 4, 2, 3, 8 }, { 5, 8, 6, 4 }, { 8, 5 } }
local BOOK_WIDE = 0.56
-- Builds `place`'s stack on `spot` in a small winner's `world`, where everything is `shrink` times smaller; returns
-- the stack's height in the big winner's studs, and its books, bottom to top.
local function stackBooks(world, place, spot, shrink)
	local books, rise, stack = Root.Assets:FindFirstChild("WinnerBooks"), 0, {}
	local grow = BOOK_WIDE * Avatars.standing_height_studs / 10
	for i, id in STACKS[place] do
		local book = books and books:FindFirstChild("Book" .. id)
		if book then
			book = book:Clone()
			book:ScaleTo(book:GetScale() * grow / shrink)
			local askew = ((place * 7 + i * 5) % 5 - 2) * 5 -- each a little turned, the same every time
			book:PivotTo(CFrame.new(spot + Vector3.yAxis * rise / shrink) * CFrame.Angles(0, math.rad(askew), 0))
			book.Parent = world
			rise += book:GetAttribute("Thick") * grow
			table.insert(stack, book)
		end
	end
	return rise, stack
end

-- A local copy of a winner's avatar in `world` (a model of its own), back at its normal small size, standing on its
-- book stack at `spot` (the desk top; `bare`: on the spot itself, no books) and facing `facing`: it stands still until its turn.
-- Emotes made by the pipeline (docs/workshop/emote-pipeline.md, "The emote module") each live in a module of their
-- own under `emotes`, so several can be built at once and no two builders write this file. Studio only until who
-- gets which is decided: DevFirstEmote (1st) or DevRunnerUp (2nd and 3rd) names the module. `kit` is what this
-- file lends them. (Both hang on `Cutscene`, like GUM's and MAGIC's functions, to keep this file's locals down.)
Cutscene.kit = { paper = paper, ease = ease, flat = flat, sit = sit, seatOn = seatOn, holdPlane = holdPlane, jolted = jolted,
	ourClip = ourClip, runnerSound = runnerSound, Audio = Audio, Rounds = Rounds, Avatars = Avatars,
	rig = rig, bendArm = bendArm } -- (the scene's own arm bend, as Nap's: A+ puts both hands on its card on every body)
-- One crayon or pen stroke on a sheet (a Frame on a SurfaceGui), through points in the sheet's own pixels.
function Cutscene.kit.pen(sheet, color, points, closed, thick)
	local path = Instance.new("Path2D")
	path.Color3, path.Thickness, path.Closed, path.Parent = color, thick or 14, closed or false, sheet
	local list = {}
	for i, p in points do
		-- rounded: each point's tangents run along the line between its neighbours
		local a, b = points[i - 1] or (closed and points[#points]) or p, points[i + 1] or (closed and points[1]) or p
		local along = (b - a) / 6
		list[i] = Path2DControlPoint.new(UDim2.fromOffset(p.X, p.Y), UDim2.fromOffset(-along.X, -along.Y), UDim2.fromOffset(along.X, along.Y))
	end
	path:SetControlPoints(list)
	return path
end
-- How long the runner-ups can be seen, in seconds after 1st's light: until 1st's emote takes the lens (a pipeline
-- emote's `hides`) or the camera leaves, whichever comes first (Alan 2026-11-24: a runner-up emote with a late
-- moment, Doodler's drawing, shortens itself when 1st's emote cuts the scene short). 10.4 for a 1st that never
-- touches the lens. Known once all three stand: ask in `step`, not in `start`.
function Cutscene.kit.seenFor()
	local state, light = active, LIGHT_AT + 2 * TURN
	-- (on the emote shop's TV a runner-up is seen as long as under a 1st that never touches the lens)
	if not state and Cutscene.tv.state and Cutscene.tv.state.seen then return Cutscene.tv.state.seen end -- (a duel's roof)
	if not state and Cutscene.tv.state then return math.max(light + 3, Rounds.results_seconds - CARD - ARRIVE) - light end
	if not state then return math.huge end
	if state.flickAt then return state.flickAt + FLICK_FLIGHT - light end
	if state.kickAt then return state.kickAt + KICK_FLIGHT * 0.6 - light end
	if state.gumAt then return state.gumAt - GUM.swell - light end
	local made = state.extra and state.extra.made
	if made and (made.hides or made.leave) then return made.hides or made.leave end
	return math.max(light + 3, Rounds.results_seconds - CARD - ARRIVE) - light
end
function Cutscene.pipelineEmote(place)
	local name = Cutscene.emoteName(place)
	local folder = script.Parent:FindFirstChild("emotes")
	local module = name and folder and folder:FindFirstChild(name)
	return module and require(module) or nil
end
local function copyWinner(source, place, facing, actorId, spot, world, teamId, bare)
	source.Archivable = true
	local model = source:Clone()
	for _, item in model:GetDescendants() do
		if item.Name == "Collision" or item:IsA("BillboardGui") or item:IsA("Animation") then item:Destroy()
		elseif item:IsA("BasePart") or item:IsA("Decal") then item.LocalTransparencyModifier = 0 end
	end
	local humanoid, rootPart = model:FindFirstChildOfClass("Humanoid"), model:FindFirstChild("HumanoidRootPart")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator or not rootPart then model:Destroy(); return nil end
	model.Name = "Winner" .. place
	-- Feet sit this far below the root: hip height plus half the root for R15, the legs for R6.
	local leg = model:FindFirstChild("Left Leg")
	local feet = humanoid.RigType == Enum.HumanoidRigType.R15 and humanoid.HipHeight + rootPart.Size.Y / 2 or rootPart.Size.Y / 2 + (leg and leg.Size.Y or 2)
	local legs = humanoid.HipHeight / (KICK_HIPS * Avatars.standing_height_studs) -- against a standard kid's (Book Kicker)
	local scale = model:GetScale()
	model:ScaleTo(1)
	-- The copy comes with its student's sitting pose: stood up straight, with Roblox's own standing idle under the emote.
	for _, joint in model:GetDescendants() do
		if joint:IsA("Motor6D") or joint:IsA("AnimationConstraint") then joint.Transform = CFrame.identity end
	end
	local rise, stack = 0, {}
	if not bare then rise, stack = stackBooks(world, place, spot, scale) end
	local onDesk = spot + Vector3.new(0, (rise + feet) / scale, 0)
	local desk = CFrame.lookAt(onDesk, onDesk + facing)
	model:PivotTo(desk)
	rootPart.Anchored = true
	humanoid.EvaluateStateMachine, humanoid.DisplayDistanceType = false, Enum.HumanoidDisplayDistanceType.None
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then item.CanCollide, item.CanQuery, item.CanTouch = false, false, false end
	end
	model.Parent = world
	local flick, flickInfo
	if place == 1 and humanoid.RigType == Enum.HumanoidRigType.R15 then flick, flickInfo = flickClip() end
	local kickId, kickMarks
	if place == 1 and humanoid.RigType == Enum.HumanoidRigType.R15 then kickId, kickMarks = kickClip() end
	local kick = kickId and kickProps(stack, world, rise, kickMarks, legs) or nil -- Book Kicker: no plane in the hand
	local gumId, gumMarks
	if place == 1 and humanoid.RigType == Enum.HumanoidRigType.R15 then gumId, gumMarks = gumClip() end
	local gum = gumId and gumProps(model, world, gumMarks) or nil -- Bubblegum: no plane either
	local magicId = place == 1 and humanoid.RigType == Enum.HumanoidRigType.R15 and magicClip() or nil
	local magic = magicId and magicProps(model, world, animator, scale) or nil -- Magician: nor here
	local made = humanoid.RigType == Enum.HumanoidRigType.R15 and Cutscene.pipelineEmote(place) or nil -- a pipeline emote: its own module
	local pilot = Cutscene.emoteName(1) == "ToyPilot" and (ourClip("ToyPilot"))
	local planeEmote = flick or pilot or Root:GetAttribute("DevWinnerEmote") or Rounds.winner_plane_emote
	local prop = place == 1 and not kick and not gum and not magic and not made and planeEmote ~= "" and humanoid.RigType == Enum.HumanoidRigType.R15
		and holdPlane(model, actorId, flick and Avatars.standing_height_studs, flick and scale) or nil
	flick = prop and flick
	local runnerUp = place > 1 and humanoid.RigType == Enum.HumanoidRigType.R15
	local emote, extra
	local ours = runnerUp and Cutscene.runnerUpName(place)
	if made then
		extra = { made = made, st = made.start(Cutscene.kit, { model = model, humanoid = humanoid, animator = animator, cast = world,
			stack = stack, rise = rise, legs = legs, scale = scale, place = place, actorId = actorId, desk = desk,
			top = onDesk - Vector3.yAxis * feet / scale, teamId = teamId }) } -- (teamId: A+ holds up its own team card)
		emote = extra.st.track
	elseif ours == "GoodGame" then
		emote = goodGame(animator, model)
	elseif ours == "Nap" then
		emote = nap(animator, model, place, world, onDesk - Vector3.yAxis * feet / scale)
	elseif ours == "NextOne" then
		emote = nextOne(animator, model, world, onDesk - Vector3.yAxis * feet / scale)
	else
		local animation = Instance.new("Animation"); animation.AnimationId = kick and kickId or gum and gumId or magicId or prop and planeEmote or place == 1 and pilot or runnerUp and runnerUpClip(place) or emoteFor(place)
		emote = animator:LoadAnimation(animation); emote.Looped, emote.Priority = not (flick or kick or gum or magic), Enum.AnimationPriority.Action
		-- A plane emote's first pose is held from the dark on (Alan 2026-11-21: starting at the light, the arm snapped up
		-- from the side in a fifth of a second, "extremely rushed"); the light only sets it going.
		if prop and not flick or kick or gum or magic then emote:Play(0, 1, 0) end -- Book Kicker, Bubblegum and Magician too: they start in their stance on the stack
	end
	local standing = Instance.new("Animation"); standing.AnimationId = IDLE[humanoid.RigType] or IDLE[Enum.HumanoidRigType.R15]
	local idle = animator:LoadAnimation(standing); idle.Looped, idle.Priority = true, Enum.AnimationPriority.Idle
	idle:Play(0)
	return { model = model, emote = emote, prop = prop, held = prop and not flick or kick ~= nil or gum ~= nil or magic ~= nil or (extra ~= nil and extra.st.held == true), extra = extra, actorId = actorId, animator = animator, kick = kick, gum = gum, magic = magic, pilot = prop and not flick and pilot and true, flick = flick and flickInfo or nil, place = place, scale = scale, spot = spot, desk = desk, lit = false }
end

-- The name plates under the winners (place, name, points) on the main menu's paper strips, one ScreenGui on this screen.
local PLATE_W, PLATE_H = 290, 106 -- pixels on a 1080-tall screen
local function makePlates(rows)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "WinnerPlates", true, false, 9
	local plates = {}
	for place, row in rows do
		local plate = Instance.new("ImageLabel")
		plate.Name, plate.Image, plate.BackgroundTransparency, plate.ScaleType = "Plate" .. place, STRIPS[place], 1, Enum.ScaleType.Stretch
		plate.AnchorPoint, plate.Size, plate.Visible = Vector2.new(0.5, 0), UDim2.fromOffset(PLATE_W, PLATE_H), false
		local size = Instance.new("UIScale"); size.Parent = plate
		local function words(text, y, h, color, outline)
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency, label.Text, label.TextScaled = 1, text, true
			label.Position, label.Size = UDim2.fromScale(0.1, y), UDim2.fromScale(0.8, h)
			label.FontFace, label.TextColor3 = PaperUI.font, color
			if outline then local stroke = Instance.new("UIStroke"); stroke.Thickness, stroke.Parent = 2.5, label end
			label.Parent = plate
			return label
		end
		words(PLACES[place], 0.06, 0.4, COLORS[place], true)
		local name = words(row.displayName, 0.44, 0.28, PaperUI.INK)
		-- The winner's rank badge just before the name (shared/Ranks): the name takes the plate's right part, the badge
		-- follows the drawn words' left edge.
		if row.level then
			name.Position, name.Size = UDim2.fromScale(0.2, 0.44), UDim2.fromScale(0.7, 0.28)
			local badge = Ranks.badge(row.rank, row.prestige)
			badge.AnchorPoint, badge.Size, badge.Parent = Vector2.new(1, 0.5), UDim2.fromOffset(36, 36), name
			local function follow()
				local wide = name.AbsoluteSize.X > 0 and name.TextBounds.X / name.AbsoluteSize.X or 1
				badge.Position = UDim2.new(0.5 - wide / 2, -4, 0.5, 0)
			end
			name:GetPropertyChangedSignal("TextBounds"):Connect(follow); follow()
		end
		words(string.format("%d pts", math.floor(row.contribution or 0)), 0.7, 0.22, PaperUI.INK)
		plate.Parent = gui
		plates[place] = { frame = plate, scale = size }
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui, plates
end

local wholeScreen = Instance.new("ScreenGui") -- empty: only measures the whole screen, a phone's notch strips included
wholeScreen.Name, wholeScreen.ScreenInsets, wholeScreen.IgnoreGuiInset, wholeScreen.ResetOnSpawn = "WinnersWholeScreen", Enum.ScreenInsets.None, true, false
wholeScreen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function popIn(a) a = math.clamp(a, 0, 1) - 1; return 1 + 2.7 * a ^ 3 + 1.7 * a ^ 2 end -- overshoots a little

-- winners: { { actorId, displayName, contribution }, ... } in place order. onStage("banner" | "group" | "card") as it
-- moves on: the banner while the camera sets off, nothing over the winners' shot, the results card as it glides back.
-- Four pieces of the scene that the emote shop's TV (Cutscene.tv, below) runs too, so both always play an emote the
-- same way. `state`: the scene's (or the TV's) table; its `flickAt`, `kickAt`, `gumAt`, `magicAt` and `extraAt` are
-- seconds after the camera arrives.
-- What 1st's emote puts on that clock once its copy stands, and when its first sound comes (`arrived`: the arrival on
-- os.clock()).
local function clockIn(state, copy, place, arrived)
	local first = LIGHT_AT + 2 * TURN -- 1st's light
	if copy.flick then
		state.flickAt = first + copy.flick.release -- the release
		firstSoundAt = arrived + state.flickAt -- the throw's sound (flickSounds)
	elseif copy.pilot then
		firstSoundAt = arrived + first + PILOT_SOUNDS[1] -- the first whoosh (pilotSounds)
	elseif copy.kick then
		state.kickAt = first + copy.kick.marks.Kick -- the kick
		firstSoundAt = arrived + first + copy.kick.marks.HopTo -- the landing's thump (kickBooks)
	elseif copy.gum then
		state.gumAt = first + copy.gum.marks.Pop -- the pop
		firstSoundAt = arrived + first + copy.gum.marks.Snap -- the small bubble's snap (gumBubble)
	elseif copy.magic then
		state.magicAt = first -- the planes' clock
		firstSoundAt = arrived + state.magicAt + MAGIC.sounds[1][1] -- the bass (magicPlanes)
	elseif copy.extra and place == 1 then
		state.extra, state.extraAt = copy.extra, first -- a pipeline emote on 1st
		if copy.extra.made.firstSound then firstSoundAt = arrived + state.extraAt + copy.extra.made.firstSound end
	end
end
-- When the camera leaves the winners, in seconds after it arrived: so the results card gets its CARD seconds, or as
-- an emote that takes the lens ends.
local function leaveAt(state)
	return state.flickAt and state.flickAt + FLICK_AFTER or state.kickAt and state.kickAt + KICK_AFTER or state.gumAt and state.gumAt + GUM.after
		or state.extra and state.extra.made.leave and state.extraAt + state.extra.made.leave
		or math.max(LIGHT_AT + 2 * TURN + 3, Rounds.results_seconds - CARD - ARRIVE)
end
-- The steady camera as 1st's emote knocks, jolts or moves it, `t` seconds after arriving.
local function shaken(state, steady, t, height)
	return state.flickAt and knocked(steady, t - state.flickAt - FLICK_FLIGHT, height) or state.kickAt and jolted(steady, t - state.kickAt - KICK_FLIGHT, height)
		or state.gumAt and jolted(steady, t - state.gumAt, height) or state.magicAt and MAGIC.trembling(steady, t - state.magicAt, height)
		or state.extra and state.extra.made.camera and state.extra.made.camera(state.extra.st, steady, t - state.extraAt, height) or steady
end
-- One winner's built-in emote this frame (a pipeline emote's `step` runs after all three stand).
local function stepEmote(w, since, shot, steady, height, fov)
	if w.flick then
		flickPlane(w, since, shot, steady, height)
		flickSounds(w, since)
	elseif w.prop then
		flyPlane(w)
		if w.pilot then pilotSounds(w, since) end
	elseif w.kick then kickBooks(w, since, shot, steady, height)
	elseif w.gum then gumBubble(w, since, shot, height, fov)
	elseif w.magic then magicPlanes(w, since, shot, height) end
end
-- Book Kicker: how out of focus the open book on the lens is (0 to 1), `flown` seconds after the kick (see KICK_BLUR).
local function kickSoft(flown)
	local come = 1 - (1 - math.clamp(flown / KICK_FLIGHT, 0, 1)) ^ 2 -- how far along its flight the book is (kickBooks)
	return (1 / (1 - (1 - KICK_NEAR) * come) - 1) / (1 / KICK_NEAR - 1) * (1 - math.clamp((flown - KICK_FLIGHT - KICK_STUCK) / 0.45, 0, 1))
end

-- The emotes' clock, for a scene of its own (DuelRoof): seconds after the camera "arrives". light: 1st's turn, each place before it `turn` sooner.
Cutscene.kit.clock = { light = LIGHT_AT + 2 * TURN, turn = TURN, magic = MAGIC.speed, shaken = shaken, step = stepEmote,
	begin = function(...) firstSoundAt = nil; clockIn(...) end,
	soft = function(state, t) return state.kickAt and KICK_BLUR * kickSoft(t - state.kickAt) or 0 end }

function Cutscene.play(winners, onStage, seed)
	Cutscene.stop()
	Cutscene.tv.stop() -- the emote shop's TV gives the camera back
	Cutscene.choose(winners, seed)
	firstSoundAt = nil
	local room = workspace:FindFirstChild("Arena")
	local toys = room and room:FindFirstChild("CityToys")
	if not toys then return end
	local Roof = require(script.Parent.DuelRoof) -- (its thuds, scraps and shadows; here, as it needs this file first)
	local camera = workspace.CurrentCamera
	local height = Avatars.standing_height_studs -- every avatar is scaled to stand this tall (AvatarService)
	local q = height / KID -- how much bigger the emotes' own space is than the town
	local look = (-BACK * math.cos(math.rad(GROUP_TILT)) - Vector3.yAxis * math.sin(math.rad(GROUP_TILT))).Unit
	local right = look:Cross(Vector3.yAxis).Unit
	local function on(out, across) return Vector3.new(0, DECK, 0) + BACK * out + right * across end
	local places = { on(OUT_FIRST, 0), on(OUT_SIDE, APART), on(OUT_SIDE, -APART) }
	-- As close as the whole screen allows, both ways. On a phone ViewportSize is only the notch-free middle (749 x 381 of a picture drawn 873 x 401).
	local whole = wholeScreen.AbsoluteSize.Y > 1 and wholeScreen.AbsoluteSize or camera.ViewportSize
	local books, tanHalf = Cutscene.emoteName(1) == "BookKicker", math.tan(math.rad(SHOT_FOV / 2)) -- (by emoteName: the Dev buttons name one too)
	local distance = math.max((APART + SIDE_ROOM * KID) / (whole.X / math.max(whole.Y, 1)), TALL * KID / 2) / tanHalf
	local aim = places[1] + Vector3.yAxis * MID * KID
	local eye = aim - look * distance
	local function holdAt(angle) return CFrame.lookAt(aim + CFrame.Angles(0, angle, 0) * (eye - aim), aim) end
	-- The way up: from over the street, a little round the tower (buildings stand close on both sides of it).
	local function climbAt(a)
		local out = Vector3.new(eye.X - aim.X, 0, eye.Z - aim.Z) * (1.5 - 0.5 * a)
		return Vector3.new(aim.X, LOW + (eye.Y - LOW) * a, aim.Z) + CFrame.Angles(0, -ROUND + SWING * (1 - a), 0) * out
	end

	local state = { start = os.clock(), winners = {}, cleared = {}, folders = {}, scraps = {}, stage = "banner", cameraType = camera.CameraType, fov = camera.FieldOfView, written = nil, home = camera.CFrame }
	active = state
	Cutscene.kit.roof = { winners = #winners, tower = true } -- (Fold It Up's drawing and its camera)
	state.blur = Instance.new("DepthOfFieldEffect") -- Roblox's own camera blur, on this screen only
	state.smear = Instance.new("BlurEffect") -- the way up, Book Kicker's book on the lens, and under the card
	state.smear.Name, state.smear.Size, state.smear.Enabled, state.smear.Parent = "WinnersLens", 0, false, camera
	state.blur.Name, state.blur.NearIntensity, state.blur.FarIntensity, state.blur.Parent = "WinnersFocus", 0, 0, camera
	state.set = Instance.new("Folder") -- the small winners and what flies about them
	state.set.Name, state.set.Parent = "WinnerStage", workspace
	state.bars = Instance.new("ScreenGui") -- under every word and button
	state.bars.Name, state.bars.DisplayOrder, state.bars.ResetOnSpawn, state.bars.ScreenInsets = "WinnersBars", -10, false, Enum.ScreenInsets.None
	local bars = {}
	for i = 0, 1 do
		local bar = Instance.new("Frame")
		bar.BackgroundColor3, bar.BorderSizePixel, bar.AnchorPoint, bar.Position, bar.Size, bar.Parent = Color3.new(), 0, Vector2.new(0, i), UDim2.fromScale(0, i), UDim2.fromScale(1, 0), state.bars
		bars[i + 1] = bar
	end
	state.bars.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	state.bell = toys:FindFirstChild("bell-tower/Belfry-Bell") -- (not there in a slow phone's plain town: that one's bell is part of its tower)
	state.bellAt = state.bell and state.bell.CFrame
	Root:SetAttribute("Cutscene", true)
	Light.scene(true) -- (real kids on every device)
	onStage("banner")
	state.plateGui, state.plates = makePlates(winners)

	-- Everybody's name tags, found a few hundred things a frame while the banner is up; put away with the planes at the cut.
	local tags = {}
	task.spawn(function()
		for i, item in workspace:GetDescendants() do
			if active ~= state then return end
			if item:IsA("BillboardGui") then table.insert(tags, item) end
			if i % 800 == 0 then RunService.Heartbeat:Wait() end
		end
	end)
	local function clear()
		local planes = workspace:FindFirstChild("Planes")
		for _, item in planes and planes:GetDescendants() or {} do putAway(state, item) end
		for _, item in tags do if item.Parent then putAway(state, item) end end
		for _, name in { "BoosterMotion", "WeaponMotion" } do -- (moving pieces of the planes, drawn every frame)
			local folder = workspace:FindFirstChild(name)
			if folder then table.insert(state.folders, folder); folder.Parent = nil end
		end
		state.added = workspace.DescendantAdded:Connect(function(item)
			if item:IsA("BillboardGui") or planes and item:IsDescendantOf(planes) then putAway(state, item) end
		end)
		local deck = Instance.new("Part")
		deck.Name, deck.Size, deck.CFrame, deck.Material, deck.Color = "Deck", Vector3.new(DEEP, 1, OPEN), CFrame.new(0, DECK - 0.5, 0), Enum.Material.Cardboard, Color3.fromRGB(239, 181, 115)
		deck.Anchored, deck.CanCollide, deck.CanQuery, deck.CanTouch, deck.Parent = true, false, false, false, state.set
	end
	-- Copies of the winners, out of sight until they fall: one a frame, so nothing stutters.
	local sources = {}
	for _, kid in Rooms.kids() do
		for place = 1, 3 do if winners[place] and kid:GetAttribute("PilotId") == winners[place].actorId then sources[place] = kid end end
	end
	local function standNext()
		local place, source = next(sources)
		if not place then return end
		sources[place] = nil
		local entry = winners[place]
		local copy = source.Parent and Cutscene.tv.stand(state, place, source, BACK, entry.actorId, eye + (places[place] - eye) * q, false, not (books and place == 1), entry.teamId)
		if not copy then return end
		copy.roof, copy.shade = places[place], Roof.shade(state, places[place], KID)
		copy.edge = (DEEP / 2 - (places[place] - Vector3.new(0, DECK, 0)):Dot(BACK)) * q -- (WinnersCrowd: the deck's front edge, in the emotes' space)
		clockIn(state, copy, place, state.start + ARRIVE)
	end

	local rings, whooshed = {}, false
	-- One of them lands: the thud, dust, scraps and the camera's knock, 1st's the biggest. (The bell itself rings in WinnersSound.)
	local function land(w, place)
		local first = place == 1
		for _, disc in w.shade do disc.Transparency = 0.87 end
		Roof.burst(state, w.roof + Vector3.yAxis * 2, first and 40 or 14, first and 2 or 1.3, 0.9)
		local dust = Instance.new("Part")
		dust.Name, dust.Anchored, dust.CanCollide, dust.CanQuery, dust.CanTouch, dust.Transparency = "Dust", true, false, false, false, 1
		dust.Size, dust.CFrame, dust.Parent = Vector3.new(KID * 0.5, 0.2, KID * 0.3), CFrame.new(w.roof + Vector3.yAxis), state.set
		local puff = Instance.new("ParticleEmitter")
		puff.Texture, puff.Color, puff.Rate, puff.LightInfluence = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(Color3.fromRGB(246, 232, 206)), 0, 1
		puff.Lifetime, puff.Speed, puff.Drag, puff.SpreadAngle = NumberRange.new(0.7, 1.3), NumberRange.new(KID * 0.8, KID * (first and 2.6 or 1.7)), 3.5, Vector2.new(82, 82)
		puff.Size = NumberSequence.new(KID * 0.18, KID * (first and 0.75 or 0.5))
		puff.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
		puff.Rotation, puff.RotSpeed, puff.Parent = NumberRange.new(0, 360), NumberRange.new(-60, 60), dust
		puff:Emit(first and 34 or 16)
		state.knock = { at = os.clock(), hard = first and 1.25 or 0.6, punch = first and 10 or 4 }
		Audio.play("kickThud", nil, nil, nil, first and 0.72 or 1.05)
		if first then Audio.play("comboSlam", nil, nil, nil, 0.75) end
	end
	RunService:BindToRenderStep("WinnersCutscene", Enum.RenderPriority.Camera.Value + 3, function(dt)
		local t = os.clock() - state.start
		-- The camera as the game would show it this frame (your plane or hangar view); if nothing moved it, where it was.
		local live = camera.CFrame ~= state.written and camera.CFrame or state.home
		local liveFov = camera.CFrame ~= state.written and camera.FieldOfView or state.fov
		state.home, state.fov = live, liveFov
		local leave = ARRIVE + leaveAt(state) -- so the results card gets its CARD seconds, or as Camera Flick ends
		if t > 0.4 and t < BANNER then standNext() end
		if t >= BANNER and not state.added then clear() end
		-- The bell: a swing from each ring, dying away.
		local swing = 0
		for place = 3, 1, -1 do
			local since = t - ARRIVE - LIGHT_AT - (3 - place) * TURN + LANDS
			if since >= 0 then swing += math.rad(place == 1 and 17 or 9) * math.exp(-0.5 * since) * math.sin(since * 4) end
			local w = state.winners[place]
			if w and since >= 0 and not rings[place] then rings[place] = true; land(w, place) end
		end
		if state.bell then state.bell.CFrame = CFrame.new(BELL_TOP) * CFrame.fromAxisAngle(BACK, swing) * CFrame.new(-BELL_TOP) * state.bellAt end
		Roof.flutter(state, dt)

		local steady, shot, fov
		if t < BANNER then steady, shot, fov = live, live, liveFov
		elseif t < ARRIVE then
			if not whooshed then whooshed = true; Audio.play("pilotWhoosh") end
			local a = 1 - (1 - (t - BANNER) / CLIMB) ^ 2.4 -- (a rush that brakes hard at the top)
			steady = CFrame.lookAt(climbAt(a), (aim - Vector3.yAxis * DECK * 0.4):Lerp(aim, a)) * CFrame.Angles(0, 0, math.rad(8) * (1 - a))
			shot, fov = steady, SHOT_FOV + (RUSH - SHOT_FOV) * (1 - ease((t - BANNER) / CLIMB))
		else
			steady = holdAt(ROUND * (2 * ease((t - ARRIVE) / (leave - ARRIVE)) - 1))
			shot = shaken(state, steady, t - ARRIVE, KID) -- (the camera moves in the town's own studs)
			fov = state.extra and state.extra.made.fov and state.extra.made.fov(state.extra.st, t - ARRIVE - state.extraAt) or SHOT_FOV
		end
		if state.knock then
			local jolt, punch = Roof.jolt(state.knock)
			shot, fov = shot * jolt, fov - punch
		end
		-- The same camera in the emotes' own space, which stands still while the town is seen from a camera that moves.
		local wide = steady + (steady.Position - eye) * (q - 1)
		for place, w in state.winners do
			local since = t - ARRIVE - LIGHT_AT - (3 - place) * TURN
			if since >= 0 and not w.lit then
				w.lit = true
				if w.held then w.emote:AdjustSpeed(w.magic and MAGIC.speed or 1) else w.emote:Play(0.3) end
			end
			-- where the small one at the lens covers the one on the tower, whatever the camera does; out of sight behind the lens until they fall, in
			-- front of the eaves
			local fallen = math.clamp((since + LANDS) / DROP + 1, 0, 1)
			local up = HIGH * KID * (1 - fallen * fallen)
			w.here = shot.Position + (w.roof + Vector3.yAxis * up + BACK * up * 0.3 - shot.Position) * q -- (in the emotes' space, from this frame's lens)
			w.shift = shot.Position + (w.here - shot.Position) / w.scale - w.spot
			if fallen <= 0 then w.shift = shot.Position - shot.LookVector * 200 - w.spot end
			w.world:PivotTo(CFrame.new(w.spot + w.shift))
			Roof.follow(w, shot, q, DECK)
			if fallen >= 1 or fallen > 0 and not w.flick then stepEmote(w, since, shot, wide, height, fov) end -- (Camera Flick's plane is placed by the camera: not before its kid is there)
			w.since = since
		end
		-- Pipeline emotes run once all three are made and stand where they belong this frame: one may use the others (Skeet Shoot).
		for _, w in state.winners do
			if not next(sources) and w.extra and w.extra.made.step then w.extra.made.step(w.extra.st, w.since, shot, wide, state.winners, fov) end
		end
		local stage = t < BANNER and "banner" or t < ARRIVE and "climb" or t < leave and "group" or "card"
		if stage ~= state.stage then state.stage = stage; onStage(stage) end
		if t >= leave + AWAY then Cutscene.stop(); return end
		if t >= BANNER then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame, camera.FieldOfView = shot, fov
			state.written = shot
		end
		local firstAt = ARRIVE + LIGHT_AT + 2 * TURN
		state.bars.Enabled = not Root:GetAttribute("MenuView") -- (somebody who left for the main menu meanwhile)
		for _, bar in bars do bar.Size = UDim2.fromScale(1, BAR * ease((t - BANNER + 0.4) / 0.4) * (1 - ease((t - firstAt) / 0.5))) end
		-- Each plate pops in as its winner lands, its top under their feet.
		local screen = camera.ViewportSize
		-- a pipeline emote on 1st says when it has the lens (name plates and the Menu tag put away, as for the book and the gum)
		local over = state.extra and state.extra.made.covered and state.extra.made.covered(state.extra.st, t - ARRIVE - state.extraAt)
			or state.flickAt ~= nil and t - ARRIVE > state.flickAt + FLICK_FLIGHT * 0.6 and t < leave -- Camera Flick: the plane on the lens, the camera on its back
		for place, w in state.winners do
			local plate = state.plates[place]
			local shown = t - ARRIVE - LIGHT_AT - (3 - place) * TURN
			-- Book Kicker: gone once the open book is most of the way to the lens (Alan 2026-11-21: "The nameplates
			-- can't stay on top of the book when the book covers it")
			-- Bubblegum: gone once the bubble swells over the picture
			plate.frame.Visible = shown > 0 and t < leave and not (state.kickAt and t - ARRIVE > state.kickAt + KICK_FLIGHT * 0.6)
				and not (state.gumAt and t - ARRIVE > state.gumAt - GUM.swell) and not over
			if plate.frame.Visible then
				local at = camera:WorldToViewportPoint(w.roof)
				plate.scale.Scale = screen.Y / 1080 * popIn(shown / 0.35)
				local half = PLATE_W / 2 * screen.Y / 1080 + 6 -- a whole plate stays on the screen (clear of a phone's notch strips)
				plate.frame.Position = UDim2.fromOffset(math.clamp(at.X, half, screen.X - half), math.min(at.Y + 14 * screen.Y / 1080, screen.Y - PLATE_H * screen.Y / 1080 - 8))
			end
		end
		-- Focus on the winners (the small ones, near the camera); the room behind them a touch soft.
		local one = state.winners[1] or state.winners[2] or state.winners[3]
		local depth = distance * q / (one and one.scale or 28)
		state.blur.FocusDistance, state.blur.InFocusRadius = depth, math.max(8, depth * 0.6)
		state.blur.FarIntensity = t < leave and 0.12 * ease((t - ARRIVE + 1) / 1) or 0
		-- Book Kicker: the open book on the lens is out of focus (see KICK_BLUR); the cut to the street and the one under the card are soft too
		local flown = state.kickAt and t - ARRIVE - state.kickAt or 0
		local veil = t < BANNER and 22 * ease((t - BANNER + 0.15) / 0.15) or t < ARRIVE and 22 * (1 - ease((t - BANNER) / 0.5)) or 22 * ease((t - leave) / 0.3)
		local soft = math.max(KICK_BLUR * screen.Y * kickSoft(flown), veil)
		state.smear.Size, state.smear.Enabled = soft, soft > 0.1
		-- and the HUD's "Menu" tag is put away with the name plates until the book has slid off (Alan 2026-11-21;
		-- MenuController reads LensCovered): sharp on a blurred book, it stood out
		local covered = state.kickAt ~= nil and flown > KICK_FLIGHT * 0.6 and flown < KICK_FLIGHT + KICK_STUCK + 0.45
			or state.gumAt ~= nil and t - ARRIVE > state.gumAt - GUM.swell and t - ARRIVE < state.gumAt + GUM.snap + GUM.stuck + GUM.gone -- Bubblegum: from the swell until the gum is torn off
			or over
		if covered ~= state.covered then state.covered = covered; Root:SetAttribute("LensCovered", covered or nil) end
	end)
end

function Cutscene.now() return active end -- the scene's state while it plays (WinnersCrowd reads the winners and the stage)
function Cutscene.stop()
	if not active then return end
	local state = active
	active = nil
	RunService:UnbindFromRenderStep("WinnersCutscene")
	for _, w in state.winners do if w.extra and w.extra.made.stop then w.extra.made.stop(w.extra.st) end end -- a pipeline emote's own clean-up
	Cutscene.kit.roof = nil
	state.set:Destroy()
	state.bars:Destroy()
	if state.added then state.added:Disconnect() end
	for item, was in state.cleared do
		if was == true then item.Enabled = true else item.LocalTransparencyModifier = was end
	end
	for _, folder in state.folders do folder.Parent = workspace end
	if state.bell then state.bell.CFrame = state.bellAt end
	state.blur:Destroy()
	state.smear:Destroy()
	Root:SetAttribute("LensCovered", nil)
	state.plateGui:Destroy()
	local camera = workspace.CurrentCamera
	if state.written then camera.CFrame = state.home end
	camera.CameraType, camera.FieldOfView = state.cameraType, state.fov
	Root:SetAttribute("Cutscene", false)
	Light.scene(false)
end

-- ===== The emote shop's TV (docs/plan/EMOTE-SHOP-PLAN.md; Alan 2026-11-24: "you need to be able to see your
-- character doing the emote") =====
-- The TV's glass is a hole in the Emotes page and the real picture shows through it: a menu's own 3D window (a
-- ViewportFrame) draws no SurfaceGui (A+'s card, Doodler's drawing, Fold It Up's picture, Book Kicker's pages) and no
-- blur. One copy of the player stands alone in a small classroom set, small and right at the camera as in the winners'
-- moment, and the same emote code runs on the same clock. The hole sits in the middle of the screen and the real
-- camera's lens is widened so the hole shows exactly the middle SHOT_FOV degrees: the picture in the TV is the middle
-- of the winners' moment's own picture, so everything an emote sends at the lens lands on the glass.
-- A Leader emote is played as 1st. A Runner-up emote is played as 2nd, with a 1st that is not there (`stub`: only
-- where they would stand and their clock, which the runner-up emotes look at). Skeet Shoot needs its two throwers:
-- they stand where 2nd and 3rd would, unseen, so only their planes fly in.
local TV = Cutscene.tv
-- The picture's height where the kid stands and its middle over the desk top, in kid heights, by place. 1st's is the
-- winners' moment's own room over the head (its picture reached 2.8 heights over the desk top):
-- Alan 2026-11-25, at 2.7 tall the Magician floated out of the top of the TV. The runner-ups stay on their books.
TV.TALL = { 3.1, 2.7, 2.7 }
TV.MID = { 1.2, 0.75, 0.7 }
TV.ON = 0.5 -- seconds the kid stands still in the picture before their light (the TV flicks on over them)
TV.SHRINK = 12 -- the set is this many times smaller than it looks: less than any avatar's own scale, so it is always behind them
TV.WALL = Color3.fromRGB(47, 82, 66) -- chalkboard green
TV.TRIM, TV.DESK, TV.SIDE = Color3.fromRGB(150, 105, 60), Color3.fromRGB(196, 150, 96), Color3.fromRGB(226, 214, 190)

-- The player's own avatar at the room's size, as AvatarService makes the one at a desk (no desk at the main menu):
-- fetched once, copied for each emote. `TV.source` once it is there.
function TV.avatar()
	if TV.source or TV.loading then return TV.source end
	TV.loading = true
	task.spawn(function()
		local ok, model = pcall(function() -- (slimmed like the kid at the desk: AvatarLook)
			local look = Players:GetHumanoidDescriptionFromUserIdAsync(Players.LocalPlayer.UserId)
			return Players:CreateHumanoidModelFromDescriptionAsync(require(Root.Shared.AvatarLook).trim(look), Enum.HumanoidRigType.R15)
		end)
		if not ok then ok, model = pcall(function() return Players:CreateHumanoidModelFromUserIdAsync(Players.LocalPlayer.UserId) end) end -- as worn
		if not ok then -- (a Studio test player has no avatar of its own: a plain one)
			ok, model = pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15) end)
		end
		TV.loading = false
		local humanoid = ok and model:FindFirstChildOfClass("Humanoid")
		local root = ok and model:FindFirstChild("HumanoidRootPart")
		if not humanoid or not root then warn("WinnersCutscene: the emote shop's TV has no avatar to show:", model); return end
		if not humanoid:FindFirstChildOfClass("Animator") then Instance.new("Animator").Parent = humanoid end
		local top, bottom = -math.huge, math.huge
		for _, item in model:GetDescendants() do
			if item:IsA("LuaSourceContainer") then item:Destroy()
			elseif item:IsA("AnimationConstraint") then item.IsKinematic = true
			elseif item:IsA("BasePart") then
				item.CanCollide, item.CanQuery, item.CanTouch, item.Massless, item.CastShadow = false, false, false, true, false
				if item.Parent == model and item ~= root then
					top, bottom = math.max(top, item.Position.Y + item.Size.Y / 2), math.min(bottom, item.Position.Y - item.Size.Y / 2)
				end
			end
		end
		model:ScaleTo(model:GetScale() * Avatars.standing_height_studs / math.max(1, top - bottom))
		root.Anchored = true
		TV.source = model
	end)
	return nil
end

-- A card's still on the Emotes page: the body clip of each emote and how far into it the picture is taken (a share
-- of its length). Props are not in it.
TV.POSE = { ToyPilot = { "ToyPilot", 0.5 }, CameraFlick = { "CameraFlick", 0.35 }, BookKicker = { "BookKicker", 0.3 }, Bubblegum = { "Bubblegum", 0.4 },
	Magician = { false, 0.3 }, APlus = { "APlus", 0.4 }, SkeetShoot = { "SkeetShoot", 0.4 }, FoldItUp = { "FoldItUp", 0.2 },
	-- (Nap and So Close at a moment they sit up facing you: Alan 2026-11-25, curled over they showed only the top of
	-- the head; picked from pictures in Edit)
	GoodGame = { "GoodGameWave", 0.5 }, Nap = { "NapWake", 0.6 }, NextOne = { "NextOne", 0.8 }, SoClose = { "SoCloseLeft", 0.1 },
	SneakyToss = { "SneakyTossLeft", 0.4 }, SoreLoser = { "SoreLoserLeft", 0.5 }, TestFlight = { "TestFlightLeft", 0.5 }, Doodler = { "Doodler", 0.5 } }
function TV.pose(name)
	local still = TV.POSE[name]
	if not still then return nil end
	return still[1] and (ourClip(still[1])) or MAGIC.clip, still[2]
end

-- Open air for the camera and its small set: over the winners' desks, the first height with nothing within reach.
function TV.clearSpot(height)
	local room = workspace:FindFirstChild("Arena")
	local desk = room and room:FindFirstChild(Rounds.winner_desks[1])
	local base = desk and desk.Position or Vector3.new(0, 200, 0)
	local best
	for _, up in { 4, 5, 6, 3, 7, 8 } do
		local at = base + Vector3.yAxis * up * height
		best = best or at
		if #workspace:GetPartBoundsInRadius(at, 0.6 * height) == 0 then return at end
	end
	return best
end

-- The set: a plain classroom corner, in the big winner's studs around `spot` (the desk top under the kid), built
-- TV.SHRINK times smaller and moved every frame like a winner. It closes the camera in on every side, so nothing of
-- the real room shows whichever way an emote turns the camera.
function TV.room(parent, spot, back, height)
	local right = Vector3.yAxis:Cross(back)
	local model = Instance.new("Model")
	local function slab(name, color, at, size) -- `at`: right, up, towards the camera, in kid heights from `spot`; `size` the same way
		local part = Instance.new("Part")
		part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = name, true, false, false, false, false
		part.Material, part.Color, part.TopSurface, part.BottomSurface = Enum.Material.SmoothPlastic, color, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Size = size * height / TV.SHRINK
		part.CFrame = CFrame.fromMatrix(spot + (right * at.X + Vector3.yAxis * at.Y + back * at.Z) * height / TV.SHRINK, right, Vector3.yAxis)
		part.Parent = model
		return part
	end
	local anchor = slab("Anchor", TV.DESK, Vector3.zero, Vector3.one * 0.01)
	anchor.Transparency = 1
	model.Name, model.PrimaryPart = "Set", anchor
	slab("Desk", TV.DESK, Vector3.new(0, -0.1, 2), Vector3.new(14, 0.2, 9)).Material = Enum.Material.Wood -- its top is the desk top
	slab("Board", TV.WALL, Vector3.new(0, 3, -2.5), Vector3.new(14, 6, 0.2))
	slab("Tray", TV.TRIM, Vector3.new(0, 0.12, -2.35), Vector3.new(14, 0.24, 0.3)).Material = Enum.Material.Wood -- the chalk tray along its foot
	slab("Left", TV.SIDE, Vector3.new(-7, 3, 2), Vector3.new(0.2, 6, 9))
	slab("Right", TV.SIDE, Vector3.new(7, 3, 2), Vector3.new(0.2, 6, 9))
	slab("Behind", TV.SIDE, Vector3.new(0, 3, 6.5), Vector3.new(14, 6, 0.2))
	slab("Ceiling", TV.SIDE, Vector3.new(0, 6, 2), Vector3.new(14, 0.2, 9))
	model.Parent = parent
	return { model = model, spot = spot }
end

-- One kid of a small set (this TV's, the bell tower's, or the duel's roof: DuelRoof): a copy of `source` as place `p`, at `where` in the emotes' space, facing `back`.
function TV.stand(s, p, source, back, actorId, where, unseen, bare, teamId)
	local world, anchor, cast = Instance.new("Model"), Instance.new("Part"), Instance.new("Model")
	anchor.Name, anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.Transparency = "Anchor", true, false, false, false, 1
	anchor.Size, anchor.CFrame, anchor.Parent = Vector3.one * 0.2, CFrame.new(where), world
	world.Name, world.PrimaryPart = "Winner" .. p .. "Stage", anchor
	cast.Name, cast.Parent = "Cast", world
	world.Parent = s.set -- in the room before the avatar goes in: animations only load on an avatar that is in the game
	local copy = copyWinner(source, p, back, actorId, where, cast, teamId, bare)
	if not copy then world:Destroy(); return nil end
	if copy.prop then copy.prop.plane.Parent = cast end
	copy.world, copy.fading, copy.since = world, {}, -math.huge
	for _, piece in cast:GetDescendants() do
		if piece:IsA("BasePart") then
			piece.CastShadow = false -- the set is far behind them: a shadow would fall in the wrong place
			if unseen then piece.LocalTransparencyModifier = 1 end
		elseif unseen and (piece:IsA("Decal") or piece:IsA("Texture")) then piece.LocalTransparencyModifier = 1 end
	end
	s.winners[p] = copy
	return copy
end

-- Plays `name` once. `glass`: the hole (a GuiObject in the middle of the screen); `layer`: the page's own ScreenGui,
-- which covers the whole screen; `plane`: the player's plane as a model, for the emotes that hold one; `done()`: called
-- when it is over (not when stopped). False when it cannot play now (the avatar is still on its way, or the real
-- winners' moment has the camera).
function TV.play(name, glass, layer, plane, done)
	TV.stop()
	if active or not TV.source then TV.avatar(); return false end
	local place = table.find(Cutscene.FIRSTS, name) and 1 or 2
	local height, camera = Avatars.standing_height_studs, workspace.CurrentCamera
	local s = { name = name, place = place, names = { [place] = name }, plane = plane, glass = glass, layer = layer, done = done,
		winners = {}, cameraType = camera.CameraType, fov = camera.FieldOfView, home = camera.CFrame }
	TV.state = s -- from here on the scene's own helpers ask the TV which emote and which plane
	firstSoundAt = nil
	local at, back = TV.clearSpot(height), Vector3.zAxis
	local right, tilt = Vector3.yAxis:Cross(back), -math.rad(GROUP_TILT)
	s.view = CFrame.lookAt(at, at - back * math.cos(tilt) + Vector3.yAxis * math.sin(tilt))
	local spot = at + s.view.LookVector * (TV.TALL[place] * height / 2 / math.tan(math.rad(SHOT_FOV / 2))) - Vector3.yAxis * TV.MID[place] * height
	s.set = Instance.new("Folder")
	s.set.Name, s.set.Parent = "EmoteShopTV", workspace
	s.smear = Instance.new("BlurEffect") -- Book Kicker's book on the glass
	s.smear.Name, s.smear.Size, s.smear.Enabled, s.smear.Parent = "EmoteShopLens", 0, false, camera
	s.room = TV.room(s.set, spot, back, height)
	local function stand(p, where, unseen) return TV.stand(s, p, TV.source, back, tostring(Players.LocalPlayer.UserId), where, unseen) end
	-- The scene's clock, so every emote's own numbers hold: 3rd's light LIGHT_AT after "arriving", 2nd's and 1st's TURN
	-- apart. Arrival is set so the kid shown gets their light TV.ON from now.
	s.arrived = os.clock() + TV.ON - LIGHT_AT - (3 - place) * TURN
	local me = stand(place, spot)
	if not me then TV.stop(); return false end
	local desk = workspace:FindFirstChild("Arena") and workspace.Arena:FindFirstChild(Rounds.winner_desks[1])
	local apart = (desk and desk.Size.X or 2 * height) + 50 -- from one winner to the next
	if place == 1 then
		clockIn(s, me, 1, s.arrived)
		if name == "SkeetShoot" then
			stand(2, spot - right * apart, true) -- (no emote named for them: a silent dance, unseen)
			stand(3, spot + right * apart, true)
		end
	else
		firstSoundAt = nil
		s.stub = { place = 1, spot = spot + right * apart, scale = me.scale, world = me.world, fading = {}, since = -math.huge }
	end
	s.list = { s.winners[1] or s.stub, s.winners[2], s.winners[3] }
	RunService:BindToRenderStep("EmoteShopTV", Enum.RenderPriority.Camera.Value + 4, TV.frame)
	return true
end

function TV.frame()
	local s = TV.state
	if not s then return end
	local height, camera = Avatars.standing_height_studs, workspace.CurrentCamera
	local t = os.clock() - s.arrived
	local steady = s.view
	local shot = shaken(s, steady, t, height)
	local fov = s.extra and s.extra.made.fov and s.extra.made.fov(s.extra.st, t - s.extraAt) or SHOT_FOV
	for place, w in s.winners do
		local since = t - LIGHT_AT - (3 - place) * TURN
		if since >= 0 and not w.lit then
			w.lit = true
			if w.held then w.emote:AdjustSpeed(w.magic and MAGIC.speed or 1) else w.emote:Play(0.3) end
		end
		w.shift = (shot.Position - w.spot) * (1 - 1 / w.scale)
		w.world:PivotTo(CFrame.new(w.spot + w.shift))
		stepEmote(w, since, shot, steady, height, fov)
		w.since = since
	end
	if s.stub then
		s.stub.since, s.stub.shift = t - LIGHT_AT - 2 * TURN, (shot.Position - s.stub.spot) * (1 - 1 / s.stub.scale)
	end
	for _, w in s.winners do
		if w.extra and w.extra.made.step then w.extra.made.step(w.extra.st, w.since, shot, steady, s.list, fov) end
	end
	s.room.model:PivotTo(CFrame.new(s.room.spot + (shot.Position - s.room.spot) * (1 - 1 / TV.SHRINK)))
	-- The lens: the hole is `share` of the screen's height and shows the middle `fov` degrees.
	local share = math.clamp(s.glass.AbsoluteSize.Y / math.max(s.layer.AbsoluteSize.Y, 1), 0.3, 1)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame, camera.FieldOfView = shot, math.deg(2 * math.atan(math.tan(math.rad(fov / 2)) / share))
	local soft = s.kickAt and kickSoft(t - s.kickAt) or 0
	s.smear.Size, s.smear.Enabled = KICK_BLUR * camera.ViewportSize.Y * share * soft, soft > 0
	if t >= leaveAt(s) + AWAY then -- (as the winners' moment does behind the card)
		local done = s.done
		TV.stop()
		if done then done() end
	end
end

function TV.stop()
	local s = TV.state
	if not s then return end
	RunService:UnbindFromRenderStep("EmoteShopTV")
	for _, w in s.winners do
		if w.extra and w.extra.made.stop then pcall(w.extra.made.stop, w.extra.st) end
	end
	TV.state = nil
	firstSoundAt = nil
	Audio.hush(s) -- its sounds stop with it (Alan 2026-11-25: Magician's played on under the next emote)
	s.set:Destroy()
	s.smear:Destroy()
	local camera = workspace.CurrentCamera
	camera.CameraType, camera.FieldOfView = s.cameraType, s.fov
	if s.cameraType == Enum.CameraType.Scriptable then camera.CFrame = s.home end
end

return Cutscene
