-- A friend's invite chest waiting (Alan 2026-11-30, pick B: docs/decisions/2026-11-30-bring-friends.md). While it
-- waits for the player's first real match it sits taped shut on the main menu board, in the top-left drawing's place,
-- with a "From Sam" tag; tapping it shows the note again. On their first arrival a sticky note says who invited them and
-- how to open it, with the chest big beside it; "Let's fly!" sends the chest to its spot on the board, then the tutorial
-- question comes (Tutorial waits for Welcome to clear). When it's earned, the gift plane brings it (GiftMoment).
-- The server sets the player attributes InviteChest (the friend's name), InviteFace (their user id) and Welcome
-- (RoundRuntime:inviteChest). Studio: set them on your player in Play to see it.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ChestArtwork = require(script.Parent.ChestArtwork)
local InviteWelcome = {}
local TAG_SLICE = Rect.new(96, 40, 416, 120) -- tutorial tag.png (512x160), as Tutorial slices it

-- The taped-shut chest with its tag, drawn in a 400 x 400 box (UIScale sizes it): returns the box and its tag words.
local function chest(parent, name)
	local box = Instance.new("Frame")
	box.Name, box.BackgroundTransparency, box.AnchorPoint, box.Size, box.Parent = name, 1, Vector2.new(0.5, 0.5), UDim2.fromOffset(400, 400), parent
	local scale = Instance.new("UIScale")
	scale.Parent = box
	ChestArtwork.picture(PaperUI.image(box, "Chest", "", 0, 0, 400, 400), { id = "paper" })
	-- Two strips of masking tape across the clasp: it's shut until the match is played.
	for i, turn in { -32, 38 } do
		local tape = PaperUI.image(box, "Tape" .. i, Assets.ingame.tapeLabel, 238 - 150, 222 - 21, 300, 41, turn)
		tape.ScaleType, tape.ImageColor3 = Enum.ScaleType.Stretch, Color3.fromRGB(225, 205, 165) -- (darker than the chest's paper)
	end
	PaperUI.image(box, "Pin", Assets.hud.pinRed, 176, 44, 44, 44) -- pinned to the board like the drawings
	local tag = PaperUI.image(box, "Tag", Assets.tutorial.tag, 50, 300, 300, 108, 4) -- (under the chest, centred)
	tag.ScaleType, tag.SliceCenter, tag.SliceScale = Enum.ScaleType.Slice, TAG_SLICE, 0.45
	local from = PaperUI.loud(PaperUI.words(tag, "From", "", 0, 14, 300, 44, 38))
	local left = PaperUI.words(tag, "Left", "One match opens it", 0, 56, 300, 36, 38) -- (not "1": it reads as "I" in this hand)
	for _, w in { from, left } do w.TextXAlignment = Enum.TextXAlignment.Center end
	return box, tag, from, left
end

-- The tag grows to its words (words never shrink: design-theory 3.3); bigger words on a phone, where the board is drawn
-- at about a third (40 is about 14 points there).
local function fitTag(tag, from, left)
	local phone = PaperUI.isPhone()
	local a, b, h = phone and 48 or 38, phone and 48 or 38, phone and 140 or 116
	from.TextSize, left.TextSize = a, b
	from.Position, left.Position = UDim2.fromOffset(0, phone and 14 or 12), UDim2.fromOffset(0, phone and 72 or 58)
	task.spawn(function()
		local width = 0
		for _, w in { from, left } do
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = w.Text, w.FontFace, w.TextSize, 100000
			local ok, bounds = pcall(game:GetService("TextService").GetTextBoundsAsync, game:GetService("TextService"), params)
			if ok then width = math.max(width, bounds.X) end
		end
		width = math.max(300, width + 90)
		tag.Size = UDim2.fromOffset(width, h)
		from.Size, left.Size = UDim2.fromOffset(width, a + 8), UDim2.fromOffset(width, b + 8)
	end)
end

function InviteWelcome.start(board)
	local player = Players.LocalPlayer
	local drawing = board.frame:FindFirstChild("Drawing1", true)
	-- On the board, in the drawing's place.
	local pinned, pinnedTag, pinnedFrom, pinnedLeft = chest(drawing.Parent, "InviteChest")
	pinned.Position, pinned.Rotation, pinned.UIScale.Scale = drawing.Position, drawing.Rotation, 0.95
	PaperUI.phone(pinned, { Position = drawing.Position - UDim2.fromOffset(0, 45) }) -- (its phone tag is taller: clear of the invite note)
	local again = Instance.new("TextButton")
	again.Name, again.Text, again.BackgroundTransparency, again.Size, again.Parent = "Again", "", 1, UDim2.fromScale(1, 1), pinned

	-- The note, over the board.
	local cover, sheet = PaperUI.screen(player:WaitForChild("PlayerGui"), "InviteWelcome", {})
	cover.Active = true -- (a tap beside its papers stops here)
	cover.Parent.DisplayOrder = 11 -- (over the board, under nothing else)
	-- The sticky note sliced so it can be taller than its picture without stretching its tape or peeled corner.
	local note = PaperUI.image(sheet, "Note", Assets.ingame.stickyWide, 150, 570, 1210, 470)
	note.ScaleType, note.SliceCenter, note.SliceScale = Enum.ScaleType.Slice, Rect.new(120, 120, 880, 280), 1210 / 1024
	local face = PaperUI.image(note, "Face", "", 165, 192, 170, 170) -- (face and words centred as one: even room each side)
	local round = Instance.new("UICorner")
	round.CornerRadius, round.Parent = UDim.new(0.5, 0), face
	face.BackgroundColor3, face.BackgroundTransparency = Color3.fromRGB(240, 225, 208), 0
	local title = PaperUI.loud(PaperUI.words(note, "Title", "", 365, 137, 680, 70, 64))
	-- (Alan's approved words, 2026-11-30)
	local line = PaperUI.words(note, "Line", "Fly and fight one whole match and this is yours!", 365, 210, 680, 104, 46)
	line.TextWrapped = true
	for _, w in { title, line } do w.TextXAlignment = Enum.TextXAlignment.Center end
	PaperUI.fitWords(title, function() return title.Size.X.Offset end) -- (only a very long name gets smaller)
	local big, bigTag, bigFrom, bigLeft = chest(sheet, "Chest")
	-- PC: the chest on the right, its pin clear of the strips' words. Phones (the board drawn at about a third): words
	-- about 1.5 times the PC ones (title 92, line 66 on two lines, button 72), the note taller, the chest beside it.
	PaperUI.phone(note, { Size = UDim2.fromOffset(1210, 570), Position = UDim2.fromOffset(700, 765) })
	PaperUI.phone(face, { Size = UDim2.fromOffset(200, 200), Position = UDim2.fromOffset(150, 340) })
	PaperUI.phone(title, { TextSize = 92, Position = UDim2.fromOffset(270, 140), Size = UDim2.fromOffset(900, 96) })
	PaperUI.phone(line, { TextSize = 66, Position = UDim2.fromOffset(420, 238), Size = UDim2.fromOffset(600, 150) }) -- (breaks after "match")
	local home, homeScale
	PaperUI.onPhone(function(phone)
		home, homeScale = phone and UDim2.fromOffset(1565, 690) or UDim2.fromOffset(1580, 770), phone and 0.85 or 1.05
		fitTag(pinnedTag, pinnedFrom, pinnedLeft); fitTag(bigTag, bigFrom, bigLeft)
	end)
	big.Position, big.Rotation, big.UIScale.Scale = home, 4, homeScale

	local showing = false
	local function close(fly)
		if not showing then return end
		showing = false
		player:SetAttribute("Welcome", nil) -- (on this screen only: Tutorial asks its question now)
		note.Visible = false
		if not fly then cover.Visible = false; return end
		-- The chest flies to its place on the board, getting smaller, then the board's own one takes over.
		local info = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
		cover.BackgroundTransparency = 1
		TweenService:Create(big, info, { Position = pinned.Position, Rotation = pinned.Rotation }):Play()
		local shrink = TweenService:Create(big.UIScale, info, { Scale = pinned.UIScale.Scale })
		shrink:Play()
		shrink.Completed:Wait()
		cover.Visible = false
	end
	local go = PaperUI.button(note, "Go", Assets.mainmenu.strip.green, "Let's fly!", 540, 328, 330, 96, -1, function() close(true) end, 50)
	go.ZIndex = note.ZIndex + 1
	PaperUI.phone(go, { Size = UDim2.fromOffset(420, 120), Position = UDim2.fromOffset(705, 455) })
	PaperUI.phone(go.Label, { TextSize = 72 })

	local function refresh()
		local name = player:GetAttribute("InviteChest")
		local id = player:GetAttribute("InviteFace")
		pinned.Visible = type(name) == "string" and not showing
		drawing.Visible = not pinned.Visible and not showing
		if type(name) ~= "string" then close(false); return end
		title.Text = name .. " invited you!"
		for _, w in { pinnedFrom, bigFrom } do w.Text = "From " .. name end
		fitTag(pinnedTag, pinnedFrom, pinnedLeft); fitTag(bigTag, bigFrom, bigLeft)
		face.Image = type(id) == "number" and "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" or ""
	end
	local function show()
		if showing or type(player:GetAttribute("InviteChest")) ~= "string" then return end
		showing = true
		big.Position, big.Rotation, big.UIScale.Scale = home, 4, homeScale
		note.Visible, cover.BackgroundTransparency, cover.Visible = true, 0.3, true -- (darker than usual: the board recedes)
		require(script.Parent.Audio).opened()
		refresh()
	end
	again.Activated:Connect(show)
	-- MenuController calls this when the main menu shows: the note, once, if the server asked (Welcome).
	function InviteWelcome.offer()
		if player:GetAttribute("Welcome") and board.frame.Visible then show() end
	end
	-- (the name comes a moment after Welcome: the server asks Roblox for it)
	for _, key in { "InviteChest", "InviteFace" } do player:GetAttributeChangedSignal(key):Connect(function() refresh(); InviteWelcome.offer() end) end
	refresh()
	function InviteWelcome.showing() return showing end
	-- (pinned.Visible follows showing: hide the board's chest while the big one is up, show it after it lands)
	cover:GetPropertyChangedSignal("Visible"):Connect(refresh)
end

return InviteWelcome
