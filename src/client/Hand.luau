-- The hand that shows how (Alan 2026-12-26, docs/decisions/2026-12-26-learnable-with-the-words-covered.md): one crayon hand for the whole
-- game, with three movements on the real thing: tap, hold and drag. The words stay beside it for whoever reads.
-- Hand.new(parent, z): show(kind, at, size, reach, left) each frame while it's wanted (at: where the fingertip goes, in the parent's
-- pixels; left: it comes from the left, so what is under and right of the finger stays in sight),
-- hide() when it isn't. show gives back whether the finger is down, and for a drag which way (a Vector2, -1 to 1).
local PaperUI = require(script.Parent.PaperUI)
local Guide = require(script.Parent.Guide)

local TIP = { hand = Vector2.new(0.16, 0.05), press = Vector2.new(0.2, 0.15) } -- where the fingertip is in each picture
local CYCLE = { tap = 1.5, hold = 2.8, drag = 2.6 } -- seconds, one showing
local COME = 0.4 -- seconds: from beside the thing onto it; the way back too

local Hand = {}

function Hand.new(parent, z)
	local rings, hand = Guide.picture(parent, "rings", 0, 0, 10), Guide.picture(parent, "hand", 0, 0, 10)
	rings.AnchorPoint, rings.ZIndex, hand.ZIndex = Vector2.new(0.5, 0.5), z or 1, (z or 1) + 1
	rings.Visible, hand.Visible = false, false
	local self, since, doing = {}, nil, nil
	function self.hide()
		since, rings.Visible, hand.Visible = nil, false, false
	end
	function self.show(kind, at, size, reach, left)
		if not since or doing ~= kind then since, doing = os.clock(), kind end
		local t = (os.clock() - since) % CYCLE[kind]
		local down, away, way = true, 0, Vector2.zero
		if kind == "drag" then -- a lying eight, the finger always down
			local a = t / CYCLE.drag * 2 * math.pi
			way = Vector2.new(math.sin(a), 0.45 * math.sin(2 * a))
		else
			local up = kind == "tap" and COME + 0.25 or CYCLE.hold - COME - 0.3
			down = t >= COME and t < up
			away = t < COME and 1 - t / COME or t >= up and math.min(1, (t - up) / COME) or 0
			away *= away
		end
		local point = at + way * (reach or 0) + Vector2.new(left and -0.25 or 0.25, 0.2) * size * away
		local cell = down and "press" or "hand"
		Guide.set(hand, cell)
		local tip = TIP[cell]
		if left then -- the picture turned over
			hand.ImageRectOffset += Vector2.new(hand.ImageRectSize.X, 0)
			hand.ImageRectSize *= Vector2.new(-1, 1)
			tip = Vector2.new(1 - tip.X, tip.Y)
		end
		hand.AnchorPoint, hand.Position, hand.Size, hand.Visible = tip, UDim2.fromOffset(point.X, point.Y), UDim2.fromOffset(size, size), true
		-- The rings spread from the fingertip as it lands, and over and over while it stays down.
		local ago = down and kind ~= "drag" and (t - COME) % 0.6 or nil
		if kind == "tap" and t >= COME and t < COME + 0.45 then ago = t - COME end
		rings.Visible = ago ~= nil and ago < 0.45
		if rings.Visible then
			local wide = size * (0.25 + 1.5 * ago)
			rings.Position, rings.Size, rings.ImageTransparency = UDim2.fromOffset(point.X, point.Y), UDim2.fromOffset(wide, wide), ago / 0.45
		end
		return down, way, kind == "tap" and t - COME or nil
	end
	return self
end

-- With a mouse and keys there is nothing on the screen to press, so the thing itself is drawn, on the note: a mouse and a little plane that
-- leans with it ("steer"), a finger held on its left or right button ("shoot", "second"), or held on a key beside the picture of what
-- it does ("brake", "bolt"). Hand.lesson(parent, z) gives back its frame and show(what, key); show(nil) puts it away.
Hand.WIDE, Hand.TALL = { steer = 360, shoot = 196, second = 196, brake = 330, bolt = 330 }, 140 -- its room, at 1080p
function Hand.lesson(parent, z)
	z = z or 1
	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.Size, frame.Visible, frame.ZIndex, frame.Parent = "Lesson", 1, UDim2.fromOffset(Hand.WIDE.steer, Hand.TALL), false, z, parent
	local mouse, other = Guide.picture(frame, "mouse", 0, 0, 128), Guide.picture(frame, "plane", 0, 0, 120)
	local cap = PaperUI.words(frame, "Key", "", 14, 26, 164, 78, 40)
	cap.BackgroundTransparency, cap.BackgroundColor3, cap.TextXAlignment, cap.TextScaled = 0, Color3.fromRGB(250, 250, 245), Enum.TextXAlignment.Center, true
	Instance.new("UITextSizeConstraint", cap).MaxTextSize = 40
	Instance.new("UICorner", cap).CornerRadius = UDim.new(0, 12)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight, pad.Parent = UDim.new(0, 12), UDim.new(0, 12), cap
	local edge = Instance.new("UIStroke")
	edge.Thickness, edge.Color, edge.ApplyStrokeMode, edge.Parent = 5, PaperUI.INK, Enum.ApplyStrokeMode.Border, cap
	mouse.ZIndex, other.ZIndex, cap.ZIndex = z, z, z
	local hand = Hand.new(frame, z + 1)
	return frame, function(what, key)
		frame.Visible = what ~= nil
		if not what then hand.hide(); return end
		local steer, second, keyed = what == "steer", what == "second", what == "brake" or what == "bolt"
		mouse.Visible, other.Visible, cap.Visible = not keyed, steer or keyed, keyed
		if keyed then
			local down = hand.show("hold", Vector2.new(100, 76), 112)
			local long = key == "Space" -- (shaped like the real one: the space bar long and low)
			cap.Text, cap.Size = key or "", UDim2.fromOffset(long and 172 or 122, long and 58 or 88)
			cap.Position = UDim2.fromOffset(long and 10 or 40, (long and 36 or 20) + (down and 6 or 0)) -- (it goes down under the finger)
			Guide.set(other, what)
			other.Position, other.Rotation = UDim2.fromOffset(262, 66), 0
			other.ImageTransparency = down and 0 or 0.45 -- (and what it does wakes up)
			return
		end
		Guide.set(mouse, steer and "mousePlain" or "mouse")
		if second then mouse.ImageRectSize, mouse.ImageRectOffset = Vector2.new(-256, 256), Vector2.new(1024, 512) end -- (turned over: its coloured button is the right one)
		local at = Vector2.new(steer and 104 or second and 62 or 128, 66)
		if steer then
			local _, way = hand.show("drag", at + Vector2.new(12, 22), 112, 32)
			mouse.Position = UDim2.fromOffset(at.X + way.X * 32, at.Y + way.Y * 32)
			Guide.set(other, "plane")
			other.ImageTransparency = 0
			other.Position, other.Rotation = UDim2.fromOffset(268 + way.X * 16, 66 + way.Y * 16), 30 + 38 * way.X
		else
			mouse.Position = UDim2.fromOffset(at.X, at.Y)
			hand.show("hold", at + Vector2.new(second and 22 or -22, -28), 112, nil, not second)
		end
	end
end

return Hand
