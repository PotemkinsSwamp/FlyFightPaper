-- The Propeller Booster shows its own boost tank (Alan 2026-12-06): the propeller spins while its plane boosts, winds down
-- to its resting pose and twirls backward on a top-up; the rubber band is tight, medium or slack by how full the tank is
-- (numbers: Shared.BoosterSpin). Like WeaponMotion, the welded original stays put (it is what shots and crashes meet) and
-- is hidden on this client while a local copy is drawn moved; under a shape skin the copy follows the skin's moved booster.
-- A plane whose propeller is at rest with a tight band has no copies showing and moves nothing.
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Spin = require(Root.Shared.BoosterSpin)
local Deaths = require(script.Parent.PlaneDeaths)

local SHOWN = { FLYING = true, TAKEOFF = true, LANDING = true }
local Motion = {}
local planes = {} -- model -> { appearance, state, propeller = piece, band = piece }; piece: { original, id, copies = {} }
local folder

local function drop(entry)
	for _, piece in { entry.propeller, entry.band } do
		for _, copy in piece.copies do copy:Destroy() end
	end
end

local function track(model)
	local appearance = model:FindFirstChild("Appearance")
	local entry = planes[model]
	if entry and entry.appearance == appearance then return entry end
	if entry then drop(entry) end
	entry = { appearance = appearance, state = Spin.new() }
	planes[model] = entry
	local library = Root.Assets:FindFirstChild("AircraftPieces")
	for _, part in appearance and library and appearance:GetChildren() or {} do
		local id = string.match(part.Name, "^Booster%-(boost_%a+)%-")
		local booster = id and library:FindFirstChild(id)
		local template = booster and booster:FindFirstChild(string.sub(part.Name, 9))
		local role = template and template:GetAttribute("Role")
		if role == "spin" then entry.propeller = { original = part, copies = {} }
		elseif role == "band" then entry.band = { original = part, template = template, spare = booster:FindFirstChild(id .. "-spare"), id = id, copies = {} } end
	end
	if not (entry.propeller and entry.band) then entry.propeller, entry.band = nil, nil end
	return entry
end

-- Show `piece` moved by `relative` from where its still part sits (nil: the still part itself shows). `make` builds the
-- local copy named `key` from the still part. The still part: the skin's moved copy under a shape skin, else the original.
local function draw(entry, piece, key, relative, make, hidden, parts, frames)
	local still = entry.appearance:FindFirstChild("Skin" .. piece.original.Name) or piece.original
	for name, copy in piece.copies do
		if name ~= key or not relative then copy.LocalTransparencyModifier = 1 end
	end
	if not relative then
		-- Put back what this module hid, once the plane itself shows again (not mid-death or in the launch hand).
		if piece.hid and not hidden then piece.hid = false; still.LocalTransparencyModifier = 0 end
		return
	end
	-- A copy wears what its still part wore when it was made: a skin put on or taken off since means a new copy.
	local look = still:GetAttribute("Skin")
	local copy = piece.copies[key]
	if not copy or piece.of ~= still or piece.look ~= look then
		for _, old in piece.copies do old:Destroy() end
		table.clear(piece.copies)
		copy = make(still)
		for _, child in copy:GetChildren() do if not child:IsA("SurfaceAppearance") then child:Destroy() end end
		copy.Anchored, copy.CanCollide, copy.CanQuery, copy.CanTouch, copy.Parent = true, false, false, false, folder
		piece.copies[key], piece.of, piece.look = copy, still, look
	end
	piece.hid = true
	still.LocalTransparencyModifier, copy.LocalTransparencyModifier = 1, 0
	table.insert(parts, copy)
	table.insert(frames, still.CFrame * relative)
end

function Motion.start()
	folder = Instance.new("Folder")
	folder.Name = "BoosterMotion"
	folder.Parent = workspace
	local parts, frames = {}, {}
	RunService.RenderStepped:Connect(function(dt)
		table.clear(parts); table.clear(frames)
		for _, model in workspace.Planes:GetChildren() do
			local entry = track(model)
			if not entry.propeller then continue end
			local hidden = Deaths.dying(model) or model:GetAttribute("InHand")
			local shown = SHOWN[model:GetAttribute("State")] and not hidden
			local boost, max = model:GetAttribute("Boost") or 0, model:GetAttribute("BoostMax") or 0
			local angle = Spin.step(entry.state, dt, shown and model:GetAttribute("Boosting") == true, boost)
			-- The propeller turns about its own middle, along the plane.
			draw(entry, entry.propeller, "spin", shown and angle ~= 0 and CFrame.Angles(0, 0, angle) or nil,
				function(still) return still:Clone() end, hidden, parts, frames)
			-- The medium or slack band stands in for the tight one, as far from it as their models sit apart.
			local band, level = entry.band, shown and Spin.band(boost, max) or "tight"
			local spare = level ~= "tight" and band.spare and band.spare:FindFirstChild(band.id .. "-band-" .. level)
			local factor = band.original.Size.X / band.template.Size.X
			local offset = spare and band.template.CFrame:ToObjectSpace(spare.CFrame)
			draw(entry, band, level, offset and offset.Rotation + offset.Position * factor or nil, function()
				local copy = spare:Clone()
				copy.Size *= factor
				return copy
			end, hidden, parts, frames)
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
	workspace.Planes.ChildRemoved:Connect(function(model)
		local entry = planes[model]
		if entry and entry.propeller then drop(entry) end
		planes[model] = nil
	end)
end

return Motion
