-- In-game desk quick menu, shown while your plane sits in its desk hangar (Alan's pick 2026-10-22: concept
-- assets/references/ui-concepts/desk-quick-menu-b.png). Pieces pinned round the screen edges with the new Hangar's
-- art, so the runway, the match strip (top middle) and the kill feed (top right) stay in view: top left the plane's
-- photo, name tape and a short stat sheet; down the left your five loadouts as small photos, or flipped over the six
-- presets; down the right the
-- service strips and Customize; bottom middle the hangar note and LAUNCH!.
-- Picking a build selects it and shows it on the photo; Full refold (or a fresh plane) flies it. Customize opens the
-- full Hangar's binder on it: builds only change at the desk (Alan 2026-10-17).
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage.FlyFightPaper
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local Aircraft = require(Root.Shared.Aircraft)
local Rules = require(Root.Shared.ServiceRules)
local Capsule = require(Root.Shared.Capsule)
local Builder = require(Root.Shared.BuilderModel)
local Assets = require(Root.Shared.UIAssets)
local Shelf, Desk = Assets.hangarShelf, Assets.deskMenu
local Hangar = require(script.Parent.Hangar)
local BuildStats = {}
for _, entry in Hangar.STATS do BuildStats[entry[1]] = entry end
local PaperUI = require(script.Parent.PaperUI)
local PlaneLooks = require(script.Parent.PlaneLooks)
local ScreenFit = require(script.Parent.ScreenFit)
local DeskHangar = {}


-- A camera framing a model in a ViewportFrame like the Hangar's cubbies: from above and behind, nose away and a
-- little to the side. room: camera distance as a share of "whole model just fits" (smaller = bigger plane).
-- tilt: the photo's turn in degrees; the camera rolls with it (a ViewportFrame itself can't turn).
local function frame(view, model, room, tilt)
	local camera = Instance.new("Camera")
	camera.FieldOfView, camera.Parent, view.CurrentCamera = 40, view, camera
	local box, size = model:GetBoundingBox()
	local distance = math.max(size.X, size.Z) / 2 * 1.1 / math.sin(math.rad(20)) * room
	camera.CFrame = CFrame.new(box.Position) * CFrame.Angles(0, 0.5, 0) * CFrame.Angles(-0.6, 0, 0) * CFrame.new(0, 0, distance)
		* CFrame.Angles(0, 0, math.rad(tilt))
end

local function viewport(parent, name, x, y, w, h)
	local view = Instance.new("ViewportFrame")
	view.Name, view.BackgroundTransparency = name, 1
	view.Position, view.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	view.Ambient, view.LightColor, view.LightDirection = Color3.fromRGB(140, 140, 150), Color3.fromRGB(255, 250, 235), Vector3.new(-0.6, -1, -0.4)
	view.Parent = parent
	return view
end

-- A fresh copy of a build's 3D plane in a view (the old one goes), wearing `skin` (the one you wear is on every build,
-- like the Hangar's shelf).
local function showBuild(view, loadout, room, tilt, skin)
	view:ClearAllChildren()
	local world = Instance.new("WorldModel")
	world.Parent = view
	local model = Instance.new("Model")
	model.Parent = world
	if Aircraft.build(model, loadout, Catalog, true) then frame(view, model, room, tilt) end
	if skin and skin ~= "" then model:SetAttribute("Skin", skin); PlaneLooks.dress(model) end
end

-- The photo piece's sky-blue picture area, as shares of the piece (measured on assets/ui/deskmenu/ready/photo.png).
local BLUE = { 41 / 464, 50 / 384, 422 / 464, 306 / 384 }
local BIG_TILT, BUILD_TILTS = -2, { -4, 3, -2, 4, -3 }
local PHOTO_Y = 56 -- the big photo's top in the left group (which starts 8 px down, level with the match strip)
-- The time capsule's box in the hangar: the plane's own scale; studs right of and ahead of the plane; its turn in degrees.
local BOX = { scale = 2.26, right = 24, ahead = 17, turn = 195, phoneRight = 16 } -- phoneRight: a phone's bigger desk buttons covered its padlock at 24

-- api = { flight(action) = FlightAction, round = RoundAction remote, feed = the kill feed's frame (FlightHUD) }
function DeskHangar.new(playerGui, api)
	-- Just pieces over the live game (Alan: you are still in the match, the quick menu is only pulled up).
	local layer = Instance.new("ScreenGui")
	layer.Name, layer.IgnoreGuiInset, layer.ResetOnSpawn, layer.DisplayOrder = "DeskHangar", true, false, 5 -- under the Menu button (6)
	layer.ZIndexBehavior, layer.Parent = Enum.ZIndexBehavior.Sibling, playerGui
	local cover = Instance.new("Frame")
	cover.Name, cover.Size, cover.BackgroundTransparency, cover.Visible, cover.Parent = "Cover", UDim2.fromScale(1, 1), 1, false, layer
	-- Three groups pinned to the screen's edges, drawn in 1920x1080 sheet pixels and scaled to fit the screen.
	local scales = {}
	local function panel(name, anchor, w, h)
		local group = Instance.new("Frame")
		group.Name, group.AnchorPoint, group.BackgroundTransparency, group.Size, group.Parent = name, anchor, 1, UDim2.fromOffset(w, h), cover
		local scale = Instance.new("UIScale")
		scale.Parent = group
		table.insert(scales, scale)
		return group
	end
	local left = panel("Left", Vector2.new(0, 0), 640, 1068)
	local right = panel("Right", Vector2.new(1, 0), 490, 642)
	local bottom = panel("Bottom", Vector2.new(0.5, 1), 760, 300)
	local rightUsed = 642 -- how far down the right-hand group's strips reach (set once they're made)
	local function fit()
		local view = workspace.CurrentCamera.ViewportSize
		local s = math.min(view.X / PaperUI.W, (view.Y - 12) / 1068)
		for _, scale in scales do scale.Scale = s end
		-- Level with the match strip, but the big photo stays under Roblox's top bar (its buttons sit there): on a
		-- phone the column shrinks a little to make room.
		local bar = GuiService.TopbarInset.Max.Y + ScreenFit.GAP
		local leftScale = math.min(s, (view.Y - 4 - bar) / (1068 - PHOTO_Y))
		left.UIScale.Scale = leftScale
		left.Position, bottom.Position = UDim2.fromOffset(16, math.max(8, bar - PHOTO_Y * leftScale)), UDim2.new(0.5, 0, 1, -12)
		-- The service strips sit at the bottom, Customize's bottom level with LAUNCH's (Alan 2026-12-04: down from under
		-- the kill feed, on a computer and a phone); they shrink if they'd reach up into the kill feed.
		local top = api.feed.AbsolutePosition.Y + api.feed.AbsoluteSize.Y - layer.AbsolutePosition.Y + ScreenFit.GAP
		local scale = math.min(s, (view.Y - 12 - top) / rightUsed)
		right.AnchorPoint, right.UIScale.Scale = Vector2.new(1, 1), scale
		right.Position = UDim2.new(1, -16, 1, -12 + (642 - rightUsed) * scale)
		-- The note and LAUNCH fit between the left strips and the right column (Alan 2026-12-14: on a phone they
		-- overlapped; LAUNCH and the note may be smaller): centred on the screen while they fit, slid and shrunk into
		-- the gap when they don't (16:9 phones).
		local from = 16 + (PaperUI.isPhone() and 646 or 526) * leftScale + ScreenFit.GAP * 2 -- the strips' right edge
		local to = view.X - 16 - 490 * scale - ScreenFit.GAP * 2 -- Customize's left edge
		local bottomScale = math.min(s, (to - from) / 760)
		local middle = math.clamp(view.X / 2, from + 380 * bottomScale, to - 380 * bottomScale)
		bottom.UIScale.Scale, bottom.Position = bottomScale, UDim2.new(0, middle, 1, -12)
	end
	ScreenFit.watch(fit)
	api.feed:GetPropertyChangedSignal("AbsolutePosition"):Connect(fit)
	api.feed:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	local image, words, button = PaperUI.image, PaperUI.words, PaperUI.button
	-- A turned group of pieces (a photo and its tape turn together); x, y, w, h like PaperUI.image.
	local function turned(name, x, y, w, h, rotation, parent)
		local group = Instance.new("Frame")
		group.Name, group.BackgroundTransparency, group.AnchorPoint = name, 1, Vector2.new(0.5, 0.5)
		group.Position, group.Size, group.Rotation, group.Parent = UDim2.fromOffset(x + w / 2, y + h / 2), UDim2.fromOffset(w, h), rotation, parent or left
		return group
	end
	local function centred(label, size)
		label.TextXAlignment, label.TextScaled = Enum.TextXAlignment.Center, true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize, cap.Parent = size, label
		return label
	end

	-- Top left: the plane's taped photo (just under Roblox's own buttons and the Menu button) with its name on masking
	-- tape, and beside it, its top level with the photo's (Alan 2026-10-24, every screen), the short stat sheet.
	image(left, "Photo", Desk.photo, 0, PHOTO_Y, 300, 250, BIG_TILT).ScaleType = Enum.ScaleType.Stretch
	local planeView = viewport(left, "Plane", 300 * BLUE[1], PHOTO_Y + 250 * BLUE[2], 300 * (BLUE[3] - BLUE[1]), 250 * (BLUE[4] - BLUE[2]))
	local notYet = PaperUI.phone(words(left, "NotFlyingYet", "", 30, PHOTO_Y + 36, 240, 26, 24), { TextSize = 40 })
	notYet.TextXAlignment, notYet.TextColor3 = Enum.TextXAlignment.Center, Color3.fromRGB(190, 35, 30)
	local tape = turned("NameTape", 25, PHOTO_Y + 204, 250, 48, BIG_TILT)
	local tapeArt = image(tape, "Tape", Assets.ingame.tapeLabel, 0, 0, 250, 48) -- (pictures keep their own shape)
	local name = centred(words(tape, "BuildName", "", 30, 10, 190, 28, 26), 26) -- on the tape (drawn 250 x 34)
	-- Phones: the photo's whole width of tape, the name as big as the skin names (Alan 2026-12-14: it was 8 points).
	PaperUI.phone(tape, { Position = UDim2.fromOffset(150, PHOTO_Y + 226), Size = UDim2.fromOffset(310, 64) })
	PaperUI.phone(tapeArt, { Position = UDim2.fromOffset(155, 32), Size = UDim2.fromOffset(310, 64) })
	PaperUI.phone(name, { Position = UDim2.fromOffset(25, 9), Size = UDim2.fromOffset(260, 46) })
	PaperUI.phone(name.UITextSizeConstraint, { MaxTextSize = 46 })

	-- Health, Lift and Boost show what is left now; Speed shows the build (Alan 2026-10-22: these four, no turning
	-- or weight here; Customize has the full sheet). Rows sit clear of the paper's binder holes and edges.
	-- The sheet in a frame of its own so a phone draws it half again bigger (Alan 2026-12-14: its words were 8 points
	-- there; the skin names' 14 is the aim). The phone's four strips below sit lower to make room.
	local statsCard = Instance.new("Frame")
	statsCard.Name, statsCard.BackgroundTransparency, statsCard.Parent = "StatsCard", 1, left
	statsCard.Position, statsCard.Size = UDim2.fromOffset(296, PHOTO_Y), UDim2.fromOffset(324, 330)
	local statsGrow = Instance.new("UIScale")
	statsGrow.Parent = statsCard
	PaperUI.phone(statsGrow, { Scale = 1.5 })
	local statsPaper = image(statsCard, "StatsSheet", Shelf.statsPaper, 0, 0, 324, 330, 1)
	statsPaper.ScaleType = Enum.ScaleType.Stretch
	ScreenFit.atSide(statsPaper) -- (notes over the game keep right of the photo and stats: Alan 2026-12-04, the match tip sat on them)
	local statsPieces = { statsPaper } -- (hidden while the vote's cards lie over them, every screen: Alan 2026-12-05)
	local speed = BuildStats.Speed
	local colours = Hangar.STAT_COLOURS
	local rows = {
		{ "Health", colours.Health, function(p) return p:GetAttribute("Health") or 0, p:GetAttribute("MaxHealth") or 1 end },
		{ "Speed", colours.Speed, function(p)
			return speed[4]({ speed = p:GetAttribute("Speed") or speed[5] }) - speed[5], speed[6] - speed[5]
		end, least = 1 }, -- like the Hangar, a build stat shows at least one box
		{ "Lift", colours.Lift, function(p) return p:GetAttribute("Lift") or 0, p:GetAttribute("LiftMax") or 90 end },
		{ "Boost", colours.Swerve, function(p) return p:GetAttribute("Boost") or 0, p:GetAttribute("BoostMax") or 0 end },
	}
	for i, row in rows do
		local y = 66 + (i - 1) * 56
		-- The label at its own shape (313 x 90), the name inside its paper (Alan 2026-11-09: names filled the strip).
		local strip = image(statsCard, row[1] .. "Row", Shelf.statLabel, 44, y + 10, 125, 36)
		strip.ImageColor3 = row[2]
		local label = centred(words(statsCard, row[1] .. "Name", row[1], 52, y + 14, 109, 28, 25), 25)
		PaperUI.phone(label, { Position = UDim2.fromOffset(52, y + 12), Size = UDim2.fromOffset(109, 32) })
		PaperUI.phone(label.UITextSizeConstraint, { MaxTextSize = 32 })
		table.insert(statsPieces, strip)
		table.insert(statsPieces, label)
		row.cells = {}
		for k = 1, 5 do
			row.cells[k] = image(statsCard, row[1] .. "Box" .. k, Shelf.statBoxEmpty, 178 + (k - 1) * 26, y + 16, 24, 24)
			row.cells[k].ImageColor3 = row[2]
			table.insert(statsPieces, row.cells[k])
		end
	end

	-- Bottom middle: the hangar note on masking tape, and a big LAUNCH! on bright green paper (Alan 2026-10-22).
	-- The tape at its own shape (984 x 134), big enough for two lines inside its torn ends (Alan 2026-11-09).
	local notePaper = image(bottom, "NotePaper", Assets.ingame.tapeLabel, 13, -10, 734, 100)
	local note = centred(words(bottom, "Note", "", 78, 4, 604, 72, 28), 28)
	note.TextWrapped = true
	-- Phones: a taller tape (reaching up over the runway) so the note reads at about 12 points; no wider than LAUNCH,
	-- and LAUNCH a little smaller (Alan 2026-12-14: neither needs to be as big; they overlapped the strips).
	PaperUI.phone(notePaper, { Position = UDim2.fromOffset(380, 30), Size = UDim2.fromOffset(760, 120) })
	PaperUI.phone(note, { Position = UDim2.fromOffset(35, -16), Size = UDim2.fromOffset(690, 92) })
	PaperUI.phone(note.UITextSizeConstraint, { MaxTextSize = 40 })
	local launch = button(bottom, "Launch", Desk.launch, "LAUNCH!", 0, 72, 760, 228, -1, function() api.flight("launch") end, 120)
	PaperUI.phone(launch, { Position = UDim2.fromOffset(380, 201), Size = UDim2.fromOffset(660, 198) })
	PaperUI.phone(launch.Label, { TextSize = 104 })

	-- Down the right: the service strips, then Customize (the Hangar's orange). Alan 2026-10-22: the column curves.
	-- No Refill Lift strip: landing fills Lift and Boost by itself (Alan 2026-11-06).
	local service = function(kind) return function() api.round:FireServer("service", kind) end end
	local REFOLD = "Full refold - " .. PaperUI.commas(require(Root.Generated.Gameplay).service.full_refold_paper) .. " Paper"
	local buttons = {}
	local top = 0
	for _, entry in {
		{ "Repair", "Repair", Desk.stripGreen, service("repair"), 450, 106, 1, 48 }, -- (strips at their own shape: 4.24 x 1)
		{ "Fresh", "Fresh plane", Desk.stripYellow, function() api.flight("fresh") end, 410, 97, -1, 46 },
		{ "Refold", REFOLD, Desk.stripRed, function()
			-- Spending Paper asks once: the first click turns the strip into a question for 3 seconds.
			local text = buttons.Refold.Label
			if text.Text ~= "Sure? Click again" then
				text.Text = "Sure? Click again"
				task.delay(3, function() text.Text = REFOLD end)
				return
			end
			text.Text = REFOLD
			service("refold")()
		end, 450, 106, 1.5, 38 },
		{ "Customize", "Customize", Shelf.buttonOrange, function()
			Root:SetAttribute("HangarEdited", true)
			require(script.Parent.MenuController).show("hangar", true, "customize")
		end, 490, 138, -1, 62 }, -- (the orange paper's own shape: 3.56 x 1)
	} do
		local key, label, art, click, w, h, rotation, size = table.unpack(entry)
		local strip = button(right, key, art, label, 490 - w, top, w, h, rotation, click, size)
		-- Pinned at both top corners with the kill feed's pins (Alan 2026-10-22: tape took too much attention); a pin
		-- keeps its size on every strip and when the strip grows under the mouse.
		for _, side in { 0, 1 } do
			local pin = image(strip, "Pin", art == Desk.stripRed and Assets.hud.pinBlue or Assets.hud.pinRed, 0, 0, 30, 30) -- the kill feed's size
			pin.Position = UDim2.new(side, side == 0 and 30 or -30, 0, 24)
		end
		buttons[key] = strip
		top += h + 18
	end
	local customize = buttons.Customize
	rightUsed = top - 18
	fit()
	PaperUI.phone(buttons.Refold.Label, { TextSize = 44 })
	-- Customize wiggles until a new player has used it once (Alan 2026-10-17).
	if not Root:GetAttribute("HangarEdited") then
		local wiggle = TweenService:Create(customize, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Rotation = -3 })
		wiggle:Play()
		Root:GetAttributeChangedSignal("HangarEdited"):Once(function() wiggle:Cancel(); customize.Rotation = -1 end)
	end

	-- Down the left, on a strip of cork: your five builds as small taped photos with their names, each turned a little
	-- (Alan 2026-10-22: photos taped to a board); the picked one has the yellow crayon outline.
	local corkY = PHOTO_Y + 262
	local cork = image(left, "Cork", Desk.corkStrip, 0, corkY, 214, 1068 - corkY)
	cork.ScaleType, cork.ImageColor3 = Enum.ScaleType.Stretch, Color3.fromRGB(240, 225, 210)
	local preset, presets, shownPresets, picked = Players.LocalPlayer:GetAttribute("SelectedPreset") or 1, nil, nil, -9
	local worn -- the skin your plane wears (Studio's dev try-on first), on every photo
	-- One board of photos on the cork: rows of `count` (six presets take smaller photos), pick(i) on a tap.
	local function photoBoard(boardName, count, pick)
		local group = Instance.new("Frame")
		group.Name, group.BackgroundTransparency, group.Size, group.Parent = boardName, 1, left.Size, left
		local k = math.min(1, 730 / (count * 146))
		local slots = {}
		for i = 1, count do
			local y = corkY + 12 + (i - 1) * 146 * k
			local tilt = BUILD_TILTS[(i - 1) % 5 + 1]
			local x, w, h = 107 - 88 * k, 176 * k, 146 * k
			local back = turned("BuildPhoto" .. i, x, y, w, h, tilt, group)
			image(back, "Photo", Desk.photo, 0, 0, w, h).ScaleType = Enum.ScaleType.Stretch
			local view = viewport(group, "BuildPlane" .. i, x + w * BLUE[1], y + h * BLUE[2], w * (BLUE[3] - BLUE[1]), h * (BLUE[4] - BLUE[2]))
			local front = turned("BuildTag" .. i, x, y, w, h, tilt, group)
			local tape = image(front, "Tape", Assets.ingame.tapeLabel, 5 * k, 112 * k, 166 * k, 34 * k)
			local tag = centred(PaperUI.loud(words(front, "Name", "", 22 * k, 119 * k, 132 * k, 20 * k, 18)), 18) -- on the tape (drawn 166 x 23)
			-- Phones (Alan 2026-12-14: the names were 6 points, the presets' 4): tape the cork's whole width (the tape
			-- keeps its shape: drawn 214 x 29), the name as big as its letters fit on it. A locked preset's "level 5"
			-- goes on a second tape under the first.
			PaperUI.phone(tape, { Position = UDim2.fromOffset(w / 2, h - 18), Size = UDim2.fromOffset(214, 29) })
			PaperUI.phone(tag, { Position = UDim2.fromOffset(w / 2 - 100, h - 39), Size = UDim2.fromOffset(200, 44) })
			PaperUI.phone(tag.UITextSizeConstraint, { MaxTextSize = 44 })
			local second = image(front, "Second", Assets.ingame.tapeLabel, w / 2 - 107, h - 30, 214, 29)
			centred(PaperUI.loud(words(second, "Words", "", 7, -6, 200, 44, 44)), 44)
			second.Visible = false
			local outline = image(front, "Picked", Shelf.outline, -4, -4, w + 8, h + 8)
			outline.ScaleType, outline.SliceCenter, outline.SliceScale = Enum.ScaleType.Slice, Rect.new(48, 48, 432, 432), 0.4
			local hit = Instance.new("TextButton")
			hit.Name, hit.Text, hit.BackgroundTransparency = "Pick", "", 1
			hit.Size, hit.Parent = UDim2.fromScale(1, 1), front
			hit.Activated:Connect(function() pick(i) end)
			slots[i] = { view = view, tag = tag, tape = tape, second = second, outline = outline, tilt = tilt, h = h, w = w }
		end
		return group, slots
	end
	local loadoutBoard, slots = photoBoard("Loadouts", 5, function(i)
		preset = i; api.round:FireServer("selectPreset", i); picked = os.clock()
	end)
	local classes = Catalog:classes()
	local function locked(class) return (Players.LocalPlayer:GetAttribute("Level") or 1) < class.min_level end
	local presetBoard, classSlots = photoBoard("Presets", #classes, function(i)
		if locked(classes[i]) then return end
		api.round:FireServer("selectClass", classes[i].id); picked = os.clock()
	end)
	presetBoard.Visible = false
	local function showClasses()
		for i, slot in classSlots do
			local shut = locked(classes[i])
			local level = classes[i].min_level
			slot.tag.Text = shut and ("Unlocks at level " .. level) or classes[i].name
			-- Phones: "Unlocks at" on the first tape, lifted, "level 5" on the second.
			local two = shut and PaperUI.isPhone()
			slot.second.Visible, slot.second.Words.Text = two, "level " .. level
			if two then slot.tag.Text = "Unlocks at" end
			if PaperUI.isPhone() then
				local y = slot.h - (two and 46 or 18)
				slot.tape.Position, slot.tag.Position = UDim2.fromOffset(slot.w / 2, y), UDim2.fromOffset(slot.w / 2 - 100, y - 21)
			end
			slot.view.ImageColor3 = shut and Color3.fromRGB(70, 70, 80) or Color3.new(1, 1, 1)
			if not slot.drawn then
				slot.drawn = true
				showBuild(slot.view, Catalog:classLoadout(classes[i].id, 50), 0.85, slot.tilt, worn)
			end
		end
	end
	Players.LocalPlayer:GetAttributeChangedSignal("Level"):Connect(function() if presetBoard.Visible then showClasses() end end)
	-- Beside the cork: flips it over between your loadouts and the presets (Alan 2026-11-06). The cork turns edge-on and
	-- back; the new photos go up when it's flat again. A phone gets a bigger button (a 44-point tap).
	local onPresets, flipping = false, false
	local switch
	local function setBoard(toPresets)
		onPresets = toPresets
		if toPresets then showClasses() end
		loadoutBoard.Visible, presetBoard.Visible = not toPresets, toPresets
		switch.Label.Text = toPresets and "Switch to loadouts" or "Switch to presets"
	end
	switch = button(left, "SwitchBoard", Shelf.buttonOrange, "Switch to presets", 226, 400, 300, 96, -1, function()
		if flipping then return end
		flipping = true
		local toPresets = not onPresets
		local wide, tall = cork.Size.X.Offset, cork.Size.Y.Offset
		loadoutBoard.Visible, presetBoard.Visible = false, false
		local turn = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local out = TweenService:Create(cork, turn, { Size = UDim2.fromOffset(0, tall) })
		out:Play()
		out.Completed:Wait()
		local home = TweenService:Create(cork, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(wide, tall) })
		home:Play()
		home.Completed:Wait()
		setBoard(toPresets)
		flipping = false
	end, 34)
	-- Phones: the four strips bigger and closer (Alan 2026-12-04: "too much space" between them): each paper fills its
	-- tap, 112 tall (about 41 points), with a sliver of 12 between them so a tap never presses the next one.
	PaperUI.phone(switch, { Size = UDim2.fromOffset(420, 112), Position = UDim2.fromOffset(436, 618) })
	PaperUI.phone(switch.Label, { TextSize = 46 })
	-- Rewards (Alan 2026-11-28): between the switch and Missions. Opens the Treasure Map over the desk; a red "!" hops on
	-- it while a prize waits there. Green, the colour of the map's Collect all and the Missions' Claim.
	local rewards = button(left, "Rewards", Assets.hangar.buttonGreen, "Rewards", 226, 490, 300, 96, 1, function()
		require(script.Parent.MenuController).show("playtime", true)
	end, 36)
	-- (Position is a strip's centre: 124 apart on a phone, the taps never overlapping; 2026-11-29 boxes 140 tall only
	-- 100 apart overlapped, and Switch and Rewards pressed the strip below.)
	PaperUI.phone(rewards, { Size = UDim2.fromOffset(420, 112), Position = UDim2.fromOffset(436, 742) })
	PaperUI.phone(rewards.Label, { TextSize = 46 })
	require(script.Parent.TreasureMap).notify(rewards, 44, 64)
	-- Missions (Alan 2026-12-04): the strip opens the Mission Planner over the game, on a PC as on a phone (the
	-- drop-down list it used to open on a PC is gone). Cream, so it doesn't read as the orange switch.
	local missionsStrip = button(left, "Missions", Assets.unlock.buttonCream, "Missions", 226, 580, 300, 96, -1, function()
		require(script.Parent.MenuController).show("missions", true)
	end, 36)
	PaperUI.phone(missionsStrip, { Size = UDim2.fromOffset(420, 112), Position = UDim2.fromOffset(436, 866) })
	PaperUI.phone(missionsStrip.Label, { TextSize = 46 })
	-- A red "!" on the strip's corner while a mission is waiting to be claimed (a shape and a word, not colour alone).
	local missionsFlag = PaperUI.bang(missionsStrip, 44, 64)
	missionsFlag.Visible = false
	-- Invite friends (Alan 2026-11-30, docs/decisions/2026-11-30-bring-friends.md): under Missions, Roblox's invite
	-- window. The cream strip tinted sky blue, a colour of its own. Hidden where Roblox says you can't invite (Studio
	-- shows it so it can be checked). The Missions list drops down over it.
	local invite = button(left, "Invite", Assets.unlock.buttonCream, "Invite friends", 226, 670, 300, 96, 1, require(script.Parent.InviteFriends).invite, 36)
	invite.ImageColor3, invite.Visible = Color3.fromRGB(165, 205, 255), false
	PaperUI.phone(invite, { Size = UDim2.fromOffset(420, 112), Position = UDim2.fromOffset(436, 990) })
	PaperUI.phone(invite.Label, { TextSize = 46 })
	task.spawn(function() invite.Visible = require(script.Parent.InviteFriends).canInvite() or game:GetService("RunService"):IsStudio() end)
	-- A preset picked in the Hangar shows here too.
	Players.LocalPlayer:GetAttributeChangedSignal("SelectedClass"):Connect(function()
		if not flipping and (Players.LocalPlayer:GetAttribute("SelectedClass") ~= nil) ~= onPresets then setBoard(not onPresets) end
	end)
	PaperUI.popIn(cover, { buttons.Repair, buttons.Fresh, buttons.Refold, customize, launch })
	-- A first visit's arrows (FirstVisit): Switch to presets, then Fighter's photo, then LAUNCH.
	local fighter
	for i, class in classes do if class.id == "fighter" then fighter = presetBoard:FindFirstChild("BuildPhoto" .. i) end end
	require(script.Parent.FirstVisit).desk({ cover = cover, switch = switch, presets = presetBoard, fighter = fighter, launch = launch })
	Players.LocalPlayer:GetAttributeChangedSignal("SelectedPreset"):Connect(function()
		preset = Players.LocalPlayer:GetAttribute("SelectedPreset") or 1
	end)

	local function showPresets(list)
		presets = list
		local key = HttpService:JSONEncode(presets) .. tostring(worn)
		if key == shownPresets then return end
		shownPresets = key
		for i, slot in slots do
			local build = presets[i]
			slot.tag.Text = build and build.name or ("Loadout " .. i)
			if build and build.loadout then showBuild(slot.view, build.loadout, 0.85, slot.tilt, worn) else slot.view:ClearAllChildren() end
		end
	end
	-- The earned time capsule (shared/Capsule; docs/decisions/2026-12-12-time-capsule.md): the sealed box, the sword
	-- leaning on it, stands in this desk's own hangar, right of the plane and a little ahead, its padlock to the desk
	-- camera. Only its owner sees it (made here, never on the server), and nothing can hit it.
	local earned, box, boxAt = false, nil, nil
	local function showBox(plane)
		local body = plane and plane:FindFirstChild("Root")
		if not earned or not body then
			if box then box:Destroy(); box, boxAt = nil, nil end
			return
		end
		if plane:GetAttribute("State") ~= "DESK" or (boxAt and (boxAt - body.Position).Magnitude < 1) then return end
		local source = Root:FindFirstChild("Assets") and Root.Assets:FindFirstChild("TimeCapsule")
		if not source then return end
		if not box then
			box = source:Clone()
			box:ScaleTo(BOX.scale)
			for _, part in box:GetDescendants() do if part:IsA("BasePart") then part.CanQuery, part.CanTouch = false, false end end
			box.Parent = workspace
		end
		boxAt = body.Position
		local _, yaw = body.CFrame:ToOrientation()
		local spot = (CFrame.new(body.Position) * CFrame.Angles(0, yaw, 0) * CFrame.new(PaperUI.isPhone() and BOX.phoneRight or BOX.right, 0, -BOX.ahead)).Position
		local ignore = RaycastParams.new()
		ignore.FilterDescendantsInstances = { plane, box }
		local floor = workspace:Raycast(spot + Vector3.yAxis * 4, Vector3.yAxis * -40, ignore)
		local _, size = box:GetBoundingBox()
		box:PivotTo(CFrame.new(spot.X, (floor and floor.Position.Y or spot.Y) + size.Y / 2, spot.Z) * CFrame.Angles(0, yaw + math.rad(BOX.turn), 0))
	end
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
		earned = profile ~= nil and Capsule.earned(profile.capsule)
		if profile and profile.presets then showPresets(profile.presets) end
		if profile and profile.missions then missionsFlag.Visible = require(script.Parent.MissionsScreen).ready(profile.missions) end
	end)

	-- What the next refold flies: the picked class, or the picked build.
	local function picked_()
		local class = Players.LocalPlayer:GetAttribute("SelectedClass")
		return class and Catalog:classById(class) or presets and presets[preset]
	end
	-- The picked build when it isn't the one you fly: its model, and its stats read like a fresh plane's.
	local function pickedBuild(plane)
		local class = Players.LocalPlayer:GetAttribute("SelectedClass")
		local build = picked_()
		local loadout = class and Catalog:classLoadout(class, 50) or build and build.loadout
		local ok, flying = pcall(HttpService.JSONDecode, HttpService, plane:GetAttribute("LoadoutData") or "")
		if not loadout or not ok or Builder.equal(loadout, flying) then return nil end
		local stats = Catalog:deriveStats(loadout)
		if not stats then return nil end
		local utility = loadout.utility and Catalog:get(loadout.utility)
		local boost = utility and utility.boost_seconds or 0
		local values = { Health = stats.health, MaxHealth = stats.health, Lift = stats.lift, LiftMax = stats.lift, Speed = stats.speed,
			Boost = boost, BoostMax = boost }
		return loadout, { GetAttribute = function(_, key) return values[key] end }
	end

	-- The live plane: a copy of what your plane looks like now, rebuilt when its parts change.
	local shownPlane, shownCount
	local function showPlane(plane)
		local loadout = pickedBuild(plane)
		if loadout then
			local key = HttpService:JSONEncode(loadout) .. tostring(worn)
			if shownPlane == key then return end
			shownPlane = key
			showBuild(planeView, loadout, 0.75, BIG_TILT, worn)
			return
		end
		local appearance = plane:FindFirstChild("Appearance")
		local body = plane:FindFirstChild("Root")
		if not appearance or not body then return end
		-- Parts can arrive from the server a frame or two after the model (Alan 2026-10-24: the photo was missing a
		-- wing), so a new part count rebuilds it.
		local count = #appearance:GetChildren()
		if appearance == shownPlane and count == shownCount then return end
		shownPlane, shownCount = appearance, count
		planeView:ClearAllChildren()
		local world = Instance.new("WorldModel")
		world.Parent = planeView
		local model = Instance.new("Model")
		model.Parent = world
		for _, part in appearance:GetChildren() do
			-- Under a shape skin the real body, wings and guns hide (SkinShapes): only the skin's pieces go in the photo.
			if part:IsA("BasePart") and not part:GetAttribute("SkinHidden") then
				local copy = part:Clone()
				copy:ClearAllChildren()
				for _, look in part:GetChildren() do if look:IsA("SurfaceAppearance") or look:IsA("Decal") or look:IsA("DataModelMesh") then look:Clone().Parent = copy end end -- (DataModelMesh: the Noob Blade's round head and old tools)
				copy.Anchored, copy.CFrame, copy.Parent = true, body.CFrame:ToObjectSpace(part.CFrame), model
			end
		end
		frame(planeView, model, 0.75, BIG_TILT)
	end

	local self = {}
	local BUSY = { refold = "Folding...", repair = "Taping...", refill = "Refilling..." } -- the plane's Service (server DeskService)
	local lastMessage, messageAt = nil, -9 -- service results ("Service complete", "You need N Paper") show for 4 s
	-- Called by the HUD every 0.1 s: shown while the plane is in its hangar.
	function self.update(plane, visible)
		showBox(plane)
		cover.Visible = visible
		if not visible then shownPlane = nil; return end
		local skin = PlaneLooks.devSkin
		if skin == nil then skin = plane:GetAttribute("Skin") end
		if skin ~= worn then
			worn = skin
			for _, slot in classSlots do slot.drawn = nil end
			if presets then showPresets(presets) end
			if presetBoard.Visible then showClasses() end
		end
		showPlane(plane)
		local loadout, pickedStats = pickedBuild(plane)
		local build = picked_()
		name.Text = build and build.name or ""
		notYet.Text = loadout and "Not flying yet" or ""
		local class = Players.LocalPlayer:GetAttribute("SelectedClass")
		for i, slot in slots do slot.outline.Visible = i == preset and not class end
		for i, slot in classSlots do slot.outline.Visible = classes[i].id == class end
		switch.Visible = not Root:GetAttribute("TutorialOpen")
		for _, piece in statsPieces do piece.Visible = not Root:GetAttribute("VoteOpen") end
		for _, row in rows do
			local value, max = row[3](pickedStats or plane)
			local cells = math.max(row.least or 0, max > 0 and math.ceil(math.clamp(value / max, 0, 1) * 5) or 0)
			for k = 1, 5 do row.cells[k].Image = k <= cells and Shelf.statBox or Shelf.statBoxEmpty end
		end
		local remaining = plane:GetAttribute("ProtectionRemaining") or 120
		local repair = Rules.repair(plane:GetAttribute("OriginalHealth"), plane:GetAttribute("MaxHealth"), plane:GetAttribute("Health"))
		-- While the desk is busy LAUNCH does nothing (the server refuses it): greyed, and its word says why (item 9's rule).
		-- (Refolding: the plane is still pressing flat or springing up on this screen, RefoldShow; LAUNCH waits for it)
		-- (Readying: LAUNCH was pressed and goes by itself once your kid is in the chair, LaunchThrow)
		local busy = plane:GetAttribute("ServiceBusy") and BUSY[plane:GetAttribute("Service")] or Root:GetAttribute("Refolding") and BUSY.refold
			or Root:GetAttribute("Readying") and "Get ready..."
		launch.Label.Text, launch.ImageColor3 = busy or "LAUNCH!", busy and Color3.fromRGB(175, 170, 165) or Color3.new(1, 1, 1)
		local message = plane:GetAttribute("Message")
		if message ~= lastMessage then lastMessage, messageAt = message, os.clock() end
		note.Text = (plane:GetAttribute("ServiceBusy") or os.clock() - messageAt < 4) and message and message ~= "" and message
			or os.clock() - picked < 4 and string.format(loadout and "%s picked: Fresh plane or Full refold flies it." or "%s is on your desk.", build and build.name or "Loadout")
			or remaining <= 0 and "Hangar safety used up: back after 2 minutes out, or with a kill."
			or string.format("Safe in the hangar: %.0fs. Repair leaves %.0f max health. A fresh plane ends your streak.", remaining, repair and repair.lifeMaxHealth or 0)
		-- The note steps away for a repair or a refill: it covered half the plane on a phone, and LAUNCH says the same (DeskCare).
		local job = plane:GetAttribute("ServiceBusy") and plane:GetAttribute("Service")
		note.Visible = job ~= "repair" and job ~= "refill"
		notePaper.Visible = note.Visible
		note.TextColor3 = remaining <= 10 and Color3.fromRGB(200, 40, 30) or remaining <= 30 and Color3.fromRGB(200, 110, 20) or PaperUI.INK
	end
	self.sheet = cover
	return self
end

return DeskHangar
