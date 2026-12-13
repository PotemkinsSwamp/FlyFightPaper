-- Trial adapter for settled match summaries. Currency is always in thousandths.
-- The owner of the production save must supply purchase provenance and a settlement cursor.
local root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local config = require(root.Generated.Economy)
local economy = require(root.Shared.EconomyRules)
local catalog = require(root.Shared.Catalog).new(require(root.Generated.Catalog), require(root.Generated.Gameplay))
local Progress = { cap = config.level_cap, max = config.prestige_max }

local function copy(t)
    local out = {}
    for k,v in t do out[k] = if type(v)=="table" then copy(v) else v end
    return out
end

function Progress.threshold(level)
    assert(level>=1 and level<=Progress.cap)
    local xp=0
    for _=2,level do
        local _,_,need=economy.levelForXP(xp)
        xp+=need
    end
    return xp
end

function Progress.level(p)
    return economy.levelForXP(p.xpMilli)
end

function Progress.gift(rank)
    local rows=config.daily_gift.prestige_ladder
    local chosen=rows[1]
    for _,row in rows do
        if row.rank<=rank then chosen=row end
    end
    return chosen
end

-- Ownership is the usable subset. The permanent receipt history lives separately.
local function unlockPaid(p)
    local level=Progress.level(p)
    for id,era in p.paid do
        assert(era=="legacy" or era=="new")
        local entry=assert(catalog:get(id))
        if era=="legacy" or level>=entry.min_level then p.ownership[id]=true end
    end
end

function Progress.new()
    return {
        xpMilli=config.initial_total_xp*1000, paperMilli=config.initial_paper*1000,
        earnedPaperMilli=0,purchasedPaperMilli=0,prestige=0,
        ownership=copy(economy.starterOwnership(catalog)),paid={},refolds={},
        presets={{name="First fold",loadout=catalog:starterLoadout()}},
        statistics={matches=0,wins=0,eliminations=0,assists=0,damage=0,zonePoints=0,
            targets=0,deaths=0,best=0,podiums=0,mostFolds=0},
        settled=0, rewards={through=1,slots=0,paper=0,chests={}},earned=0,early=0,
    }
end

-- A nil schedule marks preview levels without paying anything. A later approved
-- schedule is indexed by destination level. Never pay again while replaying a result.
function Progress.advance(p,oldLevel,plan)
    local level=Progress.level(p)
    local ledger=p.rewards
    assert(ledger.through==oldLevel and level>=oldLevel)
    p.lastGift=0
    for at=oldLevel+1,level do
        ledger.slots+=1
        if plan then
            local gift=assert(plan[at],"Missing level reward")
            local amount=gift.paper or 0
            assert(type(amount)=="number" and amount%1==0 and amount>=0 and amount<=1000000)
            if gift.chest then
                assert(type(gift.chest)=="string" and #gift.chest>0)
                ledger.chests[gift.chest]=(ledger.chests[gift.chest] or 0)+1
            end
            ledger.paper+=amount
            p.lastGift+=amount
            p.paperMilli+=1000*amount
            p.earnedPaperMilli+=1000*amount
        end
    end
    ledger.through=level
    unlockPaid(p)
    p.lastLevels=level-oldLevel
end

-- Accept one ordered, already validated settlement per participant. The preview
-- sends sample summaries from the server. Never use client-provided match totals.
function Progress.record(before,row,plan)
    if row.sequence~=before.settled+1 then return nil,"out_of_order" end
    for _,field in {"xpMilli","paperMilli","eliminations","assists","deaths","damage","zonePoints","targets","place"} do
        local n=row[field]
        if type(n)~="number" or n%1~=0 or n<0 or n>1e9 then return nil,"invalid_"..field end
    end
    if row.place<1 then return nil,"invalid_place" end
    local p=copy(before)
    p.settled=row.sequence
    p.xpMilli+=row.xpMilli
    p.paperMilli+=row.paperMilli
    p.earnedPaperMilli+=row.paperMilli
    local s=p.statistics
    for _,key in {"eliminations","assists","damage","targets","zonePoints","deaths"} do s[key]+=row[key] end
    s.matches+=1
    if row.place==1 then s.wins+=1 end
    if row.place<=3 then s.podiums+=1 end
    s.best=if s.best==0 then row.place else math.min(row.place,s.best)
    s.mostFolds=math.max(s.mostFolds,row.eliminations)
    p.last=copy(row)
    Progress.advance(p,Progress.level(before),plan)
    return p
end

function Progress.prestige(before,inMatch,early)
    if inMatch then return nil,"in_match" end
    -- Practice-only early reset. The private cap check never enters the session,
    -- never advances the level ledger and cannot return a playable capped state.
    local candidate=before
    if early then
        if Progress.level(before)>=Progress.cap then return nil,"already_free" end
        candidate=copy(before)
        candidate.xpMilli=Progress.threshold(Progress.cap)
    end
    -- The existing rule validates cap, rank limit and unfinished refolds. Keep
    -- the original presets until the grandfathered items have been restored.
    local result,err=economy.prestige(candidate,catalog,"vault:"..tostring(before.prestige+1))
    if not result then return nil,err end
    local p=copy(result.profile)
    unlockPaid(p)
    for i,preset in before.presets do
        if catalog:validateLoadout(preset.loadout,p.ownership,Progress.level(p)) then
            p.presets[i]=copy(preset)
        end
    end
    p.rewards.through=Progress.level(p)
    if early then p.early+=1 else p.earned+=1 end
    p.lastGift=0
    p.last=nil
    p.lastLevels=0
    return p
end

function Progress.describe(p)
    local level,into,need=Progress.level(p)
    local items={}
    local defaults=economy.starterOwnership(catalog)
    for id in p.ownership do if not defaults[id] then items[id]=true end end
    for id in p.paid do items[id]=true end
    local gear={}
    for id in items do
        local entry=catalog:get(id)
        table.insert(gear,{id=id,name=entry.name,level=entry.min_level,era=p.paid[id] or "paper",usable=p.ownership[id]==true})
    end
    table.sort(gear,function(a,b) return a.id<b.id end)
    return {statistics=p.statistics,level=level,xp=p.xpMilli/1000,into=into/1000,need=need/1000,
        paper=p.paperMilli//1000,prestige=p.prestige,gear=gear,slots=p.rewards.slots,summary=p.last,
        lastLevels=p.lastLevels or 0,sequence=p.settled,levelPaper=p.rewards.paper,
        chests=p.rewards.chests,lastGift=p.lastGift or 0,earned=p.earned,early=p.early}
end

return Progress
