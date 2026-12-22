-- Lifetime grants are derived from rank, never from a claim or a seasonal counter.
local config=require(game.ReplicatedStorage.FlyFightPaper.Generated.Economy)
local Ladder={respecPaper=10000}
Ladder.tokens={ [1]="part",[3]="part",[5]="gear",[7]="part" }
function Ladder.tokenCount(rank,kind)
    local count=0
    for n,category in Ladder.tokens do
        if n<=rank and category==kind then count+=1 end
    end
    return count
end
Ladder.rows={
    {label="Rare skin",name="Exclusive Rare skin",art="plane",detail="A new plane print. Earn its matching trail at Prestige 2."},
    {label="Rare trail",name="Matching Rare trail",art="trail",detail="Complete the set that starts with the Prestige 1 skin."},
    {label="Emote",name="Winner emote",art="smile",detail="A new celebration for the winners' stand."},
    {label="Legendary skin",name="Exclusive Legendary skin",art="plane",detail="The first half of the set. Its trail is at Prestige 5."},
    {label="Matching trail",name="Matching Legendary trail",art="trail",detail="Complete the set that starts at Prestige 4."},
    {label="Fold effect",name="Exclusive fold effect",art="star",detail="Both pilots see the effect when you fold another plane."},
    {label="Part token",name="Permanent part token",art="plane",detail="Keep a purchased part or booster at level 1."},
    {label="Mythical set",name="Mythical bundle",art="gift",detail="A Mythical skin and its matching trail together."},
    {label="Desk decor",name="Moving desk decorations",art="gift",detail="Animated trophies for your desk and hangar."},
    {label="Secret + hangar",name="Secret bundle and hangar",art="gift",detail="A Secret skin bundle and the final hangar transformation."},
}
function Ladder.totals(rank)
    assert(rank>=0 and rank<=#Ladder.rows and rank%1==0)
    local gift=config.daily_gift.prestige_ladder[1]
    for _,row in config.daily_gift.prestige_ladder do
        if row.rank<=rank then gift=row end
    end
    return {
        paper=rank*1.5,xp=rank*2,refund=5+3*math.floor(rank/2),
        slots=5,
        rerolls=rank>=7 and 2 or rank>=3 and 1 or 0,
        playtime=rank>=10 and 10 or rank>=5 and 5 or 0,
        back=gift.back_days,free=gift.free_save_days,upgraded=rank>=9
    }
end
function Ladder.changes(rank)
    local now,old=Ladder.totals(rank),Ladder.totals(rank-1)
    local list={}
    if Ladder.tokens[rank]=="part" then table.insert(list,"1 permanent part token") end
    if Ladder.tokens[rank]=="gear" then table.insert(list,"1 permanent gear token") end
    if old.refund~=now.refund then table.insert(list,"Duplicate refund   "..now.refund.."%") end
    if old.rerolls~=now.rerolls then table.insert(list,(now.rerolls+1).." free swaps per day in total") end
    if old.playtime~=now.playtime then table.insert(list,"Treasure Map   "..now.playtime.."% faster") end
    if old.back~=now.back then table.insert(list,"Miss a gift   Go back "..now.back.." days") end
    if old.free~=now.free then table.insert(list,"Free streak save every "..now.free.." days") end
    if old.upgraded~=now.upgraded then table.insert(list,"+10% Paper in daily gifts") end
    return list
end
-- Apply only to base earnings of a practice match. Thousandths, rounded once.
function Ladder.matchBonus(rank,paperMilli,xpMilli)
    local rates=Ladder.totals(rank)
    return math.floor(paperMilli*rates.paper/100+.5),math.floor(xpMilli*rates.xp/100+.5)
end
function Ladder.example(rank)
    local t=Ladder.totals(rank)
    local map=config.playtime
    local seconds=math.ceil(map.box_seconds*#map.boxes*100/(100+t.playtime))
    local bonusPaper,bonusXP=Ladder.matchBonus(rank,330000,1190000)
    return {
        paper=330+bonusPaper/1000,xp=1190+bonusXP/1000,
        mapSeconds=seconds,refund=math.floor(5600*t.refund/100),
        dayAfterMiss=math.max(1,28-t.back),slots=t.slots,rerolls=t.rerolls,
    }
end
-- The first daily swap is already free. Preserve the entire paid sequence.
function Ladder.swapIndex(used,rank)
    return math.max(1,used+1-Ladder.totals(rank or 0).rerolls)
end
function Ladder.calendar(reward,rank)
    if not reward or not reward.paper or (rank or 0)<9 then return reward end
    local gift=table.clone(reward)
    gift.paper=math.floor((gift.paper*11+5)/10)
    return gift
end
function Ladder.lock(slot,rank)
    -- Existing hangar callers ask for the required rank. No Prestige gate remains.
    return nil
end
return Ladder
