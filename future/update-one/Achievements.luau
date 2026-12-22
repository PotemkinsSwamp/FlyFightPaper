-- One catalogue for the server's earned IDs and the player's award board.
-- Counters only advance in successful profile operations. Wearing a title is optional.
local A={}
A.groups={"Flying","Matches","Collecting","Milestones","Flight honors","Class honors","Trails","Skins"}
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
    {id="ink_rush",title="Paper Slicer",prize="trail_ink",item="Paper Scraps",place="Trail",look=true,
        task="Planes folded",key="careerFolds",goal=2500,feat="Matches with 10+ folds",stat="tenFolds",times=25},
    {id="crown_rush",title="Crown Chaser",prize="trail_crown",item="Captured Pieces",place="Trail",look=true,
        task="Matches won",key="careerWins",goal=150,feat="Free-for-all wins",stat="ffaWins",times=25},
    {id="nova_rush",title="Starbreaker",prize="trail_nova",item="Gravity Well",place="Trail",look=true,
        task="Matches finished",key="careerMatches",goal=500,feat="5-fold streak matches",stat="streakFive",times=50},
    {id="ink_legend",title="Master Shredder",prize="skin_ink",item="Paper Shredder",place="Skin",look=true,fold="Cut to Pieces",
        task="Planes folded",key="careerFolds",goal=5000,feat="Matches with 15+ folds",stat="fifteenFolds",times=75},
    {id="crown_legend",title="Grandmaster",prize="skin_crown",item="Checkmate",place="Skin",look=true,fold="Royal Stamp",
        task="Matches won",key="careerWins",goal=300,feat="Free-for-all wins",stat="ffaWins",times=75},
    {id="nova_legend",title="Gravity Breaker",prize="skin_nova",item="Event Horizon",place="Skin",look=true,fold="Singularity",
        task="Matches finished",key="careerMatches",goal=1000,feat="8-fold streak matches",stat="streakEight",times=150},
    -- Show each title by name. Keep the exact rule behind its clue.
    {id="snack",albumPrizes={"card_snack"},bonus={chest="paper"},title="Gerbil Snack",task="Caught by the gerbil",hint="Mind the little paws",key="gerbilCaught",goal=1,group=1},
    {id="frostfire",albumPrizes={"stamp_flame"},bonus={chest="sticker"},title="Frostfire",task="5 full blizzards in flight",hint="Stay up in the snow",key="snowSurvived",goal=5,group=1},
    {id="survivor",albumPrizes={"stamp_crispy"},bonus={chest="sticker"},title="Eruption Survivor",task="5 full eruptions in flight",hint="Stay aloft in the ash",key="lavaSurvived",goal=5,group=2},
    {id="thin_ice",albumPrizes={"card_cold","stamp_pick"},bonus={chest="sticker"},title="Thin Ice",task="Drop ice for 5 folds",hint="Time the drop",key="iceFolds",goal=5,group=2},
    {id="snow_break",albumPrizes={"stamp_brain"},bonus={chest="paper"},title="Slush Maker",task="Shatter 5 snowballs",hint="Catch a frozen pitch",key="snowBroken",goal=5,group=3},
    {id="meteor_break",albumPrizes={"stamp_rock"},bonus={chest="paper"},title="Meteor Breaker",task="Shatter 10 meteors",hint="Split a falling star",key="rocksBroken",goal=10,group=4},
    -- Pair real milestones. Award both the title and its bonus on the same profile transaction.
    {id="air_mail",title="Air Mail",group=15,task="Launches",key="launches",goal=25,
        feat="Desk landings",stat="landings",times=10,bonus={paper=100}},
    {id="field_trip",title="Field Trip",group=15,task="Pond flyby matches",key="pond",goal=3,
        feat="Different vent finds",stat="secrets",times=5,bonus={chest="sticker"}},
    {id="orbit",title="In Orbit",group=15,task="Different lab planets",key="labPlanets",goal=5,
        feat="Speed pickups",stat="speed",times=50,bonus={paper=150}},
    {id="wingmate",title="Wingmate",group=16,task="Assists",key="careerAssists",goal=30,
        feat="Matches finished",stat="careerMatches",times=10,bonus={paper=200}},
    {id="clutch",title="Clutch Pilot",group=16,task="Matches with a final-minute fold",key="late",goal=5,
        feat="Matches with a 2-fold streak",stat="doubles",times=3,bonus={chest="sticker"}},
    {id="storm_chaser",albumPrizes={"card_storm"},title="Storm Chaser",group=16,task="Earn Frostfire",key="snowSurvived",goal=5,
        feat="Earn Eruption Survivor",stat="lavaSurvived",times=5,bonus={chest="blue_ribbon"},linked=true},
}
function A.bonusText(row)
    local b=row.bonus
    if not b then return "" end
    if b.paper then return b.paper.." Paper" end
    if b.chest=="paper" then return "Paper chest" end
    return b.chest=="blue_ribbon" and "Blue Ribbon chest" or "Sticker chest"
end
-- Album goals are permanent unlocks, separate from wearable starter titles.
A.album={}
local function goal(group,id,title,task,key,n)
    table.insert(A.album,{group=group,id="album_"..id,title=title,task=task,key=key,goal=n})
end
goal("Takeoff","card_plane","Cleared for Takeoff","Complete 3 matches","albumMatches",3)
goal("Takeoff","stamp_rocket","Ignition","Collect 15 speed pickups","speed",15)
goal("Takeoff","card_rocket","Full Throttle","Collect 50 speed pickups","speed",50)
goal("Explorer","card_duck","Flyby","Fly low over the duck pond in 3 matches","pond",3)
goal("Explorer","stamp_ufo","Close Encounter","Find 2 hidden spots in the vents","secrets",2)
goal("Explorer","card_ufo","Classified","Find all 5 hidden spots in the vents","secrets",5)
goal("Space","stamp_planet","Space Cadet","Fly past 3 different planets","planets",3)
goal("Space","card_planet","Astronomer","Fly past all 5 lab planets","labPlanets",5)
goal("Space","card_boat","Treasure Hunter","Complete a Treasure Map","treasures",1)
goal("Teamwork","card_bee","Busy Bee","Earn 25 assists","careerAssists",25)
goal("Teamwork","stamp_bloom","Fresh Start","Complete 5 daily missions","dailies",5)
goal("Teamwork","card_bloom","Spring Cleaning","Hit 20 hidden classroom targets","targets",20)
goal("Streaks","stamp_lava","First Spark","Fold 2 in one life in 3 matches","doubles",3)
goal("Streaks","card_lava","Heating Up","Fold 2 in one life in 10 matches","doubles",10)
goal("Streaks","card_race","Photo Finish","Fold in the last minute of 5 matches","late",5)
goal("Arcade","stamp_arcade","Player One","Score 500 points in a match","highScores",1)
goal("Arcade","card_arcade","Arcade Champion","Score 500 points in 5 matches","highScores",5)
-- A category starts where its first goal appears. Extra cards stay with their
-- category and spill into another full-size row without renumbering rewards.
function A.albumRows(catalogue)
    local order,byGroup={},{}
    for _,item in catalogue do
        if not byGroup[item.group] then
            table.insert(order,item.group)
            byGroup[item.group]={}
        end
        table.insert(byGroup[item.group],item)
    end
    local rows={}
    for _,group in order do
        local items=byGroup[group]
        for i=1,#items,3 do
            local section={group=group,items={}}
            for j=i,math.min(#items,i+2) do table.insert(section.items,items[j]) end
            section.label=group
            if #items>3 then
                section.label..="   "..math.ceil(i/3).." of "..math.ceil(#items/3)
            end
            table.insert(rows,section)
        end
    end
    return rows
end
A.vents={"Flashlight","Spiders","Race car","Rubber duck","Wrench"}
local hidden={}
function A.flightEvent(event)
    if type(event)~="string" then return false end
    return hidden[event]~=nil or event=="launches" or event=="landings" or event=="speed" or event=="pond"
        or event:match("^vent[1-5]$") or event:match("^lab[1-5]$") or event:match("^town[1-3]$")
end
local index={}
local prizes={}
for i,row in A.rows do
    assert(not index[row.id] and row.goal>0)
    if row.hint then
        assert(row.group>=1 and row.group<=4 and not hidden[row.key])
        assert(row.albumPrizes and (row.bonus.chest=="paper" or row.bonus.chest=="sticker"))
        hidden[row.key]=row
    elseif row.bonus then
        local b=row.bonus
        assert(row.stat and row.times>0 and ((b.paper and b.paper>0 and not b.chest)
            or (not b.paper and (b.chest=="sticker" or b.chest=="blue_ribbon"))))
    elseif i>A.starters then
        assert(row.prize and not prizes[row.prize] and row.item and row.place)
        prizes[row.prize]=row.id
    end
    row.group=row.group or math.ceil(i/3)
    index[row.id]=row
end
function A.newlyEarned(before,after)
    local result={}
    if before and after then
        for _,list in {A.rows,A.album} do
            for _,row in list do
                if after[row.id] and not before[row.id] then table.insert(result,row.id) end
            end
        end
    end
    return result
end
function A.complete(row,counts)
    return (counts[row.key] or 0)>=row.goal and (not row.stat or (counts[row.stat] or 0)>=row.times)
end
local Titles=require(script.Parent.PassTitles)
function A.title(id)
    local title=Titles.get(id)
    if title then return title.name end
    if id=="pass_ace" then return "Toybox Boss" end -- Honor earlier trial owners only.
    return index[id] and index[id].title or ""
end
local function owns(p,a,id)
    if Titles.get(id) or id=="pass_ace" then return Titles.owns(p,id) end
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
-- A career reward is a permanent unlock. Earlier reservations already carry
-- the achievement ID, including pilots who changed their title or prestiged.
function A.restoreLooks(p)
    local a=record(p)
    if not a or not p.looks then return end
    if a.earned.nova_legend then
        p.looks.owned.skin_nova=true
        a.earned.nova_rush=true
    end
    if a.earned.nova_rush then p.looks.owned.trail_nova=true end
    if a.earned.crown_legend then
        p.looks.owned.skin_crown=true
        a.earned.crown_rush=true
    end
    if a.earned.crown_rush then p.looks.owned.trail_crown=true end
    if a.earned.ink_legend then
        p.looks.owned.skin_ink=true
        a.earned.ink_rush=true
    end
    if a.earned.ink_rush then p.looks.owned.trail_ink=true end
end
function A.view(p)
    local a=record(p) or {counts={},earned={},wear=""}
    local count=0
    local reserved={}
    for _,row in A.rows do
        if a.earned[row.id] then
            count+=1
            if row.prize and not row.look then reserved[row.prize]=row.id end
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
    if result.type=="FlightRecorded" and A.flightEvent(op.event) then key=op.event end
    if result.type=="TrialProgress" and op.mode=="hold" then key="resets" end
    if not key and result.type~="StatisticsApplied" then return end
    local a=ensure(p)
    local function add(k,n)
        if n and n>0 then a.counts[k]=(a.counts[k] or 0)+n end
    end
    if key then
        if key:match("^vent") or key:match("^lab") or key:match("^town") then
            if a.counts[key] then return end
            if key:match("^lab") then add("labPlanets",1) end
            add(key:match("^vent") and "secrets" or "planets",1)
        end
        if key=="map" and op.box==require(script.Parent.Parent.Shared.PlaytimeRules).BOX_COUNT then add("treasures",1) end
        add(key,1)
    else
        add("matches",op.deltas.matches)
        add("wins",op.deltas.wins)
        add("folds",op.deltas.eliminations)
        for _,m in result.finishedMissions or {} do
            if not op.devMission and (m.tier=="easy" or m.tier=="medium" or m.tier=="hard") then add("dailies",1) end
        end
        if op.albumRound and op.deltas.matches==1 then
            add("albumMatches",1)
            add("targets",op.albumTargets)
        end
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
            if streak>=2 then add("doubles",1) end
            if op.albumLate then add("late",1) end
            if (op.albumPoints or 0)>=500 then add("highScores",1) end
            if folds>=10 then add("tenFolds",1) end
            if folds>=15 then add("fifteenFolds",1) end
            if streak>=5 then add("streakFive",1) end
            if streak>=8 then add("streakEight",1) end
        end
    end
    for _,row in A.album do
        if A.complete(row,a.counts) then a.earned[row.id]=true end
    end
    for _,row in A.rows do
        if not a.earned[row.id] and A.complete(row,a.counts) then
            local bonus=row.bonus
            if bonus and bonus.paper then
                local milli=bonus.paper*1000
                p.paperMilli+=milli
                p.earnedPaperMilli+=milli
            elseif bonus then
                p.chests.stock[bonus.chest]+=1
            end
            a.earned[row.id]=true
        end
    end
    A.restoreLooks(p)
end
return A
