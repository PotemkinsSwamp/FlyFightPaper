-- A Mythical's own gun can hover (config/skin-shapes.json gun "hover": the Dragon's hatchlings; Alan 2026-12-09,
-- after flying them: "a little inertia like they are hovering and flying closely to the dragon"). Each one bobs on
-- its own rhythm and, when the plane turns, climbs or changes speed, is thrown a little off its spot and springs back.
-- On this screen only: the gun's hit and crash shapes stay at its resting spot.
local Motion = {}
local worn = {} -- model -> { root, velocity, pull, at, guns = { [slot] = { weld, rest, length, drift, speed, off } } }

-- Alan's to change: how far it is thrown (of its own length) by FULL_PULL, the plane's change of speed in studs/s/s
-- (a hard turn is about 200); how fast and how loosely it springs back; the bob's height (of its length).
-- LOW and HIGH box in where it may be, from its resting spot, in lengths (x across, y up, z back): little room up
-- (the wing is just above) or sideways (its neighbour), a third of a length down, ahead or behind.
local REACH, FULL_PULL = 0.33, 150
local LOW, HIGH = Vector3.new(-0.12, -0.33, -0.33), Vector3.new(0.12, 0.05, 0.33)
local SPRING, DAMP = 11, 0.55
local BOB = 0.07

-- guns: { [slot] = { weld = the Weld holding it to root, length = its length in studs } }
function Motion.wear(model, root, guns)
	for _, g in guns do
		g.rest, g.drift, g.speed, g.off = g.weld.C0, Vector3.zero, Vector3.zero, Vector3.zero
	end
	worn[model] = { root = root, velocity = root.AssemblyLinearVelocity, pull = Vector3.zero, at = os.clock(), guns = guns }
end

function Motion.clear(model)
	worn[model] = nil
end

-- Where slot's gun is drawn now, from its resting spot, in the world: the drawn shot leaves from there.
function Motion.offset(model, slot)
	local w = worn[model]
	local g = w and w.guns[slot]
	return g and w.root.CFrame:VectorToWorldSpace(g.off) or Vector3.zero
end

function Motion.step(now, eye, near)
	for model, w in worn do
		local root = w.root
		if not (model.Parent and root.Parent) then
			worn[model] = nil
			continue
		end
		local dt = math.min(now - w.at, 0.1)
		w.at = now
		if dt <= 0 or (root.Position - eye).Magnitude > near then continue end
		-- The plane's change of speed, seen from the plane and smoothed (other planes' speeds arrive in steps).
		local velocity = root.AssemblyLinearVelocity
		local change = root.CFrame:VectorToObjectSpace(velocity - w.velocity) / dt
		w.velocity = velocity
		w.pull = w.pull:Lerp(change, 1 - math.exp(-8 * dt))
		for slot, g in w.guns do
			local low, high = LOW * g.length, HIGH * g.length
			local target = (-w.pull * (g.length * REACH / FULL_PULL)):Max(low):Min(high)
			g.speed += ((target - g.drift) * SPRING * SPRING - g.speed * (2 * DAMP * SPRING)) * dt
			g.drift += g.speed * dt
			local bob = Vector3.new(math.sin(now * 1.9 + slot * 2.4) * 0.2, math.sin(now * 2.6 + slot * 1.7) - 0.4, 0) * (BOB * g.length) -- (-0.4: it bobs mostly below its spot, clear of the wing)
			g.off = (g.drift + bob):Max(low):Min(high) -- the spring overshoots a little: the box is the promise
			g.weld.C0 = g.rest + g.off
		end
	end
end

return Motion
