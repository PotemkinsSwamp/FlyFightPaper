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

-- Only the server writes these lifetime records. The balance is derived
-- from rank minus permanent selections, so a repeated join cannot award more.
local Ladder=require(root.Trial.Ladder)
local Upgrades=require(root.Shared.PartUpgrades)
local starters=economy.starterOwnership(catalog)
local categories={}
for id,entry in catalog.byId do
    if entry.slot then categories[id]="part"
    elseif not entry.boost_seconds and not starters[id] and entry.paper_price>0 then categories[id]="gear" end
end
local function history(p)
    p.tokens=p.tokens or {seen={},kept={},builds={}}
    return p.tokens
end
local function remember(p)
    local log=history(p)
    for id in categories do
        if p.ownership[id]==true or p.paid[id] then log.seen[id]=true end
    end
end
local function balance(p,kind)
    local available=Ladder.tokenCount(p.prestige,kind)
    if p.tokens then
        for _,used in p.tokens.kept do
            if used==kind then available-=1 end
        end
    end
    return math.max(0,available)
end

-- Preserve the exact original recipe. A replacement saved by the pilot
-- takes precedence over a temporary starter build, even after another reset.
local function same(a,b)
    for _,key in {"body","wings","nose","tail","utility"} do
        if a[key]~=b[key] then return false end
    end
    if #a.weapon_mounts~=#b.weapon_mounts then return false end
    for i,id in a.weapon_mounts do if b.weapon_mounts[i]~=id then return false end end
    return true
end
local function restore(p)
    if not p.tokens then return end
    local level=Progress.level(p)
    for id,kind in p.tokens.kept do
        if kind=="gear" and categories[id]==kind then p.ownership[id]=true end
    end
    for key,old in p.tokens.builds do
        local slot=p.presets[tonumber(key)]
        if not slot or not same(slot.loadout,old.temporary) then
            p.tokens.builds[key]=nil
        elseif catalog:validateLoadout(old.original,p.ownership,level) then
            slot.loadout=copy(old.original)
            p.tokens.builds[key]=nil
        end
    end
end
function Progress.refresh(p)
    remember(p)
    unlockPaid(p)
    restore(p)
end
local function eligible(p,id)
    if categories[id]=="part" then
        return Upgrades.count(p.upgrades,id)==Upgrades.PER_PART
    end
    if not categories[id] or p.paid[id]=="legacy" then return false end
    return (p.tokens and p.tokens.seen[id]==true) or p.paid[id]=="new"
        or p.ownership[id]==true
end
function Progress.spend(p,kind,id)
    if type(id)~="string" or (kind~="part" and kind~="gear") or categories[id]~=kind
        or not eligible(p,id) or (p.tokens and p.tokens.kept[id]) or balance(p,kind)<=0 then
        return false
    end
    local log=history(p)
    log.seen[id]=true
    log.direct=log.direct or {}
    if kind=="part" or p.ownership[id]==true then log.direct[id]=true end
    -- Spend the oldest grant first. A full reset is the only way to remove one.
    log.order=log.order or {}
    local n=1
    for _,used in log.kept do if used==kind then n+=1 end end
    log.order[id]=n
    log.kept[id]=kind
    restore(p)
    return true
end
-- Quoting a reset and committing it use the same rules. A purchase on this
-- climb remains usable. A token never buys the item a second time.
local function retained(p,id,level)
    return (p.tokens.direct and p.tokens.direct[id]==true) or p.paid[id]=="legacy"
        or (p.paid[id]=="new" and level>=catalog:get(id).min_level)
end
local function afterReset(p)
    local level=Progress.level(p)
    local owned=table.clone(p.ownership)
    for id,kind in p.tokens.kept do
        if kind=="part" then continue end
        if not retained(p,id,level) then owned[id]=nil end
    end
    local parked={}
    for i,slot in p.presets do
        if not catalog:validateLoadout(slot.loadout,owned,level) then table.insert(parked,i) end
    end
    return owned,parked
end
function Progress.respec(p)
    local log=p.tokens
    if not log or not next(log.kept) then return false,"no_tokens_spent" end
    if p.refolds and next(p.refolds) then return false,"refold_pending" end
    local cost=Ladder.respecPaper*1000
    if p.paperMilli<cost then return false,"insufficient_paper" end
    local owned,parked=afterReset(p)
    for _,i in parked do
        local slot=p.presets[i]
        local temporary=catalog:starterLoadout()
        log.builds[tostring(i)]={original=copy(slot.loadout),temporary=copy(temporary)}
        slot.loadout=temporary
    end
    p.paperMilli-=cost
    p.ownership=owned
    for id,kind in log.kept do
        if kind=="part" and not (log.direct and log.direct[id]) then p.upgrades[id]=nil end
    end
    log.kept={}
    log.order={}
    log.direct={}
    return true
end
-- Small enough for ordinary hangar refreshes. Keep full purchase history
-- and the reset quote on the server until the journal actually opens.
function Progress.tokenBalance(p)
    return {part=balance(p,"part"),gear=balance(p,"gear")}
end
function Progress.wallet(p)
    local wallet=Progress.tokenBalance(p)
    wallet.items,wallet.saved,wallet.parked,wallet.used={},0,{},0
    wallet.pending=p.refolds~=nil and next(p.refolds)~=nil
    local after
    if p.tokens and next(p.tokens.kept) then
        after,wallet.parked=afterReset(p)
    end
    for id,kind in categories do
        local entry=catalog:get(id)
        local kept=p.tokens and p.tokens.kept[id]~=nil or false
        if kept then wallet.used+=1 end
        if eligible(p,id) or kept then
            table.insert(wallet.items,{id=id,kind=kind,name=entry.name,level=entry.min_level,
                class=if kind=="gear" then entry.class else nil,
                order=kept and p.tokens.order and p.tokens.order[id] or 0,
                kept=kept,paid=p.paid[id]~=nil,stays=kept and (if kind=="part" then p.tokens.direct~=nil and p.tokens.direct[id]==true else after[id]==true),
                slot=entry.slot or (entry.boost_seconds and "boost" or "weapons")})
        end
    end
    table.sort(wallet.items,function(a,b)
        if a.kept~=b.kept then return a.kept end
        if a.level~=b.level then return a.level>b.level end
        return a.id<b.id
    end)
    if p.tokens then for _ in p.tokens.builds do wallet.saved+=1 end end
    return wallet
end

function Progress.new()
    return {
        xpMilli=config.initial_total_xp*1000, paperMilli=config.initial_paper*1000,
        earnedPaperMilli=0,purchasedPaperMilli=0,prestige=0,
        ownership=copy(economy.starterOwnership(catalog)),paid={},refolds={},upgrades={},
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
    restore(p)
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
    local candidate=copy(before)
    remember(candidate)
    candidate.tokens.direct={} -- A new climb ends ordinary access to Paper purchases.
    if early then
        if Progress.level(before)>=Progress.cap then return nil,"already_free" end
        candidate.xpMilli=Progress.threshold(Progress.cap)
    end
    -- The existing rule validates cap, rank limit and unfinished refolds. Keep
    -- the original presets until the grandfathered items have been restored.
    local result,err=economy.prestige(candidate,catalog,"vault:"..tostring(before.prestige+1))
    if not result then return nil,err end
    local p=copy(result.profile)
    p.upgrades=Upgrades.retained({upgrades=candidate.upgrades,protected=candidate.tokens.kept},true)
    unlockPaid(p)
    restore(p)
    for i,preset in before.presets do
        if catalog:validateLoadout(preset.loadout,p.ownership,Progress.level(p)) then
            -- A previously locked recipe may already have been restored.
            if not before.tokens or not before.tokens.builds[tostring(i)] then p.presets[i]=copy(preset) end
        elseif not p.tokens.builds[tostring(i)] then
            p.tokens.builds[tostring(i)]={original=copy(preset.loadout),temporary=copy(p.presets[i].loadout)}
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
        table.insert(gear,{id=id,name=entry.name,level=entry.min_level,era=if p.tokens and p.tokens.kept[id] then "kept" else p.paid[id] or "paper",usable=p.ownership[id]==true})
    end
    table.sort(gear,function(a,b) return a.id<b.id end)
    return {tokens=Progress.wallet(p),statistics=p.statistics,level=level,xp=p.xpMilli/1000,into=into/1000,need=need/1000,
        paper=p.paperMilli//1000,prestige=p.prestige,gear=gear,slots=p.rewards.slots,summary=p.last,
        lastLevels=p.lastLevels or 0,sequence=p.settled,levelPaper=p.rewards.paper,
        chests=p.rewards.chests,lastGift=p.lastGift or 0,earned=p.earned,early=p.early}
end

return Progress
