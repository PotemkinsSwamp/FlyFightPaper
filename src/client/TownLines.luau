-- Soft pencil edges on the rebuilt town (Alan 2026-11-30, the look pass): a thin line round every big block of a
-- rebuilt building, in a darker shade of the piece's own colour; light pieces (yellow, cream, kraft) get a lighter,
-- more see-through line. Drawn on this client only, so nothing extra downloads; off on Low graphics. Only buildings
-- near the camera show them: Roblox stops drawing far parts when the frame rate drops, but never these lines, so far
-- ones were left as wire ghosts (Alan, first Play).
local Root = game.ReplicatedStorage.FlyFightPaper

local RANGE = 450 -- studs from the camera to a building's middle; past this it shows no lines
local TownLines = {}

-- the line for one piece, parented to `parent` (the piece itself in game; a local folder for Studio previews, shown)
function TownLines.draw(p, parent)
	if not parent and p:FindFirstChild("TownLine") then return end
	if not (p.ClassName == "Part" and p.Shape == Enum.PartType.Block and p:GetAttribute("Rebuilt") and p.Transparency < 0.5) then return end
	if p.Name:find("Pane") or p.Name:find("Glass") or p.Name:find("Glint") then return end
	if p:FindFirstChildWhichIsA("DataModelMesh") then return end -- (drawn as another shape: the abacus beads stood in boxes)
	local d = { p.Size.X, p.Size.Y, p.Size.Z }
	table.sort(d)
	if d[1] < 1 or d[2] < 4 then return end -- big masses only: lines on trims and frames read as stitching
	local c = p.Color
	local h, s, v = c:ToHSV()
	local thick = math.clamp(d[1] * 0.08, 0.05, 0.12)
	local box = Instance.new("SelectionBox")
	box.Name = "TownLine"
	box.Adornee = p
	box.SurfaceTransparency = 1
	if 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B > 0.45 then
		box.Color3, box.Transparency, box.LineThickness = Color3.fromHSV(h, math.min(1, s * 1.05), v * 0.75), 0.7, thick * 0.75
	else
		box.Color3, box.Transparency, box.LineThickness = Color3.fromHSV(h, math.min(1, s * 1.05 + 0.1), v * 0.5), 0.55, thick
	end
	box.Visible = parent ~= nil -- in game the range check in start() turns it on
	box.Parent = parent or p
	return box
end

function TownLines.start()
	local toys = workspace:WaitForChild("Arena"):WaitForChild("CityToys")
	local buildings = {} -- building name -> { boxes, sum of piece positions, count, shown }
	-- Not built while graphics are Low (about 3,000 boxes nobody would see): the pieces wait here until they aren't.
	local waiting = toys:GetChildren()
	local function add(p)
		if waiting then table.insert(waiting, p) return end
		local box = TownLines.draw(p)
		if not box then return end
		local b = p:GetAttribute("Rebuilt")
		local g = buildings[b] or { boxes = {}, sum = Vector3.zero, n = 0, shown = false }
		buildings[b] = g
		table.insert(g.boxes, box)
		g.sum += p.Position
		g.n += 1
		box.Visible = g.shown
	end
	toys.ChildAdded:Connect(add) -- pieces streaming in
	local began = os.clock()
	local function build()
		local list = waiting
		waiting = nil
		for i, p in ipairs(list) do
			if p.Parent then add(p) end
			if i % 500 == 0 then task.wait() end -- spread the ~3,000 lines over a few frames
		end
	end
	-- A building a scene has faded out (WinnersCutscene; always the whole building) takes its lines with it: they stayed
	-- as wire ghosts in the dark (2026-12-17).
	local function faded(g)
		for _, box in ipairs(g.boxes) do
			if box.Parent then return box.Parent.LocalTransparencyModifier > 0.5 end
		end
		return false
	end
	-- twice a second: lines on for buildings within RANGE (and not on Low graphics), off for the rest
	while true do
		local quality = Root:GetAttribute("Quality")
		local on = quality ~= "Low"
		-- (Quality is unset until the save arrives: wait for it, or 20 s, so a Low player's join doesn't build them)
		if waiting and on and (quality or os.clock() - began > 20) then build() end
		local cam = workspace.CurrentCamera.CFrame.Position
		for _, g in pairs(buildings) do
			local show = on and (g.sum / g.n - cam).Magnitude < RANGE and not faded(g)
			if show ~= g.shown then
				g.shown = show
				for _, box in ipairs(g.boxes) do
					if box.Parent then box.Visible = show end
				end
			end
		end
		task.wait(0.5)
	end
end

return TownLines
