-- The hand that shows how (Alan 2026-12-26, docs/decisions/2026-12-26-learnable-with-the-words-covered.md): one crayon hand for the whole
-- game, with three movements on the real thing: tap, hold and drag. The words stay beside it for whoever reads.
-- Hand.new(parent, z): show(kind, at, size, reach, left) each frame while it's wanted (at: where the fingertip goes, in the parent's
-- pixels; left: it comes from the left, so what is under and right of the finger stays in sight),
-- hide() when it isn't. show gives back whether the finger is down, and for a drag which way (a Vector2, -1 to 1).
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

return Hand
