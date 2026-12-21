-- The cheap way to change many pieces every frame (measured: docs/research/ENGINE-COSTS-2026-12-20.md). Changing how
-- see-through a piece is costs the engine about six times as much as moving it, and one call that moves them all costs
-- less than half of moving them one by one. So a piece is written only when the change could be seen, and moves are
-- gathered and sent together. The meshes the trails bend get the same: every point goes in one call.
local Thrift = {}

local FADE, SIZE = 0.05, 0.02 -- the smallest change of see-through and of size worth sending
local known = setmetatable({}, { __mode = "k" }) -- part -> what it was last told
local moved, frames, count = {}, {}, 0

-- alpha: 0 solid, 1 hidden. coarse: how many times bigger a step may be (small or far pieces).
function Thrift.pose(part: BasePart, cf: CFrame, size: Vector3?, alpha: number?, color: Color3?, coarse: number?)
	local was = known[part]
	if not was then was = { alpha = part.Transparency }; known[part] = was end
	local step = coarse or 1
	if alpha then
		alpha = if alpha < 0.01 then 0 elseif alpha > 0.99 then 1 else alpha
		if alpha ~= was.alpha and (alpha == 0 or alpha == 1 or was.alpha == 1 or math.abs(alpha - was.alpha) >= FADE * step) then
			part.Transparency, was.alpha = alpha, alpha
		end
		if was.alpha == 1 then return end -- hidden: where it is and how big can wait
	end
	if size then
		local old = was.size
		if not old or (size - old).Magnitude >= SIZE * step * old.Magnitude then part.Size, was.size = size, size end
	end
	if color and color ~= was.color then part.Color, was.color = color, color end
	count += 1
	moved[count], frames[count] = part, cf
end

function Thrift.hide(part: BasePart)
	local was = known[part]
	if was and was.alpha == 1 then return end
	if was then was.alpha = 1 else known[part] = { alpha = 1 } end
	part.Transparency = 1
end

-- Send the gathered moves. The hangar's pages draw outside the workspace, where the one call does not reach.
function Thrift.flush(preview: any)
	if count == 0 then return end
	if preview then
		for i = 1, count do moved[i].CFrame = frames[i] end
	else
		for i = count + 1, #moved do moved[i], frames[i] = nil, nil end
		workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	count = 0
end

-- A mesh whose points are written with the same calls as before, but sent in one batch by flush().
local Sheet = {}
Sheet.__index = Sheet
local function add(list, id, value)
	local n = list.n + 1
	list.n, list.ids[n], list.values[n] = n, id, value
end
function Sheet:SetPosition(id, value) add(self.points, id, value) end
function Sheet:SetUV(id, value) add(self.uvs, id, value) end
function Sheet:SetColor(id, value) add(self.colors, id, value) end
function Sheet:SetColorAlpha(id, value) add(self.alphas, id, value) end
function Sheet:Destroy() self.mesh:Destroy() end
function Sheet:flush()
	for _, list in self.lists do
		if list.n == 0 then continue end
		for i = #list.ids, list.n + 1, -1 do list.ids[i], list.values[i] = nil, nil end
		self.mesh:BatchSetValues(list.ids, list.values)
		list.n = 0
	end
end
function Thrift.sheet(mesh: EditableMesh)
	local function list() return { n = 0, ids = {}, values = {} } end
	local self = { mesh = mesh, points = list(), uvs = list(), colors = list(), alphas = list() }
	self.lists = { self.points, self.uvs, self.colors, self.alphas }
	return setmetatable(self, Sheet)
end

return Thrift
