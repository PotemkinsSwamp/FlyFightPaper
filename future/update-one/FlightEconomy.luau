-- Server adapter for one in-memory FlightTest account. No ProfileStore calls here.
local root=game.ReplicatedStorage.FlyFightPaper
local P=require(root.Trial.Progress)
local Ladder=require(root.Trial.Ladder)
local Achievements=require(root.Trial.Achievements)
local Pass=require(root.Trial.FlightPass)
local gifts=require(root.Trial.LevelGifts)
local cfg=require(root.Generated.Economy)
local E={}
local function ledger(p)
    return p.extensions and p.extensions.flightTest
end
local function ensure(p)
    if not ledger(p) then
        p.extensions=p.extensions or {}
        local fresh=P.new()
        fresh.rewards.through=P.level(p)
        p.extensions.flightTest={paid={},rewards=fresh.rewards,revision=0,early=0,earned=0,
            sample=0,extra={},lastGift=0,lastLevels=0}
    end
    return ledger(p)
end
local function extract(p,t)
    local v=P.new()
    for _,key in {"paperMilli","earnedPaperMilli","purchasedPaperMilli","xpMilli","prestige","ownership","presets","refolds","upgrades"} do
        v[key]=p[key]
    end
    for _,key in {"tokens","paid","rewards","earned","early","lastGift","lastLevels","last"} do v[key]=t[key] end
    for key in v.statistics do v.statistics[key]=p.statistics[key] or t.extra[key] or 0 end
    return v
end
function E.tokenBalance(p)
    local t=ledger(p)
    return P.tokenBalance({prestige=p.prestige or 0,tokens=t and t.tokens})
end
function E.describe(p)
    local t=ledger(p) or ensure({xpMilli=p.xpMilli})
    local state=P.describe(extract(p,t))
    state.statistics.flightMillis=t.extra.flightMillis or 0
    state.statistics.bestStreak=t.extra.bestStreak or 0
    state.season=Pass.log(p)
    state.rev=t.revision
    state.awards=Achievements.view(p)
    local book=require(script.Parent.PilotCollection)
    state.paidTokens=p.tokensBought or 0
    state.album=book.current(p)
    state.albumOwned=book.owned(p)
    state.titleOwned=book.ownedTitles(p)
    state.wornTitle=Achievements.worn(p)
    state.flight=true
    return state
end
-- Called inside the existing operation transaction before profile validation.
-- The level cursor and chest stock commit with the XP, even on multi-level gains.
function E.advance(p,op)
    -- A pre-beta record has no level-reward cursor until the pilot joins the trial.
    local t=ledger(p)
    if not t then return end
    if op and op.kind=="preset" and t.tokens then t.tokens.builds[tostring(op.slot)]=nil end
    if P.level(p)<=t.rewards.through then
        if t.tokens and next(t.tokens.builds) and op and (op.kind=="equipmentPurchase" or op.kind=="partUnlock" or op.kind=="receipt" or op.kind=="starterPack") then
            P.refresh(extract(p,t))
        end
        return
    end
    local view=extract(p,t)
    local prev=table.clone(t.rewards.chests)
    P.advance(view,t.rewards.through,gifts)
    for label,key in {Sticker="sticker",["Blue Ribbon"]="blue_ribbon"} do
        p.chests.stock[key]+=(t.rewards.chests[label] or 0)-(prev[label] or 0)
    end
    t.lastGift,t.lastLevels=view.lastGift,view.lastLevels
    p.paperMilli,p.earnedPaperMilli=view.paperMilli,view.earnedPaperMilli
end
function E.seed(p)
    local initial=not ledger(p)
    local t=ensure(p)
    -- Preserve an old vault-only sixth build for migration without changing
    -- any of the five beta builds or the separate Range presets.
    if p.presets[6] then
        t.archivedSixth=table.remove(p.presets,6)
    end
    local view=extract(p,t)
    P.refresh(view)
    t.tokens=view.tokens
    if initial then
        -- The test starts at level 9. Pay the eight completed rows once.
        t.rewards.through=1
        E.advance(p)
    else
        t.rewards.through=P.level(p)
    end
end
-- Only called on a detached copy in the local Studio account switch.
function E.previewAll(p)
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    p.xpMilli=P.threshold(P.cap)
    p.unlocksSeen=P.cap
    p.prestige=P.max
    E.seed(p)
    local t=ledger(p)
    t.revision+=1
    local a=p.extensions.awards or {earned={},counts={},wear=""}
    p.extensions.awards=a
    for _,list in {Achievements.rows,Achievements.album} do
        for _,goal in list do a.earned[goal.id]=true end
    end
    Pass.previewAll(p)
    Achievements.restoreLooks(p)
    local emotes=require(root.Shared.EmoteRules)
    for _,item in emotes.list() do
        if emotes.price(item.id) then p.emotes.owned[item.id]=true end
    end
end
function E.markPaid(p,id)
    local t=ensure(p)
    t.paid[id]=t.paid[id] or "new"
end
function E.bonus(op,rank)
    if rank==0 then return 0,0 end
    local paper,xp
    if op.kind=="contribution" then
        paper=math.round(op.points*cfg.paper_per_point*1000)
        xp=math.round(op.points*cfg.xp_per_point*1000)
    else
        paper=(op.basePaper or op.finalPaper)*1000
        xp=op.finalXP*1000
    end
    return Ladder.matchBonus(rank,paper,xp)
end
function E.match(p,op,result)
    if not ledger(p) and (op.tier or p.prestige)==0 then return end
    local paper,xp=E.bonus(op,op.tier or p.prestige)
    p.xpMilli+=xp
    p.earnedPaperMilli+=paper
    p.paperMilli+=paper
    result.xpMilli+=xp
    result.paperMilli+=paper
    local t=ensure(p)
    t.last={paperMilli=result.paperMilli,xpMilli=result.xpMilli,extraPaper=paper,extraXP=xp}
    t.lastGift,t.lastLevels=0,0
end
function E.stats(p,op)
    local m=type(op.missions)=="table" and op.missions or {}
    local function count(v)
        return type(v)=="number" and v>=0 and v<math.huge and math.floor(v) or 0
    end
    local function record(s)
        local function add(k,v) s[k]=(s[k] or 0)+count(v) end
        add("flightMillis",op.flightMillis)
        add("assists",op.careerAssists or m.assists)
        add("damage",op.logDamage or m.damage)
        add("targets",op.albumTargets or m.targets)
        add("zonePoints",m.zone_points)
        add("podiums",if op.logPodium==nil then m.top3 else (op.logPodium and 1 or 0))
        if op.trialPlace and op.trialPlace>0 then s.best=math.min(s.best or op.trialPlace,op.trialPlace) end
        s.mostFolds=math.max(s.mostFolds or 0,count(op.deltas.eliminations))
        s.bestStreak=math.max(s.bestStreak or 0,count(op.careerStreak or m.best_life))
    end
    -- ProfileService already applied the four lifetime counters in this transaction.
    record(ensure(p).extra)
    local season=Pass.logForMatch(p,op.statTime or op.passTime or os.time())
    if season then
        for _,k in {"matches","wins","eliminations","deaths"} do
            season[k]=(season[k] or 0)+count(op.deltas[k])
        end
        record(season)
    end
end
-- Server-generated controls in this disposable place use the real settlement path.
function E.apply(p,op)
    local t=ensure(p)
    local player=game.Players:GetPlayerByUserId(op.user)
    if not player or player:GetAttribute("InMatch") or not game:GetService("RunService"):IsStudio()
        or game.PlaceId~=0 or op.rev~=t.revision or player:GetAttribute("DevAll") then
        return nil,"trial_unavailable"
    end
    if op.mode=="part" or op.mode=="gear" then
        local view=extract(p,t)
        if op.rank~=p.prestige or not P.spend(view,op.mode,op.item) then return nil,"invalid_token" end
        t.tokens=view.tokens
    elseif op.mode=="respec" then
        if op.rank~=p.prestige then return nil,"review_again" end
        local view=extract(p,t)
        local ok,err=P.respec(view)
        if not ok then return nil,err end
        p.ownership,p.paperMilli,p.upgrades=view.ownership,view.paperMilli,view.upgrades
        t.tokens=view.tokens
    elseif op.mode=="hold" then
        if p.prestige~=op.rank or op.early~=(P.level(p)<P.cap) then return nil,"review_again" end
        local result,err=P.prestige(extract(p,t),false,op.early)
        if not result then return nil,err end
        p.prestige,p.presets,p.xpMilli,p.ownership=result.prestige,result.presets,result.xpMilli,result.ownership
        p.upgrades,p.unfolds=result.upgrades,0
        p.unlocksSeen=1
        t.rewards,t.early,t.earned=result.rewards,result.early,result.earned
        t.tokens=result.tokens
        t.last,t.lastGift,t.lastLevels=nil,0,0
        -- Shorten an outstanding wait on the milestone that changes its length.
        local old=Ladder.totals(op.rank).free
        local new=Ladder.totals(p.prestige).free
        local gift=p.dailyGift
        if old>new then gift.freeSaveDay=math.max(0,gift.freeSaveDay-(old-new)) end
    elseif op.mode=="cap" then
        if P.level(p)==P.cap then return nil,"already_at_cap" end
        p.xpMilli=P.threshold(P.cap)
        p.unlocksSeen=P.cap
        t.last=nil
    elseif op.mode=="round" then
        local sample=extract(p,t)
        sample.settled=t.sample
        local result=require(root.Trial.Samples).round(sample)
        local row=result.last
        t.sample+=1
        p.xpMilli+=row.xpMilli
        p.paperMilli+=row.paperMilli
        p.earnedPaperMilli+=row.paperMilli
        t.last,t.lastGift,t.lastLevels=row,0,0
        p.unlocksSeen=P.level(p)
    else
        return nil,"invalid_trial"
    end
    t.revision+=1
    return {type="TrialProgress",rank=p.prestige}
end
return E
