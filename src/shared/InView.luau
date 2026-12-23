-- Can the player see this? The engine does the work we give it even for what is behind the camera, so a script that moves
-- things every frame asks here first and lets the unseen ones rest (docs/research/WHERE-A-FRAME-GOES-2026-12-21.md).
local InView = {}

InView.reach = math.huge -- studs: whatever is further off rests as well (light mode, src/client/LightMode.luau)

local eye, up, across, high, wide = CFrame.identity, 1, 1, 1, 1

-- Once at the start of a pass: take the camera as it is now. (`view`, `fov`, `size`: the unit test's own.)
function InView.look(view: CFrame?, fov: number?, size: Vector2?)
	local camera = workspace.CurrentCamera
	eye = view or camera.CFrame
	local screen = size or camera.ViewportSize
	up = math.tan(math.rad(fov or camera.FieldOfView) / 2)
	across = up * screen.X / math.max(screen.Y, 1)
	high, wide = math.sqrt(1 + up * up), math.sqrt(1 + across * across)
end

-- Is any of the ball of `radius` studs round `point` inside the picture? (Walls are not looked at.)
function InView.sees(point: Vector3, radius: number): boolean
	local p = eye:PointToObjectSpace(point)
	local ahead = -p.Z
	return ahead > -radius and ahead < InView.reach + radius and math.abs(p.X) < across * ahead + radius * wide and math.abs(p.Y) < up * ahead + radius * high
end

return InView
