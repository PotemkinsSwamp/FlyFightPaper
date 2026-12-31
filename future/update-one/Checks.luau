return function()
    local P=require(script.Parent.Progress)
    local S=require(script.Parent.Samples)
    local ladder=require(script.Parent.Ladder)
    assert(#ladder.rows==P.max)
    for rank=1,P.max do
        local t=ladder.totals(rank)
        assert(t.paper==rank*1.5 and t.xp==rank*2 and t.refund==5+3*(rank//2))
        assert(t.slots==5 and not ladder.lock(5,rank))
        assert(ladder.tokenCount(rank,"part")==(rank<3 and 1 or rank<7 and 2 or 3))
        assert(ladder.tokenCount(rank,"gear")==(rank>=5 and 1 or 0))
        assert(t.rerolls==(rank<3 and 0 or rank<7 and 1 or 2))
        assert(t.free==P.gift(rank).free_save_days and t.back==P.gift(rank).back_days)
        assert(t.playtime==rank//5*5 and t.upgraded==(rank>=9))
        assert(#ladder.changes(rank)>0 and #ladder.changes(rank)<=3)
    end
    local empty=P.new()
    assert(P.wallet(empty).part==0 and #P.wallet(empty).items==0)
    empty.ownership.pencil=true
    empty.ownership.crayon=true
    empty.ownership.boost_twin=true
    local U=require(script.Parent.Parent.Shared.PartUpgrades)
    local first=assert(P.prestige(empty,false,true))
    assert(P.wallet(first).part==1)
    assert(not P.spend(first,"part","boost_twin") and not P.spend(first,"part","pencil"))
    for i=1,8 do U.add(first.upgrades,"wings_1",1,"paper") end
    assert(not P.spend(first,"part","wings_1"))
    U.add(first.upgrades,"wings_1",2,"paper")
    assert(P.spend(first,"part","wings_1") and not P.spend(first,"part","wings_1"))
    for rank=2,10 do
        first=assert(P.prestige(first,false,true))
        assert(first.upgrades.wings_1[1]==8 and first.upgrades.wings_1[2]==1 and first.upgrades.wings_1[3]==0)
        if rank<5 then assert(not P.spend(first,"gear","pencil"))
        elseif rank==5 then
            assert(not P.spend(first,"gear","boost_twin") and not P.spend(first,"gear","staple"))
            assert(P.spend(first,"gear","pencil"))
        end
        if rank>=5 then assert(first.ownership.pencil and not P.spend(first,"gear","crayon")) end
    end
    assert(P.wallet(first).part==2 and P.wallet(first).gear==0)
    first.paperMilli=20000500
    first.refolds={pending=true}
    assert(not P.respec(first) and first.paperMilli==20000500)
    first.refolds={}
    assert(P.respec(first) and first.paperMilli==10000500 and not first.ownership.pencil and not first.upgrades.wings_1)
    assert(not P.respec(first) and first.paperMilli==10000500)
    first.ownership.crayon=true
    assert(P.spend(first,"gear","crayon"))
    assert(P.respec(first) and first.paperMilli==500 and first.ownership.crayon)
    assert(P.wallet(first).part==3 and P.wallet(first).gear==1)
    local refunds={280,280,448,448,616,616,784,784,952,952,1120}
    for n=0,10 do
        local test=ladder.example(n)
        assert(test.refund==refunds[n+1])
        assert(test.mapSeconds==(n==10 and 3491 or n>=5 and 3658 or 3840))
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
    assert(promoted.presets[1].loadout.weapon_mounts[1]=="rubber" and promoted.presets[2].loadout.utility==nil)
    assert(promoted.presets[2].name=="Long glide" and promoted.ownership.rubber)
    assert(not promoted.ownership.boost_band and not promoted.ownership.boost_spool and promoted.paid.boost_band=="new")
    local again=S.untilLevel(promoted,5)
    assert(again.last.extraXP>0 and again.last.extraPaper>0)
    assert(again.ownership.boost_band and again.ownership.rubber and not again.ownership.boost_spool)
    assert(again.rewards.slots==48+P.level(again) and again.rewards.paper==1274+(P.level(again)-1)*10)
    local partial=S.untilLevel(p,20)
    local skipped=assert(P.prestige(partial,false,true))
    assert(skipped.early==1 and skipped.earned==0 and skipped.xpMilli==0)
    assert(skipped.paperMilli==partial.paperMilli and skipped.rewards.slots==partial.rewards.slots)
    assert(not next(skipped.rewards.chests) and not skipped.ownership.boost_band and skipped.ownership.rubber)
    assert(not P.prestige(partial,true,true) and not P.prestige(r,false,true))
    local blocked=table.clone(partial)
    blocked.refolds={pending=true}
    assert(not P.prestige(blocked,false,true))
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
        assert(nextPilot.ownership.rubber and not nextPilot.ownership.boost_band)
        assert(nextPilot.statistics.matches==atCap.statistics.matches)
        pilot=nextPilot
    end
    pilot=S.untilLevel(pilot,P.cap)
    assert(pilot.rewards.slots==49*(P.max+1) and not P.prestige(pilot,false))
    assert(pilot.earned==10 and pilot.early==0 and pilot.rewards.paper==1730*11)
    assert(pilot.rewards.chests.Sticker==11 and pilot.rewards.chests["Blue Ribbon"]==11)
    local nextRound=S.round(pilot)
    assert(nextRound.lastGift==0 and nextRound.rewards.paper==pilot.rewards.paper)
    assert(not P.record(nextRound,nextRound.last,require(script.Parent.LevelGifts)))
    return true
end
