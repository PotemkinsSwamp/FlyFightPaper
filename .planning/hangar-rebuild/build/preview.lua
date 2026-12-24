-- The Customize view in Studio's editor, with sample data and real parts. Used through look.py; nothing here is saved (Archivable off).
local ORIGIN = CFrame.new(0, 3000, 0)
return function(o)
	o = o or {}
	local C = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
	local CoreGui, StarterGui = game:GetService("CoreGui"), game:GetService("StarterGui")
	for _, x in workspace:GetChildren() do if x.Name == "HangarShowroom" or x.Name == "LookPlanes" then x:Destroy() end end
	for _, g in { CoreGui, StarterGui } do local h = g:FindFirstChild("LookGui"); if h then h:Destroy() end end
	local cam = workspace.CurrentCamera
	if o.clean then
		for _, n in { "Look_HangarShowroom", "Look_HangarPartsBoard" } do local m = C:FindFirstChild(n); if m then m:Destroy() end end
		cam.FieldOfView = 70
		return "clean"
	end
	local host = Instance.new("Folder"); host.Name, host.Archivable, host.Parent = "LookGui", false, CoreGui
	local function fresh(name)
		local m = Instance.new("ModuleScript"); m.Name, m.Archivable, m.Source, m.Parent = "LookNow_" .. name, false, C["Look_" .. name].Source, C
		local ok, got = pcall(require, m); m:Destroy()
		if not ok then error(name .. ": " .. tostring(got), 0) end
		return got
	end
	local ok, why = pcall(function()
		local set = fresh("HangarShowroom").build(workspace, ORIGIN, host)
		set.folder.Archivable = false
		local view = fresh("HangarPartsBoard").build(set, ORIGIN, host)
		local Root = game.ReplicatedStorage.FlyFightPaper
		local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
		local Aircraft = require(Root.Shared.Aircraft)
		local PlaneLooks = require(C.PlaneLooks)
		local Opening = require(C.ChestOpening)
		local folder = Instance.new("Folder"); folder.Name, folder.Archivable, folder.Parent = "LookPlanes", false, workspace
		local function plane(at, widest, change, skin)
			local loadout = Catalog:starterLoadout()
			for k, v in change or {} do loadout[k] = v end
			local model = Instance.new("Model"); model.Name = "Plane"
			local root = Instance.new("Part"); root.Name, root.Anchored, root.Size, root.Transparency = "Root", true, Vector3.new(8, .4, 8), 1
			root.CanCollide, root.CanQuery, root.CFrame = false, false, ORIGIN * CFrame.new(0, -60, 0); root.Parent = model
			model.PrimaryPart = root; model.Parent = folder
			Aircraft.build(model, loadout, Catalog, true)
			if skin then pcall(PlaneLooks.dressPreview, model, skin) end
			local size = model:GetExtentsSize()
			model:ScaleTo(widest / math.max(size.X, size.Z))
			local middle = model:GetBoundingBox()
			model:PivotTo(at * CFrame.new(-root.CFrame:PointToObjectSpace(middle.Position)))
		end
		-- a part's own pieces, as a model of its own, in a hold's box
		local function piece(id, hold, turn)
			local pieces = Root.Assets.AircraftPieces
			local from = pieces:FindFirstChild(id) or pieces:FindFirstChild("launcher_" .. Aircraft.look(id)) or Root.Assets.EquipmentParts:FindFirstChild("launcher_" .. Aircraft.look(id)) or Root.Assets.EquipmentParts:FindFirstChild(id)
			if not from then return end
			local model = Instance.new("Model"); model.Name = id
			for _, p in from:IsA("BasePart") and { from } or from:GetChildren() do
				if p:IsA("BasePart") and p:GetAttribute("Region") ~= "sticker" then local c = p:Clone(); c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.Parent = true, false, false, false, model end
			end
			model.Parent = folder
			model.WorldPivot = CFrame.new((model:GetBoundingBox()).Position)
			-- GetExtentsSize follows WorldPivot. Measure in the hook's axes after
			-- turning, then keep that orientation when placing the centred piece.
			model:PivotTo(CFrame.new(ORIGIN.Position) * turn)
			model.WorldPivot = CFrame.new(ORIGIN.Position)
			local box, size = model:GetBoundingBox()
			model.WorldPivot = box
			model:ScaleTo(math.min(hold.size.X / size.X, hold.size.Y / size.Y, hold.size.Z / size.Z))
			model:PivotTo(hold.cframe * CFrame.Angles(0, math.pi, 0))
		end
		local SIDE, FLAT = CFrame.Angles(0, math.rad(107), 0) * CFrame.Angles(math.rad(4), 0, 0), CFrame.Angles(math.rad(39), 0, 0) * CFrame.Angles(0, math.rad(5), 0)
		local kind, phone = o.kind or "guns", o.phone == true
		local all = { { key = "weapons", label = "Guns" }, { key = "body", label = "Body" }, { key = "nose", label = "Nose" }, { key = "wings", label = "Wings" }, { key = "tail", label = "Tail" },
			{ key = "boost", label = "Boost" }, { key = "skin", label = "Skins" }, { key = "trail", label = "Trails" } }
		local rows = { { name = "Health", text = "120", filled = 2, cells = 5 }, { name = "Speed", text = "106", filled = 3, cells = 5 }, { name = "Climb", text = "117", filled = 2, cells = 5 },
			{ name = "Swerve", text = "117", filled = 3, cells = 5 }, { name = "Lift", text = "95s", filled = 4, cells = 5 }, { name = "Weight", text = "4/6", filled = 4, cells = 6 } }
		local data = { phone = phone, tabs = all, page = { n = 1, of = 1 }, actions = {}, clip = { title = "Loadout 1", pencil = true, rows = rows } }
		local hang, wear = {}, nil
		if kind == "guns" or kind == "buygun" then
			data.tab, data.page = "weapons", { n = 1, of = phone and 3 or 2 }
			local left, right = phone and "fire" or "left", phone and "two" or "right"
			data.cards = { { name = "Paper Pellet Gun", hit = 1, weight = 2, tick = true, mark = left }, { name = "Staple Burst Gun", hit = 2, weight = 2, trying = kind == "guns", mark = kind == "guns" and right or nil, tick = kind == "guns" },
				{ name = "Rubber Band Repeater", hit = 1, weight = 2, line = "2,100 Paper", trying = kind == "buygun" }, { name = "Spitball Straw", hit = 2, weight = 1, lock = "Level 6", grey = true },
				{ name = "Thumbtack Shooter", hit = 2, weight = 2, slip = { text = "Bigger spot", tone = "blue" } }, { name = "Point Popper", hit = 2, weight = 3, slip = { text = "Too heavy", tone = "red" } } }
			hang = { "pellet", "staple", "rubber", "spitball", "thumbtack", "popper" }
			data.about = { text = "Quick bursts of three staples, fast and far.", small = "It kicks your aim up: pull down." }
			rows[6] = { name = "Weight", text = "6/6", filled = 6, cells = 6, change = 2 }
			if kind == "buygun" then data.about = { text = "A long, long stream of rubber bands.", small = "Strong up close, poor far away." }; data.actions = { { text = "2,100 Paper", tone = "yellow" }, { robux = "99", tone = "green" } } end
		elseif kind == "wings" then
			data.tab = "wings"
			data.cards = { { name = "Classic Wings", tick = true }, { name = "Swept Wings", line = "700 Paper", trying = true }, { name = "Broad Wings", line = "1,200 Paper" }, { name = "Delta Wings", line = "2,500 Paper" },
				{ name = "Cardstock Wings", lock = "Level 16", grey = true }, { name = "Feather Folds", lock = "Level 24", grey = true } }
			hang = { "wings_0", "wings_1", "wings_2", "wings_3", "wings_4", "wings_5" }
			data.actions = { { text = "700 Paper", tone = "yellow" }, { robux = "49", tone = "green" } }
			rows[1].text, rows[1].change, rows[2].text, rows[2].change, rows[4].text, rows[4].change = "126", 6, "116", 10, "109", -8
			wear = { wings = "wings_1" }
			if phone then data.clip.rows = { rows[1], rows[2], rows[4] } end
		elseif kind == "boost" then
			data.tab = "boost"
			data.cards = { { name = "Balloon Booster", line = "+35% speed, 4 seconds", tick = true }, { name = "Propeller Booster", line = "+30% speed, 7 seconds", lock = "Level 14", grey = true, trying = true }, { name = "Twin Bottle Rockets", line = "+50% speed, 5 seconds", lock = "Level 26", grey = true } }
			hang = { "boost_band", "boost_spool", "boost_twin" }
			data.about = { text = "A longer boost: 7 seconds of extra speed.", small = "Level 14, or skip it: 199 part + 60 skip." }
			data.actions = { { text = "Level 14", tone = "grey", lock = true }, { robux = "259", tone = "green" } }
		elseif kind == "skins" or kind == "presets" then
			data.tab, data.page = "skin", { n = 1, of = 8 }
			if kind == "presets" then data.tabs, data.clip = { all[7], all[8] }, { title = "Marksman" } end
			data.cards = { { name = "Hazard Stripes", slip = { text = "Common", tone = "common" }, tick = true }, { name = "Tiger Stripes", slip = { text = "Common", tone = "common" }, lock = "" }, { name = "Lava", slip = { text = "Rare", tone = "rare" }, trying = true, lock = "" },
				{ name = "Galaxy", slip = { text = "Rare", tone = "rare" }, lock = "" }, { name = "Shark Jet", slip = { text = "Legendary", tone = "legendary" }, lock = "" }, { name = "Origami Crane", slip = { text = "Mythical", tone = "mythical" }, lock = "" } }
			data.clip.rows, data.clip.look = nil, { tier = "Rare", tone = "rare", name = "Lava", line = "Looks only. Your stats stay the same." }
			data.about, data.actions = { text = "In chests, or pick it now with Robux." }, { { text = "Find in chests", tone = "yellow" }, { robux = "135", tone = "green" } }
			hang = { "skin:hazard_stripes", "skin:tiger_stripes", "skin:lava", "skin:galaxy", "skin:shark_jet", "skin:origami_crane" }
			wear = { skin = "lava" }
		elseif kind == "secret" then
			data.tab, data.page = "skin", { n = 8, of = 8 }
			data.cards = { { name = "Dragon", slip = { text = "Mythical", tone = "mythical" }, lock = "" }, { name = "???", slip = { text = "Secret", tone = "secret" }, line = "4 of 8 goals done", trying = true, lock = "" } }
			hang = { "skin:dragon" }
			data.about = { text = "A Secret skin. Not sold, not in any chest.", small = "Comes in your beta time capsule." }
			data.clip.rows, data.clip.goals = nil, { title = "4 of 8 done", rows = {} }
			for i, text in { "Win 5 matches", "Fold 100 planes", "Fly every booster", "Finish 10 missions", "Play 5 days", "Reach level 10", "Open 5 chests", "Win a team match" } do data.clip.goals.rows[i] = { text = text, done = i < 5 } end
		elseif kind == "trails" then
			data.tab, data.page = "trail", { n = 1, of = 6 }
			data.cards = {}
			local trails = require(Root.Shared.LooksRules).config().trails
			for i = 1, phone and 4 or 6 do
				local image, size, offset = Opening.print(trails[i].id)
				data.cards[i] = { name = trails[i].name, slip = { text = "Common", tone = "common" }, print = image and { image = image, size = size, offset = offset }, lock = i > 1 and "" or nil, tick = i == 1, trying = i == 2 }
			end
			data.clip.rows, data.clip.look = nil, { tier = "Common", tone = "common", name = data.cards[2].name, line = "Looks only. Your stats stay the same." }
			data.about, data.actions = { text = "In chests, or pick it now with Robux." }, { { text = "Find in chests", tone = "yellow" }, { robux = "75", tone = "green" } }
		end
		local per = view.perPage(phone)
		for i = #data.cards, per + 1, -1 do data.cards[i] = nil end
		if o.front then
			set.layout(5); set.names({ "Loadout 1", "Loadout 2", "Loadout 3", "Loadout 4", "Loadout 5" }, {}); set.pick(1); set.tab("loadouts", {}); set.sign("Customize"); set.stats("Loadout 1", rows, nil, true)
			view.open(true); view.show(data); view.open(false)
			local slots = set.layout(5)
			for i = 1, 5 do plane(slots[i], set.slotSize) end
			plane(set.hover * CFrame.Angles(0, math.rad(35), 0), set.heroSize)
		else
			view.open(true); view.show(data)
			for i, id in hang do
				if i > per then break end
				local hold = view.holds[i]
				if not hold then continue end
				local skin = string.match(id, "^skin:(.+)")
				if skin then plane(hold.cframe * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(80), 0, 0), math.min(hold.size.X, hold.size.Y), nil, skin)
				else piece(id, hold, if string.match(id, "^wings") or string.match(id, "^body") then FLAT else SIDE) end
			end
			local hover, big = view.hover, view.heroSize
			if view.hoverFor then hover, big = view.hoverFor(o.aspect or 16 / 9, phone) end
			plane(hover * CFrame.Angles(0, math.rad(o.turn or 35), 0) * CFrame.Angles(math.rad(o.tip or 0), 0, math.rad(o.roll or 0)), big, wear and not wear.skin and wear or nil, wear and wear.skin)
		end
		if view.step then view.step(o.t or 1) end
		o.at, o.fov = (o.front and set or view).cameraFor(o.aspect or 16 / 9, phone)
		o.parts = 0
		for _, d in set.folder:GetDescendants() do if d:IsA("BasePart") then o.parts += 1 end end
	end)
	if not ok then return "failed: " .. tostring(why) end
	cam.FieldOfView = o.fov
	local eye, look = o.at.Position, o.at.Position + o.at.LookVector * 40
	return ("ok cam %.3f %.3f %.3f look %.3f %.3f %.3f fov %.1f parts %d"):format(eye.X, eye.Y, eye.Z, look.X, look.Y, look.Z, o.fov, o.parts)
end
