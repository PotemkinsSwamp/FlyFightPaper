-- Names with their rank badges (shared/Ranks, docs/systems/ranks.md; Alan 2026-11-30: "the ranks need to be everywhere
-- there is a name"). A line that names pilots is drawn over its own words label as a row of words and badges, a badge
-- just before each name; the label's own words hide. The row copies the label's font, colour, loudness, edge and
-- alignment. Every piece is measured first and the whole line shrinks by one share when it is wider than `room`.
local TextService = game:GetService("TextService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Ranks = require(Root.Shared.Ranks)
local PaperUI = require(script.Parent.PaperUI)

local NameLine = {}
local NBSP = utf8.char(160) -- spaces at a piece's ends would be dropped from its measured width

-- A line as parts: the text with each name marked by `marks` ({ ["\1"] = { name, level, prestige }, ... }); a name with
-- no level gets no badge.
function NameLine.parts(text, marks)
	local parts, at = {}, 1
	while true do
		local mark = text:find("[\1-\4]", at)
		local words = text:sub(at, (mark or 0) - 1)
		if words ~= "" then table.insert(parts, words) end
		if not mark then break end
		local who = marks[text:sub(mark, mark)] or {}
		if who[2] then table.insert(parts, { level = who[2], prestige = who[3] }) end
		table.insert(parts, who[1] or "")
		at = mark + 1
	end
	return parts
end

-- parts: strings, { text, colour } words in a colour of their own, and { level, prestige } badges, in reading order;
-- nil clears the row and shows the label's own words.
-- room: the line's width in the label's own units. clear: the pieces' transparency (the kill feed fades them).
function NameLine.draw(label, parts, room, clear)
	clear = clear or 0
	local ticket = (label:GetAttribute("NameLineTicket") or 0) + 1
	label:SetAttribute("NameLineTicket", ticket)
	local function clearOld(keep)
		for _, row in label:GetChildren() do if row.Name == "NameLine" and row ~= keep then row:Destroy() end end
	end
	if not parts then clearOld() end
	local strokes = {}
	for _, stroke in label:GetChildren() do if stroke:IsA("UIStroke") then table.insert(strokes, stroke) end end
	for _, stroke in strokes do stroke.Enabled = parts == nil end
	label.TextTransparency = parts and 1 or clear
	if not parts then return nil end
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency, row.Size, row.ZIndex = "NameLinePending", 1, UDim2.fromScale(1, 1), label.ZIndex
	local layout = Instance.new("UIListLayout")
	layout.FillDirection, layout.SortOrder, layout.VerticalAlignment = Enum.FillDirection.Horizontal, Enum.SortOrder.LayoutOrder, Enum.VerticalAlignment.Center
	layout.HorizontalAlignment = label.TextXAlignment == Enum.TextXAlignment.Left and Enum.HorizontalAlignment.Left
		or label.TextXAlignment == Enum.TextXAlignment.Right and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Center
	layout.Parent, row.Parent = row, label
	local cap = label:FindFirstChildOfClass("UITextSizeConstraint")
	local size = label.TextScaled and cap and cap.MaxTextSize or label.TextSize
	task.spawn(function()
		parts = table.clone(parts)
		local widths, total, colours = {}, 0, {}
		for k, part in parts do
			if type(part) == "table" and part.text then parts[k], colours[k] = part.text, part.colour; part = part.text end
			if type(part) == "string" then
				local params = Instance.new("GetTextBoundsParams")
				params.Text, params.Font, params.Size, params.Width = part:gsub(" ", NBSP), label.FontFace, size, 100000
				local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
				widths[k] = (ok and bounds.X or utf8.len(part) * size * 0.5) / size
			else
				widths[k] = 1.4 -- a badge is 1.4 text sizes wide, 1.28 tall
			end
			total += widths[k]
		end
		if label:GetAttribute("NameLineTicket") ~= ticket then row:Destroy(); return end -- drawn again meanwhile
		local s = math.max(10, math.min(size, math.floor(room / math.max(total, 0.01))))
		for k, part in parts do
			local piece
			if type(part) == "string" then
				piece = PaperUI.words(row, "Words" .. k, (part:gsub(" ", NBSP)), 0, 0, 0, 0, s)
				piece.FontFace, piece.TextColor3, piece.TextXAlignment = label.FontFace, colours[k] or label.TextColor3, Enum.TextXAlignment.Left
				piece.Size, piece.TextTransparency = UDim2.new(0, widths[k] * s, 1, 0), clear
				for _, key in { "Loud", "BlackOutline" } do piece:SetAttribute(key, label:GetAttribute(key)) end
				for _, stroke in strokes do local copy = stroke:Clone(); copy.Enabled = true; copy.Parent = piece end
			else
				piece = Ranks.badge(part.level, part.prestige)
				piece.Size, piece.ImageTransparency, piece.Parent = UDim2.fromOffset(math.round(s * 1.4), math.round(s * 1.28)), clear, row
				for _, star in piece:GetChildren() do star.ImageTransparency = clear end
			end
			piece.LayoutOrder, piece.ZIndex = k, row.ZIndex
		end
		clearOld(row)
		row.Name = "NameLine"
	end)
	return row
end

return NameLine
