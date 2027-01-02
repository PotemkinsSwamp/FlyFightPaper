-- The main menu's picture (Alan 2027-01-02, docs/decisions/2027-01-02-launch-desk.md): your own plane, as it is equipped now, waiting
-- in the hangar of the desk the server keeps for you (`MenuDesk`), nose to the classroom. Play throws that plane: the view stays
-- until the real one stands in its place, then turns into the throw's or the desk's own (handOver). MenuBoard is the screen over it.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Rooms = require(Root.Shared.Rooms)
local Economy = require(Root.Shared.EconomyRules)
local Looks = require(Root.Shared.LooksRules)
local Upgrades = require(Root.Shared.PartUpgrades)
local SkinFit = require(Root.Shared.SkinFit)
local Aircraft = require(Root.Shared.Aircraft)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), Gameplay)
local PlaneLooks = require(script.Parent.PlaneLooks)
local Life = require(script.Parent.MenuLife)

local MenuDesk = {}
-- From the plane's own place: the eye, and what it looks at (studs: right, up, back). Left of the tail and over it, so the whole plane
-- shows with its nose to the town, the shop's stall on its left, the clipboard and the waving mechanic on its right.
local VIEW = { eye = Vector3.new(-14, 13, 23), at = Vector3.new(3.6, 4, -18), fov = 63 }
local LAST = "DeskSouth3" -- with no desk kept (every seat is somebody's): that hangar, or the next one with no plane in it

local player = Players.LocalPlayer
local profile, model, built, building
local showing, lent, turn = false, false, nil -- the board is up; the view stays though the board is gone; { from, at, seconds } of handOver
local hidden = false
local deskName -- the desk's name the view is at now

local function home()
	local name = player:GetAttribute("MenuDesk")
	local desk = name and Rooms.desk(name)
	if not desk then
		local taken = {}
		local planes = workspace:FindFirstChild("Planes")
		for _, plane in planes and planes:GetChildren() or {} do taken[plane:GetAttribute("Desk") or ""] = plane:GetAttribute("State") == "DESK" or nil end
		name = LAST
		for i = 1, 6 do if taken[name] and not taken["DeskSouth" .. i] then name = "DeskSouth" .. i end end
		desk = Rooms.desk(name)
	end
	if not desk then return nil end
	deskName = name
	local middle = CFrame.new(desk.Position + Vector3.new(0, desk.Size.Y / 2 + 2.8, 0)) * CFrame.Angles(0, name:find("North") and math.pi or 0, 0)
	return middle * CFrame.new(0, 0, Gameplay.service.hangar_back_studs)
end

-- What you fly: the server's own rule (RoundRuntime selectedLoadout, selectedLooks).
local function equipped()
	if not profile then return nil end
	local class, slot = player:GetAttribute("SelectedClass"), player:GetAttribute("SelectedPreset") or 1
	local build = profile.presets and profile.presets[slot]
	local loadout = class and Catalog:classLoadout(class, Economy.levelForXP(math.max(0, math.floor((profile.xp or 0) * 1000))) or 1) or build and build.loadout
	local skin = Looks.flown(profile.looks, class and "class:" .. class or "loadout" .. slot)
	if PlaneLooks.devSkin ~= nil then skin = PlaneLooks.devSkin end
	return loadout, skin ~= "" and skin or nil
end

local function unseen(on)
	hidden = on
	if model then model.Parent = on and script or workspace end
end
-- The plane on show: built out of sight, and the one before stays until the new one wears its skin.
local function build()
	local spot = home()
	local loadout, skin = equipped()
	if not spot or not loadout then return end
	if model then model:PivotTo(spot) end -- (another desk, the same plane)
	local key = HttpService:JSONEncode({ loadout, skin or "", Upgrades.plane(loadout, PlaneLooks.upgrades) })
	if key == built or key == building then return end
	building = key
	task.spawn(function()
		local plane = Instance.new("Model")
		plane.Name = "MenuPlane"
		plane:SetAttribute("Still", true)
		plane:SetAttribute("OwnerId", player.UserId) -- (its hangar is furnished as yours: HangarWalls)
		local root = Instance.new("Part")
		root.Name, root.Anchored, root.Transparency, root.Size = "Root", true, 1, Vector3.new(2, 1, 2)
		root.CanCollide, root.CanQuery, root.CanTouch, root.CFrame = false, false, false, CFrame.new(0, -500, 0)
		root.Parent, plane.PrimaryPart, plane.Parent = plane, root, workspace
		local ok, made = pcall(function()
			if not Aircraft.build(plane, loadout, Catalog, true) then return false end
			PlaneLooks.fold(plane, loadout)
			pcall(PlaneLooks.dressPreview, plane, skin)
			return true
		end)
		if building ~= key or not (ok and made) then
			plane:Destroy()
			if building == key then building = nil end
			if not ok then warn("MenuDesk: " .. tostring(made)) end
			return
		end
		plane:PivotTo(home() or spot)
		if model then model:Destroy() end
		model, built, building = plane, key, nil
		if skin then plane:SetAttribute("Skin", skin) end
		unseen(hidden)
	end)
end

-- Something worth looking at is on the screen: the room is here, and the plane (or there is no save to know it from).
function MenuDesk.ready() return home() ~= nil and model ~= nil end
-- The plane for HangarWalls while the menu shows: its hangar's furniture is yours, as at the desk, but nothing in it takes taps.
function MenuDesk.plane()
	if not model or hidden then return nil end
	model:SetAttribute("Desk", deskName)
	return model
end

-- up: the board shows; stay: it goes, but the view waits for the real plane (Play was pressed).
function MenuDesk.show(up) showing = up; if up then lent, turn = false, nil end end
function MenuDesk.stay() lent = true end
function MenuDesk.staying() return lent end
-- The real plane is here: the view turns into whatever its camera shows, over `seconds`.
function MenuDesk.handOver(seconds)
	if not lent then return end
	lent = false
	local camera = workspace.CurrentCamera
	turn = { from = camera.CFrame, fov = camera.FieldOfView, at = os.clock(), seconds = seconds }
end
function MenuDesk.update(saved) profile = saved; build() end

function MenuDesk.start()
	local was = false
	for _, name in { "MenuDesk", "SelectedClass", "SelectedPreset" } do player:GetAttributeChangedSignal(name):Connect(function() if showing then build() end end) end
	task.spawn(function() -- (a desk or a room that came late)
		while task.wait(0.5) do if showing and not model then build() end end
	end)
	-- After the chase camera (+1), the mouse lock (+2) and the throw (+3): theirs is this frame's view already.
	RunService:BindToRenderStep("MenuDesk", Enum.RenderPriority.Camera.Value + 4, function(dt)
		local on = showing and not Root:GetAttribute("Showroom") or lent and not Root:GetAttribute("WinnersMoment")
		if on ~= was then
			was = on
			Root:SetAttribute("MenuView", on or nil) -- the match's own screens wait (FlightHUD, QuickLaunch), and the room has its match light (RoomLook)
			unseen(not on)
			if not on then Life.stop() end
		end
		local camera = workspace.CurrentCamera
		if on then
			local spot = home()
			if not spot then return end
			camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, VIEW.fov
			camera.CFrame = CFrame.lookAt((spot * CFrame.new(VIEW.eye)).Position, (spot * CFrame.new(VIEW.at)).Position)
			Life.step(dt, model, spot)
		elseif turn then
			local t = (os.clock() - turn.at) / turn.seconds
			if t >= 1 then turn = nil; return end
			t = t * t * (3 - 2 * t)
			camera.CFrame, camera.FieldOfView = turn.from:Lerp(camera.CFrame, t), turn.fov + (camera.FieldOfView - turn.fov) * t
		end
	end)
end
MenuDesk.VIEW = VIEW -- (a check in Studio can try another)

return MenuDesk
