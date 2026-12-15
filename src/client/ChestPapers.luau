-- The papers round a chest's prize, made like the chest that was opened (Alan 2026-12-15: "use layering ... making the
-- papers the text and buttons are on match the design of the chest they opened"): ruled notebook paper on kraft for
-- Paper, coral on pink with stickers for Sticker, teal on cardboard with the rosette for Blue Ribbon, golden orange on
-- navy with the foil star for Golden Star. Each piece is a front paper laid on its trim paper, both turned a little,
-- each with its own soft shadow; one sheet of pieces per chest (assets/ui/chestpapers/), fetched with the chest's prints.
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local Layout = require(script.Parent.ChestPapersLayout)

local Papers = {}
local WHITE = Color3.new(1, 1, 1)
-- light: white words (on the darker papers). left, room: where words and prices may go across (Paper: right of its red
-- margin line). under: the sheets showing round the big cream one, outer then inner.
-- ornaments: { piece, middle x, middle y, width (all in the card's widths and heights), turn }
local STYLE = {
	paper = { left = 0.205, room = 0.7, under = { Color3.fromRGB(205, 176, 138), Color3.fromRGB(176, 204, 232) },
		ornaments = { { "plane", 0.94, 0.08, 0.3, 6 } } },
	sticker = { light = true, left = 0.13, room = 0.74, under = { Color3.fromRGB(250, 150, 170), Color3.fromRGB(232, 78, 84) },
		ornaments = { { "apple", 0.05, 0.1, 0.2, -12 }, { "pencil", 0.95, 0.12, 0.23, 6 }, { "planet", 0.95, 0.93, 0.24, 8 }, { "sparkle", 0.05, 0.92, 0.12, -8 } } },
	blue_ribbon = { light = true, left = 0.13, room = 0.74, under = { Color3.fromRGB(214, 170, 120), Color3.fromRGB(38, 140, 138) },
		ornaments = { { "rosette", 0.95, 0.2, 0.27, 8 } } },
	golden_star = { left = 0.13, room = 0.74, under = { Color3.fromRGB(44, 62, 132), Color3.fromRGB(255, 176, 34) },
		ornaments = { { "foil", 0.06, 0.07, 0.26, -38 }, { "star", 0.95, 0.12, 0.28, 10 } } },
}

local function piece(parent, base, name, x, y, w, turn, z, shadow)
	local r = Layout[base][name]
	local h = w * r.h / r.w
	local function layer(id, dx, dy)
		local image = PaperUI.image(parent, id, Assets.chestPapers[base], x - w / 2 + dx, y - h / 2 + dy, w, h, turn)
		image.ImageRectOffset, image.ImageRectSize = Vector2.new(r.x, r.y), Vector2.new(r.w, r.h)
		image.ScaleType, image.ZIndex = Enum.ScaleType.Stretch, z
		return image
	end
	for i = 1, 3 do -- three faint copies stepping out, so the edge is soft
		local shade = layer(name .. "Shadow", shadow * i / 3 * 0.6, shadow * i / 3)
		shade.ImageColor3, shade.ImageTransparency = Color3.new(0, 0, 0), 0.85
	end
	return layer(name, 0, 0), h
end

local function layered(parent, base, name, front, trim, x, y, w)
	local r = Layout[base][front]
	local h = w * r.h / r.w
	local holder = Instance.new("Frame")
	holder.Name, holder.BackgroundTransparency, holder.AnchorPoint = name, 1, Vector2.new(0.5, 0.5)
	holder.Position, holder.Size, holder.Parent = UDim2.fromOffset(x + w / 2, y + h / 2), UDim2.fromOffset(w, h), parent
	piece(holder, base, trim, w / 2 + w * 0.008, h / 2, w * 1.07, 1.6, 1, 8)
	piece(holder, base, front, w / 2, h / 2, w, -0.7, 2, 5)
	return holder, h
end

-- The card: Buy another and its prices go on it (the holder's own pixels, w wide); then where they may go across.
function Papers.card(parent, base, x, y, w)
	local holder, h = layered(parent, base, "ChestCard", "front", "trim", x, y, w)
	for _, o in STYLE[base].ornaments do piece(holder, base, o[1], w * o[2], h * o[3], w * o[4], o[5], 8, 6) end
	return holder, w * STYLE[base].left, w * STYLE[base].room
end

-- A price sign's own soft shadow on the card, so it lies on the paper.
function Papers.lift(sign)
	local shade = Instance.new("ImageLabel")
	shade.Name, shade.BackgroundTransparency, shade.Image, shade.ScaleType = "Lift", 1, sign.Image, sign.ScaleType
	shade.ImageColor3, shade.ImageTransparency, shade.AnchorPoint = Color3.new(0, 0, 0), 0.72, sign.AnchorPoint
	shade.Position, shade.Size, shade.Rotation = sign.Position + UDim2.fromOffset(3, 6), sign.Size, sign.Rotation
	shade.ZIndex, shade.Parent = sign.ZIndex - 1, sign.Parent
end

function Papers.words(parent, base, name, text, x, y, w, h, size)
	local label = PaperUI.loud(PaperUI.words(parent, name, text, x, y, w, h, size))
	if STYLE[base].light then label.TextColor3 = WHITE; PaperUI.blackOutline(label) end
	label.TextXAlignment, label.ZIndex = Enum.TextXAlignment.Center, 5
	PaperUI.fitWords(label, w)
	return label
end

-- A line of words on the long strip (w wide, its own height).
function Papers.strip(parent, base, name, text, x, y, w, size)
	local holder, h = layered(parent, base, name, "strip", "stripTrim", x, y, w)
	local left = math.max(0.06, STYLE[base].left - 0.02)
	Papers.words(holder, base, "Words", text, w * left, 0, w * (0.94 - left), h, size)
	return holder, h
end

function Papers.button(parent, base, name, text, x, y, w, size, pressed)
	local holder = Papers.strip(parent, base, name, text, x, y, w, size)
	local hit, scale = Instance.new("TextButton"), Instance.new("UIScale")
	hit.Name, hit.Text, hit.BackgroundTransparency, hit.ZIndex, hit.Size = "Hit", "", 1, 9, UDim2.fromScale(1, 1)
	scale.Parent, hit.Parent = holder, holder
	local function to(size) return function() TweenService:Create(scale, TweenInfo.new(0.12), { Scale = size }):Play() end end
	hit.MouseEnter:Connect(to(1.05)); hit.MouseLeave:Connect(to(1))
	hit.MouseButton1Down:Connect(to(0.95)); hit.MouseButton1Up:Connect(to(1.05))
	hit.Activated:Connect(pressed)
	return holder
end

-- The chest's two papers showing round the big cream sheet (x, y, w, h: the cream paper's own box), behind it.
function Papers.under(parent, base, x, y, w, h, z)
	for i, colour in STYLE[base].under do
		local grow, turn = i == 1 and 46 or 22, i == 1 and 0.9 or -0.5
		for _, shade in { true, false } do
			local sheet = PaperUI.image(parent, "Under" .. i, Assets.ingame.prizePaper, x - grow / 2 + (shade and 5 or 0), y - grow / 2 + (shade and 9 or 0), w + grow, h + grow, turn)
			sheet.ScaleType, sheet.ZIndex = Enum.ScaleType.Stretch, z
			sheet.ImageColor3, sheet.ImageTransparency = shade and Color3.new(0, 0, 0) or colour, shade and 0.7 or 0
		end
	end
end

return Papers
