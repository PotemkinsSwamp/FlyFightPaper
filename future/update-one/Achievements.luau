-- One catalogue for the server's earned IDs and the player's award board.
-- Counters only advance in successful profile operations. Wearing a title is optional.
local A={}
A.groups={"Flying","Matches","Collecting","Milestones"}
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
}
local index={}
for _,row in A.rows do
    assert(not index[row.id] and row.goal>0)
    index[row.id]=row
end
function A.title(id)
    return index[id] and index[id].title or ""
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
    for _,row in A.rows do
        if a.earned[row.id] then count+=1 end
    end
    return {counts=table.clone(a.counts),earned=table.clone(a.earned),wear=a.wear,total=count}
end
function A.worn(p)
    local a=record(p)
    return a and a.earned[a.wear] and a.wear or ""
end
function A.equip(p,id)
    local a=ensure(p)
    if id~="" and (not index[id] or not a.earned[id]) then return nil,"title_locked" end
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
    end
    for _,row in A.rows do
        if not a.earned[row.id] and (a.counts[row.key] or 0)>=row.goal then
            a.earned[row.id]=true
        end
    end
end
return A
