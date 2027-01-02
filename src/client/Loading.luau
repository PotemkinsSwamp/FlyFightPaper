-- Loading screen on the classroom bulletin board (same art as the main menu): crayon title, a card saying what is
-- loading, a crayon progress bar and the paper plane flying across. Its own pictures load first.
local Players = game:GetService("Players")
local Content = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local NativeAssets = require(Root:WaitForChild("Shared"):WaitForChild("NativeAssets"))
local UIAssets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local Loading = {}

local cover, status, fill, skipNote, shownAt
local menuReady, townReady = false, false
local barAt, barFrom = 0, 0 -- how full the bar is, and where it starts (half way for whoever came from another room: Loading.moving)
local function bar(share)
	barAt = math.max(barAt, barFrom + (1 - barFrom) * math.clamp(share, 0.02, 1)) -- (never backwards)
	fill.Size = UDim2.fromOffset(610 * barAt, 80)
end
-- Play waits until every town shape is on the phone (Alan 2026-11-29: blurry then sharp is fine, invisible is not),
-- this long at most after the town arrives.
local SHAPES_WAIT = 45
local shapesDone = false
local LINES = {
	"The other pilots are setting up the classroom...", "Colouring in the pages...", "Folding paper planes...",
	"Sharpening the pencils...", "Drawing the roads on the rug...", "Taping the town together...",
	"Winding up the toy train...", "Hanging the paper chains...", "Filling the paint jars...",
	"Stacking the books into towers...", "Practising loop-the-loops...", "Picking the best paper...",
}
local FIRST_NOTE = "The first load is the longest. Next time it's much faster!"
-- Still here after a few seconds: why, and how long (Alan 2026-12-21: his loads in a few seconds, some take 30).
local SLOW_NOTE, SLOW_AFTER = "On a device low on storage,\nloading can take up to 30 seconds.", 5

-- Called first thing on join so the player never sees the bare room while the game connects.
function Loading.show()
	shownAt = os.clock()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local menu, results = UIAssets.mainmenu, UIAssets.results
	local sheet
	cover, sheet = PaperUI.screen(playerGui, "LoadingClassroom", menu.bg)
	cover.Parent.DisplayOrder = 100
	local image, words = PaperUI.image, PaperUI.words
	image(sheet, "Title", menu.title, 450, 140, 1010, 340, -1)
	-- (As tall as its picture at this width: 380 drew the paper only 653 wide, and two lines of words ran off it.)
	local card = image(sheet, "Card", results.xpCard, 560, 510, 800, 466, 1)
	status = words(card, "Status", "Loading the classroom", 70, 74, 660, 140, 56)
	status.TextXAlignment, status.TextWrapped = Enum.TextXAlignment.Center, true
	fill = image(card, "Fill", results.xpFill, 95, 230, 1, 80)
	fill.AnchorPoint, fill.Position, fill.ScaleType = Vector2.new(0, 0.5), UDim2.fromOffset(95, 270), Enum.ScaleType.Stretch
	barAt, barFrom = 0, playerGui:FindFirstChild("LoadingArrived") and 0.5 or 0
	bar(0)
	image(card, "Frame", results.xpFrame, 80, 215, 640, 110).ScaleType = Enum.ScaleType.Stretch
	-- Under the bar from the start (Alan 2026-10-28): only a phone's first join is slow.
	skipNote = words(card, "SkipNote", FIRST_NOTE, 100, 330, 600, 80, 34)
	skipNote.TextWrapped, skipNote.TextXAlignment = true, Enum.TextXAlignment.Center
	local note, pop = skipNote, Instance.new("UIScale")
	pop.Parent = note
	task.delay(SLOW_AFTER, function()
		if not note:IsDescendantOf(playerGui) then return end -- (loaded already)
		note.Text = SLOW_NOTE
		PaperUI.popUp(function(k) pop.Scale = k end)
	end)
	-- While loading, the plane keeps flying across nose first (Alan 2026-10-17), turned 24 degrees to its climb. No pin:
	-- it only gets pinned on the menu board.
	local plane = image(sheet, "Plane", menu.plane, 0, 0, 226, 195, 24)
	plane.Position = UDim2.fromOffset(-250, 760)
	TweenService:Create(plane, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), {
		Position = UDim2.fromOffset(PaperUI.W + 250, 260),
	}):Play()
	-- What the other pilots are busy with while you load (Alan 2026-10-17), a new line every few seconds.
	local mine = cover
	task.spawn(function()
		local i = math.random(#LINES)
		while mine.Parent do
			status.Text = LINES[i]; i = i % #LINES + 1
			task.wait(2.5)
		end
	end)
	-- Shown once its own art is in (first/LoadingFirst), so it never appears as a bare brown board; 10 s at most.
	local first = game.ReplicatedFirst.FlyFightPaper
	task.spawn(function()
		while not first:GetAttribute("ArtAt") and os.clock() - shownAt < 10 do task.wait(0.05) end
		mine:SetAttribute("Ready", first:GetAttribute("ArtAt") ~= nil) -- (its pictures are in: nothing to wait for out of sight)
		mine.Visible = true
		local arrived = playerGui:FindFirstChild("LoadingArrived") -- the last room's, shown through the move (first/LoadingFirst)
		if arrived then task.wait(0.1); arrived:Destroy() end
	end)
end

local function run()

	-- The words rotate on their own (see LINES); this only moves the crayon bar: each part of the load fills its share.
	local parts = {}
	local function progress()
		local fraction = 0
		for _, part in parts do fraction += part.span * part.done / math.max(part.total, 1) end
		bar(fraction)
	end
	-- Seconds spent in each step, kept on workspace (LoadTimes) so slow joins can be traced.
	local started, times = game.ReplicatedFirst.FlyFightPaper:GetAttribute("FirstAt") or shownAt or os.clock(), {}
	local function lap(step) table.insert(times, string.format("%s %.1f", step, os.clock() - started)); workspace:SetAttribute("LoadTimes", table.concat(times, ", ")) end
	lap("game in")
	-- Frame rate, picture memory and files waiting every 2.5 s while loading, for the load recorder (phone v364: the whole screen
	-- blurry until 35 s, then sharp all at once; Roblox is said to soften pictures when a phone is short of memory).
	local health, frames, done = {}, 0, false
	local counter = game:GetService("RunService").RenderStepped:Connect(function() frames += 1 end)
	task.spawn(function()
		local Stats = game:GetService("Stats")
		while not done and #health < 60 do
			frames = 0
			task.wait(2.5)
			table.insert(health, string.format("%d/%d/%d", frames / 2.5, Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture), Content.RequestQueueSize))
		end
		counter:Disconnect()
	end)
	-- Nothing else is asked for until the loading screen's own art is in (2026-10-25 phone: after a 10 s limit the menus
	-- shared the slow connection with it, and its board stayed blurry for 25 s). 30 s at most.
	while not game.ReplicatedFirst.FlyFightPaper:GetAttribute("ArtAt") and os.clock() - started < 30 do task.wait(0.05) end
	local artFailed = game.ReplicatedFirst.FlyFightPaper:GetAttribute("ArtFailed") or 0
	local first = game.ReplicatedFirst.FlyFightPaper
	lap(string.format("loading screen (queue %s, slowest %s%s)", tostring(first:GetAttribute("QueueAtStart")), tostring(first:GetAttribute("ArtSlowest")),
		artFailed > 0 and (", " .. artFailed .. " failed") or ""))
	-- (No "free line" wait here any more: it didn't help on phone v367, and cost phone v1232 a full second.)
	-- First-impression order (Alan 2026-11-30): what a player sees first loads first. Everything the main menu shows is
	-- in when the loading screen goes (~4 s); what the next likely tap shows (Play's HUD, in-match menus and phone
	-- buttons; the Training board) is in ~2 s later; then the other main-menu doors (hangar, settings, unlock, the
	-- training range); every other screen (shop, emote shop, playtime map) fetches its own pictures when opened. (Phone
	-- v1170 waited 97 s for a menu that needed every screen first; v1232 still had ~800 files in line after the screen
	-- went, the in-game menus blurry ~30 s.) PreloadAsync rejects mesh ids given as text, so the plane pieces go in as
	-- the things themselves.
	-- The Gift Calendar too: it pops up over the menu on a returning player's first join of the day (Alan's phone
	-- 2026-12-14: its words floated with no paper; it was last in line). 4 files.
	local MENU = { "dailygift" }
	-- What the main menu (MenuBoard) shows of the other sets, and no more of them: its corkboard went on 2027-01-02.
	local Main, Shop = UIAssets.mainmenu, UIAssets.shop
	local MENU_EXTRA = { UIAssets.ingame.stickyWide, Main.strip, Main.plane, Main.smiley, Main.boardChest, Main.boxRed, UIAssets.profile.card, UIAssets.profile.pieces1, UIAssets.profile.pieces2, UIAssets.guide, UIAssets.results.goldStar,
		Shop.itemSquare, Shop.iconPaperSmall, Shop.tabTicket, Shop.iconGiftBox, Shop.rays, Shop.burstNew, UIAssets.deskMenu.stripYellow, UIAssets.deskMenu.stripRed, UIAssets.deskMenu.wrench,
		UIAssets.ingame.clipboard, UIAssets.ingame.bountyTarget, UIAssets.hangarShelf.statLabel, UIAssets.hud.pinRed, UIAssets.hud.pinBlue, UIAssets.day.ballRed }
	local NEXT = { "results", "hud", "ingame", "deskMenu", "touch" }
	-- Pieces of other sets that Play's screens show (phone v1235: these came at 29 s, blurry at the desk): the desk menu's
	-- stats sheet, bars and buttons (DeskHangar), the flying display's bars (FlightHUD).
	local Shelf = UIAssets.hangarShelf
	local NEXT_EXTRA = { { bg = Main.bg }, UIAssets.hangar.bar, UIAssets.hangar.buttonGreen, UIAssets.unlock.buttonCream, Shelf.statsPaper,
		Shelf.statBox, Shelf.statBoxEmpty, Shelf.statLabel, Shelf.outline, Shelf.buttonOrange }
	local TRAIN = { "trainingboard", "tutorial" }
	local SOON = { "hangar", "hangarShelf", "settings", "unlock", "range", "targets" }
	-- Everything else, last in line (Alan 2026-12-12: a screen opened later showed its buttons before its paper):
	-- these used to fetch only when first opened.
	local LATER = { "planner", "playtime", "profile", "ranks", "foldCards", "weapons", "shop", "shopdeals", "emoteshop" }
	-- Pictures go in on picture labels: PreloadAsync doesn't fetch id text (see first/LoadingFirst).
	local function image(id) local label = Instance.new("ImageLabel"); label.Image = id; return label end
	-- A piece packed into a menu sheet (first/UISheets) loads as its sheet.
	local Sheets = require(game.ReplicatedFirst.FlyFightPaper.UISheets)
	local seen = {}
	local BoardPlate = require(game.ReplicatedFirst.FlyFightPaper.BoardPlate)
	local MenuArt = require(game.ReplicatedFirst.FlyFightPaper.MenuArt)
	local keepDrawn = Players.LocalPlayer.PlayerGui:FindFirstChild("KeepDrawn")
	-- What each file is drawn on while loading, put on screen only when its turn in the queue comes: anything drawn
	-- the engine fetches at once by itself (phone v364: 4 boards and 14 menu sheets drawn together at the start
	-- jumped the 3-at-a-time line; menus 48.5 s, the loading screen blurry until 35 s).
	local show = {}
	local function walk(t, into, flatOnly)
		for key, v in t do
			if key == "bg" and type(v) == "table" then
				-- A board loads the way the screens draw it (first/BoardPlate), drawn full size until the menu is up: a
				-- phone fetches a 3D picture only as sharp as it's drawn, and as a menu picture it'd be another download.
				-- ponytail: the main menu's board is drawn twice while loading (first/LoadingFirst has one too); harmless.
				if not seen[v[1]] then
					for _, id in v do seen[id] = true end
					local board, decals = BoardPlate.new(v)
					board.Size, board.ImageTransparency = UDim2.fromScale(1, 1), require(game.ReplicatedFirst.FlyFightPaper.Unseen)
					for _, decal in decals do show[decal] = board; table.insert(into, decal) end
				end
			elseif type(v) == "table" then walk(v, into, flatOnly)
			elseif type(v) == "string" and v:find("^rbxassetid://%d") then
				v = Sheets[v] and Sheets[v][1] or v
				-- A menu-only file loads the way its screens draw it (first/MenuArt), drawn full size until the menu is up;
				-- `flatOnly` screens draw every piece as an ordinary picture (the Training board: first/MenuArt).
				if not seen[v] then
					seen[v] = true
					local texture = not flatOnly and MenuArt.preload(v, nil)
					if texture then show[texture] = texture:FindFirstAncestorOfClass("ViewportFrame") end
					table.insert(into, texture or image(v))
				end
			end
		end
	end
	local menus, play, training, screens = {}, {}, {}, {}
	for _, name in MENU do walk(UIAssets[name], menus) end
	walk(MENU_EXTRA, menus)
	-- The main menu's pictures stay drawn until the menu is up, like the loading screen's (first/LoadingFirst: the
	-- engine throws away preloaded pictures nothing draws).
	if keepDrawn then
		for _, label in menus do
			if not label:IsA("ImageLabel") then continue end -- (boards and 3D cards: drawn when their turn comes)
			label.Size, label.BackgroundTransparency, label.ImageTransparency = UDim2.fromScale(0.5, 0.5), 1, require(game.ReplicatedFirst.FlyFightPaper.Unseen) -- (real size: see first/LoadingFirst)
			show[label] = label
		end
	end
	for _, name in NEXT do walk(UIAssets[name], play, true) end
	walk(NEXT_EXTRA, play, true)
	for _, name in TRAIN do walk(UIAssets[name], training, true) end
	for _, name in SOON do walk(UIAssets[name], screens) end
	local later = {}
	for _, name in LATER do walk(UIAssets[name], later) end
	local town, shapes = {}, {}
	local function collect(parent)
		-- Skin looks load when a plane wears one, not at join (Alan's phone v1170: ~1,800 of them were asked for).
		local skins = parent:FindFirstChild("SkinLooks")
		for _, item in parent:GetDescendants() do
			if skins and item:IsDescendantOf(skins) then continue end
			if item:IsA("MeshPart") then
				local key = item.MeshId .. "|" .. item.TextureID -- one part per shape (toys repeat a lot)
				if not shapes[key] then shapes[key] = true; table.insert(town, item) end
			elseif item:IsA("SurfaceAppearance") or item:IsA("Decal") or item:IsA("Texture") then table.insert(town, item) end
		end
	end
	-- One queue for the whole load, from the first menu picture to the last town group (Alan 2026-10-27): steps that
	-- each waited for their slowest file left the line idle. 8 downloads side by side (phones 3, below). Menus one file per request (so the bar moves); the town's thousands in groups of 40.
	-- `limit` s per request at most: a few plane pieces kept in ReplicatedStorage never report back (2 s), and now and
	-- then a town group of 40 doesn't either (real PC v328: 48 s on one; 12 s now). Each would hold a slot for good; it
	-- keeps loading on its own. A part's time is logged when its last request is back; one never finished shows "cut"
	-- (3 minutes in all, or nothing back for 45 s). The bar follows only what the loading screen waits for (Alan
	-- 2026-11-30: it didn't show the real loading): the menu's pictures 40%, the town arriving 10%, its shapes 50%, so
	-- it's full as the screen closes. The rest loads on behind and has no share.
	local queue, nextJob, running, closed, failures = {}, 1, 0, false, 0
	local menuJobs, nextIn = math.huge, false -- (the other doors wait in the queue until the next tap's pictures are in)
	-- The load recorder (server LoadLog): this join's times so far, read later in Studio.
	local function report()
		local view = workspace.CurrentCamera.ViewportSize
		Root.RoundAction:FireServer("loadTimes", { times = workspace:GetAttribute("LoadTimes"), skipped = workspace:GetAttribute("LoadSkippedAt"),
			failures = failures, health = table.concat(health, " "), device = string.format("%s%s %dx%d", require(script.Parent.ScreenFit).kind(),
				game:GetService("UserInputService").TouchEnabled and " touch" or "", view.X, view.Y) })
	end
	local stopAt, heard = os.clock() + 180, os.clock()
	local function add(name, items, size, limit, span)
		local part = { name = name, total = #items, done = 0, span = span }
		table.insert(parts, part)
		for i = 1, #items, size do
			table.insert(queue, { part = part, limit = limit, batch = table.move(items, i, math.min(i + size - 1, #items), 1, {}) })
		end
		if #items == 0 then lap(name) end
		return part
	end
	local function worker()
		while os.clock() < stopAt do
			local job = queue[nextJob]
			if job and nextJob > menuJobs and not nextIn then
				task.wait(0.05)
			elseif not job then
				if closed then break end
				task.wait(0.05)
			else
				nextJob += 1
				for _, item in job.batch do
					if show[item] and keepDrawn and keepDrawn.Parent then show[item].Parent = keepDrawn end
				end
				local back = false
				task.spawn(function()
					pcall(function()
						Content:PreloadAsync(job.batch, function(_, fetch)
							if fetch ~= Enum.AssetFetchStatus.Success then failures += 1 end
						end)
					end)
					back = true
				end)
				local asked = os.clock()
				while not back and os.clock() - asked < job.limit do task.wait() end
				-- Fetched is not ready: a picture never drawn takes ~0.3 s to show the first time (Alan 2026-12-12: screens
				-- opened with buttons before their paper). Each one not kept drawn is drawn small for 2 s (PaperUI.warm).
				for _, item in job.batch do
					if item:IsA("ImageLabel") then
						PaperUI.arrived[item.Image] = true
						if not show[item] then PaperUI.warm(item.Image, 2, Players.LocalPlayer.PlayerGui) end
					end
				end
				local part = job.part
				part.done += #job.batch; heard = os.clock()
				progress()
				if part.done == part.total then lap(part.name) end
			end
		end
		running -= 1
	end
	local menuPart = add("menus", menus, 1, 8, 0.4)
	menuJobs = #queue
	-- The other main-menu doors keep the line busy once the next tap's pictures are in.
	add("other screens", screens, 1, 8, 0)
	add("later screens", later, 1, 8, 0)
	-- The loading screen stays until Play is ready: the main menu's pictures and the town's shapes are in (Alan
	-- 2026-11-29: "I don't like that the menu pops up before the load is finished"). Other screens and the town's
	-- pictures go on behind; pictures sharpen as you play.
	task.spawn(function()
		while (menuPart.done < menuPart.total or not shapesDone) and os.clock() < stopAt do task.wait(0.05) end
		menuReady = true
	end)
	-- Phones 3 at a time: phone v361 at 8 took the menus 50 s (v358 at 3: 35.5 s); a phone unpacks each menu picture
	-- itself, and more at once only makes them all wait (as with the town's groups).
	local touch = game:GetService("UserInputService").TouchEnabled
	running = touch and 3 or 8
	for _ = 1, running do task.spawn(worker) end
	-- The server sends the town (streaming, docs/plan/LOAD-PLAN.md step 1) once the main menu's pictures are in (phones)
	-- or asked for (PC), so its files never queue in front of them (v358 waited: menus 35.5 s; v361/v364 overlapped:
	-- 50.0/48.5 s). Before it, in this order, each asked for all at once so it sits in Roblox's line ahead of what follows:
	-- the town's shapes (the loading screen waits for them), then the next tap's pictures, then the plane pieces.
	while (if touch then menuPart.done < menuPart.total else nextJob <= menuJobs) and os.clock() < stopAt do task.wait(0.05) end
	-- The town's shapes (server FlightService: TownShapeIds; Alan's phone v1232: they took 3.4 s of the 9.8, sharing the
	-- line with the town's pictures). The check once the town is in still decides when they're all here; this only
	-- puts them first in line.
	for id in string.gmatch(Root:GetAttribute("TownShapeIds") or "", "%S+") do
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshId = id
		task.spawn(pcall, Content.PreloadAsync, Content, { mesh })
	end
	-- The next tap's pictures, Play's first (desk menu, flying display, in-match menus, phone buttons), then the Training
	-- board's with the plane pieces, then the other doors (`nextIn`). Each stage asked for all at once, drawn almost
	-- see-through near real size and kept drawn for the whole visit: the engine throws away a preloaded picture nothing
	-- draws, and a phone fetches one only as sharp as it's drawn (lessons). Phone v1232: fetched again, small first, when
	-- the HUD first showed (in-game menus blurry ~30 s); v1235: Play's and Training's together took 9 s after the menu's
	-- (big picture files), so Play's now go alone first.
	-- Clipped to 2 px once they are in (2026-12-26): at half the screen each way, some 25 of them painted the whole screen six times over in
	-- every frame, in flight too. A menu blurry on a phone after this: the clipping made the engine let go of a sharp picture.
	local keepPlay = Instance.new("ScreenGui")
	keepPlay.Name, keepPlay.ResetOnSpawn, keepPlay.DisplayOrder = "KeepDrawnPlay", false, -10
	keepPlay.Parent = Players.LocalPlayer.PlayerGui
	local slit = Instance.new("Frame")
	slit.Name, slit.Size, slit.BackgroundTransparency, slit.ClipsDescendants, slit.Parent = "Slit", UDim2.fromOffset(2, 2), 1, true, keepPlay
	local function askAll(items, name, after)
		for _, item in items do
			if show[item] then -- a board or a 3D card: drawn until the whole load is done, like the menus'
				if keepDrawn and keepDrawn.Parent then show[item].Parent = keepDrawn end
			elseif item:IsA("ImageLabel") then
				item.Size, item.BackgroundTransparency, item.ImageTransparency = UDim2.fromScale(0.5, 0.5), 1, require(game.ReplicatedFirst.FlyFightPaper.Unseen)
				item.Parent = keepPlay
			end
		end
		local part = { name = name, total = math.max(#items, 1), done = 0, span = 0 }
		table.insert(parts, part)
		running += 1
		for _, item in items do
			task.spawn(function()
				pcall(Content.PreloadAsync, Content, { item }, function(_, fetch)
					if fetch ~= Enum.AssetFetchStatus.Success then failures += 1 end
				end)
				if item:IsA("ImageLabel") then PaperUI.arrived[item.Image] = true end -- (kept drawn: ready when a screen wants it)
				part.done += 1; heard = os.clock()
			end)
		end
		task.spawn(function()
			local since = os.clock()
			while part.done < #items and os.clock() - since < 20 do task.wait(0.1) end
			part.done = part.total
			local screen = keepPlay.AbsoluteSize
			for _, item in items do
				if item.Parent == keepPlay then item.Size, item.Parent = UDim2.fromOffset(screen.X / 2, screen.Y / 2), slit end
			end
			lap(name)
			after()
			running -= 1
		end)
	end
	-- The plane pieces, all asked for at once (phone v390: one at a time after the town, they waited behind its ~2,000
	-- files and took 10 s). A few kept in ReplicatedStorage never report back, so the part counts as in after 20 s at most.
	local function askPlanes()
		collect(Root:WaitForChild("Assets"))
		local planePart = { name = "planes", total = math.max(#town, 1), done = 0, span = 0 }
		table.insert(parts, planePart)
		running += 1
		for _, item in town do
			task.spawn(function()
				pcall(Content.PreloadAsync, Content, { item }, function(_, fetch)
					if fetch ~= Enum.AssetFetchStatus.Success then failures += 1 end
				end)
				if planePart.done < planePart.total then planePart.done += 1 end
				heard = os.clock()
			end)
		end
		task.spawn(function()
			local since = os.clock()
			while planePart.done < #town and os.clock() - since < 20 do task.wait(0.1) end
			planePart.done = planePart.total
			lap("planes")
			running -= 1
		end)
	end
	askAll(play, "play screens", function()
		askAll(training, "training", function() nextIn = true end)
		askPlanes()
	end)
	local arrivePart = { name = "town arriving", total = 1, done = 0, span = 0.1 }
	local shapePart = { name = "town shapes", total = 1, done = 0, span = 0.5 }
	table.insert(parts, arrivePart)
	table.insert(parts, shapePart)
	Root:WaitForChild("RoundAction"):FireServer("sendTown")
	Loading.waitTown()
	arrivePart.done = 1
	progress()
	lap("town arrived")
	-- The town's shapes, asked for here so we know when they're in (GetAssetFetchStatus said "None" for 613 of 747
	-- shapes Studio was already drawing). Each goes in as a childless copy of one piece per shape, so only the shape
	-- is asked for, not its pictures. All asked for at once, one per request, like the plane pieces (groups of 40 stalled
	-- 12 s each in Studio, single ones never did).
	task.spawn(function()
		local copies, seen, back = {}, {}, 0
		for _, model in { workspace:FindFirstChild("Arena"), workspace:FindFirstChild("CityRug") } do
			for _, item in model and model:GetDescendants() or {} do
				if item:IsA("MeshPart") and item.MeshId ~= "" and not seen[item.MeshId] then
					seen[item.MeshId] = true
					-- Copy only the part. Cloning its decals, maps and joints just to
					-- throw them away adds a spike on the way into the room.
					local copy = Instance.fromExisting(item)
					table.insert(copies, copy)
				end
			end
		end
		local lastBack = os.clock()
		shapePart.total = math.max(#copies, 1)
		for _, copy in copies do
			task.spawn(function()
				pcall(Content.PreloadAsync, Content, { copy }); back += 1; lastBack = os.clock()
				shapePart.done = math.min(back, shapePart.total); progress()
			end)
		end
		-- Done when all are back, or 98% are and nothing has come back for 5 s (phone v1174: 3 of 747 never reported
		-- back and held Play for the whole 45 s).
		local since = os.clock()
		while back < #copies and not (back >= #copies * 0.98 and os.clock() - lastBack > 5) and os.clock() - since < SHAPES_WAIT do task.wait(0.1) end
		for _, copy in copies do copy:Destroy() end
		shapePart.done = shapePart.total
		progress()
		shapesDone = true
		lap(string.format("town shapes (%d of %d)", back, #copies))
		report() -- the times so far: the whole load can outlast a short visit on a phone (Alan 2026-11-29: no record)
	end)
	-- The town's own pictures: Roblox fetches every piece's shape and maps by itself as the town arrives (phone v368:
	-- ~3,000 files waiting, all in by 33 s), so asking for them again only re-checked them (15 s more). Its share of
	-- the bar follows Roblox's line instead, done once the line stays (nearly) empty for a second.
	local townPart = { name = "town pictures", total = 1, done = 0, span = 0 }
	table.insert(parts, townPart)
	running += 1
	task.spawn(function()
		local peak, calm, since = 1, os.clock(), os.clock()
		while os.clock() < stopAt and os.clock() - since < 60 do -- ponytail: 60 s cap, in case the line never quite empties
			local waiting = Content.RequestQueueSize
			peak = math.max(peak, waiting)
			townPart.total, townPart.done, heard = peak, peak - waiting, os.clock()
			progress()
			if waiting > 5 then calm = os.clock() elseif os.clock() - calm > 1 then break end
			task.wait(0.25)
		end
		townPart.done = townPart.total
		progress()
		lap(townPart.name)
		running -= 1
	end)
	closed, heard = true, os.clock()
	while running > 0 and os.clock() < stopAt and os.clock() - heard < 45 do task.wait(0.1) end
	for _, part in parts do
		if part.done < part.total then lap(part.name .. " cut") end
	end
	workspace:SetAttribute("AssetLoadFailures", failures)
	-- ponytail: no "pictures didn't load" note (Alan 2026-10-17: it showed every join; the count stays in AssetLoadFailures).
	lap("done")
	done = true
	print("FlyFightPaper load times (seconds): " .. workspace:GetAttribute("LoadTimes")) -- readable on a phone: type /console in chat
	report()
end

function Loading.run()
	if not cover then Loading.show() end
	-- Whatever goes wrong while loading, the player still gets in (2026-10-25: an error here kept a published
	-- build on the loading screen for good). Skip lets them in early; the loading carries on behind the menu.
	local finished = false
	task.spawn(function()
		local ok, problem = pcall(run)
		if not ok then warn("Loading stopped early: " .. tostring(problem)) end
		finished = true
		Loading.finished = true -- (Hangar.warmSkins starts after this)
		-- The other screens keep loading behind the menu (Alan 2026-11-29), drawn faintly here until they're all in.
		local keep = Players.LocalPlayer.PlayerGui:FindFirstChild("KeepDrawn")
		if keep then keep:Destroy() end
	end)
	-- ...and until the server has decided this room (RoomSettled; a move sets Routing first), so a moved player never
	-- sees the menu before the move (Alan's phone, v1958: menu up in 1.3 s, the move a second later).
	-- ponytail: 15 s cap so a lost answer never holds the menu; the server's own wait for the save is 30 s.
	local player = Players.LocalPlayer
	local function settled() return player:GetAttribute("RoomSettled") or player:GetAttribute("Routing") or os.clock() - shownAt > 15 end
	while not ((finished or menuReady) and settled()) do task.wait(0.1) end
	if not finished then workspace:SetAttribute("LoadSkippedAt", os.clock() - (game.ReplicatedFirst.FlyFightPaper:GetAttribute("FirstAt") or shownAt)) end
	while Loading.isMoving do task.wait(0.1) end -- (moved to another room meanwhile: the screen stays up through it)
	-- It goes once the menu behind it has drawn (Alan 2026-12-17): the menu starts after this and waits out of sight for
	-- its pictures (PaperUI.screen), so its plain brown showed for 0.2 s. Half a second for a menu that stays away (a
	-- first lesson, a match joined at once), 5 s at most.
	local screen = cover.Parent
	task.spawn(function()
		local since, drawn, away = os.clock(), 0, nil
		while drawn < 3 and os.clock() - since < 5 do
			task.wait()
			local board = player.PlayerGui:FindFirstChild("MenuBoard")
			local menu = board and board:FindFirstChild("Cover")
			if menu and menu.Visible then
				drawn = if menu:GetAttribute("Drawn") then drawn + 1 else 0 -- (its papers, and your plane behind them: MenuBoard)
			elseif menu then
				away = away or os.clock()
				if os.clock() - away > 0.5 then break end
			end
		end
		while Loading.isMoving or Loading.holding do task.wait(0.1) end
		screen:Destroy()
	end)
end

-- A room move (Matchmaking sets Routing; Alan 2026-12-03): the loading screen stays up, or comes back, while the save is
-- handed over, and Roblox shows it through the move too, so a moved player sees one loading screen, never the menu or
-- Roblox's own screen in between. A move that fails takes back the screen it put up.
local movingScreen
function Loading.moving(on)
	Loading.isMoving = on
	if on then
		if not (cover and cover.Parent and cover.Parent.Parent) then Loading.show(); movingScreen = cover.Parent end
		pcall(function() game:GetService("TeleportService"):SetTeleportGui(cover.Parent) end)
		-- The bar creeps on to half way while the next room opens (Alan 2026-12-29, 12 s of a bar that stood still: "is it broken?"). The rest
		-- is that room's own loading.
		task.spawn(function()
			local since, mine = os.clock(), cover
			while Loading.isMoving and mine.Parent do bar(0.5 * (1 - math.exp((since - os.clock()) / 5))); task.wait() end
		end)
	elseif movingScreen then
		movingScreen:Destroy(); movingScreen = nil
	end
end

-- The town's parts (not yet their pictures) are all on this phone: the room, the rug and the plane pieces.
function Loading.waitTown()
	local room
	repeat room = workspace:FindFirstChild("Arena") or workspace:FindFirstChild("GreyboxRoom"); if not room then task.wait(0.1) end until room
	local assets = Root:WaitForChild("Assets")
	local function ready(model) return model and NativeAssets.ready(model) end
	while not (ready(room) and ready(assets) and (ready(workspace:FindFirstChild("CityRug")) or room.Name == "GreyboxRoom")) do task.wait(0.1) end
	return room, assets
end

-- A first visit (Alan 2026-12-23: no menu before the first match): this one loading screen stays up until the plane is on
-- its desk. join(): asks for the desk once the town is in; here(): the plane is there. After 8 s it goes anyway.
function Loading.straight(join, here)
	Loading.holding = true
	local own
	if not (cover and cover.Parent and cover.Parent.Parent) then Loading.show(); own = cover.Parent end
	task.spawn(function()
		while not townReady do task.wait(0.1) end
		local since = os.clock()
		while not shapesDone and os.clock() - since < SHAPES_WAIT do task.wait(0.1) end
		join()
		since = os.clock()
		while not here() and os.clock() - since < 8 do task.wait() end
		task.wait(0.3) -- (the camera is at the desk)
		Loading.holding = false
		if own then own:Destroy() end
	end)
end

-- Bootstrap calls this once everything that needs the town has started.
function Loading.ready() townReady = true end

-- Play, Fly and Training wait for the town's parts and shapes if they aren't here yet (a slow phone): the loading
-- screen comes back until they are (shapes: SHAPES_WAIT s at most), then the action goes ahead. Before its pictures
-- arrive a piece shows in its own colour (server: config/town-colours.json), then sharpens; without its shape it
-- would be invisible.
function Loading.town(action)
	if not townReady or not shapesDone then
		Loading.show()
		while not townReady do task.wait(0.1) end
		local since = os.clock()
		while not shapesDone and os.clock() - since < SHAPES_WAIT do task.wait(0.25) end
		cover.Parent:Destroy()
	end
	action()
end

return Loading
