local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Course = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared.TrainingCourse)
local HUD = {}

function HUD.start(getPlane, action)
	local gui = Instance.new("ScreenGui")
	gui.Name = "FlightHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local ChalkCloud = require(script.Parent.ChalkCloud)
	local Crayon = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared.UIAssets).hud
	-- Two reticles: the aim circle (where you want to go) and the nose dot (where the plane and its guns point).
	-- Hollow marks are drawn with a white crayon piece tinted to their colour (the plain outline until it is uploaded).
	local function reticle(name, size, filled, piece)
		local frame = Instance.new("Frame")
		frame.Name, frame.AnchorPoint, frame.Size = name, Vector2.new(0.5, 0.5), UDim2.fromOffset(size, size)
		frame.BackgroundColor3, frame.BackgroundTransparency, frame.BorderSizePixel = Color3.fromRGB(235, 245, 250), filled and 0 or 1, 0
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0.5, 0)
		-- Filled dots get a dark outline so they stand out against the pale room.
		local ring = Instance.new("UIStroke")
		ring.Color, ring.Thickness, ring.Transparency = filled and Color3.fromRGB(10, 20, 15) or Color3.fromRGB(255, 240, 170), 2, filled and 0.2 or 0.1
		ring.Parent = frame
		if piece and piece ~= "" then
			local art = Instance.new("ImageLabel")
			art.Name, art.Image, art.BackgroundTransparency = "Crayon", piece, 1
			art.AnchorPoint, art.Position, art.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
			art.Parent, ring.Enabled = frame, false
		end
		frame.Visible = false
		frame.Parent = gui
		return frame
	end
	local function tint(frame, color, transparency)
		frame.UIStroke.Color = color
		local art = frame:FindFirstChild("Crayon")
		if art then art.ImageColor3, art.ImageTransparency = color, transparency or 0 end
	end
	local aimCircle = reticle("AimCircle", 30, false, Crayon.ring)
	aimCircle.UIStroke.Thickness = 3
	-- Settings screen: crosshair colour tints the aim circle; size scales both reticles (nose dot keeps green/red).
	local CROSSHAIR_COLORS = { green = Color3.fromRGB(60, 255, 90), red = Color3.fromRGB(255, 60, 70), blue = Color3.fromRGB(0, 235, 255),
		yellow = Color3.fromRGB(255, 225, 40), purple = Color3.fromRGB(190, 110, 255), white = Color3.fromRGB(250, 250, 250) }
	local CROSSHAIR_SIZES = { Small = 0.75, Medium = 1, Large = 1.4 }
	local Settings = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
	local crosshairScale = 1
	local function applyCrosshair()
		tint(aimCircle, CROSSHAIR_COLORS[Settings:GetAttribute("CrosshairColor")] or CROSSHAIR_COLORS.blue)
		crosshairScale = CROSSHAIR_SIZES[Settings:GetAttribute("CrosshairSize")] or 1
		aimCircle.Size = UDim2.fromOffset(30 * crosshairScale, 30 * crosshairScale)
	end
	Settings:GetAttributeChangedSignal("CrosshairColor"):Connect(applyCrosshair)
	Settings:GetAttributeChangedSignal("CrosshairSize"):Connect(applyCrosshair)
	applyCrosshair()
	-- Bright green; turns red and grows a little only while it sits on an orange lead ring with the target in range.
	-- Phones (Alan 2026-10-23): yellow when the shots land only thanks to the touch aim help (AimHelp), so players
	-- learn what the game does for them.
	local NOSE, NOSE_ON, NOSE_HELPED = Color3.fromRGB(60, 255, 90), Color3.fromRGB(255, 40, 60), Color3.fromRGB(255, 215, 40)
	local noseDot = reticle("NoseDot", 10, true)
	noseDot.BackgroundColor3 = NOSE
	-- Eraser seeker: any enemy inside this circle (and in range) starts locking; a box on it shrinks and turns red.
	local seeker = reticle("EraserSeeker", 100, false, Crayon.ring)
	seeker.UIStroke.Transparency, seeker.UIStroke.Thickness = 0.55, 1.5
	tint(seeker, Color3.fromRGB(255, 140, 170), 0.6)
	local lockBox = reticle("LockBox", 60, false, Crayon.bracket)
	lockBox.UICorner:Destroy()
	local FlightState = require(script.Parent.FlightController).state
	-- Aim help: a lead marker for the enemy nearest the nose, with a bracket on that enemy.
	local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
	local Gameplay = require(Root.Generated.Gameplay)
	local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), Gameplay)
	local CombatRules = require(Root.Shared.CombatRules)
	local AimHelp = require(Root.Shared.AimHelp)
	local Touch = require(script.Parent.TouchControls)
	-- The lead marker is the "second crosshair": put the nose dot on it and the shots meet the enemy.
	-- One lead marker per weapon type (Alan): left-click weapon = orange ring, right-click weapon = cyan diamond.
	-- Each fills in when its own shots would hit now.
	local LEAD_LOOKS = {
		{ name = "LeadPipper", size = 26, color = Color3.fromRGB(255, 150, 60), round = true },
		{ name = "LeadPipper2", size = 22, color = Color3.fromRGB(70, 225, 255), round = false },
	}
	local pippers, leadLines = {}, {}
	for group, look in ipairs(LEAD_LOOKS) do
		local pipper = reticle(look.name, look.size, false, look.round and Crayon.ring or Crayon.keyBox)
		pipper.UIStroke.Thickness, pipper.BackgroundColor3 = 3, look.color
		tint(pipper, look.color)
		if not look.round then pipper.UICorner:Destroy(); pipper.Rotation = 45 end
		local line = Instance.new("Frame")
		line.Name, line.AnchorPoint, line.BorderSizePixel = "LeadLine" .. group, Vector2.new(0.5, 0.5), 0
		line.BackgroundColor3, line.BackgroundTransparency, line.Visible = look.color, 0.45, false
		line.Parent = gui
		pippers[group], leadLines[group] = pipper, line
	end
	local motion = {}
	local bracket = reticle("TargetBracket", 34, false, Crayon.bracket)
	bracket.UICorner:Destroy()
	bracket.UIStroke.Transparency = 0.3
	tint(bracket, Color3.fromRGB(255, 150, 60), 0.1)
	local planes = workspace:WaitForChild("Planes")
	local function enemy(me, other)
		local team = me:GetAttribute("Team") or ""
		return other ~= me and (team == "" or other:GetAttribute("Team") ~= team)
	end
	-- A small diamond over every enemy on screen, at any range, so distant planes can be found.
	-- Low health: a pulsing red border around the screen.
	-- Screen-edge warnings are a red crayon scribble around the edges (low health pulses, a lock on you flashes).
	local function scribble(name, color)
		local frame = Instance.new("ImageLabel")
		frame.Name, frame.Image, frame.ImageColor3, frame.BackgroundTransparency = name, Crayon.scribble, color, 1
		frame.Size, frame.ScaleType, frame.Visible, frame.Parent = UDim2.fromScale(1, 1), Enum.ScaleType.Stretch, false, gui
		return frame
	end
	local danger = scribble("LowHealth", Color3.fromRGB(200, 40, 30))
	local markers = {}
	local function markerFor(index)
		local marker = markers[index]
		if not marker then
			marker = Instance.new("Frame")
			marker.Name, marker.AnchorPoint, marker.Size, marker.Rotation = "EnemyMarker", Vector2.new(0.5, 1), UDim2.fromOffset(9, 9), 45
			marker.BackgroundColor3, marker.BackgroundTransparency, marker.BorderSizePixel = Color3.fromRGB(255, 120, 80), 0.15, 0
			marker.Parent = gui
			markers[index] = marker
		end
		return marker
	end
	-- Off-screen arrows: a crayon double chevron (pointing right, turned to aim) at the screen edge pointing at an
	-- enemy behind or beside you.
	local arrows = {}
	local Zone = require(script.Parent.ControlZone)
	local zoneArrow
	local function makeArrow(name)
		local arrow = Instance.new("ImageLabel")
		arrow.Name, arrow.AnchorPoint, arrow.Size, arrow.BackgroundTransparency = name, Vector2.new(0.5, 0.5), UDim2.fromOffset(40, 40), 1
		arrow.Image, arrow.ScaleType, arrow.Visible = Crayon.arrow, Enum.ScaleType.Fit, false
		Instance.new("UIScale").Parent = arrow
		arrow.Parent = gui
		return arrow
	end
	zoneArrow = makeArrow("ZoneArrow")
	local zoneMoveArrow, lastZone, zoneMovedUntil = makeArrow("ZoneMoveArrow"), nil, 0
	local voteArrow, votePhase = makeArrow("VoteArrow"), false
	local function arrowFor(index)
		local arrow = arrows[index]
		if not arrow then
			arrow = makeArrow("OffscreenArrow")
			arrows[index] = arrow
		end
		return arrow
	end
	-- The aimed (non-homing) weapon on each trigger: { [1] = left-click weapon, [2] = right-click weapon }.
	local function gunWeapons(plane)
		local found = {}
		local ids=string.split(plane:GetAttribute("Mounts") or "", ",")
		local groups=assert(CombatRules.triggerGroups({weapon_mounts=ids}))
		for slot, id in ipairs(ids) do
			local weapon = id ~= "" and Catalog:get(id)
			if weapon and not weapon.homing then found[groups[slot]] = found[groups[slot]] or weapon end
		end
		return found
	end
	-- Words on paper (Alan, 2026-10-13: notebook strips and big crayon-marker words, like the menus). Panels are
	-- laid out for 1080p and scaled to the screen height, so the HUD keeps the same share of any screen.
	local ScreenFit = require(script.Parent.ScreenFit)
	local PaperUI = require(script.Parent.PaperUI)
	local NameLine = require(script.Parent.NameLine)
	local UIArt = require(Root.Shared.UIAssets)
	local function panel(name, anchor, position, size)
		local frame = Instance.new("Frame")
		frame.Name, frame.AnchorPoint, frame.BackgroundTransparency = name, anchor, 1
		frame.Position, frame.Size, frame.Parent = position, size, gui
		local scale = Instance.new("UIScale")
		scale.Parent = frame
		-- Phones: a smaller floor (0.4 of 1080p still reads at about 15 points), so the HUD doesn't eat a small screen.
		ScreenFit.watch(function() scale.Scale = ScreenFit.scale(ScreenFit.HUD) end)
		return frame
	end
	-- A paper piece with centred words that shrink to fit and keep clear of the torn ends.
	local function note(parent, name, id, w, h, y, textSize)
		local paper = Instance.new("ImageLabel")
		paper.Name, paper.Image, paper.BackgroundTransparency, paper.ScaleType = name, id, 1, Enum.ScaleType.Stretch
		paper.AnchorPoint, paper.Position, paper.Size, paper.Visible = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, y), UDim2.fromOffset(w, h), false
		local words = PaperUI.loud(PaperUI.words(paper, "Words", "", 0, 0, 0, 0, textSize))
		words.Size, words.TextXAlignment, words.TextScaled, words.RichText = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, true, true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize, cap.Parent = textSize, words
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0.07, 0), UDim.new(0.07, 0), UDim.new(0.16, 0), UDim.new(0.1, 0)
		pad.Parent, paper.Parent = words, parent
		return paper
	end
	-- Top middle: round strip, news note, then either a warning (someone is after you) or your own eraser's lock.
	local top = panel("Top", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), UDim2.fromOffset(900, 340))
	local round = note(top, "Round", UIArt.hud.notebook, 640, 76, 0, 44)
	-- Phones have no Tab: a tap on the score strip opens and closes the live standings (RoundEnd).
	local standings = Instance.new("TextButton")
	standings.Name, standings.Text, standings.BackgroundTransparency, standings.Size, standings.Parent = "Standings", "", 1, UDim2.fromScale(1, 1), round
	standings.Activated:Connect(function() Root:SetAttribute("StandingsOpen", not Root:GetAttribute("StandingsOpen") or nil) end)
	local star = PaperUI.image(round, "Star", UIArt.results.goldStar, 0, 0, 52, 52)
	star.AnchorPoint, star.Position, star.Visible = Vector2.new(0.5, 0.5), UDim2.new(1, -40, 0.5, 2), false
	-- News note: the crumpled tape label tinted yellow (Alan's pick), kept at the label's own shape (7.3:1) so
	-- nothing stretches (Alan: the stretched pinned menu strip looked bad).
	local status = note(top, "Status", UIArt.ingame.tapeLabel, 560, 76, 84, 32)
	status.ImageColor3 = Color3.fromRGB(255, 215, 80)
	-- Pinned at both ends with the kill feed's push pins (separate pieces, so they keep their own shape).
	for _, x in { 0.07, 0.93 } do
		local pin = PaperUI.image(status, "Pin", UIArt.hud.pinRed, 0, 0, 30, 30)
		pin.Position = UDim2.new(x, 0, 0.5, -2)
	end
	status.Words.UIPadding.PaddingLeft, status.Words.UIPadding.PaddingRight = UDim.new(0.12, 0), UDim.new(0.12, 0) -- words stay clear of the pins
	-- Folded by a part you don't have yet (docs/plan/SHOP-MONEY-PLAN.md N): a card with that part and how to get it
	-- (FoldOffer), and a goal the shop's Featured card picks up.
	local owned, foldOffer = {}, require(script.Parent.FoldOffer).new(gui.Parent)
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile) owned = profile.ownership or owned end)
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			local part = event.kind == "death" and not event.practice and event.victimId == tostring(Players.LocalPlayer.UserId) and event.killer
				and event.killerId ~= event.victimId and event.how and Catalog:get(event.how.weapon or "")
			if part and not owned[part.id] then
				Players.LocalPlayer:SetAttribute("FoldGoal", part.id) -- the shop's Featured card picks it up (this client only)
				-- (with a fold cam its box offers the part: FoldCam; this desk card is for a fold with no fold cam)
				if not require(script.Parent.FoldCam).folder(event) then foldOffer.show(part, event.killer, event.killerLevel, event.killerPrestige) end
			end
		end
	end)
	local threat = note(top, "Threat", UIArt.hud.incoming, 600, 198, 150, 56)
	threat.Words.Size, threat.Words.UIPadding.PaddingTop = UDim2.fromScale(1, 0.66), UDim.new(0.2, 0)
	threat.Words.FontFace = Font.fromEnum(Enum.Font.PermanentMarker) -- the heavy marker of concept 2's INCOMING!
	local sub = PaperUI.words(threat, "Sub", "", 0, 0, 0, 0, 28)
	sub.Position, sub.Size, sub.TextXAlignment, sub.TextScaled = UDim2.new(0.12, 0, 0.58, 0), UDim2.fromScale(0.76, 0.26), Enum.TextXAlignment.Center, true
	local subCap = Instance.new("UITextSizeConstraint")
	subCap.MaxTextSize, subCap.Parent = 28, sub
	local lockInfo = note(top, "LockInfo", UIArt.hud.notebook, 640, 62, 158, 32)
	local lockLine -- the lock strip's last line with a name in it (NameLine redraws only on a change)
	-- Airspace Control: a notebook strip under the round strip: red cells | who holds the zone | blue cells, each
	-- side filling toward the control target (whole cells). The notes below it move down to make room.
	local capture = note(top, "Capture", UIArt.hud.notebook, 640, 70, 84, 30)
	capture.Words.Position, capture.Words.Size = UDim2.fromScale(0.35, 0), UDim2.fromScale(0.3, 1)
	capture.Words.UIPadding.PaddingLeft, capture.Words.UIPadding.PaddingRight = UDim.new(0, 0), UDim.new(0, 0)
	local captureCells = { {}, {} }
	for side, colour in { "red", "blue" } do
		for k = 1, 10 do
			local x = side == 1 and 44 + (k - 1) * 18 or 640 - 44 - 16 - (k - 1) * 18 -- both fill from the outside in
			PaperUI.image(capture, "Empty", UIArt.hangar.bar.empty, x, 26, 16, 18)
			captureCells[side][k] = PaperUI.image(capture, "Fill", UIArt.hangar.bar[colour], x, 26, 16, 18)
		end
	end
	local teams = { ["team:1"] = 0, ["team:2"] = 0 }
	-- The screen map's top middle (ScreenFit): the match strip is in the top row; the notes stack under it.
	ScreenFit.inRow(round)
	ScreenFit.inColumn(capture, 1); ScreenFit.inColumn(status, 2); ScreenFit.inColumn(threat, 4); ScreenFit.inColumn(lockInfo, 4)
	for _, piece in { capture, status, threat, lockInfo } do Instance.new("UIScale", piece).Name = "Fit" end -- shrinks it into a small phone's gap
	-- Top right: the last four knock-downs, oldest on top, one torn notebook slip each (CombatEffects fills and fades them), pinned with a
	-- blue pin when the line is about you and a red one otherwise.
	local feed = panel("KillFeed", Vector2.new(1, 0), UDim2.new(1, -16, 0, 10), UDim2.fromOffset(530, 240))
	ScreenFit.atSide(feed)
	for i = 1, 4 do
		local slip = note(feed, "Slip" .. i, UIArt.hud.slip, 530, 54, (i - 1) * 58, 26) -- 530 (was 450): room for two rank badges at the same word size
		slip.Words.UIPadding.PaddingLeft = UDim.new(0.11, 0)
		local pin = PaperUI.image(slip, "Pin", UIArt.hud.pinRed, 14, -6, 30, 30)
		slip.Words:GetPropertyChangedSignal("Text"):Connect(function()
			local mine = slip.Words.Text:find("%f[%a][Yy]ou%f[%A]") or slip.Words.Text:find("%f[%a][Yy]our%f[%A]")
			pin.Image = mine and UIArt.hud.pinBlue or UIArt.hud.pinRed
		end)
	end
	-- Over the landing pad while you wait for it.
	local holding = note(gui, "WaitingApproach", UIArt.hud.notebook, 230, 84, 0, 28)
	holding.AnchorPoint = Vector2.new(0.5, 0.5)
	local alarm = scribble("LockAlarm", Color3.fromRGB(255, 60, 40))
	local picker = Instance.new("Frame")
	picker.Name="WeaponPicker";picker.Size=UDim2.fromOffset(1210,80);picker.Position=UDim2.new(.5,-605,.5,64);picker.BackgroundTransparency=1;picker.Parent=gui
	for index, choice in ipairs({"pellet","popper","staple","thumbtack","crayon","rubber","spitball","paperclip","eraser","pencil"}) do
		local button=Instance.new("TextButton");button.Size=UDim2.fromOffset(104,34);button.Position=UDim2.fromOffset((index-1)*110,0)
		button.Name=choice
		button.BackgroundColor3=Color3.fromRGB(45,55,66);button.TextColor3=Color3.new(1,1,1);button.Font=Enum.Font.GothamMedium;button.TextSize=13
		button.Text=choice:gsub("_"," ");button.Parent=picker;button.Activated:Connect(function()action("loadout",choice)end)
	end
	-- Dodge practice: one bot with only an eraser hunts you.
	local eraserBots=picker.pellet:Clone();eraserBots.Name="EraserBots";eraserBots.Text="eraser hunter";eraserBots.Position=UDim2.fromOffset(0,-80)
	eraserBots.BackgroundColor3=Color3.fromRGB(120,45,70);eraserBots.Parent=picker;eraserBots.Activated:Connect(function()action("eraserBots")end)
	-- Every bot build, skill, personality and quirk at once (F10 shows which is which).
	local mixedBots=eraserBots:Clone();mixedBots.Name="MixedBots";mixedBots.Text="mixed bots";mixedBots.Position=UDim2.fromOffset(770,-40)
	mixedBots.BackgroundColor3=Color3.fromRGB(45,95,70);mixedBots.Parent=picker;mixedBots.Activated:Connect(function()action("mixedBots")end)
	-- Bots in the town (2026-11-25): every bot a veteran or an ace (one in four), the ones that dive into the streets and
	-- follow you through holes most often (Studio only).
	local aceBots=eraserBots:Clone();aceBots.Name="AceBots";aceBots.Text="ace bots";aceBots.Position=UDim2.fromOffset(660,-40)
	aceBots.BackgroundColor3=Color3.fromRGB(45,95,70);aceBots.Parent=picker;aceBots.Activated:Connect(function()action("aceBots")end)
	-- Three bots with only paperclips hunt you, to see the glint.
	local clipBots=eraserBots:Clone();clipBots.Name="ClipBots";clipBots.Text="clip hunters";clipBots.Position=UDim2.fromOffset(110,-80)
	clipBots.BackgroundColor3=Color3.fromRGB(45,70,120);clipBots.Parent=picker;clipBots.Activated:Connect(function()action("clipBots")end)
	-- Four bots with only spitballs hunt you, to feel them stick (Alan 2026-11-07).
	local spitBots=eraserBots:Clone();spitBots.Name="SpitBots";spitBots.Text="spitball hunters";spitBots.Position=UDim2.fromOffset(220,-80)
	spitBots.BackgroundColor3=Color3.fromRGB(110,105,80);spitBots.Parent=picker;spitBots.Activated:Connect(function()action("spitBots")end)
	-- Test mode (Alan, 2026-10-14): end this round and start the next one in the picked mode.
	for index, mode in ipairs({ { "FFA", "free-for-all" }, { "TDM", "team DM" }, { "CONTROL", "airspace" }, { "NEXTSPOT", "next spot" } }) do
		local button=eraserBots:Clone();button.Name="Mode"..mode[1];button.Text="mode: "..mode[2];button.Position=UDim2.fromOffset((index-1)*110,-40)
		button.BackgroundColor3=Color3.fromRGB(70,60,120);button.Parent=picker
		button.Activated:Connect(function()Root.RoundAction:FireServer("devMode",mode[1])end)
	end
	-- Dev panel: in Studio, and on the owner's own account in live servers (Alan 2026-10-29; the server checks).
	-- Test buttons (Alan 2026-10-17, 2026-10-23): end this round now to see the round end, with each finalist winners'
	-- song (WinnersSound.TRACKS) to compare them in the real moment.
	-- In Studio every one of these buttons shows our own emotes, never today's random dances (Alan 2026-11-22): a
	-- button for a 1st-place emote puts two different runner-up emotes on 2nd and 3rd, the next pair at each press, so
	-- he sees them all; a button for a runner-up emote puts it on both and a random one of ours on 1st; a song button
	-- does both. DevRunnerUp "A,B" is 2nd's and 3rd's (WinnersCutscene).
	local winnersDev={studio=game:GetService("RunService"):IsStudio(),turn=0,
		firsts={"ToyPilot","CameraFlick","BookKicker","Bubblegum","Magician","APlus","SkeetShoot","FoldItUp"},
		ups={"GoodGame","Nap","NextOne","SoClose","SneakyToss","SoreLoser","TestFlight","Doodler"}}
	function winnersDev.finish(first,up)
		if winnersDev.studio then
			winnersDev.turn+=1
			local ups=winnersDev.ups
			Root:SetAttribute("DevFirstEmote",first or winnersDev.firsts[math.random(#winnersDev.firsts)])
			Root:SetAttribute("DevRunnerUp",up or ups[(winnersDev.turn-1)%#ups+1]..","..ups[winnersDev.turn%#ups+1])
		else Root:SetAttribute("DevFirstEmote",nil) end
		Root.RoundAction:FireServer("endMatch")
	end
	for index, song in ipairs({ "depth", "step", "hyped", "relent" }) do -- the fourth sits over the third (the row is full)
		local endMatch=eraserBots:Clone();endMatch.Name="EndMatch"..index;endMatch.Text="end: "..song;endMatch.Position=UDim2.fromOffset(330+math.min(index,3)*110,index>3 and -80 or -40)
		endMatch.BackgroundColor3=Color3.fromRGB(150,40,40);endMatch.Parent=picker
		endMatch.Activated:Connect(function()Root:SetAttribute("DevWinnersSong",song);winnersDev.finish()end)
	end
	-- The same with one of our own 1st-place emotes (WinnersCutscene), Studio only: Toy Pilot, Camera Flick, Book
	-- Kicker, Bubblegum and Magician.
	if winnersDev.studio then
		for index, first in ipairs({ { "ToyPilot", "pilot" }, { "CameraFlick", "flick" }, { "BookKicker", "kicker" }, { "Bubblegum", "gum" }, { "Magician", "magic" } }) do
			local button=eraserBots:Clone();button.Name="End"..first[1];button.Text="end: "..first[2];button.Position=UDim2.fromOffset(index<3 and 220+index*110 or 550+index*110,-80) -- the third and fourth go past "tips again"
			button.BackgroundColor3=Color3.fromRGB(150,40,40);button.Parent=picker
			button.Activated:Connect(function()winnersDev.finish(first[1])end)
		end
		-- The pipeline's 1st-place emotes (docs/workshop/emote-pipeline.md), each in its own module under `emotes`: a row
		-- of their own above the others. A button for one whose module is not there yet plays today's emote.
		for index, first in ipairs({ { "APlus", "a+" }, { "SkeetShoot", "skeet" }, { "FoldItUp", "fold" } }) do
			local button=eraserBots:Clone();button.Name="End"..first[1];button.Text="end: "..first[2];button.Position=UDim2.fromOffset(330+index*110,-120)
			button.BackgroundColor3=Color3.fromRGB(150,40,40);button.Parent=picker
			button.Activated:Connect(function()winnersDev.finish(first[1])end)
		end
		-- The ending as a live server shows it (Alan's OK on the bots' plan, 2026-11-24): no names from this panel, so
		-- each bot does the random one of ours the scene picks and a person who places does the free one.
		local real=eraserBots:Clone();real.Name="EndReal";real.Text="end: real";real.Position=UDim2.fromOffset(330,-120)
		real.BackgroundColor3=Color3.fromRGB(150,40,40);real.Parent=picker
		real.Activated:Connect(function()Root:SetAttribute("DevFirstEmote",nil);Root:SetAttribute("DevRunnerUp",nil);Root.RoundAction:FireServer("endMatch")end)
		-- One button for each runner-up emote, a row above: both 2nd and 3rd play it, 1st a random one of ours.
		for index, up in ipairs({ { "GoodGame", "good game" }, { "Nap", "nap" }, { "NextOne", "next one" }, { "SoClose", "so close" }, { "SoreLoser", "sore loser" }, { "TestFlight", "test flight" }, { "SneakyToss", "sneaky toss" }, { "Doodler", "doodler" } }) do
			local button=eraserBots:Clone();button.Name="EndUp"..up[1];button.Text="2nd/3rd: "..up[2];button.Position=UDim2.fromOffset(220+index*110,-160)
			button.BackgroundColor3=Color3.fromRGB(150,40,40);button.Parent=picker
			button.Activated:Connect(function()winnersDev.finish(nil,up[1])end)
		end
		-- Doodler under the 1st-place emote that cuts the runner-ups' time the most (Alan 2026-11-24: it must shorten
		-- itself then), to see its short version; a row above.
		local short=eraserBots:Clone();short.Name="EndFoldDoodler";short.Text="fold + doodler";short.Position=UDim2.fromOffset(330,-200)
		short.BackgroundColor3=Color3.fromRGB(150,40,40);short.Parent=picker
		short.Activated:Connect(function()winnersDev.finish("FoldItUp","Doodler")end)
	end
	-- Every match tip again, seen or not (Alan 2026-10-29: his account had seen them all).
	local tipsAgain=eraserBots:Clone();tipsAgain.Name="TipsAgain";tipsAgain.Text="tips again";tipsAgain.Position=UDim2.fromOffset(770,-80)
	tipsAgain.BackgroundColor3=Color3.fromRGB(150,110,30);tipsAgain.Parent=picker
	tipsAgain.Activated:Connect(function()Root:SetAttribute("DevTipsAgain",true);tipsAgain.Text="tips: on"end)
	-- A phone's screen is narrower than the panel: it shrinks to fit.
	local pickerFit=Instance.new("UIScale");pickerFit.Parent=picker
	ScreenFit.watch(function() pickerFit.Scale=math.min(1,(workspace.CurrentCamera.ViewportSize.X-16)/880) end)
	-- Crayon colours for the round strip's words.
	local function crayon(text, hex) return string.format('<font color="#%s">%s</font>', hex, text) end
	-- The strip hides in the tutorial room (lessons, the Hangar Range). Its round pauses there and sends nothing, so the
	-- room's own flag re-checks it (Alan 2026-11-09: the FFA strip stayed over the Range after a match).
	local stripShown = { match = false, first = false }
	function stripShown.refresh()
		local on = stripShown.match and not Root:GetAttribute("TutorialRoom")
		round.Visible, star.Visible = on, stripShown.first and on
	end
	Root:GetAttributeChangedSignal("TutorialRoom"):Connect(stripShown.refresh)
	game.ReplicatedStorage.FlyFightPaper:WaitForChild("RoundView").OnClientEvent:Connect(function(snapshot)
		votePhase = snapshot.phase == "VOTE"
		local remaining=snapshot.endsAt and math.max(0,math.ceil(snapshot.endsAt-snapshot.serverTime)) or 0
		local text=crayon(({CONTROL="AIRSPACE"})[snapshot.mode] or snapshot.mode or "","D7282F").."   "..crayon(string.format("%d:%02d",math.floor(remaining/60),remaining%60),"1F5BC8")
		local first=false
		if snapshot.mode~="FFA" and snapshot.teams then
			text..="   "..crayon(string.format("Red %.0f",snapshot.teams["team:1"]),"D22828").." - "..crayon(string.format("Blue %.0f",snapshot.teams["team:2"]),"2850D2")
		elseif snapshot.pilots then
			-- Free-for-all: your points and place (pilots matched by name, like the results sheet).
			local me=Players.LocalPlayer;local mine
			for _,pilot in snapshot.pilots do if pilot.displayName==me.DisplayName or pilot.displayName==me.Name then mine=pilot end end
			if mine then
				local place=1
				for _,pilot in snapshot.pilots do if (pilot.contribution or 0)>(mine.contribution or 0) then place+=1 end end
				local suffix=({"st","nd","rd"})[place] or "th"
				text..="   "..crayon(string.format("%d pts",mine.contribution or 0),"D7282F").."   "..crayon(place..suffix,"7B3FB8")
				first=place==1
			end
		end
		-- Between rounds the strip shows the break's own clock (it showed the old round's mode at 0:00): the vote lap's,
		-- then the next mode's countdown. The winners' moment hides it.
		if snapshot.phase ~= "ACTIVE" and snapshot.phase ~= "ENDING" then
			local label = snapshot.phase == "VOTE" and "VOTE" or snapshot.phase == "COUNTDOWN" and (({CONTROL="AIRSPACE"})[Root:GetAttribute("DevMode") or snapshot.nextMode] or Root:GetAttribute("DevMode") or snapshot.nextMode) -- DevMode: Studio's mode buttons win over the vote or nil
			local left = snapshot.phaseEndsAt and math.max(0, math.ceil(snapshot.phaseEndsAt - snapshot.serverTime))
			text = label and left and crayon(label, "D7282F") .. "   " .. crayon(string.format("%d:%02d", math.floor(left / 60), left % 60), "1F5BC8") or nil
			first = false
		end
		-- The gold star sits at the strip's right end, so 1st-place words make room for it.
		-- No round running (the Range, the tutorial's own room): no clock, mode or place.
		round.Words.Text, stripShown.match, stripShown.first = text or "", text ~= nil and snapshot.endsAt ~= nil and FlightState.aimPoint == nil, first
		stripShown.refresh()
		local control = snapshot.mode == "CONTROL"
		teams = snapshot.teams or teams
		capture.Visible = control
		round.Words.UIPadding.PaddingRight = UDim.new(first and 0.14 or 0.07, 0)
	end)
	-- In the hangar: the crayon hangar menu (service, builds, LAUNCH).
	local desk = require(script.Parent.DeskHangar).new(gui.Parent, { flight = action, round = game.ReplicatedStorage.FlyFightPaper.RoundAction, feed = feed })
	-- The dev picker shows with that sheet, on a layer of its own over everything (Alan 2026-11-24: over the report
	-- cards too), beside DevTools' switches (90).
	local devLayer = Instance.new("ScreenGui")
	devLayer.Name, devLayer.ResetOnSpawn, devLayer.IgnoreGuiInset, devLayer.DisplayOrder, devLayer.Parent = "DevPicker", false, true, 90, gui.Parent
	picker.AnchorPoint, picker.Position, picker.Parent = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0.6, 0), devLayer
	-- The match strip and the kill feed stay up at the desk too (Alan 2026-10-22: the quick menu leaves them in
	-- view), so they live on their own layer that hides only with the rest of the game's HUD.
	local matchInfo = Instance.new("ScreenGui")
	matchInfo.Name, matchInfo.ResetOnSpawn, matchInfo.IgnoreGuiInset, matchInfo.Parent = "MatchInfo", false, true, gui.Parent
	top.Parent, feed.Parent = matchInfo, matchInfo
	Input.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.Return then action("launch")
		elseif input.KeyCode == Enum.KeyCode.R then action("fresh") end
	end)
	-- Crayon bars (Alan, 2026-10-13: hangar crayon cells on notebook strips). Each bar is a paper strip with ten cells;
	-- the last cell fills part-way. Bottom-left: Health, Lift, Boost. Bottom-right: one row per trigger with a pip
	-- per weapon (fills while reloading, or while the eraser locks) or, for guns that overheat, ten heat cells.
	-- Panels are laid out for 1080p and scaled to the screen height.
	local HangarArt = UIArt.hangar
	local function corner(name, anchor, width)
		return panel(name, anchor, UDim2.new(anchor.X, anchor.X == 0 and 20 or -20, 1, -16), UDim2.fromOffset(width, 230))
	end
	-- Ten cells holding `value` out of `max`.
	local function tenths(value, max)
		local fills = {}
		for k = 1, 10 do fills[k] = max > 0 and value / max * 10 - (k - 1) or 0 end
		return fills
	end
	-- Words and cells keep about 30 pixels clear of the strip's torn ends (Alan: no text on the edge of the paper).
	-- Trigger rows (`key` = "L" or "R") show the mouse button in a crayon box before the weapon's name.
	local function bar(panel, name, y, cellsAt, width, key)
		local row = { strip = PaperUI.image(panel, name .. "Strip", UIArt.hud.notebook, 0, y, width, 70) }
		row.strip.ScaleType = Enum.ScaleType.Stretch
		local nameAt = key and 92 or 42
		if key then
			local box = PaperUI.image(panel, name .. "Key", UIArt.hud.keyBox, 36, y + 11, 48, 48)
			box.ImageColor3 = PaperUI.INK
			local letter = PaperUI.words(box, name .. "Letter", key, 0, 2, 48, 46, 38)
			letter.TextXAlignment, letter.TextScaled = Enum.TextXAlignment.Center, true
		end
		row.name = PaperUI.words(panel, name .. "Name", key and "" or name:upper(), nameAt, y + 5, cellsAt - nameAt - 10, 60, 38)
		row.name.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize, cap.Parent = 38, row.name
		row.value = PaperUI.words(panel, name .. "Value", "", width - 128, y + 8, 82, 56, 36)
		row.value.TextXAlignment, row.value.TextScaled = Enum.TextXAlignment.Right, true
		local valueCap = Instance.new("UITextSizeConstraint")
		valueCap.MaxTextSize, valueCap.Parent = 36, row.value
		row.cells = {}
		for k = 1, 10 do
			local x = cellsAt + (k - 1) * 33
			local empty = PaperUI.image(panel, name .. "Cell" .. k, HangarArt.bar.empty, x, y + 19, 31, 32)
			local clip = Instance.new("Frame")
			clip.Name, clip.BackgroundTransparency, clip.ClipsDescendants = "Fill", 1, true
			clip.Position, clip.Size, clip.Parent = UDim2.fromOffset(x, y + 19), UDim2.fromOffset(31, 32), panel
			local fill = Instance.new("ImageLabel")
			fill.Name, fill.BackgroundTransparency, fill.Size, fill.Parent = "Crayon", 1, UDim2.fromOffset(31, 32), clip
			row.cells[k] = { empty = empty, clip = clip, fill = fill }
		end
		-- fills[k] = how full cell k is (0..1); missing cells are hidden. Cells from `worn` on are faded out.
		function row.show(fills, color, worn)
			for k, cell in row.cells do
				local on = row.on ~= false and fills[k] ~= nil
				cell.empty.Visible, cell.clip.Visible = on, on
				cell.fill.Image = HangarArt.bar[color]
				cell.clip.Size = UDim2.fromOffset(31 * math.clamp(fills[k] or 0, 0, 1), 32)
				cell.empty.ImageTransparency = worn and k > worn and 0.75 or 0
			end
		end
		function row.visible(on)
			row.on = on
			for _, item in panel:GetChildren() do if item.Name:sub(1, #name) == name then item.Visible = on end end
		end
		return row
	end
	local left = corner("Bars", Vector2.new(0, 1), 630)
	ScreenFit.atSide(left, function() return left.AnchorPoint.Y == 0 end) -- touch screens: up top, under the Menu button
	local healthRow = bar(left, "Health", 160, 178, 630)
	local liftRow = bar(left, "Lift", 85, 178, 630)
	local boostRow = bar(left, "Boost", 10, 178, 630)
	-- Under the middle of the view while the brake (Space) or a phone's speed matching is slowing the plane: the game's
	-- crayon words, no paper (Alan 2026-11-11: white words didn't match; a notebook strip behind them, he didn't like).
	local slowTag = PaperUI.loud(PaperUI.words(panel("Slow", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.66), UDim2.fromOffset(520, 66)), "SlowTag", "", 0, 0, 520, 66, 36))
	slowTag.TextXAlignment = Enum.TextXAlignment.Center
	local right = corner("Weapons", Vector2.new(1, 1), 700)
	local triggerRows = { bar(right, "Left", 85, 308, 700, "L"), bar(right, "Right", 160, 308, 700, "R") }

	local sight = RaycastParams.new()
	sight.FilterType = Enum.RaycastFilterType.Include
	sight.FilterDescendantsInstances = { workspace:FindFirstChild("Arena") or workspace:WaitForChild("GreyboxRoom") }
	-- Where a shot of `weapon` fired now meets `root`, following its current turn (`m`: its tracked motion).
	-- Practice targets fly a set path (TrainingCourse.pathOf), so their lead is exact, read on the synced server
	-- clock (the server judges at the moment you aimed). Guessing from the turn misses them: over a pencil's 1.3 s
	-- flight the Range's swoops beat it every time (measured 2026-10-20).
	local function leadOf(root, m, weapon, body)
		local path, now = Course.pathOf(root.Parent), workspace:GetServerTimeNow()
		return CombatRules.lead(weapon, body.Position, function(t)
			return path and Course.pathAt(path, now + t).Position or root.Position + m.velocity * t + m.acceleration * (0.5 * t * t)
		end)
	end
	local glint = require(script.Parent.ClipGlint).start()
	local STICKY, picked = math.rad(3), nil -- how much closer another enemy's lead must be to take the marker
	-- Reticles move every frame, after the camera.
	RunService:BindToRenderStep("FlightReticles", Enum.RenderPriority.Camera.Value + 3, function()
		local plane = getPlane()
		local body = plane and plane.Parent and plane:FindFirstChild("Root")
		local flying = body and gui.Enabled and plane:GetAttribute("State") == "FLYING"
		local camera = workspace.CurrentCamera
		local function place(frame, world)
			local point, visible = camera:WorldToViewportPoint(world)
			frame.Position, frame.Visible = UDim2.fromOffset(point.X, point.Y), visible
		end
		if flying and FlightState.aim then place(aimCircle, camera.CFrame.Position + FlightState.aim * 1000) else aimCircle.Visible = false end
		-- Only planes the pilot can actually see get markers: nothing shows through books or buildings.
		local sightline = {}
		local function seen(root)
			if sightline[root] == nil then
				local from = camera.CFrame.Position
				local hit = workspace:Raycast(from, root.Position - from, sight)
				sightline[root] = not ChalkCloud.blocks(from, root.Position)
					and (not hit or (hit.Instance.Transparency > 0.5 and not hit.Instance:GetAttribute("Solid")))
			end
			return sightline[root]
		end
		glint(plane, body, flying and not Root:GetAttribute("TutorialOpen"), enemy, seen, camera)
		-- Pick the enemy whose lead (where you'd shoot to hit it) is closest to where the pilot is aiming, not the plane
		-- itself: a far plane is aimed at well ahead of it, so a near one crossing the sight mustn't steal the marker
		-- (Alan 2026-10-19). The current pick holds until another is clearly closer. Track each plane's turning so the
		-- lead curves with it.
		local now = os.clock()
		local target, guns, best = nil, flying and gunWeapons(plane) or {}, math.rad(35)
		local look = FlightState.aim or (body and body.CFrame.LookVector)
		local gun = guns[1] or guns[2]
		-- The Range's card targets (CombatService:addCard) are picked like planes but get no diamond or arrow
		-- (Alan 2026-10-21: the whole stage is in view).
		local candidates = planes:GetChildren()
		local cards = workspace:FindFirstChild("RangeCards")
		for _, card in cards and cards:GetChildren() or {} do
			if card:GetAttribute("DrillOf") == Players.LocalPlayer.UserId then table.insert(candidates, card) end
		end
		for _, other in ipairs(candidates) do
			local root = other:FindFirstChild("Root")
			if root and other ~= plane then
				local m = motion[root]
				local velocity = root.AssemblyLinearVelocity
				if not m then m = { velocity = velocity, acceleration = Vector3.zero, at = now }; motion[root] = m end
				local dt = now - m.at
				if dt > 0 then
					local raw = (velocity - m.velocity) / dt
					if raw.Magnitude > 400 then raw = raw.Unit * 400 end
					m.acceleration = m.acceleration:Lerp(raw, 1 - math.exp(-6 * dt))
					m.velocity, m.at = velocity, now
				end
				if next(guns) and other:GetAttribute("State") == "FLYING" and enemy(plane, other) and seen(root) then
					local offset = (gun and leadOf(root, m, gun, body) or root.Position) - body.Position
					-- The ring reaches 1000 studs; a gun that pays for long shots gets it out to the shot's full reach (Alan 2026-11-06).
					local reach = gun and gun.damage_by_range and CombatRules.shotRange(gun) or 1000
					local angle = (root.Position - body.Position).Magnitude < reach and math.acos(math.clamp(look:Dot(offset.Unit), -1, 1)) or math.pi
					if root == picked then angle -= STICKY end
					if angle < best then target, best = root, angle end
				end
			end
		end
		for root in pairs(motion) do if not root.Parent then motion[root] = nil end end
		picked, FlightState.target = target, target
		local shown = 0
		for _, other in ipairs(flying and planes:GetChildren() or {}) do
			local root = other:FindFirstChild("Root")
			if root and other:GetAttribute("State") == "FLYING" and enemy(plane, other) then
				local point, visible = camera:WorldToViewportPoint(root.Position)
				if visible and seen(root) then
					shown += 1
					local marker = markerFor(shown)
					marker.Position, marker.Visible = UDim2.fromOffset(point.X, point.Y - 14), true
				end
			end
		end
		for index = shown + 1, #markers do markers[index].Visible = false end
		-- Off-screen arrows: the nearest enemies within 800 studs that are behind or beside you and not hidden behind
		-- the city (up to 4), plus always the plane locking on to you, in red.
		local behind = {}
		for _, other in ipairs(flying and planes:GetChildren() or {}) do
			local root = other:FindFirstChild("Root")
			if root and other:GetAttribute("State") == "FLYING" and enemy(plane, other) then
				local point, visible = camera:WorldToViewportPoint(root.Position)
				local size = camera.ViewportSize
				local onScreen = visible and point.X >= 0 and point.X <= size.X and point.Y >= 0 and point.Y <= size.Y
				local locker = other:GetAttribute("LockTarget") == plane.Name
				local distance = (root.Position - body.Position).Magnitude
				if not onScreen and (locker or distance < 800 and seen(root)) then
					table.insert(behind, { root = root, locker = locker, rank = locker and -1 or distance })
				end
			end
		end
		table.sort(behind, function(a, b) return a.rank < b.rank end)
		-- Puts an edge arrow on the screen's rim pointing at `world`.
		local function pointAt(arrow, world, color)
			-- Direction on screen (x right, y down); straight behind points down.
			local relative = camera.CFrame:PointToObjectSpace(world)
			local direction = Vector2.new(relative.X, -relative.Y)
			direction = direction.Magnitude > 0.01 and direction.Unit or Vector2.new(0, 1)
			-- Ride a box inset from the edges, kept above the bottom bars.
			local size, scale = camera.ViewportSize, ScreenFit.scale(ScreenFit.NOTE)
			-- Below the top strips (and, on touch screens, below Health and Lift, which move up there).
			local roof = 190 * scale
			if left.Visible and left.AnchorPoint.Y == 0 then roof = math.max(roof, left.AbsolutePosition.Y + left.AbsoluteSize.Y - gui.AbsolutePosition.Y + 40 * scale) end
			local function edge(down)
				local halfX, up = size.X / 2 - 70 * scale, size.Y / 2 - roof
				return size / 2 + direction * math.min(halfX / math.max(math.abs(direction.X), 1e-3), (direction.Y < 0 and up or down) / math.max(math.abs(direction.Y), 1e-3))
			end
			-- Bottom edge between the bar panels; if that lands on a panel, stop above it.
			local at = edge(size.Y / 2 - 100 * scale)
			if at.Y > size.Y - 250 * scale and (at.X < 640 * scale or at.X > size.X - 740 * scale) then at = edge(size.Y / 2 - 280 * scale) end
			arrow.Position, arrow.Rotation = UDim2.fromOffset(at.X, at.Y), math.deg(math.atan2(direction.Y, direction.X))
			arrow.UIScale.Scale = scale * 1.7
			arrow.ImageColor3 = color
		end
		for index = 1, math.max(#arrows, math.min(#behind, 4)) do
			local entry = index <= 4 and behind[index]
			local arrow = entry and arrowFor(index) or arrows[index]
			arrow.Visible = entry ~= nil and entry ~= false
			if arrow.Visible then
				pointAt(arrow, entry.root.Position, entry.locker and Color3.fromRGB(255, 50, 40) or Color3.fromRGB(255, 120, 80))
			end
		end
		-- Airspace Control: a yellow arrow to the zone while it is off screen (to the next spot once it is about to move).
		local zoneState = Zone.state
		local goal = zoneState.zone and (zoneState.moveIn <= Gameplay.rounds.control_warning_seconds and zoneState.nextZone or zoneState.zone)
		local goalAt = goal and Vector3.new(table.unpack(goal.center))
		local _, goalSeen = goalAt and camera:WorldToViewportPoint(goalAt)
		-- When the zone moves, a bigger green arrow flashes toward the new spot for a moment, on screen or not, so the
		-- player can turn toward it (Alan 2026-10-14).
		if zoneState.zone ~= lastZone then
			if lastZone and zoneState.zone then zoneMovedUntil = os.clock() + 2.5 end
			lastZone = zoneState.zone
		end
		zoneMoveArrow.Visible = flying and goalAt ~= nil and os.clock() < zoneMovedUntil
		if zoneMoveArrow.Visible then
			pointAt(zoneMoveArrow, goalAt, Color3.fromRGB(60, 220, 90))
			zoneMoveArrow.UIScale.Scale *= 1.4
		end
		zoneArrow.Visible = flying and goalAt ~= nil and not goalSeen and not zoneMoveArrow.Visible
		if zoneArrow.Visible then pointAt(zoneArrow, goalAt, Color3.fromRGB(255, 205, 40)) end
		-- The vote lap: a white arrow to the nearest vote ring while none is on screen.
		local nearest, anySeen
		if flying and votePhase then
			for _, ring in Gameplay.rounds.vote_rings do
				local at = Vector3.new(table.unpack(ring.center))
				local _, seen = camera:WorldToViewportPoint(at)
				anySeen = anySeen or seen
				if not nearest or (at - body.Position).Magnitude < (nearest - body.Position).Magnitude then nearest = at end
			end
		end
		voteArrow.Visible = nearest ~= nil and not anySeen
		if voteArrow.Visible then pointAt(voteArrow, nearest, Color3.fromRGB(255, 255, 255)) end
		local noseRange = 300
		if target then
			-- Where the target will be when a shot fired now reaches it, following its current turn.
			local m = motion[target]
			-- Shared with the gun assist, which leads each weapon by its own speed, drag and drop.
			FlightState.leadFor = function(weapon) return leadOf(target, m, weapon, body) end
			local path = Course.pathOf(target.Parent)
			place(bracket, path and Course.pathAt(path, workspace:GetServerTimeNow()).Position or target.Position)
			-- The nose dot sits at the left-click lead's range, so dot-on-marker means the guns really point there.
			local anyHit, anyHelped, b = false, false, bracket.Position
			FlightState.onTarget = false -- FIRE's ring is red or yellow (its shots land): phone auto-fire (CombatController)
			for group, pipper in ipairs(pippers) do
				local weapon, line = guns[group], leadLines[group]
				if weapon then
					local lead = FlightState.leadFor(weapon)
					place(pipper, lead)
					if group == 1 or not guns[1] then noseRange, FlightState.leadPoint = (lead - body.Position).Magnitude, lead end
					-- Red = the shots land if fired now without any aim help (Alan 2026-10-19: red only if you'd hit without the
					-- assist): the nose line passes within 2 studs of the ring's point, where the guns meet.
					local offset = lead - body.Position
					local look = body.CFrame.LookVector
					local lands = (body.Position + look * offset.Magnitude - lead).Magnitude <= 2
					local angle = math.deg(math.acos(math.clamp(look:Dot(offset.Unit), -1, 1)))
					local helped = not lands and Touch.active() and AimHelp.bend(Gameplay.combat, angle, offset.Magnitude, true) >= 1
					local reaches = pipper.Visible and CombatRules.travelTime(weapon, offset.Magnitude) < math.huge
					local onTarget = reaches and lands
					anyHit, anyHelped = anyHit or onTarget, anyHelped or (reaches and helped)
					if group == 1 then FlightState.onTarget = onTarget or reaches and helped end
					pipper.BackgroundTransparency = onTarget and 0.35 or reaches and helped and 0.65 or 1
					local a = pipper.Position
					local dx, dy = a.X.Offset - b.X.Offset, a.Y.Offset - b.Y.Offset
					line.Position = UDim2.fromOffset((a.X.Offset + b.X.Offset) / 2, (a.Y.Offset + b.Y.Offset) / 2)
					line.Size, line.Rotation = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 2), math.deg(math.atan2(dy, dx))
					line.Visible = pipper.Visible and bracket.Visible
				else
					pipper.Visible, line.Visible = false, false
				end
			end
			local on = anyHit or anyHelped
			noseDot.BackgroundColor3, noseDot.Size = anyHit and NOSE_ON or anyHelped and NOSE_HELPED or NOSE, UDim2.fromOffset((on and 11 or 10) * crosshairScale, (on and 11 or 10) * crosshairScale)
		else
			FlightState.leadFor, FlightState.leadPoint, FlightState.onTarget = nil, nil, false
			noseDot.BackgroundColor3, noseDot.Size = NOSE, UDim2.fromOffset(10 * crosshairScale, 10 * crosshairScale)
			bracket.Visible = false
			for group, pipper in ipairs(pippers) do pipper.Visible, leadLines[group].Visible = false, false end
		end
		-- The Range: the plane points at the spot under the aim circle (FlightController), so the dot goes at that spot's
		-- range and sits on the circle once the plane has turned (Alan 2026-10-19: they didn't line up and it drifted).
		if FlightState.aimPoint and body then noseRange = (FlightState.aimPoint - body.Position).Magnitude end
		if flying then place(noseDot, body.Position + body.CFrame.LookVector * noseRange) else noseDot.Visible = false end
		local carriesEraser = flying and string.find(plane:GetAttribute("Mounts") or "", "eraser") ~= nil
		if carriesEraser then
			-- Circle radius on screen for the lock cone around the nose.
			local Combat = Gameplay.combat
			local radius = math.tan(math.rad(Combat.eraser_lock_cone_deg)) / math.tan(math.rad(camera.FieldOfView / 2)) * camera.ViewportSize.Y / 2
			place(seeker, body.Position + body.CFrame.LookVector * 300)
			seeker.Size = UDim2.fromOffset(radius * 2, radius * 2)
		else
			seeker.Visible = false
		end
		local lockId = plane and plane:GetAttribute("LockTarget") or ""
		local locked = carriesEraser and (planes:FindFirstChild(lockId) or workspace:FindFirstChild("RangeCards") and workspace.RangeCards:FindFirstChild(lockId))
		local progress = plane and plane:GetAttribute("LockProgress") or 0
		if locked and locked:FindFirstChild("Root") and progress > 0 then
			local path = Course.pathOf(locked) -- a Range card: where it's drawn
			place(lockBox, path and Course.pathAt(path, workspace:GetServerTimeNow()).Position or locked.Root.Position)
			local size = 70 - 30 * progress
			lockBox.Size = UDim2.fromOffset(size, size)
			tint(lockBox, progress >= 1 and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(255, 220, 90))
			lockBox.UIStroke.Thickness = progress >= 1 and 3 or 2
		else
			lockBox.Visible = false
		end
	end)
	local update, noteAt = 0, 0
	Root:GetAttributeChangedSignal("Cutscene"):Connect(function() update = 1 end) -- (the launch throw: the desk menu goes on the same frame)
	RunService.RenderStepped:Connect(function(dt)
		update += dt
		if update < 0.1 then return end
		update = 0
		local plane = getPlane()
		local shown=plane~=nil and plane.Parent~=nil and not Root:GetAttribute("OverlayOpen") and not Root:GetAttribute("PhotoMode") and not Root:GetAttribute("Cutscene")
		-- In the hangar the hangar menu shows Lift, health, score and buttons, so the flight HUD steps aside.
		local inHangar=shown and plane:GetAttribute("State")=="DESK"
		desk.update(plane,inHangar)
		if plane then -- the fold card: put away by a menu over the desk, photo mode or the report card
			local roundEnd=gui.Parent:FindFirstChild("RoundEnd")
			foldOffer.step(plane:GetAttribute("State"),Root:GetAttribute("OverlayOpen")==true or Root:GetAttribute("PhotoMode")==true or (roundEnd~=nil and roundEnd.Cover.Visible))
		end
		picker.Visible=inHangar and desk.sheet.Visible and Players.LocalPlayer:GetAttribute("Dev")==true and Players.LocalPlayer:GetAttribute("DevShown")==true -- Studio, or the owner's account live (server-set); F8 shows it (DevTools)
		-- The fold cam: only the match strip and the kill feed stay over the shot (Alan 2026-12-04: no Lift, Health,
		-- weapons or news note; its box says what happens next).
		local foldCam=Players.LocalPlayer.PlayerGui:FindFirstChild("FoldCam")
		local watching=foldCam~=nil and foldCam.Enabled
		gui.Enabled=shown and not inHangar and not Root:GetAttribute("WinnersMoment") and not watching -- (the report card's row sits where the weapon slip is)
		matchInfo.Enabled=shown
		-- The match strip is centred unless that runs into the Menu button: then just right of its real edge (phones).
		-- The kill feed starts level with the match strip, four slips, on a phone too (Alan 2026-10-29); at the desk too.
		local touch, phone = Touch.active(), ScreenFit.kind() == "phone"
		local menu = Players.LocalPlayer.PlayerGui:FindFirstChild("GameMenu")
		local menuButton = menu and menu:FindFirstChild("OpenMenu")
		local menuRight = menuButton and menuButton.Visible and menuButton.AbsolutePosition.X + menuButton.AbsoluteSize.X or 0
		top.Position = UDim2.fromOffset(math.max(workspace.CurrentCamera.ViewportSize.X / 2, menuRight + ScreenFit.GAP * 2 + 320 * top.UIScale.Scale), 8)
		feed.Position = phone and UDim2.new(1, -8, 0, 8) or UDim2.new(1, -16, 0, 10)
		for _, piece in { capture, status, threat, lockInfo } do
			local x, y, fit = ScreenFit.place(piece)
			piece.Position, piece.Fit.Scale = UDim2.new(0.5, x, 0, y), fit
		end
		-- At the desk only the match strip shows up top: the desk's own note carries the news.
		if inHangar or watching then status.Visible, threat.Visible, lockInfo.Visible = false, false, false end
		if not gui.Enabled then return end
		-- Outline other planes so they read at range: orange for enemies, blue for teammates.
		for _, other in ipairs(planes:GetChildren()) do
			if other ~= plane then
				local outline = other:FindFirstChild("Outline") or Instance.new("Highlight")
				outline.Name, outline.FillTransparency, outline.OutlineTransparency = "Outline", 1, 0.15
				outline.DepthMode = Enum.HighlightDepthMode.Occluded
				outline.OutlineColor = enemy(plane, other) and Color3.fromRGB(255, 120, 80) or Color3.fromRGB(110, 190, 255)
				local root = other:FindFirstChild("Root")
				-- The chalk cloud hides outlines like a wall (Alan 2026-10-15); outlines only stop at real walls.
				outline.Enabled = other:GetAttribute("State") == "FLYING"
					and not (root and ChalkCloud.blocks(workspace.CurrentCamera.CFrame.Position, root.Position))
				outline.Parent = other
			end
		end
		local state = plane:GetAttribute("State")
		danger.Visible = state == "FLYING" and (plane:GetAttribute("Health") or 0) < (plane:GetAttribute("MaxHealth") or 1) * 0.3
		danger.ImageTransparency = 0.35 + 0.25 * math.sin(os.clock() * 8)
		local waitPosition=plane:GetAttribute("HoldingPosition")
		holding.Visible=waitPosition~=nil and state=="FLYING"
		if holding.Visible then
			local camera=workspace.CurrentCamera;local point,visible=camera:WorldToViewportPoint(waitPosition);local size=camera.ViewportSize
			if visible then holding.Position=UDim2.fromOffset(math.clamp(point.X,75,math.max(75,size.X-75)),math.clamp(point.Y,165,math.max(165,size.Y-175)))
			else holding.Position=UDim2.new(.5,camera.CFrame:PointToObjectSpace(waitPosition).X<0 and -290 or 290,.5,0) end
			holding.Words.Text=plane:GetAttribute("DeskAvailable") and "PAD OPEN\nApproach ring" or "WAIT HERE\nPosition "..tostring(plane:GetAttribute("DeskQueuePosition") or 1)
		end
		-- The top note shows only real news (the controls are taught by the tutorial, not a standing note).
		-- In flight a note fades after 4 seconds; at the desk or when shot down it stays.
		local message = plane:GetAttribute("Message") or ""
		if message ~= status.Words.Text then status.Words.Text, noteAt = message, os.clock() end
		-- During a lesson the news note and the kill feed stay hidden: the lesson's own note is the only text (Alan).
		local lesson = Root:GetAttribute("TutorialOpen") == true
		status.Visible = message ~= "" and (state ~= "FLYING" or os.clock() - noteAt < 4) and not lesson
		feed.Visible = not lesson
		if capture.Visible then
			local target, zone = Gameplay.rounds.control_target, Zone.state
			for side, team in { "team:1", "team:2" } do
				for k, cell in captureCells[side] do cell.Visible = (teams[team] or 0) >= target * k / 10 end
			end
			local words = { ["team:1"] = { "RED HOLDS", "D22828" }, ["team:2"] = { "BLUE HOLDS", "2850D2" }, contested = { "CONTESTED!", "7B3FB8" } }
			local holder = words[zone.holder] or { "ZONE OPEN", "1C1A1E" }
			capture.Words.Text = zone.zone and zone.moveIn <= Gameplay.rounds.control_warning_seconds
				and string.format("MOVING IN %d", math.ceil(zone.moveIn)) or crayon(holder[1], holder[2])
		end
		local health, cap, full = plane:GetAttribute("Health") or 0, plane:GetAttribute("MaxHealth") or 120, plane:GetAttribute("OriginalHealth") or 120
		-- Worn maximum: repairs can't reach the faded cells.
		healthRow.show(tenths(health, full), "red", cap < full and cap / full * 10 or nil)
		healthRow.value.Text = tostring(math.max(0, math.ceil(health)))
		local lift, liftMax = plane:GetAttribute("Lift") or 0, plane:GetAttribute("LiftMax") or 90
		liftRow.show(tenths(lift, liftMax), "orange")
		liftRow.value.Text = string.format("%ds", math.ceil(lift))
		liftRow.name.TextColor3 = lift <= 0 and Color3.fromRGB(200, 40, 20) or PaperUI.INK -- out of Lift
		local boostMax = plane:GetAttribute("BoostMax") or 0
		boostRow.visible(boostMax > 0)
		boostRow.show(tenths(plane:GetAttribute("Boost") or 0, boostMax), "blue")
		boostRow.value.Text = string.format("%.1fs", plane:GetAttribute("Boost") or 0)
		local flyingNow = plane:GetAttribute("State") == "FLYING"
		local slow = flyingNow and (plane:GetAttribute("Braking") and "BRAKE" or FlightState.matching and "SPEED MATCH") or ""
		slowTag.Text, slowTag.Visible = slow, slow ~= ""
		left.Visible = not plane:GetAttribute("Pinned") -- the Range: nothing hurts you and Lift never runs out
		local ids=string.split(plane:GetAttribute("Mounts") or "",",")
		local groups=assert(CombatRules.triggerGroups({weapon_mounts=ids}));local eraserButton="right-click"
		for slot,id in ipairs(ids) do if id=="eraser" then eraserButton=(groups[slot]==1 and "left" or "right").."-click" end end
		local progress=plane:GetAttribute("LockProgress") or 0
		for group, row in triggerRows do
			local name = group == 1 and "Primary" or "Alternate"
			local weapon = plane:GetAttribute(name .. "Name") or "None"
			row.visible(weapon ~= "None")
			row.name.Text = weapon
			local button = group == 1 and "Fire" or "Fire2" -- phones: the same state fills the touch button (TouchControls)
			if plane:GetAttribute(name .. "HasHeat") then
				-- Guns that overheat: ten green cells while cool, emptying as the gun heats; red while it cools down.
				local cool, color = 1 - (plane:GetAttribute(name .. "Heat") or 0), plane:GetAttribute(name .. "Cooling") and "red" or "green"
				row.show(tenths(cool, 1), color)
				Touch.gauge(button, cool, color, weapon)
			else
				-- One pip per weapon on this trigger: orange while reloading, green when ready; a ready eraser's pip
				-- fills blue while it locks and turns red once locked.
				local fills, color = {}, "green"
				for slot, id in ids do
					if groups[slot] ~= group or id == "" then continue end
					local ready = plane:GetAttribute("MountReady" .. slot) or 1
					if ready < 1 then color = "orange" elseif id == "eraser" and progress > 0 then ready, color = progress, progress >= 1 and "red" or "blue" end
					table.insert(fills, ready)
				end
				row.show(fills, color)
				local total = 0
				for _, share in fills do total += share end
				Touch.gauge(button, #fills > 0 and total / #fills or 0, color, weapon)
			end
		end
		-- Phones: the FIRE and 2 buttons stand where the weapons panel was and show its state; Health and Lift move up
		-- under the Menu button, away from the left thumb's stick.
		right.Visible = not touch
		left.AnchorPoint = touch and Vector2.zero or Vector2.new(0, 1)
		left.Position = touch and UDim2.fromOffset(12, GuiService.TopbarInset.Max.Y + 4 - (boostRow.on ~= false and 10 or 85) * left.UIScale.Scale) or UDim2.new(0, 20, 1, -16)
		-- Threats to you: once locked on or an eraser is coming, the screen edge flashes red.
		local serverNow=workspace:GetServerTimeNow()
		local incoming=serverNow<(plane:GetAttribute("EraserIncomingUntil") or 0)
		local lockedOn=serverNow<(plane:GetAttribute("IncomingLockUntil") or 0)
		local locking=serverNow<(plane:GetAttribute("LockingUntil") or 0)
		local loud=incoming or lockedOn
		alarm.Visible=loud and state=="FLYING"
		alarm.ImageTransparency=math.floor(os.clock()*6)%2==0 and 0 or .6
		-- Someone after you: the yellow INCOMING note (Alan's pick), small while they lock, big and shaking once
		-- locked or an eraser is coming. Otherwise your own eraser's lock shows on a notebook strip.
		local gap=plane:GetAttribute("EraserDistance") or 0
		local headline, line
		if incoming and gap<Gameplay.combat.eraser_break_studs then headline, line = "BREAK NOW!", "Turn hard!"
		elseif incoming then headline, line = "INCOMING!", string.format("Eraser %d studs away: break hard when it's close", gap)
		elseif lockedOn then headline, line = "LOCKED ON!", "Shake them off!"
		elseif locking then headline, line = "WATCH OUT!", "Someone is locking on to you" end
		threat.Visible, threat.Words.Text, sub.Text = headline ~= nil, headline or "", line or ""
		threat.Size = loud and UDim2.fromOffset(600, 198) or UDim2.fromOffset(450, 149)
		threat.Rotation = loud and (math.floor(os.clock()*8)%2==0 and -3 or 2) or -2
		-- In a lesson it sits under the lesson's note (ScreenFit's column), a size smaller (Alan 2026-10-19).
		if lesson then threat.Size = UDim2.fromOffset(450, 149) end
		local target=plane:GetAttribute("LockName") or ""
		local mine=os.clock()-(Players.LocalPlayer:GetAttribute("EraserAwayAt") or -9)<1.2 and "ERASER AWAY"
			or progress>=1 and string.format("LOCKED: \1  (%s)",eraserButton)
			or progress>0 and string.format("Locking %d%%: \1  (hold %s)",math.floor(progress*100),eraserButton) or nil
		lockInfo.Visible, lockInfo.Words.Text = headline==nil and mine~=nil, mine and mine:gsub("\1",function() return target end) or ""
		lockInfo.Words.TextColor3 = progress>=1 and Color3.fromRGB(200, 40, 20) or PaperUI.INK
		-- The target's rank badge before its name (NameLine), redrawn only when the line changes.
		local marked=mine and plane:GetAttribute("LockLevel") and mine:find("\1") and mine or nil
		if marked~=lockLine then
			lockLine=marked
			NameLine.draw(lockInfo.Words,marked and NameLine.parts(marked,{["\1"]={target,plane:GetAttribute("LockLevel"),plane:GetAttribute("LockPrestige")}}),640*.86)
		end
	end)
end
return HUD
