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
