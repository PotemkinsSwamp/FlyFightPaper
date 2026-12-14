-- Server adapter for one in-memory FlightTest account. No ProfileStore calls here.
local root=game.ReplicatedStorage.FlyFightPaper
local P=require(root.Trial.Progress)
local Ladder=require(root.Trial.Ladder)
local Achievements=require(root.Trial.Achievements)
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
    for _,key in {"paperMilli","earnedPaperMilli","purchasedPaperMilli","xpMilli","prestige","ownership","presets","refolds"} do
        v[key]=p[key]
    end
    for _,key in {"paid","rewards","earned","early","lastGift","lastLevels","last"} do v[key]=t[key] end
    for key in v.statistics do v.statistics[key]=p.statistics[key] or t.extra[key] or 0 end
    return v
end
function E.describe(p)
    local t=ledger(p) or ensure({xpMilli=p.xpMilli})
    local state=P.describe(extract(p,t))
    state.rev=t.revision
    state.awards=Achievements.view(p)
    local book=require(script.Parent.PilotCollection)
    state.album=book.current(p)
    state.albumOwned=book.owned(p)
    state.flight=true
    return state
end
-- Called inside the existing operation transaction before profile validation.
-- The level cursor and chest stock commit with the XP, even on multi-level gains.
function E.advance(p)
    local t=ensure(p)
    if P.level(p)<=t.rewards.through then return end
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
    if initial then
        -- The test starts at level 9. Pay the eight completed rows once.
        t.rewards.through=1
        E.advance(p)
    else
        t.rewards.through=P.level(p)
    end
end
function E.markPaid(p,id)
    local t=ensure(p)
    t.paid[id]=t.paid[id] or "new"
end
function E.bonus(op,rank)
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
    local m=op.missions
    if type(m)~="table" then return end
    local extra=ensure(p).extra
    for _,k in {"assists","damage","targets","top3","zone_points"} do
        local value=m[k]
        if type(value)=="number" then extra[k]=(extra[k] or 0)+math.max(0,math.floor(value)) end
    end
    extra.podiums=extra.top3 or 0
    extra.zonePoints=extra.zone_points or 0
    if op.trialPlace then extra.best=math.min(extra.best or op.trialPlace,op.trialPlace) end
    extra.mostFolds=math.max(extra.mostFolds or 0,op.deltas.eliminations or 0)
end
-- Server-generated controls in this disposable place use the real settlement path.
function E.apply(p,op)
    local t=ensure(p)
    local player=game.Players:GetPlayerByUserId(op.user)
    if not player or player:GetAttribute("InMatch") or not game:GetService("RunService"):IsStudio()
        or game.PlaceId~=0 or op.rev~=t.revision or player:GetAttribute("DevAll") then
        return nil,"trial_unavailable"
    end
    if op.mode=="hold" then
        if p.prestige~=op.rank or op.early~=(P.level(p)<P.cap) then return nil,"review_again" end
        local result,err=P.prestige(extract(p,t),false,op.early)
        if not result then return nil,err end
        p.prestige,p.presets,p.xpMilli,p.ownership=result.prestige,result.presets,result.xpMilli,result.ownership
        p.unlocksSeen=1
        t.rewards,t.early,t.earned=result.rewards,result.early,result.earned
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
