-- Lab pilots keep their existing reaction and steering limits. The room never
-- teleports them away from a danger or makes their planes immune to damage.
local Events=require(script.Parent.LabEvents)
local Pilot={}
local Y=Vector3.yAxis
-- A break under the fog lasts only as long as the checked escape route.
-- On a lost target steer by the last visible position and velocity only.
function Pilot.dip(service,p,b,pos,now)
    local escaping=b.mode=="run" or b.mode=="evade"
    local hunting=b.mode=="search" and b.lastKnown and b.lastVelocity and b.lastKnown.Y<210
    if b.dip or b.duct or p.pal or not (escaping or hunting) or pos.Y>295 or pos.Y<162 or now<(b.rollAt or 0) then return end
    if (p.model:GetAttribute("Health") or 0)<p.stats.health*.45 or (p.model:GetAttribute("Lift") or 0)<p.stats.lift*.28 then return end
    b.rollAt=now+7
    local chance=if escaping then b.profile.town_dive_chance else b.profile.duct_follow_chance
    if b.random:NextNumber()>=(chance or 0) then return end
    local forward=p.body.CFrame.LookVector
    if hunting and not escaping then
        local guess=b.lastKnown+b.lastVelocity*.8-pos
        if guess.Magnitude<10 or guess.Unit:Dot(forward)<.5 then return end
        forward=guess.Unit
    end
    local flat=Vector3.new(forward.X,0,forward.Z)
    if flat.Magnitude<.4 then return end
    local dir=flat.Unit
    local distance=math.max(110,pos.Y-106)
    local low=pos+dir*distance+Y*(109-pos.Y)
    local turn=low+dir*56
    local up=turn+dir*145+Y*152
    local function clear(a,c) return service.routes:clear(a,c,22) end
    if clear(pos,low) and clear(low,turn) and clear(turn,up) then
        b.dip={low=low,turn=turn,up=up,dir=dir,deadline=now+(distance+130)/math.max(p.stats.speed,60)}
    end
end
local function dive(p,b,pos,now)
    local d=b.dip
    if not d then return end
    local exit=(d.turn-pos):Dot(d.dir)<32 or now>d.deadline or (p.fogTime or 0)>.78
    local aim=if exit then d.up else (d.low-pos):Dot(d.dir)>30 and d.low or d.turn
    if exit then d.deadline=0 end
    if exit and pos.Y>207 or (p.fogTime or 0)>1.6 or (aim-pos).Magnitude<5 then b.dip=nil return end
    return (aim-pos).Unit
end
function Pilot.steer(service,p,b,pos,direction,now)
    local velocity=p.body.AssemblyLinearVelocity
    if now>=(b.labNext or 0) then
        b.labNext=now+math.clamp(b.reaction*.65,.12,.34)
        b.labAim=nil
        local steer,why=Events.course(pos,velocity,(p.model:GetAttribute("Lift") or 0)<p.stats.lift*.26,
            (p.model:GetAttribute("Health") or 0)>math.ceil(p.stats.health/3))
        if steer and steer.Magnitude>.01 and service.routes:clear(pos,pos+steer.Unit*82,17) then
            b.labAim=steer.Unit
        end
    end
    if b.dip then
        if b.avoid then b.dip=nil else
            local v=dive(p,b,pos,now)
            if v then return v end
        end
    end
    if not b.avoid and b.labAim then direction=b.labAim end
    -- Catch a dive before the pilot enters the fog. Don't chase an unseen
    -- opponent through a bench or try to descend through a sealed tube.
    if pos.Y+math.min(0,velocity.Y)*.65<206 and direction.Y<.48 and not b.avoid then
        direction=(Vector3.new(direction.X,.72,direction.Z)).Unit
    end
    return direction
end
return Pilot
