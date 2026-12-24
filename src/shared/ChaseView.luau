-- What the chase camera shows from behind a plane. The player's camera flies by these numbers (client ChaseCamera) and a
-- bot sees by them (BotService:sees; Alan 2026-12-22: "the bots should have the same exact view as the players").
local View = {
	distance = 24, height = 6, ahead = 60, -- studs behind and above the plane; it is tipped down to look `ahead` past it
	calm = 1.35, -- how much further back and up everybody sits (Alan 2026-12-24); the Legacy camera sits at 1 and widens with speed
	lift = 2, -- it looks at a point this far above the plane
	follow = 9, -- how quickly it catches up with a moving plane, so at speed it hangs further back
	turn = 30, -- how quickly it turns with the mouse
	tuck = 0.5, -- the share of its sideways trailing that is left out with the mouse
	fov = 72, extraFov = 12, -- up and down; the Legacy camera's gets wider when faster than cruise
	screen = Vector2.new(16, 9), -- the screen a bot looks through
}

function View.lens(speed: number, cruise: number): number
	return View.fov + View.extraFov * math.clamp(speed / math.max(1, cruise) - 1, 0, 0.4) / 0.4
end

-- `offset` from the plane, pulled in when a wall or building (`params`) sits between.
function View.place(focus: Vector3, offset: Vector3, params: RaycastParams): Vector3
	local hit = offset.Magnitude > 0.1 and workspace:Spherecast(focus, 1.5, offset, params)
	return hit and focus + offset.Unit * math.max(2, hit.Distance - 0.5) or focus + offset
end

function View.tilt(back: number): CFrame
	return CFrame.Angles(-math.atan(View.height / (View.ahead + back)), 0, 0)
end

-- The camera behind a plane in steady flight that is being steered toward `look` (the sky up, as bots fly).
function View.behind(position: Vector3, look: Vector3, velocity: Vector3, params: RaycastParams): CFrame
	local up = CFrame.lookAlong(Vector3.zero, look).UpVector
	local trail = velocity / View.follow
	local along, back = look:Dot(trail), View.distance * View.calm
	local offset = up * View.height * View.calm - look * (back + along) - (trail - look * along) * (1 - View.tuck)
	return CFrame.lookAlong(View.place(position + up * View.lift, offset, params), look) * View.tilt(math.max(back, back + along))
end

return View
