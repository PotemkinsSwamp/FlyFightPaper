-- Local ThreeMaps server. No active pilot or profile is mutated.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local trial=game.ReplicatedStorage.FlyFightPaper.Trial
local awards=require(trial.Achievements)
local album=require(trial.PilotCollection)
local weather=require(trial.WeatherAwards)
local ice=require(trial.Icefall)
local snow=require(trial.Blizzard)
local events={}
local p={id="pilot",model=Instance.new("Model"),player=Instance.new("Folder")}
p.model:SetAttribute("State","FLYING")
local f={byId={pilot=p},pilots={p},records={pilot={deaths=0}}}
function f.onMilestone(who,key)
    assert(who==p)
    table.insert(events,key)
end
local a,b=snow.window(100,145)
assert(a==145 and b==185 and not snow.window(100,144) and not snow.window(100,185))
local function sample(t,at)
    weather.progress(f,t,.05,"snowSurvived",at,at+40)
end
sample(10,10)
sample(50,10)
sample(51,10)
assert(#events==1 and events[1]=="snowSurvived")
sample(71,70) sample(110,70)
sample(120,120)
f.records.pilot.deaths+=1
sample(160,120)
p.model:SetAttribute("State","DESK")
sample(170,170)
p.model:SetAttribute("State","FLYING")
sample(210,170)
sample(220,220)
weather.progress(f,230,.05,nil)
sample(260,220)
sample(270,270)
f.records.pilot={deaths=1}
sample(310,270)
assert(#events==1,"late, folded, parked, interrupted or replaced run")
weather.progress(f,330,.05,"lavaSurvived",330,400)
weather.progress(f,400,.05,"lavaSurvived",330,400)
assert(events[2]=="lavaSurvived")
-- Each event has its own roster. Touching down disqualifies only that pilot,
-- even if they relaunch before the final tick. A new event starts fresh.
for _,key in {"snowSurvived","lavaSurvived"} do
    for _,state in {"LANDING","DESK","TAKEOFF","DESTROYED"} do
        local marks={}
        local other={id="other",player=p.player,model=Instance.new("Model")}
        other.model:SetAttribute("State","FLYING")
        local flight={pilots={p,other},byId={pilot=p,other=other},records={pilot={deaths=0},other={deaths=0}}}
        function flight.onMilestone(who,event)
            assert(event==key)
            marks[who]=(marks[who] or 0)+1
        end
        local function at(t,start) weather.progress(flight,t,.05,key,start,start+40) end
        at(10,10)
        p.model:SetAttribute("State",state)
        at(11,10)
        p.model:SetAttribute("State","FLYING")
        at(12,10) at(50,10) at(50.01,10)
        assert(not marks[p] and marks[other]==1,key.." rejoined during "..state)
        at(90,90) at(130,90)
        assert(marks[p]==1 and marks[other]==2)
        at(200,200)
        p.model:SetAttribute("State",state)
        at(240,200)
        assert(marks[p]==1 and marks[other]==3,key.." final tick "..state)
        p.model:SetAttribute("State","FLYING")
        other.model:Destroy()
    end
end
local pos=Vector3.new(0,400,0)
local victim={model=Instance.new("Model"),stats={health=100},body={Position=pos-Vector3.yAxis*6}}
victim.model:SetAttribute("State","FLYING")
f.pilots={victim}
function f:protected() return false end
local lethal=true
function f:damage(v,amount)
    assert(v==victim and amount==25)
    if lethal then v.model:SetAttribute("State","DESTROYED") end
    return amount
end
local function drop(expected,natural)
    local count=#events
    local node,part=Instance.new("Folder"),Instance.new("Part")
    part.Position=pos
    local r={node=node,top=pos,height=12,lane=1,scale=24,duration=1,
        pieces={{base=pos,length=12,diameter=4,boxes={part}}}}
    f.snowRoutes={routes={r},blocked={},epoch=1}
    if natural then r.release=10 else
        assert(ice.disturb(f,pos,p))
        assert(not ice.disturb(f,pos,victim),"trigger stolen")
        assert(r.trigger==p)
    end
    victim.model:SetAttribute("State","FLYING")
    victim.lastIce=nil
    ice.fall(f,r,r.release+.01,.05,r.release-1)
    assert(r.broken and not r.trigger and #events==count+expected)
    node:Destroy()
    part:Destroy()
end
drop(0,true)
lethal=false drop(0)
lethal=true p.team="Blue" victim.team="Blue" drop(0)
victim.team="Red" drop(1)
f.byId.pilot=nil drop(0)
assert(events[3]=="iceFolds")
local test={chests={stock={blue_ribbon=0,paper=0,sticker=0}}}
local n=0
local locked=album.titles({})
for _,row in awards.rows do
    if not row.hint then continue end
    n+=1
    local found=false
    for _,item in locked do
        if item.id==row.id then
            assert(item.name==row.title and item.source==row.hint)
            found=true
        end
    end
    assert(found and not awards.equip(test,row.id))
    for i=1,row.goal+1 do
        local before=awards.view(test).earned
        awards.credit(test,{event=row.key},{type="FlightRecorded"})
        local view=awards.view(test)
        local fresh=awards.newlyEarned(before,view.earned)
        assert(#fresh==(i==row.goal and (row.id=="survivor" and 2 or 1) or 0))
        assert((view.earned[row.id]==true)==(i>=row.goal))
        if i==row.goal then assert(fresh[1]==row.id and awards.equip(test,row.id)) end
    end
end
assert(test.chests.stock.blue_ribbon==1 and awards.view(test).earned.storm_chaser)
assert(n==6 and not awards.flightEvent("fakeWeather"))
awards.credit(test,{mode="hold"},{type="TrialProgress"})
assert(awards.view(test).total==8)
p.model:Destroy()
p.player:Destroy()
victim.model:Destroy()
return "Six secrets, locked hints, wear, replay, survival exclusions, drop attribution and Prestige passed"
