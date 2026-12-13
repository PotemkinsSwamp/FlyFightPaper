-- One catalogue for the server's earned IDs and the player's award board.
-- Counters only advance in successful profile operations. Wearing a title is optional.
local A={}
A.groups={"Flying","Matches","Collecting","Milestones","Desk","Hangar","Trails","Skins"}
A.starters=12
A.rows={
    {id="wings",title="First Flight",task="Launch from a desk",key="launches",goal=1},
    {id="landing",title="Smooth Landing",task="Land at a desk",key="landings",goal=1},
    {id="regular",title="Frequent Flyer",task="Launch 5 times",key="launches",goal=5},
    {id="bell",title="Class Regular",task="Finish a match",key="matches",goal=1},
    {id="podium",title="Top of Class",task="Win a match",key="wins",goal=1},
    {id="folds",title="Paper Ace",task="Fold 5 planes",key="folds",goal=5},
    {id="box",title="Box Opener",task="Open a chest",key="chests",goal=1},
    {id="chart",title="Treasure Hunter",task="Collect a map reward",key="map",goal=1},
    {id="collector",title="Collector",task="Open 5 chests",key="chests",goal=5},
    {id="gift",title="Early Bird",task="Claim a daily gift",key="gifts",goal=1},
    {id="homework",title="Honor Roll",task="Claim 3 missions",key="missions",goal=3},
    {id="graduate",title="Graduate",task="Prestige once",key="resets",goal=1},
    -- Career rewards reserve stable catalogue keys. No temporary item is
    -- added to the real looks catalogue while their art is undecided.
    {id="runway",title="Runway Royalty",prize="desk_runway",item="Runway beacon",place="Desk",
        task="Desk landings",key="landings",goal=100},
    {id="scissors",title="The Shredder",prize="desk_fold",item="Golden plane",place="Desk",
        task="Planes folded",key="careerFolds",goal=1000},
    {id="pennant",title="Headliner",prize="desk_pennant",item="Victory pennant",place="Desk",
        task="Matches won",key="careerWins",goal=100},
    {id="globe",title="World Traveler",prize="roof_globe",item="Spinning globe",place="Roof",
        task="Matches finished",key="careerMatches",goal=250},
    {id="scholar",title="The Mastermind",prize="wall_honors",item="Gold honor roll",place="Inside",
        task="Missions claimed",key="missions",goal=100},
    {id="squad",title="Guardian Angel",prize="wall_squad",item="Squad mural",place="Inside",
        task="Assists",key="careerAssists",goal=500},
    {id="ink_rush",title="Inkstorm",prize="trail_ink",item="Ink Eclipse",place="Trail",
        task="Planes folded",key="careerFolds",goal=2500,feat="Matches with 10+ folds",stat="tenFolds",times=25},
    {id="crown_rush",title="Crown Chaser",prize="trail_crown",item="Royal Riot",place="Trail",
        task="Matches won",key="careerWins",goal=150,feat="Free-for-all wins",stat="ffaWins",times=25},
    {id="nova_rush",title="Starbreaker",prize="trail_nova",item="Supernova",place="Trail",
        task="Matches finished",key="careerMatches",goal=500,feat="Matches with a 5-fold streak",stat="streakFive",times=50},
    {id="ink_legend",title="Eclipse Reaper",prize="skin_ink",item="Ink Eclipse",place="Skin",
        task="Planes folded",key="careerFolds",goal=5000,feat="Matches with 15+ folds",stat="fifteenFolds",times=75},
    {id="crown_legend",title="Sky Sovereign",prize="skin_crown",item="Royal Riot",place="Skin",
        task="Matches won",key="careerWins",goal=300,feat="Free-for-all wins",stat="ffaWins",times=75},
    {id="nova_legend",title="Gravity Breaker",prize="skin_nova",item="Supernova",place="Skin",
        task="Matches finished",key="careerMatches",goal=1000,feat="Matches with an 8-fold streak",stat="streakEight",times=150},
}
local index={}
local prizes={}
for i,row in A.rows do
    assert(not index[row.id] and row.goal>0)
    if i>A.starters then
        assert(row.prize and not prizes[row.prize] and row.item and row.place)
        prizes[row.prize]=row.id
    end
    index[row.id]=row
end
assert(#A.rows==#A.groups*3)
function A.complete(row,counts)
    return (counts[row.key] or 0)>=row.goal and (not row.stat or (counts[row.stat] or 0)>=row.times)
end
function A.title(id)
    if id=="pass_ace" then return require(script.Parent.PassCatalogue).rows[1][1].name end
    return index[id] and index[id].title or ""
end
local function owns(p,a,id)
    if id=="pass_ace" then
        local pass=p.extensions and p.extensions.flightPass
        return pass and pass.items.pass_ace
    end
    return index[id] and a.earned[id]
end
local function record(p)
    return p.extensions and p.extensions.awards
end
local function ensure(p)
    p.extensions=p.extensions or {}
    local a=record(p)
    if not a then
        a={counts={},earned={},wear=""}
        p.extensions.awards=a
    end
    return a
end
function A.view(p)
    local a=record(p) or {counts={},earned={},wear=""}
    local count=0
    local reserved={}
    for _,row in A.rows do
        if a.earned[row.id] then
            count+=1
            if row.prize then reserved[row.prize]=row.id end
        end
    end
    return {counts=table.clone(a.counts),earned=table.clone(a.earned),wear=a.wear,total=count,reserved=reserved}
end
function A.worn(p)
    local a=record(p)
    return a and owns(p,a,a.wear) and a.wear or ""
end
function A.equip(p,id)
    local a=ensure(p)
    if id~="" and not owns(p,a,id) then return nil,"title_locked" end
    a.wear=id
    return {type="TitleEquipped"}
end
local events={ChestOpened="chests",PlaytimeBoxTaken="map",MissionClaimed="missions",DailyGiftClaimed="gifts"}
function A.credit(p,op,result)
    local key=events[result.type]
    if result.type=="FlightRecorded" then key=op.event end
    if result.type=="TrialProgress" and op.mode=="hold" then key="resets" end
    if not key and result.type~="StatisticsApplied" then return end
    local a=ensure(p)
    local function add(k,n)
        if n and n>0 then a.counts[k]=(a.counts[k] or 0)+n end
    end
    if key then
        add(key,1)
    else
        add("matches",op.deltas.matches)
        add("wins",op.deltas.wins)
        add("folds",op.deltas.eliminations)
        -- A round pays at most one mark per feat. Normal bots are opponents.
        -- No marks for solo rooms, withdrawals or a forced Studio finish.
        if op.careerMatch and op.deltas.matches==1 then
            local folds=op.deltas.eliminations or 0
            local wins=op.deltas.wins or 0
            local streak=op.careerStreak or 0
            add("careerMatches",1)
            add("careerFolds",folds)
            add("careerWins",wins)
            add("careerAssists",op.careerAssists)
            if op.careerFFA then add("ffaWins",wins) end
            if folds>=10 then add("tenFolds",1) end
            if folds>=15 then add("fifteenFolds",1) end
            if streak>=5 then add("streakFive",1) end
            if streak>=8 then add("streakEight",1) end
        end
    end
    for _,row in A.rows do
        if not a.earned[row.id] and A.complete(row,a.counts) then
            a.earned[row.id]=true
        end
    end
end
return A
