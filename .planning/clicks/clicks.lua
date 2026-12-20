-- Asked by clicks.py in a Play's client: what is on the screen, what takes a tap where.
local gui = game.Players.LocalPlayer.PlayerGui
local function shown(o) while o and not o:IsA("LayerCollector") do if o:IsA("GuiObject") and not o.Visible then return false end o = o.Parent end return o ~= nil and o:IsA("ScreenGui") and o.Enabled and o end
local function path(o) local l = {} while o and o ~= gui do table.insert(l, 1, o.Name) o = o.Parent end return table.concat(l, "/") end
local function OPEN()
	local l = {}
	for _, g in gui:GetChildren() do
		local c = g:IsA("ScreenGui") and g.Enabled and g:FindFirstChild("Cover")
		if c and c.Visible then table.insert(l, g.Name) elseif g:IsA("ScreenGui") and g.Enabled and (g.Name == "PitStop" or g.Name == "TouchLayoutEditor" or g.Name == "DeskHangar") and not c then table.insert(l, g.Name) end
	end
	table.sort(l) return table.concat(l, ",")
end
local function SNAP()
	local l = {}
	for _, o in gui:GetDescendants() do
		if o.Name ~= "Chest" and (o:IsA("TextLabel") or o:IsA("TextBox") or o:IsA("ImageLabel") or o:IsA("ImageButton")) and shown(o) and not path(o):find("^Dev") then
			local what = o:IsA("TextLabel") and (o.Text:match("^%d+%.?%d*%%?$") or (o.Text:gsub("%d+", "#"))) or o:IsA("TextBox") and o.Text or (o.Image:match("%d+") or "") .. tostring(o.ImageColor3) .. tostring(o.ImageRectOffset)
			table.insert(l, path(o) .. "|" .. what:gsub("\n", " "))
		end
	end
	-- The Hangar's room writes on boards in the world, and rings the picked plane.
	local room = workspace:FindFirstChild("HangarShowroom")
	if room then
		for _, g in gui:GetDescendants() do
			if g:IsA("SurfaceGui") and g.Adornee and g.Adornee:IsDescendantOf(room) then
				for _, o in g:GetDescendants() do if o:IsA("TextLabel") and o.Visible then table.insert(l, "room/" .. g.Name .. "/" .. o.Name .. "|" .. o.Text .. tostring(g.Adornee.Color)) end end
			end
		end
		for _, p in room:GetDescendants() do if p:IsA("BasePart") and p.Name:find("Ring") then table.insert(l, "room/ring|" .. tostring(p.Position) .. tostring(p.Transparency)) end end
	end
	return OPEN() .. "\n" .. table.concat(l, "\n")
end
local function taker(x, y) -- who gets a tap here: a button, or anything that soaks taps up
	for _, o in gui:GetGuiObjectsAtPosition(x, y) do
		if o:IsA("GuiButton") and o.Interactable then return o elseif (o:IsA("TextBox") or o.Active) and not o:IsA("GuiButton") then return o end
	end
end
local function owner(o) if o and o.Name == "Hit" and o.Parent:IsA("GuiButton") then return o.Parent end return o end
-- A picture lying over the button where it still takes the tap: a press on that paper would set off what is under it.
local function over(b, x, y)
	for _, o in gui:GetGuiObjectsAtPosition(x, y) do
		if o == b or o:IsDescendantOf(b) then return nil end
		if o:IsA("ImageLabel") and o.Image ~= "" and o.ImageTransparency < .4 and not o.Name:find("hadow") and not b:IsDescendantOf(o) then return o end
	end
end
local function art(b)
	local lo, hi = b.AbsolutePosition, b.AbsolutePosition + b.AbsoluteSize
	for _, d in b:GetDescendants() do
		if d:IsA("ImageLabel") and d.ImageTransparency < .9 and d.Image ~= "" and shown(d) and not d.Name:find("hadow") then lo, hi = lo:Min(d.AbsolutePosition), hi:Max(d.AbsolutePosition + d.AbsoluteSize) end
	end
	return lo, hi
end
local function words(b) for _, d in b:GetDescendants() do if d:IsA("TextLabel") and d.Text ~= "" and not d.Name:find("hadow") then return d.Text end end return b:IsA("TextButton") and b.Text or "" end
local LOOK = { "^Card", "^Deal_", "^More%d", "^Chest_" } -- cards that show a price: a tap only opens their page (ShopScreen, EmoteShop)
local function robux(b)
	for _, p in LOOK do if b.Name:find(p) then return false end end
	if b.Name == "Buy" then return true end
	for _, o in { b, table.unpack(b:GetDescendants()) } do
		if o.Name:lower():find("robux") or o.Name == "Patch" or (o:IsA("TextLabel") and (o.Text:find("R%$") or o.Text:find("Robux") or o.Text:find("Practice"))) then return true end
		if (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.Image:lower():find("robux") then return true end
	end
	return false
end
local function BUTTONS()
	local out, http = {}, game:GetService("HttpService")
	local screen = workspace.CurrentCamera.ViewportSize
	for _, b in gui:GetDescendants() do
		local g = b:IsA("GuiButton") and b.Name ~= "Hit" and b.Name ~= "Blocker" and shown(b)
		if g and not g.Name:find("^Dev") and b.AbsoluteSize.X > 3 and b.AbsoluteSize.X * b.AbsoluteSize.Y < screen.X * screen.Y * .6 then
			local lo, hi = art(b) local ok, n, rest, odd, far, at, under, high = 0, 0, {}, nil, -1, nil, {}, 0
			local bar = game:GetService("GuiService").TopbarInset -- (Roblox's own buttons: left of bar.Min.X, its height tall)
			local mid, size = (lo + hi) / 2, hi - lo
			for i = 0, 6 do for j = 0, 4 do
				local u = Vector2.new(.08 + i * .14, .12 + j * .19)
				local p = lo + size * u
				if p.X > 0 and p.Y > -58 and p.X < screen.X and p.Y < screen.Y - 58 then
					n += 1
					if p.Y < bar.Height - 58 and p.X < bar.Min.X then high += 1 end
					local who = owner(taker(p.X, p.Y))
					if who == b or (who and who:IsDescendantOf(b) and not who:IsA("GuiButton")) then
						ok += 1
						local o = over(b, p.X, p.Y) if o then under[o.Name] = (under[o.Name] or 0) + 1 end
						local d = ((u - Vector2.new(.5, .5))).Magnitude + (i * 7 + j * 3) % 5 * .01
						if d > far then far, odd = d, { math.round(p.X), math.round(p.Y) } end
						if not at or (p - mid).Magnitude < (Vector2.new(at[1], at[2]) - mid).Magnitude then at = { p.X, p.Y } end
					else local k = who and (who.Parent.Name .. "/" .. who.Name) or "nobody" rest[k] = (rest[k] or 0) + 1 end
				end
			end end
			if ok > 0 then
				local u = {} for k, c in under do if c >= 5 then table.insert(u, k .. " " .. c) end end
				local r = {} for k, c in rest do table.insert(r, k .. " " .. c) end
				table.insert(out, http:JSONEncode({ gui = g.Name, name = b.Name, words = words(b), robux = robux(b), ok = ok, n = n, rest = table.concat(r, ", "), under = table.concat(u, ", "), high = high, odd = odd, at = at, box = { b.AbsolutePosition.X, b.AbsolutePosition.Y, b.AbsoluteSize.X, b.AbsoluteSize.Y }, w = b.AbsoluteSize.X, h = b.AbsoluteSize.Y }))
			end
		end
	end
	return table.concat(out, "\n")
end
local function HAS(name, x, y) local who = owner(taker(x, y)) return tostring(who ~= nil and who.Name == name) end
-- Art that is a button somewhere but takes no tap here: a player may try it.
local function FLAT()
	local used, out = {}, {}
	for _, b in gui:GetDescendants() do if b:IsA("ImageButton") and b.Image ~= "" then used[b.Image .. tostring(b.ImageRectOffset)] = true end end
	for _, o in gui:GetDescendants() do
		if o:IsA("ImageLabel") and used[o.Image .. tostring(o.ImageRectOffset)] and o.ImageTransparency < .9 and shown(o) and o.AbsoluteSize.X > 24 and not o:FindFirstAncestorWhichIsA("GuiButton") then
			local c = o.AbsolutePosition + o.AbsoluteSize / 2 local who = owner(taker(c.X, c.Y))
			local seen = false for _, x in gui:GetGuiObjectsAtPosition(c.X, c.Y) do if x == o then seen = true break elseif x:IsA("ImageLabel") and x.ImageTransparency < .5 and x.AbsoluteSize.X > o.AbsoluteSize.X and x.Parent ~= o then break end end
			if seen and not (who and who:IsA("GuiButton") and who.Name ~= "Blocker" and who.AbsoluteSize.X < 900) then table.insert(out, path(o) .. " '" .. words(o):sub(1, 40) .. "'") end
		end
	end
	return table.concat(out, "\n")
end

-- With this page open: what else on the screen still takes taps, and how much of it reaches the world (the desk's things).
local function LEAK(page)
	local v, found = workspace.CurrentCamera.ViewportSize, {}
	for i = 0, 31 do for j = 0, 17 do
		local x, y = v.X * (i + .5) / 32, v.Y * (j + .5) / 18 - 58
		local o = owner(taker(x, y))
		local g = o and o:FindFirstAncestorWhichIsA("LayerCollector")
		local k = not o and "the world" or g and g.Name ~= page and not g.Name:find("^Dev") and g.Name .. "/" .. o.Name or nil
		if k then found[k] = (found[k] or 0) + 1 end
	end end
	local l = {} for k, n in found do table.insert(l, k .. " " .. math.ceil(n / 5.76) .. "%") end
	return table.concat(l, ", ")
end
