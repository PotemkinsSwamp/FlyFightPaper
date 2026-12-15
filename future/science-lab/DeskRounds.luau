-- Installed on the server only in the combined rehearsal. All scoring and
-- eligibility decisions still belong to MatchService.
local Players=game:GetService("Players")
local root=game.ReplicatedStorage.FlyFightPaper
local Desk={}
function Desk.park(rounds)
    local f=rounds.flight
    if f.atBell then return end
    f.atBell=true
    f.active=false
    f.padReservations,f.landingQueues={},{}
    for _,p in f.pilots do
        f:clearLandingQueue(p)
        f:clearSpit(p)
        p.held,p.takeoff,p.landing,p.refoldAt=nil,nil,nil,nil
        p.brakeHeld,p.boostHeld,p.snow=false,false,nil
        p.lastHitAt,p.spawnProtectionUntil,p.scrapeSince=nil,nil,nil
        -- A free, unfired life at the pilot's own desk. Never call destroy:
        -- no fold, repair, payout, or pending respawn belongs to this step.
        f:replace(p)
    end
end
function Desk.finish(rounds)
    local match=rounds.engine.round
    -- The server has already sealed the result. Return under the winners
    -- camera before the report card comes up, even for a mid-flight finish.
    task.delay(10,function()
        if rounds.engine.round==match and rounds.engine.phase=="RESULTS" then
            Desk.park(rounds)
        end
    end)
end
function Desk.phase(rounds,phase)
    if phase=="VOTE" then
        Desk.park(rounds)
    elseif phase=="COUNTDOWN" and not rounds.quickRoom then
        local engine=rounds.engine
        local mode=root:GetAttribute("DevMode") or engine.nextMode
        rounds.voteRoom=rounds.ballot[mode]
        -- Preserve the original three-second window that runs the room
        -- transfer. Show the winner for three seconds before that flight.
        if rounds.voteRoom~=workspace:GetAttribute("ActiveRoom") then
            engine.phaseEndsAt+=3
        end
    end
end
function Desk.snapshot(rounds,s)
    local engine=rounds.engine
    if engine.phase=="VOTE" then
        s.rooms=rounds.ballot
        s.voters={FFA={},TDM={},CONTROL={}}
        for _,player in Players:GetPlayers() do
            local key=tostring(player.UserId)
            local mode=engine.round.votes[key]
            if mode then table.insert(s.voters[mode],player.UserId) end
        end
    elseif engine.phase=="COUNTDOWN" then
        s.nextRoom=rounds.quickRoom or rounds.voteRoom or rounds.ballot[engine.nextMode]
        local left=engine.phaseEndsAt-engine:_clock()
        local moving=s.nextRoom~=workspace:GetAttribute("ActiveRoom")
        s.travel=rounds.quickRoom~=nil or (moving and left<=3)
        s.bell=math.clamp(math.ceil(left-(if moving then 3 else 0)),1,3)
        if s.travel then rounds:prepareRoom(s.nextRoom) end
    end
end
return Desk
