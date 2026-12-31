-- What a player sees of the others in a duel (docs/systems/duels.md; pictures .planning/beta-05/13, 16e and 16f): two gold rings round everybody
-- when the planes glow (their outlines through the walls: FlightHUD), and, two a side, your partner from behind once you are down.
-- Nothing to press there. The Root attribute DuelWatch (this client only) is on while you watch: the flying screen steps aside.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local View = require(Root.Shared.ChaseView)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local Screens = require(script.Parent.DuelScreens)
local dress = require(script.Parent.TornPaper).dress
local DuelSight = {}
local GOLD = Color3.fromRGB(255, 214, 60)
local OWN, SWING = 1.4, 0.7 -- seconds your own plane's end stays in view, and the camera's way over to your partner
local V = Vector2.new

local planes = workspace:WaitForChild("Planes")
-- Your partner's plane while the round is on and it still flies, or nil.
function DuelSight.partner()
	local view, me = Screens.view, tostring(Players.LocalPlayer.UserId)
	if not view or view.size < 2 or view.phase ~= "FIGHT" and view.phase ~= "SHOWN" then return nil end
	for _, plane in view.planes do
		if plane.side == view.side and plane.id ~= me then
			local model = planes:FindFirstChild(plane.id)
			return model and model:FindFirstChild("Root") and model:GetAttribute("State") == "FLYING" and model or nil, plane
		end
	end
	return nil
end

-- "Watching Leo" and the partner's health, low in the middle.
local function panel(gui)
	local card = Instance.new("Frame")
	card.Name, card.BackgroundTransparency, card.AnchorPoint = "Watching", 1, V(0.5, 1)
	card.Position, card.Size, card.Visible, card.Parent = UDim2.new(0.5, 0, 1, -18), UDim2.fromOffset(860, 176), false, gui
	dress(card, "paleBlue", 0)
	local scale = Instance.new("UIScale")
	scale.Parent = card
	local function fit() scale.Scale = ScreenFit.scale(0.34) * (ScreenFit.kind() == "pc" and 0.72 or 1) end
	ScreenFit.watch(fit);fit()
	PaperUI.image(card, "GooglyEye", Assets.hud.googlyEye, 46, 18, 140, 140).ZIndex = 3 -- (Alan: arts and crafts, so a plastic googly eye)
	local name = PaperUI.loud(PaperUI.words(card, "Name", "", 210, 14, 600, 78, 62))
	name.TextXAlignment, name.ZIndex = Enum.TextXAlignment.Center, 3
	PaperUI.fitWords(name, 600)
	local cells = {}
	for k = 1, 10 do
		local x = 216 + (k - 1) * 59
		PaperUI.image(card, "Cell" .. k, Assets.hangar.bar.empty, x, 98, 52, 52).ZIndex = 3
		local clip = Instance.new("Frame")
		clip.Name, clip.BackgroundTransparency, clip.ClipsDescendants, clip.ZIndex = "Fill", 1, true, 3
		clip.Position, clip.Size, clip.Parent = UDim2.fromOffset(x, 98), UDim2.fromOffset(52, 52), card
		PaperUI.image(clip, "Crayon", Assets.hangar.bar.red, 0, 0, 52, 52).ZIndex = 4
		cells[k] = clip
	end
	return card, name, cells
end

-- A plane from close behind with the "Watching ..." paper: your partner here, any pilot in Last Plane Flying (WatchPilot).
function DuelSight.watcher(gui)
	local card, name, cells = panel(gui)
	local params = RaycastParams.new()
	params.FilterType, params.RespectCanCollide = Enum.RaycastFilterType.Include, true
	params.FilterDescendantsInstances = require(Root.Shared.Rooms).solid()
	local watching, from, last, since, look
	local eye = { card = card }
	-- This frame behind `model` (it has a Root), with `text` on the paper. A new plane: the camera swings over to it.
	function eye.follow(camera, model, text, dt)
		if watching ~= model then watching, from, since = model, camera.CFrame, os.clock() end
		local body = model.Root
		local ahead = body.CFrame.LookVector
		look = look and look:Lerp(ahead, 1 - math.exp(-5 * dt)) or ahead
		look = look.Magnitude > 0.05 and look.Unit or ahead
		last = View.behind(body.Position, look, body.AssemblyLinearVelocity, params)
		local way = math.clamp((os.clock() - since) / SWING, 0, 1)
		if way < 1 then last = from:Lerp(last, way * way * (3 - 2 * way)) end
		camera.CFrame = last
		camera.FieldOfView = View.fov
		if name.Text ~= text then name.Text = text end
		local share = math.clamp((model:GetAttribute("Health") or 0) / math.max(1, model:GetAttribute("OriginalHealth") or model:GetAttribute("MaxHealth") or 1), 0, 1) * 10
		for k, clip in cells do clip.Size = UDim2.fromOffset(52 * math.clamp(share - k + 1, 0, 1), 52) end
	end
	-- Nobody to follow: the view stays where it was.
	function eye.hold(camera) if last then camera.CFrame = last end end
	function eye.reset() watching, from, last, since, look, card.Visible = nil, nil, nil, nil, nil, false end
	return eye
end

function DuelSight.start(getPlane)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "DuelSight", true, false, 3
	gui.ScreenInsets, gui.ZIndexBehavior, gui.Parent = Enum.ScreenInsets.None, Enum.ZIndexBehavior.Sibling, Players.LocalPlayer:WaitForChild("PlayerGui")
	local eye = DuelSight.watcher(gui)
	local rings = {}

	local function glow(camera, me)
		local view, n = Screens.view, 0
		if view and view.pulse and view.phase == "FIGHT" and me then
			for _, plane in view.planes do
				local model = plane.side ~= view.side and planes:FindFirstChild(plane.id)
				local body = model and model:GetAttribute("State") == "FLYING" and model:FindFirstChild("Root")
				local at, ahead
				if body then at, ahead = camera:WorldToViewportPoint(body.Position) end
				if not ahead then continue end
				for k = 1, 2 do
					n += 1
					local ring = rings[n]
					if not ring then
						ring = Instance.new("ImageLabel")
						ring.Name, ring.BackgroundTransparency, ring.AnchorPoint, ring.Image, ring.ImageColor3, ring.Parent = "Glow", 1, V(0.5, 0.5), Assets.hud.ring, GOLD, gui
						rings[n] = ring
					end
					local size = camera.ViewportSize.Y * (0.07 + 0.06 * k + 0.012 * math.sin(os.clock() * 9 + k))
					ring.Visible, ring.Position, ring.Size, ring.ImageTransparency = true, UDim2.fromOffset(at.X, at.Y), UDim2.fromOffset(size, size), 0.1 + 0.25 * (k - 1)
				end
			end
		end
		for k = n + 1, #rings do rings[k].Visible = false end
	end

	local downAt, watching
	local function stop()
		if watching then Root:SetAttribute("DuelWatch", nil) end
		downAt, watching = nil, nil
		eye.reset()
	end
	RunService:BindToRenderStep("DuelSight", Enum.RenderPriority.Camera.Value + 2, function(dt)
		local view, mine = Screens.view, getPlane()
		if not view then if downAt or #rings > 0 and rings[1].Visible then stop();glow(workspace.CurrentCamera) end return end
		local camera = workspace.CurrentCamera
		if not (view.phase == "FIGHT" or view.phase == "SHOWN") or view.size < 2 or not mine or mine:GetAttribute("State") ~= "DESTROYED" then
			if downAt then stop() end
			glow(camera, mine)
			return
		end
		glow(camera)
		downAt = downAt or os.clock()
		if os.clock() - downAt < OWN then return end
		local model, plane = DuelSight.partner()
		if model then
			if not watching then watching = true;Root:SetAttribute("DuelWatch", true) end
			eye.follow(camera, model, "Watching " .. (plane.bot and "your partner" or plane.name), dt)
		else
			eye.hold(camera) -- (down too: the view stays where it happened)
		end
		eye.card.Visible = model ~= nil and not Root:GetAttribute("OverlayOpen")
	end)
end

return DuelSight
