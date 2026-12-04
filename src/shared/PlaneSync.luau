-- Where a plane is now (dead reckoning; Alan 2026-12-04). Every screen and the server see planes at the same moment:
-- the present. A plane's last known pose, stamped with the server-clock time it was true, is flown on along its speed
-- and turn to now. Planes can't stop or dodge sideways, so the guess is off only by how much the pilot changed the
-- turn since the stamp (a stud or two at normal lag). Roblox's own copy of other planes is 0.18 s+ old (about 20
-- studs; docs/systems/weapons.md "Screen delay measured"), which made planes collide from 10-15 studs away.
local Sync = {}
Sync.MAX_AHEAD = 0.5 -- never fly a pose on further than this (seconds); an older pose is stale
Sync.SEND_SECONDS = 0.05 -- poses go out 20 times a second each way

-- cf flown on for dt seconds at velocity v (studs/s) turning at w (radians/s, world axes): the velocity turns too,
-- so a plane in a steady turn follows its arc.
function Sync.predict(cf: CFrame, v: Vector3, w: Vector3, dt: number): CFrame
	dt = math.clamp(dt, 0, Sync.MAX_AHEAD)
	local turn = w.Magnitude * dt
	local rotation = turn > 1e-6 and CFrame.fromAxisAngle(w.Unit, turn) * cf.Rotation or cf.Rotation
	return CFrame.new(cf.Position + v * dt + w:Cross(v) * (0.5 * dt * dt)) * rotation
end
-- The velocity v after turning at w for dt seconds.
function Sync.velocity(v: Vector3, w: Vector3, dt: number): Vector3
	dt = math.clamp(dt, 0, Sync.MAX_AHEAD)
	local turn = w.Magnitude * dt
	return turn > 1e-6 and CFrame.fromAxisAngle(w.Unit, turn):VectorToWorldSpace(v) or v
end

-- One message holds every flying plane: 42 bytes each (an unreliable event carries at most ~900 bytes).
-- Per plane: Life (u32), age in ms before `t` (u16), position (3 f32), look and up (3 i16 each, unit vectors),
-- velocity (3 i16, 1/50 stud/s), turn (3 i16, 1/1000 rad/s).
local HEAD, EACH = 8, 42
local function i16(b, at, x, scale) buffer.writei16(b, at, math.clamp(math.round(x * scale), -32767, 32767)) end
function Sync.encode(t: number, samples): buffer
	local b = buffer.create(HEAD + EACH * #samples)
	buffer.writef64(b, 0, t)
	for i, s in ipairs(samples) do
		local at = HEAD + EACH * (i - 1)
		local cf, v, w = s.cf, s.v, s.w
		buffer.writeu32(b, at, s.life)
		buffer.writeu16(b, at + 4, math.clamp(math.round((t - s.at) * 1000), 0, 65535))
		buffer.writef32(b, at + 6, cf.X);buffer.writef32(b, at + 10, cf.Y);buffer.writef32(b, at + 14, cf.Z)
		local look, up = cf.LookVector, cf.UpVector
		i16(b, at + 18, look.X, 32767);i16(b, at + 20, look.Y, 32767);i16(b, at + 22, look.Z, 32767)
		i16(b, at + 24, up.X, 32767);i16(b, at + 26, up.Y, 32767);i16(b, at + 28, up.Z, 32767)
		i16(b, at + 30, v.X, 50);i16(b, at + 32, v.Y, 50);i16(b, at + 34, v.Z, 50)
		i16(b, at + 36, w.X, 1000);i16(b, at + 38, w.Y, 1000);i16(b, at + 40, w.Z, 1000)
	end
	return b
end
function Sync.decode(b: buffer)
	local samples = {}
	if typeof(b) ~= "buffer" or buffer.len(b) < HEAD or (buffer.len(b) - HEAD) % EACH ~= 0 then return samples end
	local t = buffer.readf64(b, 0)
	local function v3(at, scale) return Vector3.new(buffer.readi16(b, at), buffer.readi16(b, at + 2), buffer.readi16(b, at + 4)) / scale end
	for i = 1, (buffer.len(b) - HEAD) // EACH do
		local at = HEAD + EACH * (i - 1)
		local position = Vector3.new(buffer.readf32(b, at + 6), buffer.readf32(b, at + 10), buffer.readf32(b, at + 14))
		local look, up = v3(at + 18, 32767).Unit, v3(at + 24, 32767)
		local right = look:Cross(up).Unit
		samples[i] = {
			life = buffer.readu32(b, at), at = t - buffer.readu16(b, at + 4) / 1000,
			cf = CFrame.fromMatrix(position, right, right:Cross(look)), v = v3(at + 30, 50), w = v3(at + 36, 1000),
		}
	end
	return samples
end
return Sync
