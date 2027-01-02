-- Last Plane Flying: the last plane is celebrated (Alan 2027-01-01: "there needs to be something more cinematic ... it doesn't really celebrate
-- who got the last plane"). The server holds the plane still in the air (DayModes on_shown); every screen rushes in to it, the words slam down with
-- its pilot's name, paper scraps burst round it, and the camera goes slowly round until the break. On this screen only.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.LastPlaneRules)
local DayState = require(script.Parent.DayState)
local Audio = require(script.Parent.Audio)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local dress = require(script.Parent.TornPaper).dress
local DuelRoof = require(script.Parent.DuelRoof)
local LastShot = {}
local LENGTH = Rules.NUMBERS.shown_seconds - 0.3
local RUSH = 0.9 -- seconds the camera takes to get there
local AWAY, UP = 52, 15 -- studs from the plane and over it
local TURN = math.rad(20) -- a second, round it
local FOV, WIDE = 50, 85 -- the lens there, and on the way
local BAR = 0.085 -- the black strips, of the picture's height
local V = Vector2.new
local now

local function ease(t) t = math.clamp(t, 0, 1); return t * t * (3 - 2 * t) end

local function slip(gui, name, paper, turn, w, h, text, size)
	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.Size, frame.AnchorPoint, frame.Visible, frame.Parent = name, 1, UDim2.fromOffset(w, h), V(0.5, 0.5), false, gui
	dress(frame, paper, turn)
	local label = PaperUI.loud(PaperUI.words(frame, "Words", text, w * 0.08, 0, w * 0.84, h, size))
	label.TextXAlignment, label.ZIndex = Enum.TextXAlignment.Center, 3
	PaperUI.fitWords(label, w * 0.8)
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	return { frame = frame, scale = scale }
end

LastShot.slip = slip -- (BlimpWins)

local function stop()
	local s = now
	if not s then return end
	now = nil
	RunService:UnbindFromRenderStep("LastShot")
	s.gui:Destroy()
	s.set:Destroy()
	local camera = workspace.CurrentCamera
	camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, s.fov
	Root:SetAttribute("Cutscene", false)
end

local function play(model, name, mine)
	local camera, body = workspace.CurrentCamera, model.Root
	local s = { scraps = {}, set = Instance.new("Folder"), fov = camera.FieldOfView }
	s.set.Name, s.set.Parent = "LastShot", workspace
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.ScreenInsets = "LastShot", true, false, 8, Enum.ScreenInsets.None
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local bars = {}
	for i = 0, 1 do
		local bar = Instance.new("Frame")
		bar.BackgroundColor3, bar.BorderSizePixel, bar.AnchorPoint, bar.Position, bar.Parent = Color3.new(), 0, V(0, i), UDim2.fromScale(0, i), gui
		bars[i + 1] = bar
	end
	local title = slip(gui, "Title", "goldBoard", 1, 620, 180, "LAST PLANE FLYING!", 92)
	local tag = slip(gui, "Name", mine and "row" or "paleBlue", 2, 400, 110, mine and "It's you!" or name, 64)
	title.frame.Position, tag.frame.Position = UDim2.fromScale(0.5, BAR + 0.12), UDim2.fromScale(0.5, 1 - BAR - 0.1)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	s.gui, now = gui, s
	Root:SetAttribute("Cutscene", true)
	Audio.play("pilotWhoosh")
	local start, from, at = os.clock(), camera.CFrame, body.Position
	-- In front of it and to its side first, then round.
	local look = body.CFrame.LookVector
	local first = math.atan2(look.X, look.Z) - math.rad(50)
	local slammed, named, burst = false, false, 0
	RunService:BindToRenderStep("LastShot", Enum.RenderPriority.Camera.Value + 6, function(dt)
		if now ~= s then return end
		local t = os.clock() - start
		if t > LENGTH then stop(); return end
		if body.Parent then at = body.Position end
		local a = ease(t / RUSH)
		local angle = first + TURN * math.max(0, t - RUSH * 0.5)
		local there = CFrame.lookAt(at + Vector3.new(math.sin(angle) * AWAY, UP, math.cos(angle) * AWAY), at)
		local shot = from:Lerp(there, a)
		local u = t - RUSH
		if u > 0 then
			if not slammed then
				slammed = true
				Audio.play("aPlusSlap")
				Audio.play("comboSlam", nil, nil, nil, 0.8)
			end
			local left = math.exp(-u * 7)
			shot *= CFrame.new(math.sin(u * 71) * 1.3 * left, math.cos(u * 83) * 1.7 * left, 0) * CFrame.Angles(0, 0, math.sin(u * 47) * math.rad(1.6) * left)
		end
		if burst < 3 and u >= burst * 1.4 then
			burst += 1
			DuelRoof.burst(s, at, 30, 1.7, 1.2)
			if burst > 1 then Audio.play("pop", nil, nil, nil, 0.8) end
		end
		DuelRoof.flutter(s, dt)
		camera.CameraType, camera.CFrame = Enum.CameraType.Scriptable, shot
		camera.FieldOfView = (WIDE + (FOV - WIDE) * a) - (u > 0 and 8 * math.exp(-u * 5) or 0)
		local unit = ScreenFit.scale(0.34) * (ScreenFit.kind() == "pc" and 0.8 or 1)
		for _, bar in bars do bar.Size = UDim2.fromScale(1, BAR * ease(t / 0.6)) end
		local slam = math.clamp(u / 0.14, 0, 1)
		title.frame.Visible, title.scale.Scale = u > 0, unit * (2.6 - 1.6 * slam * slam + 0.1 * math.sin(math.clamp((u - 0.14) / 0.2, 0, 1) * math.pi))
		title.frame.Rotation = -2 - 10 * (1 - slam)
		local v = math.clamp((u - 0.45) / 0.2, 0, 1)
		if v > 0 and not named then named = true; Audio.play("pop") end
		tag.frame.Visible, tag.scale.Scale = v > 0, unit * math.max(v * (1 + 0.5 * (1 - v)), 0.05)
	end)
end

local function heard()
	local view = DayState.view
	if not view or view.mode ~= "LAST" or view.phase ~= "SHOWN" or view.over and not now then
		if now and (not view or view.phase ~= "SHOWN") then stop() end
		return
	end
	if now or not Players.LocalPlayer:GetAttribute("InMatch") or Root:GetAttribute("OverlayOpen") then return end
	local id = view.flying[1]
	local model = DayState.plane(id)
	if model and model:FindFirstChild("Root") and LastShot.round ~= view.round then
		LastShot.round = view.round
		play(model, DayState.name(id), id == DayState.me)
	end
end

function LastShot.start()
	DayState.changed.Event:Connect(function()
		if DayState.view and DayState.view.phase == "FIGHT" then LastShot.round = nil end
		heard()
	end)
end

return LastShot
