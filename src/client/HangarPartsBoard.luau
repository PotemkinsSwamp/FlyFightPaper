-- Customize in the desk showroom. The caller brings the planes and the pieces
-- on the hooks. Coordinates on paper run right and down, a hold looks out (-Z).
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local dress = require(script.Parent.TornPaper).dress
local TokenBadge = require(script.Parent.TokenBadge)
local PartsBoard = {}

type Spot = { cframe: CFrame, size: Vector2 }
type Hold = { cframe: CFrame, size: Vector3 }
export type View = {
	open: (boolean) -> (), show: (any) -> (), step: (number) -> (),
	cameraFor: (number, boolean) -> (CFrame, number),
	hoverFor: (number, boolean) -> (CFrame, number),
	perPage: (boolean) -> number,
	holds: { [number]: Hold }, spots: { [string]: Spot },
}

local C, V, XY, offset = CFrame.new, Vector3.new, Vector2.new, UDim2.fromOffset
local turn, rad, rgb = CFrame.Angles, math.rad, Color3.fromRGB
local FRONT, OUT = turn(0, math.pi, 0), turn(0, math.pi/2, 0)
local INK, WHITE = PaperUI.INK, rgb(255, 250, 234)
local RED, GREEN = rgb(172, 32, 24), rgb(21, 105, 39)
local BIRCH, HONEY = rgb(247, 180, 108), rgb(210, 137, 70)
local WOOD, ROUND = Enum.Material.Wood, Enum.PartType.Cylinder
local DONE = rgb(70, 206, 62) -- an upgrade made
local ROBUX = "rbxasset://textures/ui/common/robux@3x.png"
local PAPER = require(game.ReplicatedStorage:WaitForChild("FlyFightPaper").Shared.UIAssets).shop.iconPaperSmall
local STAT = {
	Health = rgb(230, 72, 65), Speed = rgb(52, 139, 224), Climb = rgb(76, 179, 77),
	Swerve = rgb(46, 186, 196), Lift = rgb(246, 149, 36), Weight = rgb(163, 103, 210),
}
local TINT = {
	blue = rgb(132, 218, 252), red = rgb(255, 127, 127), gold = rgb(255, 201, 74),
	common = rgb(215, 205, 181), rare = rgb(130, 205, 255), legendary = rgb(255, 187, 75),
	mythical = rgb(221, 169, 251), secret = rgb(255, 165, 208),
}

-- Keep every label and picture at its address on the sheet across refreshes.
-- Hide only things no longer printed. In particular, a price or stat change
-- never takes down the other five cards, even for a frame.
local function stationery()
	local used, previous, children = {}, {}, {}
	local scale = 1
	local function node(parent, key, class, x, y, w, h, angle)
		local list = children[parent]
		if not list then list = {}; children[parent] = list end
		local item = list[key]
		if not item then
			item = Instance.new(class)
			item.Name, item.BackgroundTransparency, item.BorderSizePixel = key, 1, 0
			item.Parent, list[key] = parent, item
		end
		used[item], previous[item] = true, nil
		item.Visible, item.Rotation = true, angle or 0
		item.Position, item.Size = offset(x*scale, y*scale), offset(w*scale, h*scale)
		return item
	end
	local function frame(parent, key, x, y, w, h, angle)
		return node(parent, key, "Frame", x, y, w, h, angle)
	end
	local function stroke(parent, key, x, y, w, h, colour, radius, angle)
		local mark = frame(parent, key, x, y, w, h, angle)
		mark.BackgroundColor3, mark.BackgroundTransparency = colour, 0
		if radius then
			local corner = mark:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", mark)
			corner.CornerRadius = UDim.new(0, radius*scale)
		end
		return mark
	end
	local function image(parent, key, id, x, y, w, h, angle, colour)
		local picture = node(parent, key, "ImageLabel", x, y, w, h, angle)
		picture.Image, picture.ImageColor3 = id, colour or Color3.new(1, 1, 1)
		return picture
	end
	local function text(parent, key, words, x, y, w, h, size, colour, wrap)
		-- Kalam's line box includes an unusually deep descent. Let that
		-- empty space straddle the baseline gap, especially on phones.
		if not wrap and colour ~= WHITE then
			local extra = scale == 4 and .31 or .14
			h, y, size = h*(1+extra), y-h*extra*.46, size*(1+extra)
		end
		local label = node(parent, key, "TextLabel", x, y, w, h)
		if not label:FindFirstChild("UIStroke") then
			label.FontFace, label.ZIndex = PaperUI.font, 3
			Instance.new("UIStroke", label)
			Instance.new("UITextSizeConstraint", label)
		end
		label.Text, label.TextColor3 = tostring(words or ""), colour or INK
		if not label.TextScaled or label.TextWrapped ~= (wrap == true) then
			label.TextWrapped, label.TextScaled = false, true
			if wrap then label.TextWrapped = true end
		end
		label.UITextSizeConstraint.MaxTextSize = math.round(size*scale)
		label.UIStroke.Color = colour == WHITE and INK or label.TextColor3
		label.UIStroke.Thickness = size*scale*(colour == WHITE and 0.058 or 0.009)
		return label
	end
	local function paper(parent, key, kind, flip, x, y, w, h, angle, tint)
		local f = frame(parent, key, x, y, w, h, angle)
		local shape = math.round(100*w/h)
		if f:GetAttribute("Cut") ~= shape then
			f:SetAttribute("Cut", shape)
			f:SetAttribute("Paper", nil)
		end
		dress(f, kind, flip)
		if tint or f:GetAttribute("Tint") then
			for _, bit in f.Paper:GetChildren() do
				if bit.Name == "Part" then bit.ImageColor3 = tint or rgb(250, 236, 218) end
			end
			f:SetAttribute("Tint", tint)
		end
		return f
	end
	local function boxes(parent, key, x, cy, pitch, cells, filled, tint)
		local side = pitch*0.92
		for j = 1, cells do
			local square = image(parent, key..j, Art.hangarShelf.statBoxEmpty, x + (j-1)*pitch, cy-side/2, side, side, 0, INK)
			if j <= filled then
				image(square, "Fill", Art.hangarShelf.statBox, side*.09, side*.09, side*.82, side*.82, 0, tint)
			end
		end
	end
	local function lock(parent, x, y, h)
		local w = h*.81
		stroke(parent, "Bow", x+w*.13, y, w*.74, h*.8, INK, h*.35)
		stroke(parent, "Hole", x+w*.31, y+h*.14, w*.38, h*.5, WHITE, h*.2)
		stroke(parent, "Lock", x, y+h*.39, w, h*.61, INK, h*.12)
		stroke(parent, "Keyhole", x+w*.4, y+h*.54, w*.2, h*.32, WHITE, h*.08)
	end
	local function mouse(parent, x, y, h, left)
		local w = h*.74
		local body = stroke(parent, "Mouse", x, y, w, h, INK, w/2)
		stroke(body, "Shell", .08*h, .08*h, .58*h, .84*h, WHITE, .29*h)
		local tint = left and rgb(255, 130, 20) or rgb(20, 160, 235)
		stroke(body, "Button", (left and .08 or .39)*h, .1*h, .27*h, .36*h, tint, .115*h)
		stroke(body, "Split", 0, .44*h, w, .065*h, INK)
		stroke(body, "Wheel", .34*h, .03*h, .06*h, .45*h, INK)
	end
	local function finish()
		for item in previous do item.Visible = false end
		table.clear(previous)
		used, previous = previous, used
	end
	return {
		frame = frame, stroke = stroke, image = image, text = text, paper = paper,
		boxes = boxes, lock = lock, mouse = mouse, finish = finish,
		resolution = function(n) scale = n end,
	}
end

-- Split at the nearest space to keep a long sentence from shrinking
-- its whole line. The catalogue includes single sentences of 115 letters.
local function balanced(words, count)
	local lines = {}
	for left = count, 2, -1 do
		local target, cut = #words/left, nil
		for i in words:gmatch("()%s+") do
			if not cut or math.abs(i-target) < math.abs(cut-target) then cut = i end
		end
		if not cut then break end
		table.insert(lines, words:sub(1, cut-1))
		words = words:sub(cut+1)
	end
	table.insert(lines, words)
	return lines
end

-- The original easel and spring clip, with a different page under the spring.
local function writeClip(p, page, spots, clip, phone)
	-- At full canvas resolution Kalam reaches its size limit before the
	-- big skin name fills the sheet. Use a coarser canvas for that page.
	local factor = clip.look and .5 or 1
	page.Parent.CanvasSize = XY(640, 682)*factor
	page.Size = offset(640*factor, 682*factor)
	p.resolution(factor)
	local at, size = page.Parent.Adornee.CFrame, page.Parent.Adornee.Size
	local function area(key, x, y, w, h)
		spots[key] = {
			cframe = at * C((320-x-w/2)*size.X/640, (341-y-h/2)*size.Y/682, -.04),
			size = XY(w*size.X/640, h*size.Y/682),
		}
	end
	local titleW = clip.pencil and 421 or 536
	p.text(page, "Title", clip.title, 52, 40, titleW, 98, 98)
	p.stroke(page, "Underline", 64, 133, titleW-24, 10, rgb(219, 49, 40), 5, -1.2)
	area("Name", 38, phone and 0 or 34, titleW+13, phone and 170 or 117)
	if clip.pencil then
		p.image(page, "Pencil", Art.settings.pencil, 479, 69, 105, 39, 137)
		area("Pencil", 474, phone and 0 or 34, phone and 166 or 136, phone and 170 or 117)
	end
	if clip.look then
		local look = clip.look
		if look.tier then
			local tier = p.paper(page, "Rarity", "cream", 2, 134, 191, 372, 112, -1.5, TINT[look.tone])
			p.text(tier, "Tier", look.tier, 24, 7, 324, 98, 88)
		end
		p.text(page, "Look", look.name, 44, look.tier and 305 or 235, 552, 180, 165, INK, #look.name > 10)
		if phone and look.line then
			local hint = balanced(look.line, 2)
			for i, words in hint do
				p.text(page, "Hint"..i, words, 40, 508+(i-(#hint+1)/2)*79, 560, 84, 79)
			end
		else
			p.text(page, "Hint", look.line, 47, 475, 546, 143, 61, INK, true)
		end
	elseif clip.goals then
		local goals = clip.goals
		p.text(page, "Progress", goals.title, 50, 146, 540, 72, 65)
		for i, goal in goals.rows do
			local y = 219 + (i-1)*(phone and 54 or 52)
			p.boxes(page, "Goal"..i, 48, y+25, 41, 1, 0, INK)
			if goal.done then p.image(page, "Done"..i, Art.settings.check, 47, y+1, 46, 43) end
			local words = p.text(page, "Task"..i, goal.text, 100, phone and y-8 or y, 502, phone and 68 or 52, phone and 68 or 51)
			words.TextXAlignment = Enum.TextXAlignment.Left
		end
	else
		local rows = clip.rows or {}
		local step = math.min(145, 480/math.max(1, #rows))
		for i, row in rows do
			local cy = 396 + (i-(#rows+1)/2)*step
			local ink, tint = row.warn and RED or INK, STAT[row.name] or STAT.Speed
			local hasChange = row.change and row.change ~= 0
			local band = math.min(step*.94, 101)
			local w = hasChange and 178 or 204
			local line = p.frame(page, "Row"..i, 0, cy-step/2, 640, step)
			local middle = step/2
			local strip = p.paper(line, "Strip", "cream", i%4, 34, middle-band/2, w, band, 0,
				row.warn and rgb(255, 211, 200) or tint:Lerp(Color3.new(1,1,1), .37))
			p.text(strip, "Label", row.name, 11, 1, w-22, band-2, phone and 79 or 68, ink)
			p.text(line, "Number", row.text, 37+w, 0, hasChange and 91 or 123, step, phone and 86 or 73, ink)
			if hasChange then
				local change = row.change
				p.text(line, "Delta", (change > 0 and "+" or "")..change, 310, 0, 77, step, 62,
					(change > 0) ~= (row.name == "Weight") and GREEN or RED)
			end
			local start = hasChange and 394 or 370
			p.boxes(line, "Box", start, middle, (604-start)/math.max(5,row.cells), row.cells, row.filled, tint)
			area(row.name, 32, cy-step/2, 576, step)
		end
	end
end

-- A sight line through each painted centre keeps the hooks under their
-- parts even at the near edge of the board. The bottom rail rests on the desk.
local function lens(origin, phone)
	local eye = origin * C(phone and 10.6 or 3.45, 18.9, 51) * turn(rad(-10.7), 0, 0)
	return eye, phone and 573 or 1270
end

local function furniture(set, origin, host, group)
	local easel, page = set.clipboard(group, host, origin)
	local pieces = {}
	local function part(name, cf, size, colour, material, shape)
		local obj = pieces[name]
		if not obj then
			obj = Instance.new("Part")
			obj.Name, obj.Anchored = name, true
			obj.CanCollide, obj.CanTouch, obj.CanQuery = false, false, false
			obj.Material, obj.Color = material or WOOD, colour
			if shape then obj.Shape = shape end
			obj.Parent, pieces[name] = group, obj
		end
		obj.CFrame, obj.Size = cf, size
		return obj
	end
	-- The smaller kraft flaps behind the first rack are visible when it's
	-- put away. Their seam follows the existing split in the back doors.
	local door = origin * C(2, 0, -35.05)
	for s = -1, 1, 2 do
		part("Flap"..s, door*C(12.25*s, 14.2, 0), V(23.55, 28.4, .48), rgb(204, 157, 107), Enum.Material.Plaster)
		local tab = door * C(s*2.25, 22.05, .34)
		part("Pull"..s, tab, V(3.05, 2.1, .24), rgb(194, 36, 29), Enum.Material.Plaster)
		part("PullEnd"..s, tab*C(s*1.5,0,0)*OUT, V(.24, 2.1, 2.1), rgb(194, 36, 29), Enum.Material.Plaster, ROUND)
		part("Brad"..s, tab*C(s*1.5,0,.11), V(.64,.64,.42), rgb(247,184,67), Enum.Material.Metal, Enum.PartType.Ball)
	end
	local surface = Instance.new("SurfaceGui")
	surface.Name, surface.Face = "PartsPaper", Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surface.LightInfluence, surface.ResetOnSpawn, surface.ZIndexBehavior = .12, false, Enum.ZIndexBehavior.Sibling
	surface.Parent = host

	local board = { surface = surface, page = page }
	local holes = stationery()
	local unit, at, w, h, eye, distance
	local function point(x, y, depth)
		local cf = at * C((w/2-x)*unit, (h/2-y)*unit, 0)
		return cf + (eye.Position-cf.Position)*(depth*unit/distance)
	end
	function board.spot(spots, key, x, y, width, height)
		spots[key] = { cframe = point(x+width/2, y+height/2, 0), size = XY(width*unit, height*unit) }
	end
	function board.arrange(phone)
		if board.phone == phone then return end
		board.phone = phone
		local focal
		eye, focal = lens(origin, phone)
		local sw, sh = phone and 844 or 1536, phone and 390 or 864
		w, h = phone and 400 or 534, phone and 337 or 810
		local left, top, trim = phone and 437 or 972, phone and 49 or 15, phone and 6 or 16
		local floorRay = eye:VectorToWorldSpace(V(0, (sh/2-top-h)/focal, -1))
		distance = -18.9 / floorRay:Dot(origin.UpVector)
		unit = distance/focal
		at = eye * C((left+w/2-sw/2)*unit, (sh/2-top-h/2)*unit, -distance) * FRONT
			* turn(0, 0, rad(phone and 0 or -.42))
		local sheet = part("Pegboard", at * C(0, 0, .42), V(w*unit, h*unit, .84), rgb(169, 108, 67), Enum.Material.Plaster)
		board.w, board.h, board.trim, board.res = w, h, trim, phone and 4 or 2
		surface.Adornee, surface.CanvasSize = sheet, XY(w, h)*board.res
		-- The drill pattern never changes with the player's selection.
		holes.resolution(board.res)
		local edge, pitch = phone and 10 or 24, phone and 12 or 22
		local nx, ny = math.floor((w-2*edge)/pitch), math.floor((h-2*edge)/pitch)
		local dia = phone and 2.4 or 5
		for r = 0, ny do
			for c = 0, nx do
				local dot = holes.stroke(surface, "Hole"..r.."_"..c, (w-dia)/2+(c-nx/2)*pitch,
					(h-dia)/2+(r-ny/2)*pitch, dia, dia, rgb(69, 36, 20), dia)
				dot.ZIndex = 0
			end
		end
		holes.finish()
		local function wood(key, x, y, width, height, z, deep, tint)
			part(key, at * C(x*unit, y*unit, z), V(width*unit, height*unit, deep), tint)
		end
		for s = -1, 1, 2 do
			local x, y = (w-trim)/2*s, (h-trim)/2*s
			wood("Rail"..s, 0, y, w, trim, .19, 1.18, BIRCH)
			wood("Stile"..s, x, 0, trim, h-2*trim, .19, 1.18, BIRCH)
			wood("Lip"..s, 0, y-s*trim*.49, w-2*trim, trim*.15, -.09, .24, HONEY)
			wood("Bead"..s, x-s*trim*.49, 0, trim*.15, h-2*trim, -.09, .24, HONEY)
			for t = -1, 1, 2 do
				part("Stud"..s..t, at*C(x*unit, t*(h-trim)*unit/2, -.4)*OUT,
					V(.065, trim*unit*.44, trim*unit*.44), rgb(246, 183, 74), Enum.Material.Metal, ROUND)
			end
		end
		easel:ScaleTo(phone and .85 or .81)
		easel:PivotTo(origin * C(phone and -11.9 or -13.3, 0, 13.2) * turn(0, rad(-165), 0))
		local mount = part("Light", point(w*.36, h*.33, 0) * C(0, 0, -9), V(.1,.1,.1), BIRCH)
		mount.Transparency = 1
		local light = mount:FindFirstChildOfClass("PointLight") or Instance.new("PointLight", mount)
		light.Color, light.Range, light.Brightness = rgb(255, 241, 223), 24, .35
	end
	function board.hang(i, x, y, width, height, print, skin)
		local depth = math.min(width*.71, height*(skin and .55 or 1.7))
		local lift = print and 0 or depth*.49
		local radius = math.min(width*.046, height*.13)
		local reach = lift + radius*.88
		for s = -1, 1, 2 do
			local base = point(x+s*math.min(width*.27, height*(skin and .34 or .74)), y+height*.42, reach)
			local peg = part("Peg"..i..s, base*C(0,0,reach*unit/2)*OUT,
				V((reach+2)*unit, radius*unit*1.62, radius*unit*1.62), HONEY, WOOD, ROUND)
			local endSize = radius*unit*2
			local cap = part("Knob"..i..s, base*OUT, V(.12,endSize,endSize), BIRCH, WOOD, ROUND)
			peg.Transparency, cap.Transparency = 0, 0
		end
		if print then return nil end
		return { cframe = point(x, y, lift), size = V(width, height, depth)*unit*(1-lift*unit/distance) }
	end
	function board.clear(i)
		for s = -1, 1, 2 do
			local peg = pieces["Peg"..i..s]
			if peg then peg.Transparency, pieces["Knob"..i..s].Transparency = 1, 1 end
		end
	end
	return board
end

local function outline(p, parent, x, y, w, h, phone)
	local line = phone and 3 or 6
	local ring = p.frame(parent, "Trying", x, y, w, h, -.35)
	local function wax(key, cx, cy, length, angle)
		p.image(ring, key, Art.results.rowHighlight, cx-length/2, cy-line*1.5, length, line*3, angle, rgb(255, 253, 107))
	end
	wax("Top", w/2, 0, w+2, -.32)
	wax("Bottom", w/2, h, w+2, .27)
	wax("Left", 0, h/2, h+2, 89.55)
	wax("Right", w, h/2, h+2, 90.24)
end

local function tabs(p, board, data, spots, edge)
	local phone, w = board.phone, board.w
	local top, pitch = phone and 8 or 22, phone and 45 or 57
	local cols = math.min(#data.tabs, 4)
	for i, tab in data.tabs do
		local width = (w-2*edge)/cols
		local x, y = edge+(i-1)%cols*width, top+math.floor((i-1)/cols)*pitch
		local on = data.tab == tab.key
		local margin = phone and 2 or 4
		local tw, th = width-2*margin, phone and 38 or 49
		local f = p.paper(board.surface, "Tab"..i, on and "yellow" or "cream", (i+math.floor((i-1)/4))%4,
			x+margin, y+(pitch-th)/2, tw, th, i%2 == 1 and -1 or .6)
		p.text(f, "Title", tab.label, tw*.065, 0, tw*.87, th*(on and .91 or 1), phone and 28 or 40)
		if on then p.stroke(f, "Underline", tw*.15, th*.8, tw*.7, th*.082, RED, 4, -1) end
		board.spot(spots, "Tab_"..tab.key, x, y, width, pitch)
	end
	return top + pitch*math.ceil(#data.tabs/4)
end

local function footer(p, board, data, spots, edge)
	local phone, w = board.phone, board.w
	local bottom = board.h - (phone and 8 or 24)
	local actions, page = data.actions or {}, data.page
	local paging = page and page.of > 1
	local gap = phone and 4 or 9
	local upgrades = actions[1] and actions[1].gain ~= nil
	if upgrades then
		-- other: pay the other way, a token or Paper. A row of its own over the buttons; on a phone a small plate beside them.
		local other, side = actions.other, 0
		if other and phone then side = 72 end
		local height, step = phone and 46 or 77, (w-edge*2+gap-side)/#actions
		local y = bottom-height
		for i, a in ipairs(actions) do
			local aw, ah = step-gap, height-6
			local x = edge+(i-1)*step
			local f = p.paper(board.surface, "Action"..i, a.tone, i%4, x, y+3, aw, ah, i%2 == 1 and -.5 or .4)
			local side = ah*(phone and .74 or .72)
			local ink = a.tone == "grey" and INK or WHITE
			-- One button alone (Better) keeps the picture and its words together in the middle.
			local body = math.min(aw, phone and 260 or 390)
			local left = (aw-body)/2 + body*.05
			local wide = body*.9
			if a.paper then
				local iw = side*1.5
				p.image(f, "PaperIcon", PAPER, left+iw*.27, ah*.09, iw*.46, iw*.35, 0)
				p.text(f, "Price", a.paper, left, ah*.42, iw, ah*.54, ah*.52, ink)
				left, wide = left+iw+gap, wide-iw-gap
			elseif a.token then
				TokenBadge.fill(p.frame(f, "Token", left, (ah-side)/2, side, side))
				left, wide = left+side+gap, wide-side-gap
			elseif a.robux then
				p.image(f, "Robux", ROBUX, left+side*.2, ah*.13, side*.6, side*.6, 0, INK)
				p.text(f, "Price", a.robux, left, ah*.52, side, ah*.38, ah*.36, ink)
				left, wide = left+side+gap, wide-side-gap
			end
			p.text(f, "Action", a.text, left, ah*(ink == INK and .02 or -.05), wide, ah*.64, ah*.62, ink) -- (dark words are drawn a little higher)
			p.text(f, "Gain", a.gain, left, ah*.43, wide, ah*.54, ah*.52, ink)
			board.spot(spots, "Action"..i, x, y, aw, height)
		end
		if other then
			local ox, ow, oh = phone and w-edge-side+gap or edge+40, phone and side-gap or w-edge*2-80, phone and height or 54
			local oy = phone and y or y-oh-3
			local f = p.paper(board.surface, "Action3", "yellow", 2, ox, oy+3, ow, oh-6, .5)
			local icon, words = (oh-6)*(phone and .52 or .8), other[phone and "short" or "text"]
			local ix, iy = phone and (ow-icon)/2 or ow*.05, phone and (oh-6)*.04 or (oh-6-icon)/2
			if other.token then TokenBadge.fill(p.frame(f, "Token", ix, iy, icon, icon))
			else p.image(f, "PaperIcon", PAPER, ix, iy+icon*.12, icon, icon*.76, 0) end
			if phone then p.text(f, "Words", words, 2, oh*.46, ow-4, oh*.4, 18, INK)
			else p.text(f, "Words", words, ix+icon+8, 0, ow*.9-icon-8, oh-8, 33, INK) end
			board.spot(spots, "Action3", ox, oy, ow, oh)
			if not phone then y = oy end
		end
		bottom = y-gap
		actions = {}
	end
	local between = upgrades and paging -- (phones: the slip takes the page count's place, one row for both)
	if paging or #actions > 0 then
		local height = phone and 46 or (paging and 57 or 77)
		local y, side = bottom-height, phone and 46 or 60
		local x, wide = edge, w-edge*2
		if paging then
			local function arrow(key, left, dir)
				local f = p.paper(board.surface, key, "cream", dir == 1 and 3 or 0, left+2, y+4, side-4, height-8, dir)
				local cx, cy = side/2-2, height/2-4
				local a = phone and 10 or 14
				p.stroke(f, "Shaft", cx-a, cy-a*.14, a*2, a*.28, INK, 3)
				for s = -1, 1, 2 do
					p.stroke(f, "End"..s, cx+dir*a*.57-a*.58, cy+s*a*.36-a*.14, a*1.16, a*.28, INK, 3, -s*dir*43)
				end
				board.spot(spots, key, left, y, side, height)
			end
			local cw = phone and 49 or 73
			local right = w-edge-side
			if #actions == 0 and not between then
				local centre = w/2
				x, right = centre-cw/2-gap-side, centre+cw/2+gap
			end
			arrow("Prev", x, -1)
			arrow("Next", right, 1)
			local cx = #actions == 0 and (w-cw)/2 or right-gap-cw
			if not between then
				local count = p.paper(board.surface, "Count", "cream", 2, cx, y+5, cw, height-10, -.65)
				p.text(count, "Page", page.n.."/"..page.of, 3, 1, cw-6, height-12, phone and 23 or 33)
			end
			x += side+gap
			wide = cx-gap-x
		end
		local step = (wide+gap)/math.max(1,#actions)
		for i, a in actions do
			local aw, ah = step-gap, height-6
			local f = p.paper(board.surface, "Action"..i, a.tone, i%4, x, y+3, aw, ah, i%2 == 1 and -.7 or .55)
			local icon = (a.robux or a.lock) and math.min(ah*.57, aw*.26) or 0
			if a.robux then
				p.image(f, "Robux", ROBUX, aw*.22, (ah-icon)/2, icon, icon, 0, INK)
			elseif a.lock then p.lock(f, aw*.12, (ah-icon)/2, icon) end
			local long = not a.robux and #a.text > 14 and aw < 170
			p.text(f, "Action", a.robux or a.text, aw*.07+icon, ah*.06, aw*.86-icon, ah*.88,
				math.min(ah*.91, aw*.29), a.tone == "grey" and INK or WHITE, long)
			board.spot(spots, "Action"..i, x, y, aw, height)
			x += step
		end
		bottom = between and bottom or y-gap
	end
	if data.about then
		local note = data.about
		local words, small = note.text or "", note.small or ""
		local lines = small ~= "" and { words, small } or { words }
		local limit = phone and 46 or 53
		if #words > limit or #small > limit then
			local both = small == "" and words or words.." "..small
			lines = balanced(both, math.min(3, math.ceil(#both/limit)))
		end
		local h = phone and (#lines == 3 and 52 or 38) or ({48, 72, 84})[#lines]
		local width, left = w-edge*2, edge
		if between then left, width, h = edge+46+gap, width-2*(46+gap), 42 end
		local slip = p.paper(board.surface, "About", "cream", 1, left, bottom-h-(between and 2 or 0), width, h, .2, note.warn and rgb(255,218,200) or nil)
		local pad, room = phone and 10 or 17, h*.85
		local ink = note.warn and RED or INK
		local step = room/#lines
		for i, line in lines do
			p.text(slip, "Line"..i, line, pad, (h-room)/2+(i-1)*step, width-2*pad, step,
				phone and (i == 1 and 19 or 18) or (i == 1 and 32 or 27), ink)
		end
		bottom -= h+gap
	end
	return bottom
end

local function gunStats(p, f, width, y, card, phone)
	local count = card.weight or 0
	if phone then
		local pitch = math.min(9.5,(width-21)/(5+count))
		local x = (width-(5+count)*pitch-9)/2
		p.boxes(f, "Hit", x, y, pitch, 5, card.hit, STAT.Health)
		p.boxes(f, "Weight", x+5*pitch+9, y, pitch, count, count, STAT.Weight)
	else
		local pitch = math.min(14, (width-128)/(5+count))
		local x = (width-pitch*(5+count)-106)/2
		p.text(f, "Hit", "Hit", x, y-12, 29, 24, 22)
		p.boxes(f, "HitBox", x+32, y, pitch, 5, card.hit, STAT.Health)
		x += 39 + 5*pitch
		p.text(f, "Weight", "Weight", x, y-12, 63, 24, 22)
		p.boxes(f, "WeightBox", x+67, y, pitch, count, count, STAT.Weight)
	end
end

local function cardAt(p, board, i, card, x, y, w, h, tab)
	local phone = board.phone
	local margin, inset = phone and 6 or 11, phone and (h < 65 and 4 or 5) or 10
	local locked = card.lock and card.lock ~= ""
	local skin = tab == "skin" or tab == "trail"
	-- A little plane is nearly square. On a phone it needs the full height
	-- of its hook beside the name. Same for a booster with two extra lines.
	local split = phone and (card.hit or tab == "boost")
	local beside = phone and not split
	local shelf = beside and (skin and 52 or card.condition and 74 or 84) or 0
	local width, middle = w-2*margin-shelf, beside and x+margin+shelf/2 or x+w/2
	local title = phone and 20 or 28
	local stat = card.hit and (phone and (h < 65 and 10 or 12) or 22) or 0
	local lineH, slipH = phone and 16 or card.condition and 27 or 23, phone and (split and 15 or 18) or 25
	local gap = phone and (h < 65 and 2 or 3.5) or 7
	local extras = stat + (card.condition and lineH or 0) + (card.line and lineH or 0) + (locked and lineH or 0) + (card.slip and slipH or 0)
	if beside then title = math.min((#card.name > 14 or not skin and card.name:find(" ")) and 37 or 26, h-2*inset-2*gap-extras) end
	local height = split and (h < 65 and 22 or 24) or 2*gap + title + extras + (beside and 2 or 0)
	local top = beside and y+(h-height)/2 or y+h-height-inset
	local room = beside and h-2*inset or math.max(5, top-y-inset-gap)
	local f = p.paper(board.surface, "Card"..i, "cream", (i+math.floor((i-1)/2))%4,
		x+margin+shelf, top, width, height, i%2 == 1 and -.62 or .54, card.grey and rgb(218, 213, 209) or nil)
	local pad = phone and 8 or 11
	local right = width-pad
	local trigger = split and (card.mark == "fire" or card.mark == "two")
	local badge = beside and skin and (card.tick or card.lock == "")
	if badge then
		if card.tick then p.image(f, "Tick", Art.trainingboard.tick, width-24, height-gap-17, 16, 16, 0, rgb(42,164,66))
		else p.lock(f, width-22, height-gap-17, 15) end
	elseif card.tick and not trigger then
		local size = math.min(title,22)*.79
		right -= size
		p.image(f, "Tick", Art.trainingboard.tick, right, gap+title*.08, size, size, 0, rgb(42, 164, 66))
		right -= 2
	end
	if card.lock == "" and not badge then
		right -= title*.72
		p.lock(f, right, gap+title*.09, title*.79)
	end
	if card.mark and not trigger then
		right -= title*.75+2
		p.mouse(f, right+2, gap, title*.97, card.mark == "left")
	end
	local names = beside and title > (card.condition and 25 or 32) and balanced(card.name, 2) or { card.name }
	local step = title/#names
	for j, name in names do
		local rowTop = (split and (height-title)/2 or gap)+(j-1)*step
		if beside and #names > 1 then rowTop += j == 1 and 2 or .5 end
		p.text(f, "Name"..j, name, pad, rowTop, right-pad, step, phone and 21 or 29)
	end
	local nextY = gap+title
	local infoW = width
	-- Keep a gun's whole name below the two pegs. Its firing tag and
	-- gauges share a second, smaller sheet beside the barrel on phones.
	if split then
		infoW = card.hit and 96 or 128
		shelf = width-infoW-3
		middle = x+margin+shelf/2
		local total = extras + (trigger and 15 or 0)
		local paperH = math.min(room+1.5, total+7)
		f = p.paper(board.surface, "Detail"..i, "cream", (i+1)%4, x+margin+width-infoW,
			y+inset+(room-paperH)/2, infoW, paperH, i%2 == 1 and .4 or -.3, card.grey and rgb(218,213,209) or nil)
		nextY = (paperH-total)/2
		if trigger then
			local tag = p.paper(f, "Trigger", "cream", 1, 13, nextY, 44, 15, 0, card.mark == "fire" and TINT.gold or TINT.blue)
			p.text(tag, "Mark", card.mark == "fire" and "FIRE" or "2", 2, -.5, 40, 17, 17)
			if card.tick then p.image(f, "Tick", Art.trainingboard.tick, 63, nextY, 17, 16, 0, rgb(42,164,66)) end
			nextY += 15
		end
	end
	if card.hit then
		gunStats(p, f, infoW, nextY+stat/2, card, phone)
		nextY += stat
	end
	if card.condition then -- the word, then its three boxes, centred together
		local tw, pitch = lineH*.5*#card.condition, lineH*(phone and .6 or .82)
		local k = math.min(1, (infoW-2*pad)/(tw+lineH*.25+3*pitch))
		tw, pitch = tw*k, pitch*k
		local x = (infoW-tw-lineH*.25*k-3*pitch)/2
		p.text(f, "Condition", card.condition, x, nextY, tw, lineH, lineH)
		p.boxes(f, "Upgrade", x+tw+lineH*.25*k, nextY+lineH*.52, pitch, 3, card.upgrades, DONE)
		nextY += lineH
	end
	if card.line then
		p.text(f, "Line", card.line, pad, nextY, infoW-2*pad, lineH, lineH)
		nextY += lineH
	end
	if locked then
		local span = math.min(infoW-pad*2, lineH*(1.1+#card.lock*.39))
		p.lock(f, (infoW-span)/2, nextY+lineH*.09, lineH*.81)
		p.text(f, "Level", card.lock, (infoW-span)/2+lineH*.82, nextY, span-lineH*.82, lineH, lineH)
		nextY += lineH
	end
	if card.slip then
		if badge then infoW -= 21 end
		local sw = math.min(infoW-pad*1.5, math.max(infoW*.54, (#card.slip.text*.44+1.1)*slipH))
		local slip = p.paper(f, "Slip", "cream", i%4, (infoW-sw)/2, nextY, sw, slipH, -.42, TINT[card.slip.tone])
		p.text(slip, "Status", card.slip.text, sw*.07, 0, sw*.86, slipH, split and 17 or slipH*.91)
	end
	local cy = y+inset+room/2
	local hidden = skin and card.slip and card.slip.tone == "secret" and card.lock and card.name == "???"
	local holdW, holdH = width*(card.hit and .94 or .82), room*.94
	if skin then
		holdH = math.min(width*.92, room)
		holdW = math.min(width, holdH*(card.print and 1.83 or 1.45))
	end
	if beside or split then holdW, holdH = shelf-4, math.min(room-3, shelf) end
	if card.print then
		local print = card.print
		local ratio = print.size and print.size.X/print.size.Y or 1
		holdH = math.min(holdH, holdW/ratio)
		holdW = holdH*ratio
		local photo = p.paper(board.surface, "Photo"..i, "cream", (i+1)%4, middle-holdW/2, cy-holdH/2, holdW, holdH, i%2 == 1 and 1 or -1)
		local pic = p.image(photo, "Print", print.image, holdW*.08, holdH*.08, holdW*.84, holdH*.84)
		pic.ImageRectSize, pic.ImageRectOffset = print.size or Vector2.zero, print.offset or Vector2.zero
		pic.ScaleType = Enum.ScaleType.Fit
	elseif hidden then
		local side = holdH*.86
		local sealed = p.paper(board.surface, "Secret"..i, "board", 2, middle-side/2, cy-side/2, side, side, -3)
		p.lock(sealed, side*.26, side*.19, side*.59)
		holdW, holdH = side, side
	end
	if card.trying then
		local d = phone and 1.8 or 3.5
		outline(p, board.surface, x+d, y+d, w-2*d, h-2*d, phone)
	end
	return board.hang(i, middle, cy, holdW, holdH, card.print or hidden, skin or beside)
end

function PartsBoard.build(set, origin: CFrame, gui: Instance): View
	local group, host = Instance.new("Folder"), Instance.new("Folder")
	group.Name, host.Name = "PartsBoard", "PartsPaper"
	set.folder.Destroying:Once(function()
		if not group.Parent then group:Destroy() end
		host:Destroy()
	end)
	local board = furniture(set, origin, host, group)
	local p, spots, holds = stationery(), {}, {}
	local function perPage(phone) return phone and 4 or 6 end
	local function open(on)
		set.front(not on)
		group.Parent = on and set.folder or nil
		host.Parent = on and gui or nil
	end
	local function show(data)
		local phone = data.phone == true
		board.arrange(phone)
		table.clear(spots)
		table.clear(holds)
		p.resolution(board.res)
		local w, h = board.w, board.h
		board.spot(spots, "Board", 0, 0, w, h)
		local edge = phone and 10 or 24
		local top = tabs(p, board, data, spots, edge) + (phone and 1 or 5)
		local bottom = footer(p, board, data, spots, edge)
		local per = perPage(phone)
		local rows = math.clamp(math.ceil(#data.cards/2), 1, per/2)
		local cw, ch = (w-2*edge)/2, (bottom-top)/rows
		for i = 1, 6 do
			local card = i <= per and data.cards[i]
			if not card then board.clear(i); continue end
			local x, y = edge+(i-1)%2*cw, top+math.floor((i-1)/2)*ch
			board.spot(spots, "Card"..i, x, y, cw, ch)
			holds[i] = cardAt(p, board, i, card, x, y, cw, ch, data.tab)
		end
		writeClip(p, board.page, spots, data.clip, phone)
		p.finish()
	end
	local function cameraFor(aspect, phone)
		local eye, focal = lens(origin, phone)
		local half = phone and math.max(195, 420/aspect) or math.max(432, 753/aspect)
		return eye, math.deg(2*math.atan(half/focal))
	end
	local function hoverFor(aspect, phone)
		-- The diagonally opposite wing tips sweep a wider circle than the
		-- span alone. Centre that circle between the clip and the left rail, in the
		-- middle of the screen (Alan 2026-12-24: at 17.4 it was "all the way at the top").
		return origin * C(phone and 1.6 or .6, 10.4, 0) * FRONT, phone and 17.4 or 18.8
	end
	return {
		open = open, cameraFor = cameraFor, hoverFor = hoverFor, perPage = perPage,
		holds = holds, spots = spots, show = show, step = function() end,
	}
end

return PartsBoard
