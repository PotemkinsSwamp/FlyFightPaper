local Auto=require("./Autopilot")
for _,mode in {"Club","Duel","Away"} do
    local a=Auto.new("Pibbler",3.6)
    assert(a.skill==4 and Auto.new("Rookie",0).skill==1)
    local pilot=a.lease
    assert(not a:request(mode,true))
    assert(a:credit(pilot,"deaths",1))
    a:atDesk()
    assert(a.role==mode and a.owner=="Pibbler")
    assert(not a:request("Duel",false))
    assert(not a:credit(pilot,"folds",1))
    local bot=a.lease
    for field in a.pilot do
        assert(not a:credit(bot,field,10))
        assert(a.pilot[field]==(if field=="deaths" then 1 else 0))
        assert(a.substitute[field]==10)
    end
    for i=1,4 do assert(a:rematch()==(mode=="Duel" and i<=3)) end
    assert(a:resume() and a.role==mode)
    a:atDesk()
    assert(a.role=="Pilot" and not a:credit(bot,"folds",1))
    assert(a:credit(a.lease,"folds",1) and a.pilot.folds==1)
    a:request(mode,false)
    a:resume()
    a:depart()
    a:atDesk()
    assert(not a.owner and a.role=="Vacant" and not a:credit(a.lease,"points",100))
end
print("Passed takeover, engagement, rating limits, 16 separate counters, delayed events, rematch limits, return and departure")

local Courts=require("./Courts")
local state=Courts.new()
local roster={}
local sent={}
local function sample(t)
    local matches,status=Courts.sample(state,t,roster)
    for _,match in matches do table.insert(sent,match) end
    return status
end
for i,p in Courts.slots do
    assert(Courts.spot(p.x,3,p.z)==i)
    assert(Courts.spot(p.x,9,p.z)==nil)
    roster["P"..i]=i
end
assert(Courts.spot(0,3,0)==nil)
local initial=sample(0)
roster.duplicate=1
assert(not sample(.2).duplicate)
roster.duplicate=nil
for n=2,14 do sample(n*.2) end
assert(#sent==0)
roster.P1=nil
sample(3)
assert(#sent==3)
roster.Replacement=1
for i=16,32 do sample(i*.2) end
assert(#sent==4 and sent[4][1][1]=="Replacement")
for _,match in sent do
    assert(#match[1]==#match[2])
    local unique={}
    for side,list in match do
        for _,player in list do
            local index=roster[player]
            assert(not unique[player] and Courts.slots[index].team==side)
            unique[player]=true
        end
    end
end
sample(7)
assert(#sent==4)
state=Courts.new()
sample(10)
sample(16)
assert(#sent==4,"a long frame cannot confirm a match")
print("Four independent courts, ties, no double starts, step-off, stale samples and team splits passed")
