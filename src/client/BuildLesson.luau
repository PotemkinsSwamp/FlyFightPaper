-- Build your plane (Alan 2026-12-29, docs/decisions/2026-12-29-new-players-are-walked-through-an-upgrade.md): in the first break, on the real
-- Customize board, with only the next thing to press lit and working: a shape, 200 Paper given, a part, and its first upgrade. A lesson that
-- runs where the player is (`here`: Tutorial asks the server for no practice plane); MenuController starts it and takes them back to Launch.
-- What they do here is real: the shape is saved and the Paper spent. The board shows the four paper parts only (HangarParts).
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Upgrades = require(Root.Shared.PartUpgrades)
local PAPER = require(Root.Generated.Economy).lesson_gift.build_paper
local PaperUI = require(script.Parent.PaperUI)
local Report = require(script.Parent.Report)
local Build = {}
local player = Players.LocalPlayer
local CARDS, PARTS = { "Card1", "Card2", "Card3", "Card4", "Card5", "Card6" }, { "body", "nose", "wings", "tail" }
local COUNT = 3.4 -- seconds the Paper's line stays
local WAIT = 6 -- seconds for the server's Paper before the lesson goes on without it: never stuck

local function paper() return player:GetAttribute("Paper") or 0 end
local function said(ctx) return ctx.data.words or "" end
-- What pressing each button is about, from what it adds: "Pick one: more Speed, or more Health."
function Build.choice(catalog, loadout, upgrades, part)
	local more = {}
	for way in Upgrades.ways(part) do
		local adds = Upgrades.gain(catalog, loadout, upgrades, part.id, way, "paper")
		if adds then table.insert(more, (adds:gsub("[%+%-]%d+ ", ""):gsub(", ", " and "))) end
	end
	if #more == 2 and more[1] ~= more[2] then return string.format("Pick one: more %s, or more %s.", more[1], more[2]) end
	return #more == 2 and "Pick one!" or "Click to make it better!"
end

-- hangar: the Hangar module (its `tour`: the board's own state and taps).
function Build.lesson(hangar)
	local function state() local tour = hangar.tour; return tour and tour.state.draft and tour.state end
	local shape = { text = said }
	shape.enter = function() shape.gotIt, shape.reach = nil, nil; Report.offer("build plane", "seen") end
	shape.update = function(ctx)
		local s = state()
		if not s or not ctx.menuOpen() then return false end
		ctx.data.from = ctx.data.from or s.draft.body
		if s.draft.body ~= ctx.data.from and not shape.gotIt then
			shape.gotIt, shape.reach, shape.button = true, true, "Keep it" -- (they can go on trying the others)
			ctx.ding()
			Report.offer("build plane", "shape")
		end
		ctx.data.words = shape.gotIt and "It's yours! Keep it, or try another." or PaperUI.isPhone() and "Pick a shape! Swipe for more." or "Pick a shape!"
		ctx.spotlight(table.unpack(CARDS))
		return false
	end
	return { name = "Build your plane", here = true, live = true, dim = 0.5, screen = "HangarScreen", ding = "softDing", reportAs = "build", waitText = "Opening the hangar...",
		ready = function(ctx)
			local s = state()
			if s and ctx.menuOpen() then
				if s.page ~= "customize" then hangar.tour.api.customize() end
				return true
			end
			if not Root:GetAttribute("OverlayOpen") and os.clock() - (ctx.data.opened or 0) > 1 then
				ctx.data.opened = os.clock()
				require(script.Parent.MenuController).show("hangar", true, "customize", "body")
			end
			return false
		end,
		steps = {
			shape,
			{ text = "Here's " .. PAPER .. " Paper. Use it to upgrade any part!",
				enter = function(ctx) ctx.data.had, ctx.data.at = paper(), os.clock(); Root.RoundAction:FireServer("lessonDone", "build") end,
				update = function(ctx)
					ctx.spotlight("PaperCount")
					local t = os.clock() - ctx.data.at
					if not ctx.data.here and paper() >= ctx.data.had + PAPER then ctx.data.here = true; ctx.ding(); Report.offer("build plane", "paper") end
					return t > COUNT and ctx.data.here or t > WAIT
				end },
			{ text = "Click any part.",
				update = function(ctx)
					if ctx.data.picked then return true end
					local names = {}
					for _, part in PARTS do
						if ctx.clicked("Tab_" .. part) then ctx.data.picked = true; Report.offer("build plane", "part"); return true end
						table.insert(names, "Tab_" .. part)
					end
					ctx.spotlight(table.unpack(names))
					return false
				end },
			{ text = said, linger = 5.5,
				enter = function(ctx) ctx.data.at = os.clock() end,
				update = function(ctx)
					if ctx.data.up then return true end -- (still asked while its line is read)
					local s = state()
					if not s or not s.ctx or not ctx.menuOpen() then return false end
					local mine, catalog = s.ctx.profile.upgrades, s.ctx.catalog
					local part = catalog:get(s.draft[s.slot])
					if not part or not part.upgrades then return true end
					local n = Upgrades.count(mine, part.id)
					ctx.data.n = ctx.data.n or n
					if n > ctx.data.n then
						ctx.data.words = "Every 3 upgrades your part gets a new look and more power."
						ctx.data.up = true
						hangar.tour.whirl()
						Report.offer("build plane", "upgraded")
						return true
					end
					-- (never without the Paper for it: the same button is for sale then)
					if n >= Upgrades.PER_PART or paper() < Upgrades.price(mine, part.id) then return os.clock() - ctx.data.at > WAIT end
					ctx.data.words = ctx.data.words or Build.choice(catalog, s.draft, mine, part)
					ctx.spotlight("Action1", #part.upgrades > 1 and "Action2" or nil)
					return false
				end },
		} }
end

return Build
