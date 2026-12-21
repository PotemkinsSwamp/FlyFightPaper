-- Toybox Takeover. The Studio export supplies the worksheet's rows and costs.
local Pass=require(script.Parent.PassCatalogue)
local Titles=require(script.Parent.PassTitles)
local Emotes=require(script.Parent.Parent.Shared.EmoteRules)
local daySeconds=86400
local origin=os.time()//daySeconds
local daily={easy=true,medium=true,hard=true}
local weekly={two_day=true,three_day=true,five_day=true}
Pass.threshold={[0]=0}
for i=1,50 do
    Pass.threshold[i]=Pass.threshold[i-1]+Pass.costs[math.ceil(i/10)]
end
local cap=Pass.threshold[50]
Pass.premiumPrice=499
local prices={40,55,70,85,100}
-- Pay only for the stages crossed. Keep progress within the current
-- stage, or discount it against the last purchase when there is no next stage.
function Pass.skip(s)
    if s.stage>=50 then return nil end
    local last=math.min(s.stage+10,50)
    local partial=s.xp-Pass.threshold[s.stage]
    local price=0
    for n=s.stage+1,last do price+=prices[math.ceil(n/10)] end
    if last==50 then
        price-=math.floor(partial*prices[5]/Pass.costs[5])
        partial=0
    end
    return {to=last,amount=last-s.stage,price=price,xp=Pass.threshold[last]+partial}
end
local function initial()
    return {xp=0,stage=0,free=0,paid=0,premium=false,rev=0,offset=0,seenDays={},
        items={},last="",lastXP=0}
end
local function record(p)
    return p.extensions and p.extensions.flightPass
end
-- Unspent minutes belong to the pilot. Move older balances once, before
-- replacing a season. Never reconstruct them by paying earned stages again.
function Pass.migrateBank(p)
    local s=record(p)
    if not s or not s.bank then return end
    local ext=p.extensions
    if not ext.passBoosts then ext.passBoosts=table.clone(s.bank) end
    s.bank=nil
end
local function balance(p)
    local ext=p.extensions
    return ext and (ext.passBoosts or (ext.flightPass and ext.flightPass.bank)) or {xp=0,paper=0}
end
-- A season's receipt book can be replaced without taking away its collectibles.
local function retain(p,s)
    local permanent=p.extensions.collectibles or {}
    p.extensions.collectibles=permanent
    for _,milestone in Pass.titles do
        if s.free>=milestone.stage then s.items[milestone.id]=true end
    end
    if s.premium and s.paid>=45 then s.items.toybox_jack_in_the_box=true end
    -- Earlier trial ledgers could list the trail at 45 without its skin.
    -- Only the Secret set supplies ownership. The album card is unrelated.
    if s.items.toybox_cursed_plush then
        s.items.toybox_loose_threads=true
    elseif not permanent.toybox_cursed_plush then
        s.items.toybox_loose_threads=nil
        permanent.toybox_loose_threads=nil
    end
    -- Cosmetics follow the earned track, including earlier trial saves.
    -- Never replay wallet, boost or chest payments when reconciling a save.
    for _,emote in Emotes.season do
        if (if emote.premium then s.paid else s.free)>=emote.stage then
            s.items[emote.reward]=true
        end
    end
    if s.free>=49 then s.items.toybox_mint_condition=true end
    for id in s.items do permanent[id]=true end
    for _,emote in Emotes.season do
        if permanent[emote.reward] then p.emotes.owned[emote.id]=true end
    end
    if permanent.toybox_cursed_plush then permanent.toybox_loose_threads=true end
    if permanent.toybox_wind_up_rex then permanent.toybox_snap_attack=true end
    if p.looks then
        for _,id in {"toybox_playmat","toybox_rush_hour","toybox_wind_up_rex","toybox_snap_attack","toybox_cursed_plush","toybox_loose_threads"} do
            if permanent[id] then p.looks.owned[id]=true end
        end
    end
    if s.free>=45 and s.items.album_card_dino then
        permanent.album_stamp_dino=true
        s.items.album_stamp_dino=true
    end
end
local burst,jack,mint="toybox_stuffing_burst","toybox_jack_in_the_box","toybox_mint_condition"
-- Read the permanent skin inventory directly. Old owners, chest winners and
-- pass winners share one entitlement, with no migration or duplicate payouts.
Pass.signatureSkin=table.freeze({
    dragonfire="dragon", blossom_break="origami_crane", pixel_panic="pixel_invader",
    moofo="ufo", crystallized="crystal_jet", soul_snare="phantom", oof="noob_blade",
    [burst]="toybox_cursed_plush", cut_to_pieces="skin_ink", royal_stamp="skin_crown", singularity="skin_nova",
})
function Pass.ownsFold(p,id)
    if id=="classic" then return true end
    local skin=Pass.signatureSkin[id]
    if skin and p and p.looks and p.looks.owned[skin]==true then return true end
    -- Stuffing Burst can also be earned before the Secret set.
    local earned=p and p.extensions and p.extensions.collectibles
    return (id==burst or id==jack or id==mint) and earned~=nil and earned[id]==true
end
function Pass.foldEffect(p)
    local ext=p and p.extensions
    local choice=ext and ext.foldChoice
    if choice and Pass.ownsFold(p,choice) then return choice end
    -- Preserve the existing pass defaults. A skin alone never changes the selection.
    local earned=ext and ext.collectibles
    if earned and earned[jack] then return jack end
    return earned and earned[burst] and burst or "classic"
end
function Pass.foldSet(p)
    local set={classic=true,equipped=Pass.foldEffect(p)}
    for id in Pass.signatureSkin do set[id]=Pass.ownsFold(p,id) end
    set[jack],set[mint]=Pass.ownsFold(p,jack),Pass.ownsFold(p,mint)
    return set
end
local function ensure(p)
    p.extensions=p.extensions or {}
    Pass.migrateBank(p)
    if not p.extensions.passBoosts then p.extensions.passBoosts={xp=0,paper=0} end
    if not record(p) then p.extensions.flightPass=initial() end
    retain(p,record(p))
    return record(p)
end
local function day(s,now)
    return now//daySeconds-origin+1+s.offset
end
-- Studio's separate everything account can try every collectible without
-- replaying receipts, crediting the wallet or advancing any real missions.
function Pass.previewAll(p)
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local s=ensure(p)
    s.xp,s.stage,s.free,s.paid,s.premium=cap,#Pass.rows,#Pass.rows,#Pass.rows,true
    for _,row in Pass.rows do
        for _,item in row do
            if item.kind=="look" then
                s.items[item.id]=true
                if item.bundle then s.items[item.bundle]=true end
            end
        end
    end
    retain(p,s)
    s.rev+=1
end
-- The season log lives with its pass. Replacing the pass drops only this
-- column. During the break keep the final numbers readable and frozen.
function Pass.log(p)
    local s=record(p)
    return table.clone(s and s.flightLog or {})
end
function Pass.logForMatch(p,stamp)
    local s=ensure(p)
    local d=day(s,stamp)
    if d<1 or d>42 then return end
    s.flightLog=s.flightLog or {}
    return s.flightLog
end
-- Only display rows cross into the book, reward details and preview.
-- A paid track, a high stage or the matching album card is not ownership.
local hidden=table.freeze({name="???",label="Secret set",mystery=true,kind="secret"})
function Pass.previewable(row)
    return row.kind=="look" or row.mystery==true
end
function Pass.display(s,n,track)
    local row=Pass.rows[n][track]
    if s.secretOwned~=true then
        if row.id=="toybox_cursed_plush" or row.id=="toybox_loose_threads" or row.bundle=="toybox_loose_threads" then return hidden end
        if row.id=="album_card_plush" then
            local card=table.clone(row)
            card.name="Patchwork"
            return card
        end
    end
    return row
end
function Pass.view(p,now)
    local s=record(p) or initial()
    local d=day(s,now)
    local unlocked={}
    for _,title in Pass.titles do unlocked[title.id]=Titles.owns(p,title.id) end
    local permanent=p.extensions and p.extensions.collectibles
    local secret=(permanent and permanent.toybox_cursed_plush==true) or s.items.toybox_cursed_plush==true
    return {secretOwned=secret,leader=p.emotes.leader,runner_up=p.emotes.runnerUp,foldEffect=Pass.foldEffect(p),unlocked=unlocked,worn=require(script.Parent.Achievements).worn(p),rev=s.rev,day=d,stage=s.stage,xp=s.xp,premium=s.premium,free=s.free,paid=s.paid,
        bank=table.clone(balance(p)),items=table.clone(s.items),stock=table.clone(p.chests.stock),
        last=s.last,lastXP=s.lastXP,paper=p.paperMilli//1000,first=not s.seenDays[tostring(d)]}
end
local function pay(p,s,track,from,to)
    local bank=p.extensions.passBoosts
    for i=from,to do
        local prize=Pass.rows[i][track]
        if prize.kind=="paper" or prize.extraPaper then
            local amount=prize.extraPaper or prize.amount
            p.paperMilli+=amount*1000
            p.earnedPaperMilli+=amount*1000
        end
        if prize.kind=="chest" then
            p.chests.stock[prize.id]+=1
        elseif prize.kind=="both" then
            bank.paper+=prize.amount
            bank.xp+=prize.amount
        elseif prize.kind=="boost" then
            bank[prize.id]+=prize.amount
        elseif prize.kind=="look" then
            s.items[prize.id]=true
            if prize.bundle then s.items[prize.bundle]=true end
        end
    end
end
local function settle(p,s)
    while s.stage<50 and s.xp>=Pass.threshold[s.stage+1] do s.stage+=1 end
    pay(p,s,1,s.free+1,s.stage)
    s.free=s.stage
    if s.premium then
        pay(p,s,2,s.paid+1,s.stage)
        s.paid=s.stage
    end
    retain(p,s)
end
local function advance(p,s,amount,message)
    local old=s.xp
    s.xp=math.min(cap,s.xp+amount)
    s.lastXP=s.xp-old
    s.last=message
    settle(p,s)
    s.rev+=1
end
-- Runs only inside the profile operation, after mission settlement and before
-- validation. A replay returns from ProfileService before this point.
function Pass.match(p,stamp,finished)
    local s=ensure(p)
    local d=day(s,stamp)
    if d<1 or d>42 or s.stage==50 then return end
    local key=tostring(d)
    local xp=s.seenDays[key] and 200 or 600
    s.seenDays[key]=true
    for _,m in finished or {} do
        if daily[m.tier] then xp+=250 elseif weekly[m.tier] then xp+=1000 end
    end
    advance(p,s,xp,"Match and missions")
end
function Pass.boost(p,op)
    local s=record(p)
    if op.rev~=(s and s.rev or 0) then return nil end
    local bank=balance(p)
    local key=op.mode=="useXP" and "xp" or op.mode=="usePaper" and "paper"
    if not key or bank[key]<=0 then return nil end
    return {[key.."_seconds"]=math.min(bank[key],15)*60}
end
function Pass.apply(p,op,now)
    local s=ensure(p)
    if op.rev~=s.rev then return nil,"stale_pass" end
    local mode=op.mode
    local d=day(s,now)
    if mode=="useXP" or mode=="usePaper" then
        local grant=Pass.boost(p,op)
        if not grant then return nil,"empty_bank" end
        local key=mode=="useXP" and "xp" or "paper"
        local amount=grant[key.."_seconds"]/60
        p.extensions.passBoosts[key]-=amount
        s.last="Started "..amount.." min of 2x "..(key=="xp" and "pilot XP" or "Paper")
    elseif mode=="emote" then
        local item=Emotes.get(op.emoteID)
        if not item or not item.reward or not p.extensions.collectibles[item.reward] then return nil,"emote_locked" end
        local ok,reason,slot=Emotes.wear(p.emotes,item.id)
        if not ok then return nil,reason end
        p.emotes[slot]=item.id
        s.last=item.name.." equipped"
    elseif mode=="fold" or mode=="burst" or mode=="classic" or mode=="jack" or mode=="mint" then
        local choice=if mode=="fold" then op.effect else ({jack=jack,burst=burst,mint=mint,classic="classic"})[mode]
        if type(choice)~="string" or not Pass.ownsFold(p,choice) then return nil,"effect_locked" end
        p.extensions.foldChoice=choice
        s.last=if mode=="fold" then "Fold effect updated" elseif mode=="mint" then "Mint Condition equipped" elseif mode=="jack" then "Jack in the Box equipped" elseif mode=="burst" then "Stuffing Burst equipped" else "Classic fold equipped"
    elseif mode=="wear" or mode=="remove" then
        local awards=require(script.Parent.Achievements)
        local title=mode=="wear" and op.title or ""
        local target=Titles.get(mode=="wear" and title or awards.worn(p))
        if not target or not Titles.owns(p,target.id) then return nil,"title_locked" end
        local equipped,why=awards.equip(p,title)
        if not equipped then return nil,why end
        s.last=mode=="wear" and target.name.." equipped" or "Title removed"
    elseif d<1 or d>42 then return nil,"season_closed"
    elseif mode=="premium" then
        if s.premium then return nil,"already_premium" end
        s.premium=true
        settle(p,s)
        s.last=s.stage==0 and "Both tracks are active" or "Premium rewards added through Stage "..s.stage
    elseif mode=="skip" then
        local offer=Pass.skip(s)
        if not offer then return nil,"pass_complete" end
        advance(p,s,offer.xp-s.xp,"Reached Stage "..offer.to)
        return {type="PassApplied",stage=s.stage,price=offer.price}
    elseif mode=="match" and s.stage<50 then
        Pass.match(p,now,{})
        s.last="Test match"
        return {type="PassApplied"}
    elseif mode=="day" then
        s.offset+=1
        s.last="Next test day"
    elseif mode=="end" then
        s.offset+=43-d
        s.last="Test break"
    else
        local target=({next=s.stage+1,half=25,gold=48,finish=50})[mode]
        if not target or target<=s.stage or target>50 then return nil,"invalid_target" end
        advance(p,s,Pass.threshold[target]-s.xp,"Test progress")
        return {type="PassApplied"}
    end
    s.lastXP=0
    s.rev+=1
    return {type="PassApplied"}
end
return Pass
