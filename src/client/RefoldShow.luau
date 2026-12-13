-- The plane on your desk shows a refold (Alan 2026-12-11, backlog B12: after a Hangar change mid-match LAUNCH did
-- nothing for 3 s and only a line of words said why). While the desk refolds (the plane's ServiceBusy with Service
-- "refold", server DeskService): the plane presses down flat into a sheet of paper, the sheet lies there, and once
-- the refold is over the plane as it now is springs up out of the sheet. On this screen only, on a copy
-- (LaunchThrow.planeCopy); the real plane hides meanwhile, as in the launch throw.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Throw = require(script.Parent.LaunchThrow)

local Refold = {}
local FLATTEN, RISE, FLAT = 1, 0.45, 0.04 -- seconds down, seconds up, the pressed plane's share of its height
local SETTLE = 0.15 -- seconds after the refold before the new plane is copied: its parts arrive a frame or two late
local PAPER = Color3.fromRGB(246, 243, 234)

-- A copy of the plane that can be pressed flat: press(k) draws it k times as tall, standing on its lowest point.
-- low, high: its box in the plane's own frame.
local function pressable(plane)
	local copy = Throw.planeCopy(plane)
	if not copy then return nil end
	local root = copy.PrimaryPart
	local pieces, low, high = {}, Vector3.one * math.huge, -Vector3.one * math.huge
	for _, piece in copy:GetChildren() do
		if piece == root then continue end
		local at, size = root.CFrame:ToObjectSpace(piece.CFrame), piece.Size
		local x, y, z = at.XVector, at.YVector, at.ZVector
		local reach = Vector3.new(math.abs(x.X) * size.X + math.abs(y.X) * size.Y + math.abs(z.X) * size.Z,
			math.abs(x.Y) * size.X + math.abs(y.Y) * size.Y + math.abs(z.Y) * size.Z,
			math.abs(x.Z) * size.X + math.abs(y.Z) * size.Y + math.abs(z.Z) * size.Z) / 2
		low, high = low:Min(at.Position - reach), high:Max(at.Position + reach)
		table.insert(pieces, { part = piece, at = at, size = size, up = Vector3.new(x.Y, y.Y, z.Y) }) -- up: how far each side points up
	end
	copy.Parent = workspace
	local function press(k)
		-- A side that points up shrinks to k, a side that lies flat keeps its length, one in between by its slope.
		local function side(up) return math.sqrt(1 - up * up * (1 - k * k)) end
		for _, p in pieces do
			local pos = p.at.Position
			p.part.Size = p.size * Vector3.new(side(p.up.X), side(p.up.Y), side(p.up.Z))
			p.part.CFrame = root.CFrame * (p.at.Rotation + Vector3.new(pos.X, low.Y + (pos.Y - low.Y) * k, pos.Z))
		end
	end
	return { model = copy, press = press, root = root, low = low, high = high }
end

-- getPlane() returns your plane model; play = Audio.play.
function Refold.start(getPlane, play)
	local show -- the refold on screen: { plane, copy, sheet, full (the sheet's size), stage = "down" | "flat" | "settle" | "up", at }
	local function drop()
		if show.copy then show.copy.model:Destroy() end
		show.sheet:Destroy()
		-- (a launch throw that began meanwhile has the plane hidden for itself, and shows it again when it ends)
		if show.plane.Parent and not Root:GetAttribute("Cutscene") then
			Throw.show(show.plane, false)
			show.plane:SetAttribute("InHand", nil)
		end
		show = nil
	end
	local function paper(grow) -- the sheet at `grow` of its size (0: gone)
		show.sheet.Size = Vector3.new(show.full.X * grow, 0.05, show.full.Z * grow)
		show.sheet.Transparency = grow > 0 and 0 or 1
	end
	RunService.RenderStepped:Connect(function()
		local plane, now = getPlane(), os.clock()
		local atDesk = plane and plane.Parent and plane:GetAttribute("State") == "DESK"
		if show and (show.plane ~= plane or not atDesk) then drop() end
		if not atDesk then return end
		local busy = plane:GetAttribute("ServiceBusy") and plane:GetAttribute("Service") == "refold"
		if not show then
			local copy = busy and pressable(plane)
			if not copy then return end
			local sheet = Instance.new("Part")
			sheet.Name, sheet.Anchored, sheet.CanCollide, sheet.CanQuery, sheet.CanTouch = "RefoldSheet", true, false, false, false
			sheet.Material, sheet.Color, sheet.CastShadow = Enum.Material.SmoothPlastic, PAPER, false
			local mid = (copy.low + copy.high) / 2
			sheet.CFrame = copy.root.CFrame * CFrame.new(mid.X, copy.low.Y + 0.03, mid.Z)
			sheet.Parent = workspace
			show = { plane = plane, copy = copy, sheet = sheet, full = (copy.high - copy.low) * 0.9, stage = "down", at = now }
			paper(0)
			plane:SetAttribute("InHand", true) -- its guns' moving pieces hide with it (WeaponMotion), as in the launch throw
			play("pageOpen")
		end
		Throw.show(plane, true) -- (every frame: the parts a refold puts on arrive unhidden)
		local t = now - show.at
		if show.stage == "down" then
			local k = math.min(t / FLATTEN, 1)
			show.copy.press(1 + (FLAT - 1) * TweenService:GetValue(k, Enum.EasingStyle.Quad, Enum.EasingDirection.In))
			paper(math.clamp((k - 0.6) / 0.4, 0, 1))
			if k >= 1 then
				show.copy.model:Destroy()
				show.copy, show.stage = nil, "flat"
			end
		elseif show.stage == "flat" then
			if not busy then show.stage, show.at = "settle", now end -- done or refused: the plane as it is now comes back up
		elseif show.stage == "settle" then
			if t >= SETTLE then
				local copy = pressable(plane)
				if not copy then drop(); return end
				copy.press(FLAT)
				show.copy, show.stage, show.at = copy, "up", now
				play("pageOpen")
			end
		else
			local k = math.min(t / RISE, 1)
			show.copy.press(FLAT + (1 - FLAT) * TweenService:GetValue(k, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
			paper(1 - math.clamp(k / 0.5, 0, 1))
			if k >= 1 then drop() end
		end
	end)
end

return Refold
