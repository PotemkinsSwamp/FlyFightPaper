-- Pose the existing two-sided cloth grids. The hull, yards and masts never move.
local Cloth = {}
local V = Vector3.new
local function follow(dt, seconds)
	return 1 - math.exp(-dt / seconds)
end

-- Both sides of the fabric share a displacement. Keep its original thickness.
local function grid(mesh, ids, indices, columns, rows)
	assert(#indices == 2 * columns * rows)
	local points = {}
	for i = 1, columns * rows do
		local a, b = ids[indices[i]], ids[indices[i + columns * rows]]
		local front, back = mesh:GetPosition(a), mesh:GetPosition(b)
		points[i] = {
			a = a, b = b, centre = (front + back) / 2, half = (front - back) / 2,
			u = ((i - 1) % columns) / (columns - 1), v = math.floor((i - 1) / columns) / (rows - 1),
		}
	end
	return points
end

function Cloth.new(mesh, groups)
	local ids = mesh:GetVertices()
	local front = grid(mesh, ids, groups.sail_front, 9, 7)
	local rear = grid(mesh, ids, groups.sail_rear, 9, 7)
	local flag = grid(mesh, ids, groups.flag, 7, 3)
	local length = 0
	for i = 2, 7 do
		local d = flag[i].centre - flag[i-1].centre
		length += Vector2.new(d.X, d.Z).Magnitude
	end
	for i, point in flag do
		local base = flag[1 + math.floor((i-1)/7)*7].centre
		-- The middle row ends early at the notch in the swallowtail.
		point.u = (point.centre.Z - base.Z) / (flag[7].centre.Z - flag[1].centre.Z)
		point.base = base
	end
	return {
		mesh = mesh, front = front, rear = rear, flag = flag, length = length,
		time = 0, wind = 0, bend = 0, velocity = 0, tip = 0, pitch = 0,
	}
end

local function place(mesh, point, centre, half)
	mesh:SetPosition(point.a, centre + half)
	mesh:SetPosition(point.b, centre - half)
end

local function sail(s, points, phase)
	local height = points[5].centre.Y - points[59].centre.Y
	local wind = 0.13 + 0.87 * s.wind
	for _, p in points do
		if p.v == 0 then continue end -- stitched to the yard
		local x, v = 2*p.u-1, p.v
		local loose = v * (0.45 + 0.55 * v)
		local wave = s.time + phase - 4.6*v + 2.8*x
		local ripple = math.sin(wave) + 0.35*math.sin(1.71*wave - 2*x)
		local belly = math.sin(math.pi*v) * (1 - 0.55*x*x)
		local across = loose * (0.14*s.bend + 0.022*wind*math.sin(wave*0.72))
		local lift = loose * (0.045*wind*ripple + 0.05*x*s.bend + 0.04*s.pitch)
		local billow = -0.065*belly*wind*math.sin(s.time*0.53 + phase)
			+ 0.052*v*wind*ripple + 0.055*v*x*s.bend
		place(s.mesh, p, p.centre + V(across, lift, billow)*height, p.half)
	end
end

local function flag(s)
	-- Integrate the direction of short lengths of cloth. A hard turn bends
	-- the flag around the mast without stretching it like a rubber sheet.
	local n = 18
	local path, angles = { [0] = Vector3.zero }, {}
	for i = 1, n do
		local u = (i-0.5)/n
		local turn = s.bend + (s.tip-s.bend)*u
		local wave = s.time*1.42 - 6.9*u
		-- A slow sweep makes the pennant visible in chase view. Steering
		-- takes over that sweep as the turn tightens.
		local sweep = (0.16 + 0.32*math.sin(s.time*0.46 - 1.7*u)) * (1-math.min(1, math.abs(turn)))
		local yaw = sweep + turn*(0.76 + 0.36*u)
			+ (0.14 + 0.39*s.wind)*(0.38 + u)*math.sin(wave)
			+ 0.10*math.sin(wave*1.63 + 0.6)
		local pitch = -0.21*(1-s.wind) + 0.19*s.pitch + 0.14*u*math.sin(wave+1) + 0.06*s.wind*math.sin(s.time*0.8-2*u)
		angles[i] = CFrame.Angles(0, yaw, 0) * CFrame.Angles(-pitch, 0, 0)
		path[i] = path[i-1] + angles[i].ZVector * (s.length/n)
	end
	for _, p in s.flag do
		if p.u <= 0 then continue end -- hoist stays fastened to the mast
		local t = math.clamp(p.u, 0, 1)*n
		local i = math.max(1, math.ceil(t))
		local along = path[i-1]:Lerp(path[i], t-i+1)
		local twist = 0.19*p.u*math.sin(s.time*1.35 - 5*p.u)
		local roll = CFrame.Angles(0, 0, twist)
		local edge = roll:VectorToWorldSpace(V(0, p.centre.Y-p.base.Y, 0))
		place(s.mesh, p, p.base + along + edge, angles[i]:VectorToWorldSpace(p.half))
	end
end

function Cloth.step(s, frame, dt, flying)
	if dt <= 0 then return end
	local old = s.previous
	s.previous = if flying then frame else nil
	local speed, turn, pitch = 0, 0, 0
	if old and dt < 0.3 and (frame.Position-old.Position).Magnitude < 60 then
		speed = (frame.Position-old.Position).Magnitude/dt
		local change = (frame.LookVector-old.LookVector)/dt
		-- Use heading, so banking into a turn cannot reverse the response.
		local right = old.LookVector:Cross(Vector3.yAxis)
		right = if right.Magnitude > 0.1 then right.Unit else old.RightVector
		turn = math.clamp(-change:Dot(right)*0.92, -1.12, 1.12)
		pitch = math.clamp(-change:Dot(old.UpVector)*0.65, -1, 1)
	else
		s.bend, s.tip, s.velocity = 0, 0, 0
	end
	dt = math.min(dt, 0.15)
	s.wind += (math.clamp(speed/105, 0, 1.25)-s.wind)*follow(dt, 0.22)
	s.pitch += (pitch-s.pitch)*follow(dt, 0.2)
	s.time += dt*(1.65 + 4.7*s.wind)
	-- Damped spring with short substeps keeps the same response on slow frames.
	local steps = math.ceil(dt*120)
	local h = dt/steps
	for _ = 1, steps do
		s.velocity += (98*(turn-s.bend) - 15*s.velocity)*h
		s.bend += s.velocity*h
		s.tip += (s.bend-s.tip)*follow(h, 0.15)
	end
	sail(s, s.front, 0)
	sail(s, s.rear, 1.35)
	flag(s)
end

return Cloth
