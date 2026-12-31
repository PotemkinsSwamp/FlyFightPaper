-- Practice data only. This module is excluded from the integration package.
local P=require(script.Parent.Progress)
local Ladder=require(script.Parent.Ladder)
local gifts=require(script.Parent.LevelGifts)
local Samples={}
function Samples.fresh()
    local p=P.new()
    p.ownership.boost_spool=true
    p.ownership.rubber=true
    p.ownership.boost_band=true
    p.paid={rubber="legacy",boost_band="new"}
    p.presets[1].loadout.weapon_mounts[1]="rubber"
    p.presets[2]={name="Long glide",loadout=table.clone(p.presets[1].loadout)}
    p.presets[2].loadout.utility="boost_band"
    return p
end
function Samples.round(p,plan)
    local n=p.settled+1
    local place=({3,7,1,5,2,6})[(n-1)%6+1]
    local folds=12-place
    -- The six synthetic results average 1,190 XP and 330 Paper before Prestige.
    local xp,paper=(1190+50*(folds-8))*1000,(330+17*(folds-8))*1000
    local extraPaper,extraXP=Ladder.matchBonus(p.prestige,paper,xp)
    return assert(P.record(p,{
        sequence=n,place=place,eliminations=folds,assists=1+n%4,damage=folds*92+58,
        deaths=2+place,zonePoints=25*(n%5),targets=n%6,
        xpMilli=xp+extraXP,paperMilli=paper+extraPaper,extraXP=extraXP,extraPaper=extraPaper,
    },plan or gifts))
end
function Samples.untilLevel(p,level)
    while P.level(p)<level do p=Samples.round(p) end
    return p
end
return Samples
