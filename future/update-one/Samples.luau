-- Practice data only. This module is excluded from the integration package.
local P=require(script.Parent.Progress)
local Ladder=require(script.Parent.Ladder)
local Samples={}
function Samples.fresh()
    local p=P.new()
    p.ownership.tail_1=true
    p.ownership.wings_2=true
    p.ownership.nose_2=true
    p.paid={wings_2="legacy",nose_2="new"}
    p.presets[1].loadout.wings="wings_2"
    p.presets[2]={name="Long glide",loadout=table.clone(p.presets[1].loadout)}
    p.presets[2].loadout.nose="nose_2"
    return p
end
function Samples.round(p,plan)
    local n=p.settled+1
    local place=({3,7,1,5,2,6})[(n-1)%6+1]
    local folds=12-place
    local xp,paper=(740+50*folds)*1000,(155+17*folds)*1000
    local extraPaper,extraXP=Ladder.matchBonus(p.prestige,paper,xp)
    return assert(P.record(p,{
        sequence=n,place=place,eliminations=folds,assists=1+n%4,damage=folds*92+58,
        deaths=2+place,zonePoints=25*(n%5),targets=n%6,
        xpMilli=xp+extraXP,paperMilli=paper+extraPaper,extraXP=extraXP,extraPaper=extraPaper,
    },plan))
end
function Samples.untilLevel(p,level)
    while P.level(p)<level do p=Samples.round(p) end
    return p
end
return Samples
