-- The Crash Course (Alan 2026-12-24; in the small map Fan Circle since 2026-12-30, docs/decisions/2026-12-30-the-crash-course-in-fan-circle.md):
-- a piece of everything while you fly, at most five words at a time: nothing is held still, nothing can fold you.
-- Its first half is the first desk's quick lesson (`quick`; `crash` when the rest follows): pop three balloons, the fan, boost after a plane
-- that runs away, the eraser at it, home through the ring. 
-- Then `crash2`: at the desk the toy mechanic, his sheet, Customize (Alan 2026-12-30: "it should show you from the desk"), and the real Hangar on
-- the Range's stage: swap a gun, swap the wings.
-- Then `crash3`, back in the small map on that plane: one gets on your tail, brake and turn, it flies past, fold it. The chest is for the whole.
-- The server's side: RoundRuntime:course and :lesson, BotService:palFly.
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), Gameplay)
local Touch = require(script.Parent.TouchControls)
local Crash = {}

local player = Players.LocalPlayer
local STUCK = 10 -- seconds on one thing before it comes closer
local STEERED = 1.5 -- seconds of steering before the balloons are spoken of...
local UNSTEERED = 5 -- ...or of flying without any
local ARRIVE = 12 -- seconds the small map is waited for at most
-- A share of match speed: slow enough to read a line while flying (Alan 2026-12-24: at full speed from the fan on, "my plane is moving too fast").
local SLOW = { first = 0.55, fan = 0.65, boost = 0.8, eraser = 0.75, home = 0.7, tail = 0.7 }

---------------------------------------------------------------------------------------------------------------------------------
-- In the air.
local function balloons(ctx)
	local folder, list = workspace:FindFirstChild("RangeCards"), {}
	for _, model in folder and folder:GetChildren() or {} do
		local root = model:FindFirstChild("Root")
		if root and model:GetAttribute("DrillOf") == player.UserId and model:GetAttribute("RangeTarget") == "balloon" and model:GetAttribute("State") == "FLYING" then table.insert(list, model) end
	end
	if ctx.body then table.sort(list, function(a, b) return (a.Root.Position - ctx.body.Position).Magnitude < (b.Root.Position - ctx.body.Position).Magnitude end) end
	return list
end
-- Balloons popped in this step (the server's count starts over a moment after the step does).
local function popped(ctx)
	local now = ctx.count("DrillDown")
	if now < (ctx.data.base or 0) then ctx.data.base = 0 end
	return now - (ctx.data.base or 0)
end
local function touch() return Touch.active() end
local function auto() return Touch.active() and Root:GetAttribute("AutoFire") ~= false end
-- Whoever takes their time on a step never runs out of Lift there (the fan step has shown what it is).
local function topUp(ctx)
	if (ctx.plane:GetAttribute("Lift") or 100) < 15 and os.clock() - (ctx.data.topped or 0) > 1 then ctx.data.topped = os.clock(); ctx.lesson({ lift = 1 }) end
end

-- Into the air of the small map, once all its pieces are here (they come in small models: SmallTown).
local function fly(ctx, slow)
	local now = os.clock()
	if ctx.state ~= "DESK" or now - (ctx.data.asked or 0) < 1 then return end
	ctx.data.came = ctx.data.came or now
	local town, here = Crash.town(), 0
	for _, piece in town and town.Parent:GetChildren() or {} do if piece.Name == town:GetAttribute("Bit") then here += 1 end end
	if now - ctx.data.came < ARRIVE and (not town or here < town:GetAttribute("Bits")) then return end
	ctx.data.asked = now
	ctx.lesson({ air = true, slow = slow })
end
-- The small map this lesson is in: its model, with where things are on it.
function Crash.town()
	local slot = player:GetAttribute("OwnLesson")
	local towns = slot and workspace:FindFirstChild("SmallTowns")
	for _, model in towns and towns:GetChildren() or {} do if model:GetAttribute("Slot") == slot then return model end end
	return nil
end

local function first() -- in the air at once: aim where it will be
	return { text = function(ctx)
			if not ctx.data.steered then return touch() and "Left thumb steers." or "Move the mouse to steer." end
			return auto() and "Aim: pop 3 balloons!" or "Hold click: pop 3 balloons!"
		end, count = 3, counts = function(ctx) return ctx.data.steered end, linger = 0.5, leave = function() Touch.restStick = false end,
		enter = function(ctx) ctx.data.held, ctx.data.best, ctx.data.base = 0, 0, ctx.count("DrillDown"); Touch.restStick = touch() end,
		update = function(ctx)
			local now = os.clock()
			if ctx.state ~= "FLYING" then fly(ctx, SLOW.first); return 0 end
			if not ctx.data.steered then
				ctx.pulse("StickBase")
				if Touch.steering or not touch() and Input:GetMouseDelta().Magnitude > 0 then ctx.data.held += ctx.dt end
				ctx.data.flown = (ctx.data.flown or 0) + ctx.dt
				if ctx.data.held < STEERED and ctx.data.flown < UNSTEERED then return 0 end
				ctx.data.steered = true
				ctx.data.last = now
				ctx.lesson({ balloons = "drift", left = 3, lift = 1 }) -- (far ahead, and they float off in front of you: TrainingCourse.floatOff)
			end
			local got, list = popped(ctx), balloons(ctx)
			if got > ctx.data.best then ctx.data.best, ctx.data.last = got, now; ctx.ding() end
			ctx.pulse(auto() and "StickBase" or "Fire") -- (guns that shoot by themselves: the thumb has the work)
			if list[1] then ctx.marker(list[1].Root.Position, "POP", 13, list[1]); ctx.softSpot("LeadPipper"); ctx.softTag("AIM HERE") end
			-- 10 s without one: the rest come round in front again, and let you nearer.
			if got < 3 and now - ctx.data.last > STUCK then
				ctx.data.last = now
				ctx.lesson({ balloons = "drift", left = 3 - got, near = true, lift = 1 })
			end
			return got
		end }
end
local function fan() -- low Lift, and what fills it
	return { text = function(ctx) return ctx.data.inWind and "Fans fill your Lift!" or "Low Lift! Into the wind!" end, linger = 1.6,
		enter = function(ctx) ctx.lesson({ slow = SLOW.fan, balloons = false, lift = 0.25 }) end,
		update = function(ctx)
			if not ctx.body then return false end
			ctx.pulse("LiftStrip")
			local fan = ctx.fan(ctx.body.Position)
			if not ctx.data.inWind and (ctx.plane:GetAttribute("Lift") or 0) < 8 and os.clock() - (ctx.data.topped or 0) > 1 then ctx.data.topped = os.clock(); ctx.lesson({ lift = 0.25 }) end -- (low, never out)
			ctx.marker(fan.center - Vector3.new(0, fan.half.Y * 0.25, 0), "THE FAN", fan.half.X, fan.blades)
			if not ctx.data.inWind and ctx.inFan(ctx.body.Position) then ctx.data.inWind = true; ctx.lesson({ lift = 1 }) end
			return ctx.data.inWind == true
		end }
end
local CLOSE = 180 -- studs behind it: caught up
local function boost() -- a plane runs away, round the river side toward home
	return { text = function(ctx) return (ctx.data.boosted or 0) < 1 and "Hold Shift: catch that plane!" or "Faster! Keep holding!" end, linger = 0.5,
		enter = function(ctx) ctx.data.boosted, ctx.data.since = 0, os.clock(); ctx.lesson({ slow = SLOW.boost, pal = "away" }) end,
		update = function(ctx)
			local pal = ctx.pal()
			if not ctx.body or not pal then return false end
			topUp(ctx)
			if ctx.plane:GetAttribute("Boosting") then ctx.data.boosted += ctx.dt end
			ctx.pulse("BoostStrip")
			ctx.marker(pal.Root.Position, "CATCH IT", 16, pal)
			if os.clock() - ctx.data.since > STUCK then ctx.data.since = os.clock(); ctx.lesson({ tire = true }) end
			return ctx.data.boosted >= 1 and (pal.Root.Position - ctx.body.Position).Magnitude < CLOSE
		end }
end
local function eraser() -- something to look forward to
	return { text = function(ctx)
			if ctx.count("PalFolds") > (ctx.data.start or 0) then return "Boom! Direct hit!" end
			if ctx.data.fired then return "It chases by itself!" end
			if (ctx.plane and ctx.plane:GetAttribute("LockProgress") or 0) > 0 then return "Keep it in the circle!" end
			return "Hold right click: lock on!"
		end, linger = 2,
		enter = function(ctx) ctx.data.start, ctx.data.since = ctx.count("PalFolds"), os.clock(); Touch.noAuto = true; ctx.lesson({ eraser = true, tire = true, slow = SLOW.eraser }) end,
		leave = function() Touch.noAuto = nil end,
		update = function(ctx)
			local pal = ctx.pal()
			if not pal and ctx.count("PalFolds") == ctx.data.start and os.clock() - (ctx.data.asked or ctx.data.since) > 1.5 then ctx.data.asked = os.clock(); ctx.lesson({ pal = "away" }) end -- (Skip was pressed before it came)
			if pal and ctx.body then
				topUp(ctx)
				local far = (pal.Root.Position - ctx.body.Position).Magnitude > 420
				ctx.marker(pal.Root.Position, "LOCK ON", 16, pal)
				ctx.pulse(far and "BoostStrip" or "RightStrip")
				if not far then ctx.softSpot("EraserSeeker") end
				-- Locked, then not: it has gone. (Missed after 6 s: the words start over.)
				local progress = ctx.plane:GetAttribute("LockProgress") or 0
				if (ctx.data.lock or 0) > 0.85 and progress < 0.2 then ctx.data.fired = os.clock() end
				if ctx.data.fired and os.clock() - ctx.data.fired > 6 then ctx.data.fired = nil end
				ctx.data.lock = progress
				if os.clock() - ctx.data.since > STUCK then ctx.data.since = os.clock(); ctx.lesson({ tire = true }) end
			end
			return ctx.count("PalFolds") > ctx.data.start
		end }
end
local function home(ways) -- touching the ring is enough; the plane is steered there, gently
	return { text = function(ctx) return ctx.data.fixed and "All fixed!" or ctx.data.home and "Your desk fixes you!" or "You're torn! Touch the ring!" end, land = true, linger = 1.4,
		enter = function(ctx) ctx.lesson({ pal = false, hurt = true, land = true, lift = 1, slow = SLOW.home }) end,
		update = function(ctx)
			local ring = ways.approach(ctx)
			if ring and ctx.state == "FLYING" then ctx.marker(ring.Position, "HOME", 24, ways.ringPart(ctx, ring), true) end
			if ctx.state ~= "DESK" or not ctx.data.flew then return false end
			ctx.data.home = ctx.data.home or os.clock() -- (the desk mends it by itself, as in a match: DeskService)
			ctx.data.fixed = (ctx.plane:GetAttribute("Health") or 0) >= (ctx.plane:GetAttribute("MaxHealth") or 0) or os.clock() - ctx.data.home > 5
			return ctx.data.fixed
		end }
end
local TURN = 80 -- degrees round with the brake held
local function tail(hangar) -- one on your tail: brake and turn, it flies past, then it's yours
	return { text = function(ctx)
			if ctx.data.done then return "The chest is yours!" end
			return ctx.data.past and "It flew past! Get it!" or "Behind you! Brake and turn!"
		end, linger = 2,
		enter = function(ctx) ctx.data.turned = 0; if hangar.tour then hangar.tour.close() end end,
		update = function(ctx)
			if ctx.state ~= "FLYING" then fly(ctx, SLOW.tail); return false end
			local now, pal = os.clock(), ctx.pal()
			if not ctx.data.at then ctx.data.at, ctx.data.start = now, ctx.count("PalFolds"); ctx.lesson({ pal = "tail" }) end
			if ctx.count("PalFolds") > ctx.data.start then ctx.data.done = true; return true end
			if not ctx.data.past then
				ctx.pulse("Brake")
				local look = ctx.body.CFrame.LookVector
				if ctx.data.look and ctx.plane:GetAttribute("Braking") then ctx.data.turned += math.deg(look:Angle(ctx.data.look)) end
				ctx.data.look = look
				if pal and (ctx.data.turned > TURN and now - ctx.data.at > 3 or now - ctx.data.at > STUCK * 1.5) then ctx.data.past, ctx.data.since = true, now; ctx.ding(); ctx.lesson({ past = true, repair = true }) end
				return false
			end
			ctx.pulse(auto() and "StickBase" or "Fire")
			if pal then ctx.marker(pal.Root.Position, "SHOOT IT", 16, pal); ctx.softSpot("LeadPipper"); ctx.softTag("AIM HERE") end
			if now - ctx.data.since > STUCK then ctx.data.since = now; ctx.lesson({ tire = true }) end
			return false
		end }
end

---------------------------------------------------------------------------------------------------------------------------------
-- The Hangar, the player's own taps (Alan 2026-12-24: "it should not do it for you. It should just highlight them and have you click").
-- `beats`: one lit button after another inside one step; done(state) looks at the Hangar's own state, so whatever was already so is passed over.
-- The course's own practice plane, whatever hangs in the player's Range, and the gun that takes its place.
local BASE = Catalog:starterLoadout()
for i, gun in { "pellet", false, false, false } do BASE.weapon_mounts[i] = gun end
local GUN = "rubber"
Crash.base, Crash.gun = BASE, GUN
local function follow(hangar, beats, finished)
	return function(ctx)
		local tour = hangar.tour
		local s = tour and tour.state.draft and tour.state
		if not s or not ctx.menuOpen() then return false end
		if finished(ctx, s) then return true end
		for i, beat in beats do
			if not beat.done(s, ctx) then
				if ctx.data.beat and i > ctx.data.beat then ctx.ding() end
				ctx.data.beat, ctx.data.words = i, beat.words
				ctx.spotlight(beat.at(s))
				return false
			end
		end
		return false
	end
end
local function byHand(words) return Touch.active() and words or (words:gsub("Tap", "Click"):gsub("tap", "click"):gsub("TAP", "CLICK")) end
local function said(ctx) local words = ctx.data.words; return byHand(type(words) == "function" and words() or words or "") end
local CARDS = { "Card1", "Card2", "Card3", "Card4", "Card5", "Card6" }
local SEE = 2 -- seconds a change on the plane is looked at
-- From the desk to there: the mechanic, then Customize on his sheet. While LessonDesk is set nothing else at the desk does anything (DeskHangar).
local function atDesk()
	return { desk = true, text = said, linger = 0.4, leave = function() Root:SetAttribute("LessonDesk", nil) end,
		update = function(ctx)
			if ctx.state ~= "DESK" or ctx.plane:GetAttribute("Pinned") then return false end
			Root:SetAttribute("LessonDesk", true)
			if ctx.clicked("SheetCustomize") then return true end
			local sheet = Root:GetAttribute("PitStopOpen") == true
			Root:SetAttribute("LessonMechanic", not sheet or nil)
			ctx.data.words = sheet and "Now tap Customize." or "Tap the mechanic!"
			if sheet then ctx.spotlight("SheetCustomize"); return false end
			local him = require(script.Parent.DeskHangar).mechanic
			him = him and him()
			if him then ctx.marker(him.Position, byHand("TAP HIM"), him.Size.Y * 0.45, nil, nil, true) end
			return false
		end }
end
local function fromMenu(hangar) -- the other way there, in words (Alan: "from the menu, click Hangar")
	return { text = "Also in the menu: Hangar.", page = "customize", linger = 0.2,
		update = function(ctx) ctx.data.from = ctx.data.from or os.clock(); return os.clock() - ctx.data.from > 2.6 end,
		leave = function() if hangar.tour then hangar.tour.close() end end } -- (back into the air)
end
local function swapGun(hangar)
	local function place(s) -- the page the gun is on, and its card there
		for i, part in Catalog.weapons do if part.id == GUN then return math.ceil(i / s.ctx.per), (i - 1) % s.ctx.per + 1 end end
	end
	local update = follow(hangar, {
		{ words = "Tap Guns.", at = function() return "Tab_weapons" end, done = function(s) return s.slot == "weapons" end },
		{ words = "Tap your gun.", at = function() return "Mount1" end, done = function(s) return s.mount == 1 end },
		{ words = "Tap the arrow.", at = function(s) return place(s) > (s.pages.weapons or 1) and "Next" or "Prev" end, done = function(s) return place(s) == (s.pages.weapons or 1) end },
		{ words = "Tap the " .. Catalog:get(GUN).name .. "!", at = function(s) return "Card" .. select(2, place(s)) end, done = function() return false end },
	}, function(ctx, s)
		-- The spot is always the player's own tap: another one is the chosen one first.
		if s.slot == "weapons" and s.mount and not ctx.data.off then ctx.data.off = true; if s.mount == 1 then s.mount = 2; hangar.tour.render() end end
		if s.draft.weapon_mounts[1] ~= GUN then return false end
		ctx.data.words = "A new gun!"
		return true
	end)
	return { text = said, page = "customize", linger = SEE, update = function(ctx)
		local tour = hangar.tour
		local s = tour and tour.state.draft and tour.state
		if s and s.builder and ctx.menuOpen() and not ctx.data.base then ctx.data.base = true; s.builder:setCandidate(BASE); tour.render() end
		return update(ctx)
	end }
end
local function partOn(hangar)
	return { text = said, page = "customize", linger = SEE,
		update = follow(hangar, {
			{ words = "Tap Wings.", at = function() return "Tab_wings" end, done = function(s) return s.slot == "wings" end },
			{ words = "Tap any other wings.", at = function() return table.unpack(CARDS) end, done = function() return false end },
		}, function(ctx, s)
			ctx.data.from = ctx.data.from or s.draft.wings
			if s.draft.wings == ctx.data.from then return false end
			ctx.data.words = "Every part is free!"
			return true
		end) }
end

-- ways: what TutorialLessons knows of the way home, and of getting the Hangar open. `before`: parts done by then, for the count of steps (Report).
function Crash.lessons(ways, hangar)
	local function there(ctx) if ctx.data.flew then Crash.flying = ctx.plane end; return Crash.flying ~= nil and Crash.flying == ctx.plane end
	local function part(key, before, steps, more)
		local lesson = { name = "Crash Course", live = true, chest = true, total = 10, before = before, reportAs = key, steps = steps }
		for k, v in more do lesson[k] = v end
		return lesson
	end
	local function flight() return { first(), fan(), boost(), eraser(), home(ways) } end
	local air = { ready = there, covers = true, waitText = "One moment..." }
	local function with(more) local all = table.clone(air); for k, v in more do all[k] = v end; return all end
	return {
		quick = part("quick", 0, flight(), with({ back = true })),
		crash = part("crash", 0, flight(), with({ thenKey = "crash2" })),
		crash2 = part("crash", 5, { atDesk(), swapGun(hangar), partOn(hangar), fromMenu(hangar) }, { thenKey = "crash3", screen = "HangarScreen", ding = "softDing", waitText = "One moment...",
			ready = function(ctx, step) if step.desk then return ctx.state == "DESK" end; return ways.ready(ctx, step) end }),
		crash3 = part("crash", 9, { tail(hangar) }, with({ prize = true })),
	}
end

return Crash
