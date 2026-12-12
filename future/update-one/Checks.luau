return function()
    local P=require(script.Parent.Progress)
    local S=require(script.Parent.Samples)
    local ladder=require(script.Parent.Ladder)
    assert(#ladder.rows==P.max)
    for rank=1,P.max do
        local t=ladder.totals(rank)
        assert(t.paper==rank*1.5 and t.xp==rank*2 and t.refund==10+2*(rank//2))
        assert(t.slots==math.min(6,3+(rank+1)//2))
        assert(t.rerolls==(rank<3 and 0 or rank<7 and 1 or 2))
        assert(t.free==P.gift(rank).free_save_days and t.back==P.gift(rank).back_days)
        assert(t.playtime==rank//5*5 and t.upgraded==(rank>=9))
        assert(#ladder.changes(rank)>0 and #ladder.changes(rank)<=3)
    end
    local paper,xp=ladder.matchBonus(10,100000,200000)
    assert(paper==15000 and xp==40000)
    local p=S.fresh()
    assert(P.level(p)==1 and not P.prestige(p,false))
    local plan={}
    for i=2,P.cap do plan[i]={paper=i,chest=if i%5==0 then "fixture" else nil} end
    local r=S.round(p,plan)
    assert(p.settled==0 and r.statistics.matches==1 and r.statistics.podiums==1)
    assert(r.rewards.slots==P.level(r)-1 and r.rewards.slots>1)
    assert(not P.record(r,r.last,plan))
    assert(P.level({xpMilli=P.threshold(50)-1})==49)
    while P.level(r)<P.cap do r=S.round(r,plan) end
    assert(r.rewards.slots==49 and r.rewards.chests.fixture==10 and r.rewards.paper==1274)
    r=S.round(r,plan)
    assert(r.lastLevels==0 and r.rewards.slots==49 and r.rewards.paper==1274)
    assert(not P.prestige(r,true))
    local pending=table.clone(r)
    pending.refolds={pending=true}
    assert(not P.prestige(pending,false))
    local promoted=assert(P.prestige(r,false))
    assert(P.level(promoted)==1 and promoted.prestige==1 and promoted.xpMilli==0)
    assert(promoted.paperMilli==r.paperMilli and promoted.statistics.matches==r.statistics.matches)
    assert(promoted.presets[1].loadout.wings=="wings_2" and promoted.presets[2].loadout.nose=="nose_0")
    assert(promoted.presets[2].name=="Long glide" and promoted.ownership.wings_2)
    assert(not promoted.ownership.nose_2 and not promoted.ownership.tail_1 and promoted.paid.nose_2=="new")
    local again=S.untilLevel(promoted,5)
    assert(again.last.extraXP>0 and again.last.extraPaper>0)
    assert(again.ownership.nose_2 and again.ownership.wings_2 and not again.ownership.tail_1)
    assert(again.rewards.slots==48+P.level(again) and again.rewards.paper==1274)
    local last=table.clone(r)
    last.prestige=P.max
    assert(not P.prestige(last,false))
    assert(P.gift(1).back_days==21 and P.gift(10).free_save_days==7)
    -- Every climb starts fresh, retains the paid record and stops at ten.
    local pilot=S.fresh()
    for rank=1,P.max do
        local atCap=S.untilLevel(pilot,P.cap)
        local nextPilot=assert(P.prestige(atCap,false))
        assert(nextPilot.prestige==rank and nextPilot.paperMilli==atCap.paperMilli)
        assert(nextPilot.ownership.wings_2 and not nextPilot.ownership.nose_2)
        assert(nextPilot.statistics.matches==atCap.statistics.matches)
        pilot=nextPilot
    end
    pilot=S.untilLevel(pilot,P.cap)
    assert(pilot.rewards.slots==49*(P.max+1) and not P.prestige(pilot,false))
    return true
end
