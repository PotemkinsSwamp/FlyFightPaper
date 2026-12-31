local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.ServiceRules)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local function near(a, b) assert(math.abs(a - b) < 1e-7, tostring(a) .. " != " .. tostring(b)) end
function Spec.run()
    local result, test = Suite.new()
    test("walled off pays only for a credited world impact", function()
        local server=game.ServerScriptService.FlyFightPaper
        local Combat, Runtime=require(server.CombatService), require(server.RoundRuntime)
        local match=require(script.Parent["Match.spec"])
        for _,case in {
            {"collision",{kind="crash",part="Wall"},true},{"collision",{kind="crash",part="Floor"},true},
            {"collision",{kind="crash",part="car-1"},true},{"fan",{kind="fan"},true},
            {"collision",{kind="crash",part="Floor",outOfLift=true},false},
            {"withdrawal",{kind="left"},false},{"departure",{kind="left"},false},{"fresh",{kind="fresh"},false},
            {"collision",{kind="ram"},false},{"bounds",{kind="bounds"},false},{"collision",{kind="crash"},false,true},
        } do
            local f=match.fixture(); local a,b=f:join("a",true),f:join("b",true)
            local flight={byId={},records={},spitCredit=function() end}
            local runtime=setmetatable({engine=f.m,flight=flight},Runtime)
            function runtime:combatEvent(kind,_,extra) f:event(kind,nil,"b",extra) end
            local history=if case[4] then {} else {{attacker=a.actorId,at=workspace:GetServerTimeNow(),damage=2,identity=a}}
            local combat=setmetatable({flight=flight,info={[b.actorId]={history=history}},shots={},events={}},Combat)
            combat.onDeath=function(...) runtime:combatDeath(...) end
            combat:death({id=b.actorId,identity=b,name="B",how=case[2],stats={health=100},body={Position=Vector3.zero}},case[1])
            local paid=0
            for _,r in f.m.round.earnings do if r.kind=="walled_off" then paid+=r.points end end
            assert(paid==(case[3] and 25 or 0),case[1])
        end
    end)
    test("a shot already in flight can return the fold after its pilot goes down", function()
        local server=game.ServerScriptService.FlyFightPaper
        local Combat,Flight,Runtime=require(server.CombatService),require(server.FlightService),require(server.RoundRuntime)
        local f=require(script.Parent["Match.spec"]).fixture()
        local weapon={id="pellet",damage=100,lifetime=2,projectile_speed=100}
        local flight=setmetatable({byId={},pilots={},records={},catalog={get=function()return weapon end},
            protected=function()return false end,spitCredit=function()end},Flight)
        local combat=setmetatable({flight=flight,info={},shots={},cards={},events={},cosmeticEvents={},clock=0,trackClock=0,
            shotCount=1,totalHits=0,worldCast=RaycastParams.new()},Combat)
        local rt=setmetatable({engine=f.m,flight=flight},Runtime)
        function rt:combatEvent(kind,p,facts)
            local attacker=facts.attacker and flight.byId[facts.attacker.actorId]
            f:event(kind,attacker and attacker.name,p.name,facts)
        end
        combat.onDamage=function(...)rt:combatDamage(...)end
        combat.onDeath=function(...)rt:combatDeath(...)end
        function flight:destroy(p,how,cause)
            p.how=how; p.model:SetAttribute("State","DESTROYED"); combat:death(p,cause)
        end
        local function pilot(key)
            local identity=f:join(key,true); local model=Instance.new("Folder")
            model:SetAttribute("State","FLYING");model:SetAttribute("MaxHealth",100);model:SetAttribute("Health",100)
            local p={id=identity.actorId,identity=identity,life=identity.lifeId,name=key,model=model,stats={health=100},body={Position=Vector3.zero}}
            flight.records[p.id]={name=key,kills=0,assists=0,hits=0,damage=0}; flight.byId[p.id]=p
            combat.info[p.id]={history={}}
            return p
        end
        local a,b=pilot("a"),pilot("b")
        local now=workspace:GetServerTimeNow()
        local origin=Vector3.new(0,10000,0)
        combat.shots[1]={id=1,owner=a.id,life=a.life,weapon=weapon,position=origin,origin=origin,direction0=Vector3.xAxis,
            born=now-0.1,expires=now+2,radius=0.1}
        combat:hit(b,a,100,now,nil,"pellet")
        assert(combat.shots[1] and a.model:GetAttribute("State")=="DESTROYED")
        function combat:planeHit()return b,0.5 end
        combat:step(0.01)
        assert(combat.shotCount==0 and b.model:GetAttribute("State")=="DESTROYED")
        local paid={};for _,r in f.m.round.earnings do paid[r.participantKey..":"..r.kind]=r.points end
        assert(paid["a:beyond_bin"]==50 and paid["b:clean_fold"]==25 and not paid["a:clean_fold"])
        a.model:Destroy();b.model:Destroy()
    end)
    test("hangar safety runs down inside, refills after 120 s out in a row", function()
        local r, out = Rules.hangarSafety(120, 0, true, 120, 120, 120)
        assert(r == 0 and out == 0)
        r, out = Rules.hangarSafety(r, out, false, 60, 120, 120); assert(r == 0 and out == 60)
        r, out = Rules.hangarSafety(r, out, true, 1, 120, 120); assert(r == 0 and out == 0) -- darting back resets the wait
        r, out = Rules.hangarSafety(r, out, false, 119, 120, 120); assert(r == 0)
        r, out = Rules.hangarSafety(r, out, false, 1, 120, 120); assert(r == 120)
    end)
    test("the desk makes the plane whole, however far the air still healed", function()
        for _, values in ipairs({ { 120, 120, 30 }, { 120, 60, 20 }, { 120, 48, 48 } }) do
            local p = assert(Rules.repair(table.unpack(values)))
            assert(p.health == 120 and p.lifeMaxHealth == 120 and p.restored == 120 - values[3])
        end
        for _, values in ipairs({ { 0, 0, 0 }, { 120, 121, 30 }, { 120, 120, -1 }, { 120, 120, 121 }, { math.huge, 120, 1 }, { 120, 0/0, 1 } }) do
            assert(Rules.repair(table.unpack(values)) == nil)
        end
    end)
    test("each heal in the air goes less far, by three tenths of what it gave back, never under four tenths", function()
        -- hit for `loss` again and again, healing in between: how far the air heals each time (the table on the decision page)
        local function times(loss, n)
            local H, M, h, healed, out = 100, 100, 100, 0, {}
            for i = 1, n do
                h -= loss; M, healed = Rules.airWear(H, M, h, healed, .3, .4)
                healed += M - h; h = M; out[i] = math.round(M)
            end
            return table.concat(out, " ")
        end
        assert(times(50, 4) == "100 85 75 63", times(50, 4))
        assert(times(25, 4) == "100 93 87 81", times(25, 4))
        assert(times(5, 4) == "100 99 97 96", times(5, 4))
        local M = 100; for _ = 1, 20 do M = Rules.airWear(100, M, 1, 60, .3, .4) end; near(M, 40)
        -- a scratch after a big heal: the plane still has more than the air's new mark, so the rest waits for the next hit
        local most, waits = Rules.airWear(100, 100, 95, 50, .3, .4); near(most, 95); near(waits, 100 / 3)
        most = Rules.airWear(100, most, 60, waits, .3, .4); near(most, 85)
    end)
    test("pit stop carries health and wear as a share; repair before or after a swap ends the same", function()
        local c = assert(Rules.carry(85, 85, 42.5, 220)); near(c.health, 110); near(c.lifeMaxHealth, 220)
        local back = assert(Rules.carry(220, c.lifeMaxHealth, c.health, 85)); near(back.health, 42.5); near(back.lifeMaxHealth, 85)
        -- worn and hurt: repair then swap = swap then repair
        local first = assert(Rules.repair(85, 70, 20))
        local a = assert(Rules.carry(85, first.lifeMaxHealth, first.health, 220))
        local moved = assert(Rules.carry(85, 70, 20, 220))
        local b = assert(Rules.repair(220, moved.lifeMaxHealth, moved.health))
        near(a.health, b.health); near(a.lifeMaxHealth, b.lifeMaxHealth)
        for _, values in ipairs({ { 0, 0, 0, 100 }, { 100, 100, 50, 0 }, { 100, 101, 50, 90 }, { 100, 80, 90, 90 }, { 100, 100, -1, 90 }, { 0/0, 1, 1, 1 } }) do
            assert(Rules.carry(table.unpack(values)) == nil)
        end
    end)
    test("takeoff rolls level from the hangar, then climbs through the ring centre at full speed", function()
        local cfg = { approach_out_studs = 145, approach_up_studs = 15, hangar_back_studs = 69,
            takeoff_liftoff_out_studs = 60, takeoff_exit_studs = 25 }
        local home = CFrame.new(0, 110, -850) * CFrame.Angles(0, math.pi, 0) -- north desk: faces the room (+Z)
        local legs = Rules.takeoff(home, cfg, 100)
        local roll, climb = legs[1], legs[2]
        assert((roll.cframe.Position - Vector3.new(0, 110, -790)).Magnitude < 1e-3, tostring(roll.cframe.Position))
        assert(roll.cframe.LookVector:Dot(Vector3.zAxis) > 0.9999)          -- still level, facing the room
        near(roll.seconds, 2 * 129 / 100)                                    -- 69 back + 60 out, from rest
        local ring = Rules.approach(home, cfg).Position
        local look = climb.cframe.LookVector
        assert(look.Y > 0 and look.Z > 0)                                    -- climbing out over the room
        local back = climb.cframe.Position - look * 25
        assert((back - ring).Magnitude < 1e-3, tostring(back))               -- the line passes the ring centre
        assert(math.abs(climb.seconds - (climb.cframe.Position - roll.cframe.Position).Magnitude / 100) < 1e-6)
    end)
    test("the takeoff's path: starts at rest in the hangar, never goes back, ends at the exit and flies straight on", function()
        local cfg = { approach_out_studs = 145, approach_up_studs = 15, hangar_back_studs = 69,
            takeoff_liftoff_out_studs = 60, takeoff_exit_studs = 25 }
        local home = CFrame.new(0, 110, -850) * CFrame.Angles(0, math.pi, 0)
        local hangar, legs = Rules.hangar(home, cfg), Rules.takeoff(home, cfg, 100)
        local total, exit = legs[1].seconds + legs[2].seconds, legs[2].cframe
        local at, over = Rules.takeoffAt(hangar, legs, 0, 100)
        assert((at.Position - hangar.Position).Magnitude < 1e-3 and not over)
        local last = at.Position
        for t = 0, total, 1 / 60 do
            at = Rules.takeoffAt(hangar, legs, t, 100)
            assert(at.Position.Z >= last.Z - 1e-3 and (at.Position - last).Magnitude < 100 / 60 + 0.1, "jumped at " .. t)
            last = at.Position
        end
        at, over = Rules.takeoffAt(hangar, legs, total, 100)
        assert((at.Position - exit.Position).Magnitude < 1e-2 and over)
        at = Rules.takeoffAt(hangar, legs, total + 1, 100)
        assert((at.Position - (exit.Position + exit.LookVector * 100)).Magnitude < 1e-2)
    end)
    test("landing needs the ring box and a runway-aligned heading", function()
        local cfg = { approach_out_studs = 145, approach_up_studs = 15, approach_box_studs = { 90, 90, 70 },
            approach_max_angle_degrees = 35, approach_max_pitch_degrees = 60, hangar_back_studs = 69 }
        local home = CFrame.new(0, 110, -850) * CFrame.Angles(0, math.pi, 0) -- north desk: faces the room (+Z)
        local ring = Rules.approach(home, cfg).Position
        assert((ring - Vector3.new(0, 125, -705)).Magnitude < 1e-3, tostring(ring))
        assert((Rules.hangar(home, cfg).Position - Vector3.new(0, 110, -919)).Magnitude < 1e-3)
        local inbound = Vector3.new(0, 0, -1)
        assert(Rules.linedUp(home, ring, inbound, cfg))
        assert(Rules.linedUp(home, ring, (inbound + Vector3.new(0.5, -0.2, 0)), cfg)) -- ~27 degrees off: assisted
        assert(not Rules.linedUp(home, ring, Vector3.new(1, 0, 0), cfg))             -- from the side
        assert(not Rules.linedUp(home, ring, -inbound, cfg))                         -- flying away
        assert(not Rules.linedUp(home, ring + Vector3.new(50, 0, 0), inbound, cfg))  -- beside the ring
        assert(not Rules.linedUp(home, ring + Vector3.new(0, 0, 40), inbound, cfg))  -- before it
        -- Forgiving (Alan 2026-11-07): the drawn ring is 74 across, its centre 2.8 above the box's; the box reaches past it.
        for _, edge in ipairs({ Vector3.new(0, 2.8 + 40, 0), Vector3.new(0, 2.8 - 40, 0), Vector3.new(41, 2.8, 0), Vector3.new(-41, 2.8, 0) }) do
            assert(Rules.linedUp(home, ring + edge, inbound, cfg), "just outside the ring's edge " .. tostring(edge))
        end
        local function dive(degrees) return Vector3.new(0, -math.sin(math.rad(degrees)), -math.cos(math.rad(degrees))) end
        assert(Rules.linedUp(home, ring + Vector3.new(0, 30, 0), dive(50), cfg), "a steep dive through the top")
        assert(Rules.linedUp(home, ring + Vector3.new(0, -30, 0), dive(-50), cfg), "climbing up through the bottom")
        assert(not Rules.linedUp(home, ring, dive(75), cfg), "straight down is not an approach")
        assert(not Rules.linedUp(home, ring, Vector3.new(0, -1, 0), cfg))
    end)
    test("your own ring takes you in from every angle outside it; flying out through it never does (Alan 2026-12-22)", function()
        local cfg = { approach_out_studs = 145, approach_up_studs = 15, approach_box_studs = { 90, 90, 70 } }
        for _, yaw in { 0, 90, 180, 225 } do
            local home = CFrame.new(300, 110, -850) * CFrame.Angles(0, math.rad(yaw), 0)
            local box = Rules.approach(home, cfg)
            -- Straight lines in every direction through points all over the drawn ring (74 across, 2.8 above the box's middle),
            -- looked at every 20 studs, as the server does for a fast plane: taken in, or flown out through the back?
            local taken, out = 0, 0
            for turn = 0, 345, 15 do for pitch = -90, 90, 15 do
                local way = Vector3.new(math.sin(math.rad(turn)) * math.cos(math.rad(pitch)), math.sin(math.rad(pitch)), math.cos(math.rad(turn)) * math.cos(math.rad(pitch)))
                for _, spot in { Vector3.zero, Vector3.new(34, 0, 0), Vector3.new(-34, 0, 0), Vector3.new(0, 34, 0), Vector3.new(0, -34, 0), Vector3.new(24, 24, 0) } do
                    local through = spot + Vector3.new(0, 2.8, 0)
                    -- where the line comes into the box: +Z is the wall's side
                    local first
                    for s = -200, 200, 0.5 do
                        local p = through + way * s
                        if math.abs(p.X) <= 45 and math.abs(p.Y) <= 45 and math.abs(p.Z) <= 35 then first = through + way * (s - 0.5); break end
                    end
                    local back = first.Z > 35
                    if math.abs(math.abs(first.X) - 45) < 1 and math.abs(first.Z) > 34 or math.abs(math.abs(first.Y) - 45) < 1 and math.abs(first.Z) > 34 then continue end -- (over an edge: either)
                    for start = 0, 15, 5 do
                        local caught = false
                        for s = -200 + start, 200, 20 do
                            caught = caught or Rules.entersRing(home, box * (through + way * s), box:VectorToWorldSpace(way), cfg)
                        end
                        assert(caught ~= back, `turn {turn}, pitch {pitch}, at {spot}: {caught and "taken in on the way out" or "not taken in"}`)
                    end
                    if back then out += 1 else taken += 1 end
                end
            end end
            assert(taken > 1000 and out > 200, taken .. " " .. out)
            assert(not Rules.entersRing(home, box * Vector3.new(50, 0, 0), box:VectorToWorldSpace(Vector3.zAxis), cfg), "beside the ring")
        end
    end)
    test("menu click budget lets a burst land, then refills", function()
        local tokens, last, landed = nil, nil, 0
        for i = 1, 8 do
            local ok, left = Rules.clickBudget(tokens, last, i * 0.05, 6, 0.25)
            if ok then landed += 1; tokens, last = left, i * 0.05 end
        end
        assert(landed == 7, "quick burst landed " .. landed)
        assert(not Rules.clickBudget(tokens, last, last + 0.1, 6, 0.25), "empty budget should refuse")
        assert(Rules.clickBudget(tokens, last, last + 0.3, 6, 0.25), "a quarter second refills one click")
    end)
    test("dev mode: Studio, or only the owner's own account live", function()
        assert(Rules.devAllowed(1, true, "User", 0), "Studio always")
        assert(Rules.testing(true, 10771424231) and Rules.testing(false, 10793011117) and not Rules.testing(false, 10771424231) and not Rules.testing(false, 0), "match tools: Studio and FFP Test, never the public game")
        assert(Rules.devAllowed(777, false, "User", 777), "the owner live")
        assert(not Rules.devAllowed(778, false, "User", 777), "anyone else live")
        assert(not Rules.devAllowed(777, false, "Group", 777), "a group's id is not a user")
        assert(not Rules.devAllowed(0, false, "User", 0), "unpublished place, nobody")
    end)
    test("a launch finishes a repair at once, and its old timer changes nothing later", function()
        local Desk = require(game.ServerScriptService.FlyFightPaper.DeskService)
        local model = Instance.new("Folder")
        for name, value in { State = "DESK", Health = 20, MaxHealth = 100 } do model:SetAttribute(name, value) end
        local p = { id = "1", life = 1, model = model, stats = { health = 100, lift = 90 } }
        local flight = { byId = { ["1"] = p } }
        Desk.new(flight, {})
        flight.onService(p, "repair")
        assert(p.serviceBusy and model:GetAttribute("ServiceBusy") and model:GetAttribute("Health") == 20)
        local first = p.finishService
        first()
        assert(not p.serviceBusy and not p.finishService and not model:GetAttribute("ServiceBusy") and model:GetAttribute("Health") > 20, "repaired as it leaves")
        model:SetAttribute("Lift", nil)
        flight.onService(p, "refill") -- (the next visit's job)
        first()
        assert(p.serviceBusy and p.finishService, "the first job's timer leaves the second alone")
        p.life = 2
        p.finishService()
        assert(not p.serviceBusy and model:GetAttribute("Lift") == nil, "a new plane gets nothing from the old one's job")
        -- Landed hurt: one job that mends and fills, nobody presses anything.
        model:SetAttribute("Health", 20)
        flight.onService(p, "refill")
        assert(p.serviceBusy and model:GetAttribute("Service") == "repair", "a landing mends a hurt plane")
        p.finishService()
        assert(model:GetAttribute("Health") == 100 and model:GetAttribute("Lift") == 90, "whole and full")
        flight.onService(p, "refill")
        assert(model:GetAttribute("Service") == "refill", "a whole plane is only filled")
    end)
    return result
end
return Spec
