-- Mouse-aim flight: the mouse moves a free aim direction and the shared autopilot flies the nose toward it.
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.FlightRules)
local Rooms = require(Root.Shared.Rooms)
local Deaths = require(script.Parent.PlaneDeaths)
local Glide = require(script.Parent.PlaneGlide)
local Rams = require(script.Parent.PlaneRams)
local Gameplay = require(Root.Generated.Gameplay)
local Config = Gameplay.flight
local Course = require(Root.Shared.TrainingCourse)
local Takeoff = require(Root.Shared.ServiceRules)
local Touch = require(script.Parent.TouchControls)
local AimHelp = require(Root.Shared.AimHelp)
local SpeedMatch = require(Root.Shared.SpeedMatch)
local Options = require(script.Parent.Options)
local DayState = require(script.Parent.DayState)
local PartBuyNote, PilotCard, ChestOpening = require(script.Parent.PartBuyNote), require(script.Parent.PilotCard), require(script.Parent.ChestOpening)
local Controller = {}
-- Read by the camera and HUD. `aimOverride` lets dev tools fly the plane without a mouse.
-- `herd`: the way a lost pilot's nose is nudged in a lesson (Tutorial), nil: nobody helps.
Controller.state = { aim = nil, aimUp = nil, aimOverride = nil, herd = nil, lands = { false, false } }
local plateCast = RaycastParams.new() -- the Range's picker plates and target cut-outs (what the crosshair can be on)
plateCast.FilterType = Enum.RaycastFilterType.Include
local solid = OverlapParams.new()
solid.FilterType, solid.RespectCanCollide = Enum.RaycastFilterType.Include, true
solid.FilterDescendantsInstances = Rooms.solid()
local single = RaycastParams.new()
local walls = RaycastParams.new() -- the same room, for Rules.wallBetween
walls.FilterType, walls.RespectCanCollide, walls.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, solid.FilterDescendantsInstances
single.FilterType = Enum.RaycastFilterType.Include

function Controller.start(plane)
	local state = Controller.state
	local body = plane:WaitForChild("Root")
	local drive = body:WaitForChild("ForwardVelocity")
	local orientation = body:WaitForChild("NoseOrientation")
	-- The aim is a full rotation, not yaw/pitch angles, so it can go over the top: loops, rolls, inverted.
	local heading, bank, aimFrame, lastSteer, handAt = body.CFrame.LookVector, 0, CFrame.identity, 0, 0
	local hand, sinceHold = Vector2.zero, 100 -- the mouse's speed (pixels a second, smoothed over 0.05 s), frames since its hold was taken anew
	local righted = {} -- how long upside down (Rules.upright)
	local wasFlying, locked, focused, boostSent, glide, momentum, lockedAt = false, false, true, false, nil, nil, 0
	local foldedAt = nil -- when this plane was folded
	-- A scrape's wobble: when it started and which way the plane rolls.
	local wobbleAt, wobbleSide = -math.huge, 0
	-- Beginner rooms: the turn away from a wall just hit ({ goal, normal, till }), and when a hit last cost health.
	local bounce, bouncedAt = nil, -math.huge
	local over = {} -- the thumb's way over to the other weapon's mark (AimHelp.over)
	local clear = { at = 0 } -- the help near walls: when it last looked, what it saw, the side it chose
	local slowSince = nil -- when the touch aim came within the slowdown cone of an enemy's lead (AimHelp)
	-- The phone aim guide (AimHelp.hold): what it remembers, until when it stays off after the thumb broke off and since
	-- when it has been pushing hard away, and the marker's direction last frame (for the follow) with the plane and marker it
	-- belonged to and how fast it crosses the view (smoothed).
	local ringWas, ringOf -- the same for a new player's mouse (AimHelp.mouse): the ring from the camera last frame, and whose
	local guide, guideOffUntil, awaySince, markerWas, markerKey, markerMove = {}, 0, nil, nil, nil, Vector3.zero
	local push -- this hard push away ({ plane, at }, `at` kept fresh while it is held), or nil; state.push is the last one
	-- Brake and speed matching: the share of cruise speed flown (eased), the brake as last sent, the plane followed.
	local share, brakeSent, match = 1, false, {}
	local spot, spotAt = nil, 0 -- where the plane's middle was last frame, never behind a wall (Rules.wallBetween)
	local dived = 1 -- how much faster than cruise a dive has it flying
	local planes = workspace:WaitForChild("Planes")
	-- Phones: the enemy you are tailing and the share of speed that matches it (SpeedMatch), or nil.
	local function matched(now)
		local team = plane:GetAttribute("Team") or ""
		local others = {}
		for _, other in planes:GetChildren() do
			local root = other ~= plane and other:GetAttribute("State") == "FLYING" and (team == "" or other:GetAttribute("Team") ~= team)
				and (DayState.mode() ~= "INK" or other:GetAttribute("Inky") ~= plane:GetAttribute("Inky")) and other:FindFirstChild("Root")
			if root then others[other] = { position = root.Position, velocity = Glide.velocity(root) } end
		end
		local me = { position = body.Position, look = body.CFrame.LookVector, velocity = body.AssemblyLinearVelocity }
		local id = SpeedMatch.pick(match, me, others, now, Config.speed_match)
		if not id or not others[id] then return nil end
		return id, SpeedMatch.factor(me, others[id], plane:GetAttribute("Speed") * (plane:GetAttribute("BoostSpeedFactor") or 1) * dived, Config.speed_match)
	end
	local function setAim(direction)
		local look = aimFrame.LookVector
		local angle = math.acos(math.clamp(look:Dot(direction), -1, 1))
		if angle < 1e-4 then return end
		local axis = look:Cross(direction)
		aimFrame = CFrame.fromAxisAngle(axis.Magnitude > 1e-4 and axis.Unit or aimFrame.UpVector, angle) * aimFrame
	end
	-- A scrape knocks the nose and the pilot's aim away from the wall, so they have to steer back, and rolls the
	-- touching wing up into a wobble (Alan 2026-10-18). Once per wobble, however long the contact lasts.
	local function scrape(normal, now)
		state.scrapedAt = os.clock() -- Match Tips' wall tip
		if now - wobbleAt < Config.scrape_wobble_seconds * 0.6 or normal.Magnitude < .5 then return end
		local axis = heading:Cross(normal)
		if axis.Magnitude > 1e-3 then
			local knock = CFrame.fromAxisAngle(axis.Unit, math.rad(Config.scrape_knock_deg))
			heading, aimFrame = knock:VectorToWorldSpace(heading), knock * aimFrame
		end
		wobbleAt, wobbleSide = now, orientation.CFrame.RightVector:Dot(normal) >= 0 and 1 or -1
	end
	-- A beginner's room: a head-on hit turns the nose and the aim away from the wall, quickly but not in one frame, and
	-- wobbles the plane (Alan 2026-12-22: "it should still do damage, and it should just kind of bounce you").
	local function bounceOff(normal, now)
		local wall = Gameplay.combat.beginner_wall
		state.scrapedAt = os.clock()
		bounce = { goal = Rules.turnedAway(heading, normal, aimFrame.UpVector, wall.out_deg), normal = normal, till = now + wall.turn_seconds }
		wobbleAt, wobbleSide = now, orientation.CFrame.RightVector:Dot(normal) >= 0 and 1 or -1
	end
	local function lockMouse(lock)
		if Input.MouseIconEnabled == lock then Input.MouseIconEnabled = not lock end -- (looked at every frame: a cursor hidden by anything comes back)
		if lock == locked then return end
		locked, state.mouseHeld = lock, lock -- (mouseHeld: MouseFence keeps out)
		if lock then lockedAt = os.clock() end
		Input.MouseBehavior = lock and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
	end
	local function busy() -- something else needs the mouse
		return not focused or GuiService.MenuIsOpen or Input:GetFocusedTextBox() ~= nil or Root:GetAttribute("OverlayOpen") == true
			or PartBuyNote.isOpen() or PilotCard.isOpen() or ChestOpening.busy() -- (pop-ups with buttons that no menu is under)
			or Root:GetAttribute("StandingsOpen") == true -- (the scoreboard: the mouse is free for it, the plane flies on where it aims)
	end
	-- The default camera scripts reset the mouse on right-click; re-lock after them every frame.
	-- Windows drops the hold whenever another window comes to the front, even for a moment, and Roblox takes it again only
	-- when the lock is newly set: until then the property says locked and GetMouseLocation says the middle, while the
	-- pointer slides off the window (measured 2026-12-21). So the hold is taken anew every so often (Rules.renewsHold) and a
	-- moment after the window comes back: one frame of the other lock, "held where it is", never a free one, which leaves no
	-- gap (a frame of Default did).
	local travel, still, retakeAt = Vector2.zero, 0, nil -- the hand's way and rest since the last hold, when to take it anew
	RunService:BindToRenderStep("FlightMouseLock", Enum.RenderPriority.Camera.Value + 2, function(dt)
		local now, moved = os.clock(), Input:GetMouseDelta()
		if not locked then
			travel = Vector2.zero
			if retakeAt and now > retakeAt then retakeAt = nil end -- (free by then: the next hold is a new one anyway)
			return
		end
		travel += moved
		still = moved.Magnitude > 0 and 0 or still + dt
		if Input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and (retakeAt and now >= retakeAt or Rules.renewsHold(travel, still, workspace.CurrentCamera.ViewportSize)) then
			travel, retakeAt, sinceHold = Vector2.zero, nil, 0
			Input.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
			return
		end
		Input.MouseBehavior = Enum.MouseBehavior.LockCenter
	end)
	local focusLost = Input.WindowFocusReleased:Connect(function() focused = false end)
	local focusGained = Input.WindowFocused:Connect(function() focused, retakeAt = true, os.clock() + 0.25 end) -- (after Windows has finished switching)
	-- Your takeoff, flown here from the first frame so nothing is handed over in the air (server: FlightService:launch
	-- gives this device the plane at LAUNCH and waits for it at the path's end). It starts once the plane is loose and
	-- simulated here (ReceiveAge 0), so a slow phone starts late, never from the middle; a freeze counts as 0.15 s at most.
	local rolling -- { from, legs, t }
	local function takeoff(dt)
		local from = plane:GetAttribute("TakeoffFrom")
		if not from or body.Anchored or body.ReceiveAge > 0 then return end
		local speed = plane:GetAttribute("Speed")
		rolling = rolling or { from = from, t = 0, legs = Takeoff.takeoff(from * CFrame.new(0, 0, -Gameplay.service.hangar_back_studs), Gameplay.service, speed) }
		rolling.t += math.min(dt, 0.15)
		local goal = Takeoff.takeoffAt(rolling.from, rolling.legs, rolling.t, speed)
		drive.VectorVelocity, orientation.CFrame = (goal.Position - body.Position) / dt, goal.Rotation
	end
	local connection = RunService.PreSimulation:Connect(function(dt)
		if plane.Parent and plane:GetAttribute("State") == "TAKEOFF" and dt > 0 then takeoff(dt) else rolling = nil end
		if not plane.Parent or plane:GetAttribute("State") ~= "FLYING" then
			-- The Range's aim point too (Alan 2026-11-09: left set, the Range note stayed on the main menu and the match
			-- strip hid at the desk).
			wasFlying, spot, state.aim, state.aimUp, state.aimPoint = false, nil, nil, nil, nil
			-- The mouse is held from the press on LAUNCH and for a moment after a fold (Rules.holdsMouse): free there, it left
			-- the window for a second screen or the taskbar, and the next click took the game out of focus (Alan 2026-12-21).
			local now = plane.Parent and plane:GetAttribute("State")
			foldedAt = now == "DESTROYED" and (foldedAt or os.clock()) or nil
			lockMouse(Rules.holdsMouse(now, plane:GetAttribute("InHand") == true and Root:GetAttribute("Cutscene") == true,
				foldedAt and os.clock() - foldedAt) and not busy())
			return
		end
		if not wasFlying then
			heading, bank, wasFlying, share, state.kick = body.CFrame.LookVector, 0, true, 1, 0
			aimFrame = CFrame.lookAt(Vector3.zero, heading)
			table.clear(righted)
		end
		if Deaths.dying(plane) then drive.VectorVelocity = Vector3.zero; return end
		-- Held still (a lesson's read pause, the winners' moment): the aim stays on the nose and the mouse is free to
		-- click, so when it lets go the plane flies on where it points (Alan 2026-10-19: the aim drifted off while frozen).
		if plane:GetAttribute("Held") then
			spot = nil
			heading, bank = body.CFrame.LookVector, 0
			aimFrame = CFrame.lookAt(Vector3.zero, heading)
			state.aim, state.aimUp = aimFrame.LookVector, aimFrame.UpVector
			lockMouse(false)
			return
		end
		local blocked = busy()
		lockMouse(not blocked)
		-- The mouse's own aim: more turn for a fast hand, and the camera turns with it (ChaseCamera). Not on phones and
		-- controllers, nor in the Range, whose camera stands still.
		state.mouseAim = Input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and not plane:GetAttribute("Pinned")
		state.guiding = false -- phones, the aim guide on, a thumb on the stick (AimHelp.pick reads guiding, push and shoved)
		local nudge, nudged = nil, 0 -- the aim guide's pull on the nose this frame (a turn, and its size in radians)
		if not blocked then
			-- Mouse moves turn the aim around its own axes, so "up" on screen is always up for the pilot.
			local moved = Input:GetMouseDelta()
			if moved.Magnitude == 0 and Rules.blindFrame(sinceHold) then
				moved = hand * dt -- (the hand went on moving; Roblox just doesn't say)
			elseif dt > 0 then
				hand = hand:Lerp(moved / dt, 1 - math.exp(-dt / 0.05))
			end
			sinceHold += 1
			local delta = moved * math.rad(state.mouseAim and Rules.mouseTurn(hand.Magnitude) or Config.aim_degrees_per_pixel) * (Root:GetAttribute("Sensitivity") or 1)
			-- Locking pulls the free cursor (just used on LAUNCH or the lesson's Go, right of centre) to the middle of
			-- the screen, which reads as one big mouse move: the "jolt to the left" (Alan 2026-10-19). Skip that moment.
			if os.clock() - lockedAt < 0.1 then delta = Vector2.zero end
			-- Phones: the steering stick turns the aim at up to touch_stick_deg_per_s, the same way a mouse move does,
			-- a little slower while the aim passes over an enemy's lead ring (AimHelp.slowdown) so small thumb moves can
			-- settle on it. Only the aim slows: the plane itself turns as fast as ever.
			-- Studio: the DevStick attribute (a Vector2) is a thumb on the stick, for Claude's Play checks of the aim help.
			local thumb, steering = Touch.stick, Touch.steering
			if RunService:IsStudio() and typeof(Root:GetAttribute("DevStick")) == "Vector2" then thumb, steering = Root:GetAttribute("DevStick"), true end
			local stick = thumb * math.rad(Config.touch_stick_deg_per_s) * dt * (Root:GetAttribute("Sensitivity") or 1)
			-- The marker of the weapon whose button was pressed last (CombatController: guideGroup): the orange ring, or 2's
			-- blue diamond. The slowdown and the aim guide both work on it.
			-- Or the one the pilot steered over to (Alan 2026-12-26: "what if you want to switch, like, right in the moment"): AimHelp.over.
			if state.leadPoint and state.leadPoint2 and steering then
				local eye = workspace.CurrentCamera.CFrame.Position
				local function off(mark) return math.deg(math.acos(math.clamp(aimFrame.LookVector:Dot((mark - eye).Unit), -1, 1))) end
				state.guideGroup = AimHelp.over(Gameplay.combat, over, state.guideGroup == 2 and 2 or 1, off(state.leadPoint), off(state.leadPoint2), state.shoved and os.clock() - state.shoved or math.huge, dt)
			else
				over.held = 0
			end
			local guideMarker = state.guideGroup == 2 and state.leadPoint2 and 2 or 1
			local marker = guideMarker == 2 and state.leadPoint2 or state.leadPoint
			-- The help is stronger the newer the player (the server's EasyAim, 1 to 0).
			local ease = Players.LocalPlayer:GetAttribute("EasyAim") or 0
			local combat = AimHelp.eased(Gameplay.combat, ease)
			if stick.Magnitude > 0 and marker then
				local toLead = (marker - workspace.CurrentCamera.CFrame.Position).Unit
				local function off(frame) return math.deg(math.acos(math.clamp(frame.LookVector:Dot(toLead), -1, 1))) end
				local angle = off(aimFrame)
				slowSince = angle < Gameplay.combat.touch_slowdown_cone_deg and (slowSince or os.clock()) or nil
				local away = off(aimFrame * CFrame.Angles(-stick.Y, -stick.X, 0)) > angle
				stick *= AimHelp.slowdown(Gameplay.combat, angle, slowSince and os.clock() - slowSince or 0, away) * AimHelp.soft(combat, guide, away)
			else
				slowSince = nil
			end
			delta += stick
			if delta.Magnitude > 0 then
				aimFrame = aimFrame * CFrame.Angles(-delta.Y, -delta.X, 0); lastSteer = os.clock(); handAt = lastSteer
				-- New players on a mouse: a share of the hand's own move is added toward the ring (AimHelp.mouse).
				local easy = state.mouseAim and marker and not plane:GetAttribute("Pinned") and Root:GetAttribute("AimGuide") ~= false and Players.LocalPlayer:GetAttribute("EasyAim") or 0
				if easy > 0 and state.target and state.target.Parent then
					local eye, look = workspace.CurrentCamera.CFrame.Position, aimFrame.LookVector
					local ring, on = (marker - eye).Unit, (state.target.Position - eye).Unit
					local gap = math.acos(math.clamp(look:Dot(ring), -1, 1))
					local want = Vector2.new(ring:Dot(aimFrame.RightVector), -ring:Dot(aimFrame.UpVector))
					local sweep = ringOf == state.target and math.acos(math.clamp(ringWas:Dot(ring), -1, 1)) or 0
					if sweep > math.rad(5) then sweep = 0 end -- (a jump is not a turn)
					local turn, follow = AimHelp.mouse(Gameplay.combat, easy, math.min(gap, math.acos(math.clamp(look:Dot(on), -1, 1))), gap,
						delta.Magnitude, want.Magnitude > 1e-6 and delta.Unit:Dot(want.Unit) or 0, sweep)
					local axis = look:Cross(ring)
					if turn > 1e-6 and axis.Magnitude > 1e-9 then aimFrame = CFrame.fromAxisAngle(axis.Unit, turn) * aimFrame end
					if follow > 1e-6 then aimFrame = CFrame.fromAxisAngle(ringWas:Cross(ring).Unit, follow) * aimFrame end
				end
				if state.mouseAim then aimFrame = Rules.leadAim(aimFrame, heading) end
			end
			-- The Hangar Range on a phone (Alan 2026-12-29: "a little bit of aim assist to help it lock"): near a target's mark the aim is drawn
			-- onto it while a thumb is down, until it pushes firmly away. (A match's guide, below, turns the plane's nose; here only the aim moves.)
			if marker and steering and Touch.active() and Root:GetAttribute("AimGuide") ~= false and plane:GetAttribute("Pinned") then
				local look, ring = aimFrame.LookVector, (marker - workspace.CurrentCamera.CFrame.Position).Unit
				local gap, want = math.acos(math.clamp(look:Dot(ring), -1, 1)), Vector2.new(ring:Dot(aimFrame.RightVector), -ring:Dot(aimFrame.UpVector))
				local away = thumb.Magnitude >= combat.touch_hook_swap_push and want.Magnitude > 1e-6 and thumb.Unit:Dot(want.Unit) <= combat.touch_guide_away_cos
				if gap > 1e-5 and gap < math.rad(combat.touch_slowdown_cone_deg) and not away then
					aimFrame = CFrame.fromAxisAngle(look:Cross(ring).Unit, AimHelp.pull(combat, gap, dt)) * aimFrame
				end
			end
			ringWas, ringOf = state.mouseAim and marker and (marker - workspace.CurrentCamera.CFrame.Position).Unit or nil, state.mouseAim and marker and state.target or nil
			-- The aim guide: phones, near a plane's marker, the thumb steering toward it. It turns the NOSE (where shots go) part
			-- of the way with the marker as it moves and pulls it on (AimHelp.hold says when); the aim circle turns with it so
			-- the two never fight. The orange ring, or the blue diamond once 2 has been fired, until FIRE is pressed (Alan 2026-12-15, a switch): picking
			-- by where the nose is grabbed the diamond on the way to the ring whenever it sat between them, and holding 2 to
			-- pick it left no way to time a one-shot weapon.
			-- (it goes on for a moment after the thumb is lifted)
			state.guiding = (steering or guide.on ~= nil and AimHelp.busy(combat, guide, os.clock())) and Touch.active() and Root:GetAttribute("AimGuide") ~= false and not plane:GetAttribute("Pinned")
			if marker and state.guiding then
				local key = tostring(state.target) .. guideMarker
				if combat.touch_hook_on and key ~= markerKey then awaySince = nil end -- (a push away from the last plane isn't one from this one)
				local range = (marker - body.Position).Magnitude
				local ring = (marker - body.Position).Unit
				local gap = math.acos(math.clamp(heading:Dot(ring), -1, 1))
				local toward = ring - heading -- the way the nose has to go, on screen (the stick's x is right, y down)
				-- Pushing away is judged from the aim circle, which the thumb moves: the nose sits on the ring, where the way to
				-- it is nearly random, and a pilot couldn't leave a plane (found 2026-12-15, fixed 2026-12-23).
				local toLead = (marker - workspace.CurrentCamera.CFrame.Position).Unit
				local want = Vector2.new(toLead:Dot(aimFrame.RightVector), -toLead:Dot(aimFrame.UpVector))
				local apart = aimFrame.LookVector:Dot(toLead) < math.cos(math.rad(combat.touch_guide_leave_deg))
				local cos = apart and thumb.Magnitude > 1e-3 and thumb.Unit:Dot(want.Unit) or 1
				-- Follow: the marker's own move across the view since last frame (same plane, same marker; a jump is not a turn).
				local sweep = markerKey == key and markerWas and math.acos(math.clamp(markerWas:Dot(ring), -1, 1)) or 0
				-- Steering well is toward where the marker is going: on the ring, with the plane as it turns.
				markerMove = markerMove:Lerp(sweep < math.rad(5) and markerKey == key and markerWas and (ring - markerWas) / math.max(dt, 1e-3) or Vector3.zero, math.min(1, dt * 10))
				local course = toward + markerMove * combat.touch_guide_ahead_s
				local to = Vector2.new(course:Dot(aimFrame.RightVector), -course:Dot(aimFrame.UpVector))
				local well = thumb.Magnitude > 1e-3 and to.Magnitude > 1e-6 and thumb.Unit:Dot(to.Unit) or -1
				if thumb.Magnitude >= combat.touch_hook_swap_push and cos <= combat.touch_hook_swap_away_cos then state.shoved = os.clock() end
				-- Breaking off is on purpose: a hard push away held a moment (a late thumb on a turning plane is not leaving).
				awaySince = thumb.Magnitude >= combat.touch_guide_release_push and cos <= combat.touch_guide_away_cos and (awaySince or os.clock()) or nil
				if awaySince and os.clock() - awaySince >= combat.touch_guide_release_hold_s then
					guideOffUntil = os.clock() + combat.touch_guide_release_s
					push = push or { plane = state.target }
					push.at, state.push = os.clock(), push
				else
					push = nil
				end
				local last = guide.plane
				local gone = last ~= nil and last ~= state.target and (last.Parent == nil or last:GetAttribute("State") ~= "FLYING")
				if os.clock() < guideOffUntil then guide.on = nil end -- (broken off: found again by hand)
				-- (it starts from the plane or its ring, whichever the nose is nearer)
				local near = state.target and state.target.Parent and math.acos(math.clamp(heading:Dot((state.target.Position - body.Position).Unit), -1, 1)) or gap
				local strength, pulls, short = AimHelp.hold(combat, guide, os.clock(), state.target, gone, math.deg(math.min(gap, near)), range, thumb.Magnitude, well, os.clock() < guideOffUntil)
				if strength > 0 then
					local goal = heading
					if sweep > 1e-5 and sweep < math.rad(5) then goal = CFrame.fromAxisAngle(markerWas:Cross(ring).Unit, sweep * combat.touch_guide_follow * strength) * goal end
					local left = math.acos(math.clamp(goal:Dot(ring), -1, 1))
					if left > 1e-6 then goal = Rules.turnDirection(goal, ring, AimHelp.pull(combat, math.max(0, left - short), dt) * pulls) end
					-- Never faster than the plane can turn: the guide's turn is spent from this frame's turn speed (the autopilot).
					local turn = math.acos(math.clamp(heading:Dot(goal), -1, 1))
					local axis = heading:Cross(goal)
					if turn > 1e-6 and axis.Magnitude > 1e-9 then
						nudged = math.min(turn, math.rad(plane:GetAttribute("TurnRate")) * dt)
						nudge = CFrame.fromAxisAngle(axis.Unit, nudged)
						aimFrame = nudge * aimFrame
					end
				end
				markerWas, markerKey = ring, key
			else
				guide.on, markerWas, awaySince, push = nil, nil, nil, nil
			end
		end
		-- A gun's recoil (degrees waiting in state.kick, CombatEffects) turns the nose and the aim up together, over a few
		-- frames; nothing brings them back down but the pilot's hand (Alan 2026-12-22, the Staple).
		if (state.kick or 0) > 0 then
			local up = math.min(state.kick, 60 * dt)
			state.kick -= up
			local turn = CFrame.fromAxisAngle(aimFrame.RightVector, math.rad(up))
			heading, aimFrame = turn * heading, turn * aimFrame
		end
		if state.aimOverride then setAim(state.aimOverride(body)); lastSteer = os.clock() end
		local pinned = plane:GetAttribute("Pinned")
		if state.herd and not pinned and not blocked then
			aimFrame = Rules.herd(aimFrame, state.herd, dt, os.clock() - handAt < 0.4); lastSteer = os.clock()
			if state.mouseAim then aimFrame = Rules.leadAim(aimFrame, heading) end
		end
		-- Help near walls for new players (Alan 2026-12-26; Rules.steerClear): it fades out as the aim help does, down to nothing.
		-- Never on the way home: a desk is meant to be flown into.
		local help = math.clamp(((Players.LocalPlayer:GetAttribute("EasyAim") or 0) - Gameplay.combat.aim_tuning.least) / (1 - Gameplay.combat.aim_tuning.least), 0, 1)
		state.clearing = false
		if help > 0 and not pinned and not blocked and not state.aimOverride and not state.herd and not bounce then
			local home = plane:GetAttribute("TakeoffFrom")
			local toHome = home and home.Position - body.Position
			if not (toHome and toHome.Magnitude < Config.wall_help.home_studs and aimFrame.LookVector:Dot(toHome.Unit) > 0.5) then
				local way = aimFrame.LookVector
				local reach = math.max(drive.VectorVelocity.Magnitude, 40) * Config.wall_help.ahead_s
				local hit = Rooms.spherecast(body.Position, Config.wall_help.radius_studs, way * reach, walls)
				if hit then
					if not clear.side or os.clock() - clear.at > 0.5 then
						-- (which way round: where the pilot already turns, else the most open side)
						local best = -1
						for _, side in { aimFrame.RightVector, -aimFrame.RightVector, Vector3.yAxis } do
							local open = Rooms.raycast(body.Position, (way + side).Unit * reach * 2, walls)
							local room = (open and open.Distance or reach * 2) * (1 + 0.4 * math.max(0, side:Dot((way - heading) * 4)))
							if room > best then best, clear.side = room, side end
						end
					end
					clear.at, state.clearing = os.clock(), true
					aimFrame = Rules.steerClear(aimFrame, hit.Normal, clear.side, 1 - hit.Distance / reach, help, dt)
					lastSteer = os.clock()
				end
			end
		end
		local rolled = false
		if not pinned and not state.aimOverride and Root:GetAttribute("StayUpright") ~= false then aimFrame, rolled = Rules.upright(righted, aimFrame, heading, dt) end
		if not pinned and not rolled and os.clock() - lastSteer > Config.aim_level_delay_s then aimFrame = Rules.levelAim(aimFrame, dt) end
		aimFrame = aimFrame:Orthonormalize()
		if not Root:GetAttribute("LegacyCamera") and not pinned then aimFrame = Rules.calmAim(aimFrame) end
		-- The Range: the aim is the crosshair's line from the still camera; it stays on the screen and never rolls
		-- (Alan 2026-10-19), and the plane points at what the crosshair is on, so shots land on it.
		local steer
		if pinned then
			local stage = Course.RANGE.origin.Rotation
			local pitch, yaw = stage:ToObjectSpace(aimFrame):ToOrientation()
			aimFrame = stage * CFrame.fromOrientation(math.clamp(pitch, -Course.RANGE.down, Course.RANGE.up), math.clamp(yaw, -Course.RANGE.yaw, Course.RANGE.yaw), 0)
			local eye = workspace.CurrentCamera.CFrame.Position
			local stageModel = workspace:FindFirstChild("RangeStage")
			local cards = workspace:FindFirstChild("RangeTargets")
			plateCast.FilterDescendantsInstances = { stageModel, cards }
			if not stageModel then plateCast.FilterDescendantsInstances = { cards } end
			local hit = workspace:Raycast(eye, aimFrame.LookVector * 1000, plateCast)
			local target = state.target and state.target.Parent and state.target
			-- Nothing under the crosshair: as far as the lead ring of the target the aim help picked (you're leading it, so
			-- the nose lands on the ring and it turns red), else that target, else the far row.
			local reach = hit and hit.Distance or state.leadPoint and (state.leadPoint - eye).Magnitude or target and (target.Position - eye).Magnitude or 640
			state.aimPoint = eye + aimFrame.LookVector * reach
			steer = (state.aimPoint - body.Position).Unit
		else
			state.aimPoint = nil
			-- The aim circle is drawn from the camera, which sits above and behind the plane; flying the nose along the
			-- same direction left the nose dot short of the circle for good (Alan 2026-10-21). So steer at the point on the
			-- circle's line at the dot's range (the lead's, else 300: FlightHUD), and the dot settles on the circle.
			local eye = workspace.CurrentCamera.CFrame.Position
			local range = state.leadPoint and (state.leadPoint - body.Position).Magnitude or 300
			local toward = eye + aimFrame.LookVector * ((body.Position - eye):Dot(aimFrame.LookVector) + range) - body.Position
			if toward.Magnitude > 1 then steer = toward.Unit end
		end
		state.aim, state.aimUp = aimFrame.LookVector, aimFrame.UpVector
		local boost = not blocked and (Input:IsKeyDown(Options.keys.boost) or Touch.boost)
		if boost ~= boostSent then boostSent = boost; Root.FlightAction:FireServer("boost", boost) end
		-- Brake (Space, Alan 2026-10-29): slower and a little tighter in turns while held; the server drains Lift faster.
		-- Phones also have a BRAKE button, and close behind an enemy their speed eases down to its speed (Settings > Speed
		-- match). Both at once never stack: the brake's speed wins (the pilot's own hand on it).
		local braking = not blocked and not boost and not pinned and (Input:IsKeyDown(Options.keys.brake) or Touch.brake)
		if braking ~= brakeSent then brakeSent = braking; Root.FlightAction:FireServer("brake", braking) end
		local wanted = braking and Config.brake_speed_factor or 1
		state.matching = nil
		if not boost and not braking and not pinned and Touch.active() and Root:GetAttribute("SpeedMatch") ~= false then
			local id, factor = matched(workspace:GetServerTimeNow())
			if id then state.matching, wanted = id, factor end
		elseif next(match) then
			table.clear(match)
		end
		share += math.clamp(wanted - share, -Config.speed_ease_per_s * dt, Config.speed_ease_per_s * dt)
		state.speedShare = share
		-- Brake into a turn at speed: the nose whips round while the plane slides on (Rules.drift). Nothing tells players; they find it.
		local tight, follow = 1, Config.velocity_response
		if braking then tight, follow = Rules.drift(drive.VectorVelocity.Magnitude, plane:GetAttribute("Speed"), math.deg(heading:Angle(steer or state.aim))) end
		local before = heading
		if nudge then heading = nudge * heading end -- the aim guide's pull, taken out of the turn speed left for the autopilot
		local spent = math.deg(nudged) / dt
		heading, bank, orientation.CFrame = Rules.autopilot(heading, bank, steer or state.aim, math.max(0, plane:GetAttribute("YawRate") * tight - spent), math.max(0, plane:GetAttribute("PitchRate") * tight - spent), dt, state.aimUp)
		if pinned then bank, orientation.CFrame = 0, CFrame.lookAt(Vector3.zero, heading) end -- wings stay level in the Range
		local now = workspace:GetServerTimeNow()
		-- SlowMo: the Aiming lesson's slow motion (the server allows any speed below cruise).
		local cruise = plane:GetAttribute("Speed") * (plane:GetAttribute("BoostSpeedFactor") or 1) * (plane:GetAttribute("SlowMo") or 1) * share
		local speed = cruise * Rules.turnSpeedFactor(before, heading, dt, plane:GetAttribute("TurnRate"))
		-- Boosting flies along the nose like having Lift, even when Lift is empty (Alan 2026-10-14).
		local lift = plane:GetAttribute("Boosting") and math.max(plane:GetAttribute("Lift"), 1) or plane:GetAttribute("Lift")
		-- Momentum is kept against the plain cruise: a hard turn slows the plane only while it turns.
		-- Running out of Lift mid-dive carries the dive's speed into the glide.
		glide = lift <= 0 and Rules.glide(glide or momentum, heading, cruise, dt) or nil
		momentum = lift > 0 and Rules.dive(momentum, heading, cruise, dt) or nil
		dived = (glide or momentum) / math.max(cruise, 1)
		local desired = Rules.velocity(heading, speed * (momentum or cruise) / cruise, lift, plane:GetAttribute("Updraft") or 0, glide, cruise)
		-- The Range: the plane hangs on its spot and only turns to aim.
		local pin = plane:GetAttribute("Pinned")
		if pin then desired = (pin - body.Position) * 4 end
		-- Touching the room: never sink into it; slide along it. The server decides scrape damage or a crash.
		-- First: did it go through something since last frame? (A longer way than it can fly is the server moving it.)
		local part, normal, front = nil, nil, nil
		local flown = math.max(dt, os.clock() - spotAt) * math.max(drive.VectorVelocity.Magnitude, speed) * 1.5 + 10
		if spot and not pin and now - (plane:GetAttribute("PlacedAt") or 0) > 0.5 and (body.Position - spot).Magnitude <= flown then part, normal, front = Rules.wallBetween(spot, body.Position, walls) end
		if part then
			body.CFrame = body.CFrame.Rotation + front
			body.AssemblyLinearVelocity -= normal * math.min(0, body.AssemblyLinearVelocity:Dot(normal))
		else
			part, normal = Rules.contact(plane, heading, solid, single)
		end
		spot, spotAt = body.Position, os.clock()
		if part then
			-- A real crash (the server's own test): crumple now instead of sliding until the server's word arrives.
			local into = math.max(0, -drive.VectorVelocity:Dot(normal), -heading:Dot(normal) * speed)
			-- Flight School planes (Gentle) never crash: the server only bounces them off, so the client mustn't crumple.
			-- Nor in the launch bubble (Protected while flying): the server lifts a stuck plane back onto its takeoff path.
			local top, floored = math.max(drive.VectorVelocity.Magnitude, speed), part.Name == "Floor" and lift <= 0
			if not plane:GetAttribute("Gentle") and not Rams.calm() and not plane:GetAttribute("Protected") and (Rules.crashes(into, top) or floored) then
				-- A beginner's room: it costs health and turns the plane away, unless that health is all it had.
				local cost = not floored and Rules.forgivingRoom() and Rules.wallCost(into, top) or nil
				local again = now - bouncedAt >= Gameplay.combat.beginner_wall.again_seconds
				if cost and (not again or cost * (plane:GetAttribute("OriginalHealth") or 0) < (plane:GetAttribute("Health") or 0)) then
					if again then bouncedAt = now; Root.FlightAction:FireServer("crashed", part, cost) end
					if not bounce then bounceOff(normal, now) end
				else
					-- Tell the server once: it may have missed a brief touch (a thin rail) and would bring the plane back.
					if not Deaths.dying(plane) then Root.FlightAction:FireServer("crashed", part, cost) end
					Deaths.predict(plane)
				end
			else
				scrape(normal, now)
			end
			drive.VectorVelocity -= normal * math.min(0, drive.VectorVelocity:Dot(normal))
			desired -= normal * math.min(0, desired:Dot(normal))
			desired += normal * Config.graze_slide_push_studs_s
		elseif now < (plane:GetAttribute("DeflectUntil") or 0) then
			-- Graze: drop the push into the surface and slide along it. The server's word is the only one for the
			-- train, which the pilot's own wall check doesn't see.
			local normal = plane:GetAttribute("CollisionNormal") or Vector3.zero
			if not bounce and Rules.forgivingRoom() and not plane:GetAttribute("Gentle") and Rules.crashes(-heading:Dot(normal), 1) then bounceOff(normal, now) else scrape(normal, now) end
			desired -= normal * math.min(0, desired:Dot(normal))
			desired += normal * Config.graze_slide_push_studs_s
		end
		if bounce then
			local left = math.acos(math.clamp(heading:Dot(bounce.goal), -1, 1))
			if now >= bounce.till or left < 1e-3 then
				bounce = nil
			else
				local axis = heading:Cross(bounce.goal)
				local turn = CFrame.fromAxisAngle(axis.Magnitude > 1e-4 and axis.Unit or aimFrame.UpVector, left * math.min(1, dt / (bounce.till - now)))
				heading, aimFrame = turn:VectorToWorldSpace(heading), turn * aimFrame
				desired += bounce.normal * (Gameplay.combat.beginner_wall.push_studs_s - math.min(0, desired:Dot(bounce.normal)))
			end
		end
		if now < (plane:GetAttribute("KnockUntil") or 0) then desired += plane:GetAttribute("Knock") end -- a duct fan's shove
		local wobbling = now - wobbleAt
		if wobbling < Config.scrape_wobble_seconds then
			-- The roll swings back and forth and dies away over the wobble's length.
			local fade = 1 - wobbling / Config.scrape_wobble_seconds
			orientation.CFrame *= CFrame.Angles(0, 0, -wobbleSide * math.rad(Config.scrape_wobble_deg) * fade * fade * math.cos(2 * math.pi * Config.scrape_wobble_hz * wobbling))
		end
		drive.VectorVelocity = drive.VectorVelocity:Lerp(desired, 1 - math.exp(-follow * dt))
	end)
	return function()
		connection:Disconnect()
		RunService:UnbindFromRenderStep("FlightMouseLock")
		focusLost:Disconnect()
		focusGained:Disconnect()
		lockMouse(false)
		state.aim, state.aimUp, state.aimPoint = nil, nil, nil
	end
end
return Controller
