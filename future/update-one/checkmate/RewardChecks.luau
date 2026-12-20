-- Independent Studio profiles. Does not modify the active pilot.
local R=game.ReplicatedStorage.FlyFightPaper
local A=require(R.Trial.Achievements)
local Looks=require(R.Shared.LooksRules)
local function fixture(wins,ffa,earned)
    return {paperMilli=0,earnedPaperMilli=0,chests={stock=setmetatable({},{__index=function() return 0 end})},
        extensions={awards={counts={careerWins=wins,ffaWins=ffa},earned=earned or {},wear=""}},looks={owned={}}}
end
local function credit(p,ffa,eligible)
    A.credit(p,{deltas={matches=1,wins=1},careerFFA=ffa,careerMatch=eligible},{type="StatisticsApplied"})
end
local p=fixture(149,24)
credit(p,true,false)
assert(not p.looks.owned.trail_crown)
credit(p,false,true)
assert(not p.looks.owned.trail_crown)
credit(p,true,true)
assert(p.looks.owned.trail_crown and not p.looks.owned.skin_crown)
assert(not A.view(p).reserved.trail_crown)
p=fixture(148,25)
credit(p,false,true)
assert(not p.looks.owned.trail_crown)
credit(p,false,true)
assert(p.looks.owned.trail_crown)
for _,id in {"crown_rush","crown_legend"} do
    p=fixture(0,0,{[id]=true})
    A.restoreLooks(p)
    A.restoreLooks(p)
    assert(p.looks.owned.trail_crown and (p.looks.owned.skin_crown==true)==(id=="crown_legend"))
end
assert(Looks.item("skin_crown").matchingTrail=="trail_crown")
assert(not Looks.item("trail_crown").sold)
return "Crown Chaser thresholds, restoration and pairing passed"
