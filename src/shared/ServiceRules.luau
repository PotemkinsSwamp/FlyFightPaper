-- Pure service arithmetic. No engine, wallet, clock, or persistence access.
local Rules = {}
function Rules.finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end
function Rules.copy(value)
    if type(value) ~= "table" then return value end
    local out = {}
    for key, item in pairs(value) do out[key] = Rules.copy(item) end
    return out
end
-- The desk makes the plane whole, and the air heals to full again (Alan 2026-12-30, docs/decisions/2026-12-29-health-comes-back-slowly.md).
-- Full health H, how far the air still heals M, health h.
function Rules.repair(H, M, h)
    if not Rules.finite(H) or not Rules.finite(M) or not Rules.finite(h)
        or H <= 0 or M > H or h < 0 or h > M then
        return nil, "invalid_health_bounds"
    end
    return { health = H, lifeMaxHealth = H, restored = H - h }
end
-- A hit ends a heal in the air (Alan 2026-12-30): from now on the air heals less far, by `share` of what the heals since the last hit gave
-- back (`healed`), never under `floor` of full health H. h: health after the hit; what can't come off yet, because the plane still
-- has more than that, waits for the next hit. Returns the new life maximum and what still waits.
function Rules.airWear(H, M, h, healed, share, floor)
    local goal = math.max(floor * H, M - healed * share)
    local now = math.min(M, math.max(h, goal))
    return now, (now - goal) / share
end
-- The pit stop (Alan 2026-12-18, docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md): a plane changed at the desk keeps
-- health and wear as a share of full health, so half health on an 85 plane (42.5) is half on a 220 one (110). Health H,
-- life max M (how far the air still heals) and health h on the old plane; the new plane's full health is newH. Repair is the same
-- sum scaled, so repairing before or after a swap ends the same.
function Rules.carry(H, M, h, newH)
    if not Rules.finite(H) or not Rules.finite(M) or not Rules.finite(h) or not Rules.finite(newH)
        or H <= 0 or newH <= 0 or M > H or h > M or h < 0 then
        return nil, "invalid_health_bounds"
    end
    local k = newH / H
    return { health = h * k, lifeMaxHealth = M * k }
end
function Rules.protection(used, total)
    local remaining = math.max(0, total - used)
    return { remaining = remaining, warning = remaining <= 0 and "expired"
        or remaining <= 10 and "10_seconds" or remaining <= 30 and "30_seconds" or nil }
end
-- Hangar safety (Alan, 2026-10-11): `remaining` seconds of protection run down while you sit in your hangar. Once
-- you have been out of it for `refillAfter` seconds in a row it is full again (a kill also refills it, see
-- CombatService), so leaving and darting straight back in gains nothing. Returns remaining, seconds out.
function Rules.hangarSafety(remaining, outFor, inHangar, dt, full, refillAfter)
    if inHangar then return math.max(0, remaining - dt), 0 end
    outFor += dt
    return outFor >= refillAfter and full or remaining, outFor
end
-- Menu click budget: up to `burst` quick clicks land, then one per `interval` seconds.
-- Returns whether this click lands and the tokens left after it.
function Rules.clickBudget(tokens, last, now, burst, interval)
    tokens = math.min(burst, (tokens or burst) + (now - (last or now)) / interval)
    if tokens < 1 then return false, tokens end
    return true, tokens - 1
end
-- Landing (Alan, 2026-10-11): a desk slot's `home` sits on its pad facing the room (LookVector). The approach ring
-- hangs `approach_out_studs` out over the room and `approach_up_studs` up; the hangar is `hangar_back_studs` behind.
function Rules.approach(home, cfg)
    return home * CFrame.new(0, cfg.approach_up_studs, -cfg.approach_out_studs)
end
function Rules.hangar(home, cfg)
    return home * CFrame.new(0, 0, cfg.hangar_back_studs)
end
-- Takeoff (Alan, 2026-10-13): from the hangar the plane rolls level down the runway, speeding up from rest, lifts
-- off `takeoff_liftoff_out_studs` out from the pad and climbs in a straight line through the ring's centre, ending
-- `takeoff_exit_studs` past it at full `speed`. Returns {cframe, seconds} legs; the first leg is meant to ease in
-- (Quad In ends at twice its average speed, so its time is 2 * distance / speed).
function Rules.takeoff(home, cfg, speed)
    local hangar = Rules.hangar(home, cfg)
    local liftoff = home * CFrame.new(0, 0, -cfg.takeoff_liftoff_out_studs)
    local ring = Rules.approach(home, cfg).Position
    local climb = (ring - liftoff.Position).Unit
    local exit = ring + climb * cfg.takeoff_exit_studs
    return {
        { cframe = liftoff, seconds = 2 * (hangar.Position - liftoff.Position).Magnitude / speed },
        { cframe = CFrame.lookAt(exit, exit + climb, home.UpVector), seconds = (exit - liftoff.Position).Magnitude / speed },
    }
end
-- Where that takeoff is `t` seconds after it leaves `from` (the hangar): the roll eases in from rest, the climb is
-- steady, and past its end it flies straight on. Returns the CFrame and whether the takeoff is over.
function Rules.takeoffAt(from, legs, t, speed)
    for index, leg in ipairs(legs) do
        if t < leg.seconds then
            local share = t / leg.seconds
            return from:Lerp(leg.cframe, index == 1 and share * share or share), false
        end
        t -= leg.seconds
        from = leg.cframe
    end
    return from + from.LookVector * speed * t, true
end
-- A plane may land from anywhere in the ring's box, which reaches a little past the drawn ring all round (Alan
-- 2026-11-07: clipping the ring's edge should still bring you in), while heading down the runway toward the wall:
-- within `approach_max_angle_degrees` of it left or right (never from the side), and diving or climbing at up to
-- `approach_max_pitch_degrees` (a steep dive at the ring is fine).
function Rules.linedUp(home, position, look, cfg)
    local local_ = Rules.approach(home, cfg):PointToObjectSpace(position)
    local box = cfg.approach_box_studs
    if math.abs(local_.X) > box[1] / 2 or math.abs(local_.Y) > box[2] / 2 or math.abs(local_.Z) > box[3] / 2 then
        return false
    end
    local heading = home:VectorToObjectSpace(look.Unit)
    local flat = Vector3.new(heading.X, 0, heading.Z)
    if math.abs(heading.Y) > math.sin(math.rad(cfg.approach_max_pitch_degrees)) or flat.Magnitude < 1e-6 then return false end
    return flat.Unit:Dot(Vector3.new(0, 0, 1)) >= math.cos(math.rad(cfg.approach_max_angle_degrees))
end
-- Your own ring takes you in from any angle (Alan 2026-12-22: "if you enter the ring in any form or fashion"); teammates' and
-- shared desks keep linedUp, so chasing somebody past them doesn't end the chase. Only flying out through it doesn't count,
-- as at takeoff: the plane's line, followed back, came into the box through its back, the wall's side.
function Rules.entersRing(home, position, look, cfg)
    local at = Rules.approach(home, cfg):PointToObjectSpace(position)
    local heading, box = home:VectorToObjectSpace(look), cfg.approach_box_studs
    local came, back = math.huge, false
    for i, axis in { "X", "Y", "Z" } do
        local half, along = box[i] / 2, heading[axis]
        if math.abs(at[axis]) > half then return false end
        local studs = math.abs(along) > 1e-6 and (half + math.sign(along) * at[axis]) / math.abs(along) or math.huge
        if studs < came then came, back = studs, axis == "Z" and along < 0 end
    end
    return not back
end
-- Dev mode (Alan 2026-10-29): Studio, or the account that owns the game (a user, not a group) in live servers.
-- A plane still waiting at its desk, never flown this life, changes to the picked plane at once and free (Alan 2026-11-06:
-- at a match's start and after every respawn). Once it has flown it waits for a fold, a fresh plane or a full refold.
function Rules.freeSwap(state, hasLaunched, serviceBusy, practice)
    return state == "DESK" and not hasLaunched and not serviceBusy and not practice
end
-- Is the plane picked the one already on the desk? The same parts and the same plane of yours: two loadouts with the
-- same parts are still two planes, each with its own skin and trail (Alan 2026-12-19). key: the picked plane's key in
-- the save's looks.worn; flownKey: the desk plane's; a nil key says nothing (a bot, a test).
function Rules.onDesk(sameParts, key, flownKey)
    return sameParts == true and (key == nil or key == flownKey)
end
function Rules.devAllowed(userId, studio, creatorType, creatorId)
    return studio == true or creatorType == "User" and type(creatorId) == "number" and creatorId > 0 and userId == creatorId
end
-- Where the Dev menu's match tools work: Studio, and our private test game FFP Test (docs/workshop/studio-and-rojo.md), whose
-- bots fly on Roblox's servers (Alan 2026-12-22). Never the public game.
Rules.TEST_GAME = 10793011117
function Rules.testing(studio, gameId)
    return studio == true or gameId == Rules.TEST_GAME
end
return Rules
