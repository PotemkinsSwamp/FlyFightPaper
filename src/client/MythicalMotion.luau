-- What moves by itself on a Mythical (Alan 2026-12-09, after flying the Dragon), on this screen only:
-- * Its own gun can hover (config/skin-shapes.json gun "hover": the Dragon's hatchlings; "a little inertia like
--   they are hovering and flying closely to the dragon"). Each one bobs on its own rhythm and, when the plane turns,
--   climbs or changes speed, is thrown a little off its spot and springs back. Its hit and crash shapes stay at rest.
-- * Its wings can flap (config "flap": the Dragon and its hatchlings, models with two bones a wing; "the wings have
--   to look like a slight flap"): one slow beat, both wings together, swinging up and down from the shoulder with the
--   outer half a moment behind. The hit and crash shape is the unboned model and does not move.
-- * Its own gun can open to fire (config "opens": the Crane's blossom; "the flower needs to be open whenever you're
--   shooting"): a closed bud at rest, it pops through half open to full bloom as its first shot leaves, stays open
--   while it fires and folds back a moment after. The stages are whole models shown one at a time, like a paper flip.
-- * Its own gun can light to fire (config "screen": the Pixel Invader's cube; Alan's yes, 2026-12-09): its screen is
--   off, a dim square, at rest; it snaps on as its first shot leaves, stays lit while it fires and snaps off a moment
--   after. No fade: a pixel is on or off. One model: only its look's tint and glow change. The UFO's ray gun uses
--   the same switch with a resting glow (`rest`) and no tint: its grooves and tip ball glow softly, and flare
--   while it fires (Alan's yes, 2026-12-09). A screen with an `orb` (the ray gun; his yes the same day, after the
--   game's orange puff under the plane) also has a glowing ball on its tip: there while it fires, fading out over
--   half a second once it stops, never there at rest. A screen with `fade` (the Crystal Jet's jewel, the Phantom's
--   lantern; Alan's yes to their beats, 2026-12-10) does not snap: it flares while it fires and sinks back to its
--   resting glow over that many seconds. One with `flicker` (the lantern's flame) wavers by that share, lit or not.
-- * Its own gun can swing (config gun "swing": the Phantom's lanterns, hung on two links): the same spring as the
--   hover, but it turns about the top of the gun, where it hangs, instead of sliding; no bob.
local Motion = {}
local InView = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared.InView)
local Glide = require(script.Parent.PlaneGlide)
local worn = {} -- model -> { root, velocity, pull, at, guns = { [slot] = { weld, rest, length, drift, speed, off } }, wings = { { bone, axis, sign, outer, small, phase } } }

-- Alan's to change. Hover: how far it is thrown (of its own length) by FULL_PULL, the plane's change of speed in
-- studs/s/s (a hard turn is about 200); how fast and how loosely it springs back; the bob's height (of its length).
-- LOW and HIGH box in where it may be, from its resting spot, in lengths (x across, y up, z back): little room up
-- (the wing is just above) or sideways (its neighbour), a third of a length down, ahead or behind.
local REACH, FULL_PULL = 0.33, 150
local LOW, HIGH = Vector3.new(-0.12, -0.33, -0.33), Vector3.new(0.12, 0.05, 0.33)
local SPRING, DAMP = 11, 0.55
local BOB = 0.07
-- Flap (his pick: B of the third film): degrees at the shoulder, more degrees past mid-span, beats a second; the
-- hatchlings beat faster, being small, each on its own count.
local FLAP_INNER, FLAP_OUTER = math.rad(4), math.rad(3)
local BEATS, SMALL_BEATS = 1.3, 2.1

-- Opening: seconds a flower spends half open on the way (each way), and how long it stays open after its last shot.
local HALF, STAY_OPEN = 0.08, 0.5
-- A tip orb: seconds after a shot it still counts as firing (so it does not flicker between shots), then its fade.
local ORB_HOLD, ORB_FADE = 0.2, 0.5
local SWING_MOST = 0.45 -- the furthest a hung gun swings from straight down, radians

local function stroke(at) return math.sin(at + 0.35 * math.sin(at)) end -- down a little quicker than up

-- Gives `part` (a boned mesh sized already) its bones from the config's "flap" entry and returns its wing bones for
-- Motion.wear. slot: a gun's slot (a hatchling), nil for the skin itself.
function Motion.bones(part, flap, slot)
	for _, child in part:GetChildren() do
		if child:IsA("Bone") then child:Destroy() end
	end
	local k = part.Size.Z / flap.size[3]
	local made, frames, wings = {}, {}, {}
	for _, row in flap.bones do -- parents come first
		local name, parent, at, turn = row[1], row[2], row[3], row[4]
		local bone = Instance.new("Bone")
		bone.Name = name
		bone.CFrame = CFrame.new(at[1] * k, at[2] * k, at[3] * k) * CFrame.fromOrientation(math.rad(turn[1]), math.rad(turn[2]), math.rad(turn[3]))
		bone.Parent = made[parent] or part
		made[name] = bone
		frames[name] = (frames[parent] or CFrame.identity) * bone.CFrame -- where it is in the mesh's own frame
		if string.match(name, "^wing_") then
			table.insert(wings, {
				bone = bone,
				axis = frames[name]:VectorToObjectSpace(Vector3.zAxis), -- the chord (nose to tail): turning about it is up and down
				sign = if frames[name].Position.X > 0 then 1 else -1, -- so a positive stroke lifts both tips
				outer = string.sub(name, -1) == "2",
				small = slot ~= nil,
				phase = (slot or 0) * 1.9,
			})
		end
	end
	return wings
end

-- guns: { [slot] = { weld = the Weld holding it to root, length = its length in studs, swing = nil, or half its
-- height in studs when it hangs by its top and swings } }; wings: from Motion.bones.
-- still: a hangar picture (no flight, perhaps no Root): its wings flap all the same, wherever the picture's world is.
-- opening: { [slot] = { parts = its stages' parts, closed first; shown = the one showing } }, a gun that opens to fire.
-- screens: { [slot] = { look = its SurfaceAppearance, dim = its tint while off, rest = its glow then, orb = its tip
-- orb's part or nil, fade = seconds it takes to sink back (nil: it snaps), flicker = how much its glow wavers } }, a gun that lights to fire.
function Motion.wear(model, root, guns, wings, still, opening, screens)
	for _, s in screens or {} do
		s.lit, s.glow, s.on = s.look.Color, s.look.EmissiveStrength, false
		s.rest = s.rest or 0
		s.look.Color, s.look.EmissiveStrength = s.dim, s.rest
	end
	for _, g in guns do
		g.rest, g.drift, g.speed, g.off = g.weld.C0, Vector3.zero, Vector3.zero, Vector3.zero
	end
	worn[model] = { root = root, still = still, velocity = if root then root.AssemblyLinearVelocity else Vector3.zero, pull = Vector3.zero, at = os.clock(), guns = guns, wings = wings or {}, opening = opening or {}, screens = screens or {} }
end

-- Slot's gun on `model` has just fired: a gun that opens to fire opens (or stays open), a screen lights (or stays lit).
function Motion.fired(model, slot)
	local w = model and worn[model]
	local now = os.clock()
	local s = w and w.screens[slot]
	if s then s.last = now end
	local o = w and w.opening[slot]
	if not o then return end
	if not o.last or now - o.last > STAY_OPEN + HALF then o.opened = now end -- it was closed: it opens afresh
	o.last = now
end

function Motion.clear(model)
	worn[model] = nil
end

-- Where slot's gun is drawn now, from its resting spot, in the world: the drawn shot leaves from there.
function Motion.offset(model, slot)
	local w = worn[model]
	local g = w and w.guns[slot]
	return g and w.root.CFrame:VectorToWorldSpace(g.off) or require(script.Parent.FittedMotion).lifted(model, model:FindFirstChild("Root"))
end

function Motion.step(now, eye, near)
	for model, w in worn do
		local root = w.root
		local held = root or (w.wings[1] and w.wings[1].bone)
		if not (model.Parent and held and held.Parent) then
			worn[model] = nil
			continue
		end
		if model:GetAttribute("Still") then continue end
		local dt = math.min(now - w.at, 0.1)
		w.at = now
		if dt <= 0 or (not w.still and (root.Position - eye).Magnitude > near) then continue end
		if not w.still and not InView.sees(root.Position, 40) then
			w.velocity = Glide.velocity(root) -- (kept up, so its guns are not thrown when it is seen again)
			continue
		end
		-- The plane's change of speed, seen from the plane and smoothed (other planes' speeds arrive in steps).
		local velocity = if root then Glide.velocity(root) else Vector3.zero
		local change = if root then root.CFrame:VectorToObjectSpace(velocity - w.velocity) / dt else Vector3.zero
		w.velocity = velocity
		w.pull = w.pull:Lerp(change, 1 - math.exp(-8 * dt))
		for slot, g in w.guns do
			local low, high = LOW * g.length, HIGH * g.length
			local target = (-w.pull * (g.length * REACH / FULL_PULL)):Max(low):Min(high)
			g.speed += ((target - g.drift) * SPRING * SPRING - g.speed * (2 * DAMP * SPRING)) * dt
			g.drift += g.speed * dt
			if g.swing then -- hung by its top: its foot is thrown `drift` off, so it turns about its top by that much
				local tall = 2 * g.swing
				local pitch = math.clamp(-g.drift.Z / tall, -SWING_MOST, SWING_MOST)
				local roll = math.clamp(g.drift.X / tall, -SWING_MOST, SWING_MOST)
				g.off = Vector3.new(g.drift.X, 0, g.drift.Z) * 0.7 -- about where its front pane is: the drawn shot leaves from there
				g.weld.C0 = g.rest * CFrame.new(0, g.swing, 0) * CFrame.Angles(pitch, 0, roll) * CFrame.new(0, -g.swing, 0)
				continue
			end
			local bob = Vector3.new(math.sin(now * 1.9 + slot * 2.4) * 0.2, math.sin(now * 2.6 + slot * 1.7) - 0.4, 0) * (BOB * g.length) -- (-0.4: it bobs mostly below its spot, clear of the wing)
			g.off = (g.drift + bob):Max(low):Min(high) -- the spring overshoots a little: the box is the promise
			g.weld.C0 = g.rest + g.off
		end
		for _, o in w.opening do
			local stage, full = 1, #o.parts
			if o.last then
				local clock = os.clock()
				local since = clock - o.last
				stage = if clock - o.opened < HALF then math.max(full - 1, 1) elseif since < STAY_OPEN then full elseif since < STAY_OPEN + HALF then math.max(full - 1, 1) else 1
			end
			if stage ~= o.shown then
				o.parts[o.shown].Transparency, o.parts[stage].Transparency = 1, 0
				o.shown = stage
			end
		end
		for slot, s in w.screens do
			if s.fade or s.flicker then -- a glow that sinks back and may waver: set each frame
				local since = if s.last then os.clock() - s.last else math.huge
				local level = if s.fade then math.clamp(1 - (since - ORB_HOLD) / s.fade, 0, 1) elseif since < STAY_OPEN then 1 else 0
				local waver = if s.flicker then 1 + s.flicker * math.noise(now * 6, slot * 7.3) else 1
				s.look.Color, s.look.EmissiveStrength = s.dim:Lerp(s.lit, level), (s.rest + (s.glow - s.rest) * level) * waver
				if s.orb then s.orb.Transparency = if s.last then math.clamp((since - ORB_HOLD) / ORB_FADE, 0, 1) else 1 end
				continue
			end
			local on = s.last ~= nil and os.clock() - s.last < STAY_OPEN
			if on ~= s.on then
				s.on = on
				s.look.Color, s.look.EmissiveStrength = if on then s.lit else s.dim, if on then s.glow else s.rest
			end
			if s.orb then s.orb.Transparency = if s.last then math.clamp((os.clock() - s.last - ORB_HOLD) / ORB_FADE, 0, 1) else 1 end
		end
		for _, wing in w.wings do
			local beat = 2 * math.pi * (if wing.small then SMALL_BEATS else BEATS) * now + wing.phase
			local angle = if wing.outer then FLAP_OUTER * stroke(beat - 0.8) else FLAP_INNER * stroke(beat)
			wing.bone.Transform = CFrame.fromAxisAngle(wing.axis, angle * wing.sign)
		end
	end
end

return Motion
