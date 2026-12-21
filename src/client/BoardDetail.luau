-- Boards that sharpen as you come closer (Alan 2026-12-21, docs/decisions/2026-12-21-boards-sharpen-as-you-come-closer.md).
-- The engine draws a SurfaceGui in full at any distance, behind walls too, so a board with a lot on it is written in
-- several versions, sharpest first, and only the one its size on screen needs is on.
local BoardDetail = {}

local EVERY = 0.15 -- seconds between looks
local SLACK = 1.12 -- a board you leave keeps its sharper version this much longer, so hovering at the edge never flickers
local boards = {} -- { part, guis, sharp (pixels each version needs, the last 0), tall (studs), now (the version shown) }

-- Which version to show. pixels: how tall the board's writing stands on the screen; now: the one showing, if any.
function BoardDetail.pick(sharp, pixels, now)
	for i, need in sharp do
		if pixels * (if now and now <= i then SLACK else 1) >= need then return i end
	end
	return #sharp
end

-- How many pixels one stud covers at the point of `part` nearest the camera.
local function pixelsPerStud(part, camera)
	local at = part.CFrame:PointToObjectSpace(camera.CFrame.Position)
	local half = part.Size / 2
	local near = Vector3.new(math.clamp(at.X, -half.X, half.X), math.clamp(at.Y, -half.Y, half.Y), math.clamp(at.Z, -half.Z, half.Z))
	return camera.ViewportSize.Y / 2 / math.tan(math.rad(camera.FieldOfView) / 2) / math.max(1, (at - near).Magnitude)
end

local function look(board, camera)
	local pick = BoardDetail.pick(board.sharp, pixelsPerStud(board.part, camera) * board.tall, board.now)
	if pick == board.now then return end
	board.now = pick
	for i, gui in board.guis do gui.Enabled = i == pick end
end

-- guis: the versions, sharpest first; sharp: how many pixels tall the writing must stand for each; tall: its height in studs.
function BoardDetail.watch(part, guis, sharp, tall)
	local board = { part = part, guis = guis, sharp = sharp, tall = tall }
	table.insert(boards, board)
	look(board, workspace.CurrentCamera)
	guis[1].Destroying:Connect(function()
		local at = table.find(boards, board)
		if at then table.remove(boards, at) end
	end)
	if #boards > 1 then return end
	task.spawn(function()
		while #boards > 0 do
			task.wait(EVERY)
			for _, each in boards do look(each, workspace.CurrentCamera) end
		end
	end)
end

return BoardDetail
