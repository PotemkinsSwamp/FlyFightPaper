-- Pure catalog and narrow display contract. No platform or persistence authority.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local JSON = require(Root.Generated.JSONTypes)
local EconomyConfig = require(Root.Generated.Economy)
local Looks = require(script.Parent.LooksRules)
local Emotes = require(script.Parent.EmoteRules)
local Rules = {}
local MAX = 9007199254740991
Rules.MATCH_DOUBLE_STEPS = table.freeze({10,15,25,35,49,69,99,149,199,249,299})
local expected = {}
local chestKeys = {}
for _, chest in Looks.config().chests do
    local key="chest_"..chest.id
    expected[key]={kind="developer_product", benefit="chest_stock"}
    chestKeys[key]=chest.id
end
for _, emote in Emotes.list() do
    if Emotes.price(emote.id) then
        expected["emote_"..emote.id]={kind="developer_product",benefit="emote_unlock",emoteID=emote.id}
    end
end
for _, resource in ipairs({"xp", "paper"}) do
    for _, minutes in ipairs({15, 30, 60, 180, 300}) do
        expected[resource .. "_boost_" .. minutes .. "m"] = {kind="developer_product", benefit=resource .. "_seconds", amount=minutes*60}
    end
    expected["permanent_2x_" .. resource] = {kind="pass", benefit="permanent_" .. resource, amount=2}
end
for _, amount in ipairs({1500, 5000, 7500, 15000, 40000}) do -- docs/plan/SHOP-MONEY-PLAN.md
    expected["paper_pack_" .. amount] = {kind="developer_product", benefit="paper_balance", amount=amount}
end
local dealKeys={} -- the weekly deals: one product for each kind and rarity, used again every week (DealRules.key)
for _, slot in ipairs({"skin_mythical","skin_legendary","skin_rare","skin_common","trail_legendary","trail_rare","trail_common"}) do
    expected["deal_"..slot] = {kind="developer_product", benefit="look_deal"}
    dealKeys["deal_"..slot] = true
end
expected.starter_pack = {kind="developer_product", benefit="starter_pack"} -- Bundle amounts live in economy.json.
expected.upgrade_token = {kind="developer_product", benefit="upgrade_token"} -- docs/plan/PART-UPGRADES-PLAN.md
expected.unfold = {kind="developer_product", benefit="unfold"}
expected.pick_mode = {kind="developer_product", benefit="mode_pick"} -- the next match's mode (server/Ballot)
expected.paper_jar = {kind="developer_product", benefit="paper_jar"}
for days = 1, EconomyConfig.daily_gift.max_saved_days do -- the daily gift's paid streak save, one product a number of paid days
    expected["streak_save_"..days] = {kind="developer_product", benefit="streak_save", amount=days}
end
local giftBases={}
for key,offer in pairs(expected) do
    if offer.benefit=="paper_balance" or offer.benefit=="xp_seconds" or offer.benefit=="paper_seconds" then giftBases["gift_"..key]=key end
end
for key in pairs(giftBases) do expected[key]={kind="developer_product",benefit="gift"} end
-- A kept boost's name in the save: its kind and length ("xp_900" is 15 minutes of 2x XP). boostOf reads it back.
function Rules.boostKey(resource, seconds) return resource.."_"..string.format("%d",seconds) end
function Rules.boostOf(key)
    if type(key)~="string" then return nil end
    local resource,digits=key:match("^(%l+)_([1-9]%d*)$")
    local seconds=tonumber(digits)
    if (resource~="xp" and resource~="paper") or seconds>9007199254740991 then return nil end
    return resource,seconds
end
function Rules.boostLength(seconds) -- "15 min", "1 hour", "5 hr 13 min"
    local minutes=math.ceil(seconds/60)
    local hours,rest=minutes//60,minutes%60
    if hours==0 then return minutes.." min" end
    if rest==0 then return hours..(hours==1 and " hour" or " hours") end
    return hours.." hr "..rest.." min"
end
function Rules.giftBase(key) return type(key)=="string" and giftBases[key] or nil end
function Rules.giftable(key) return type(key)=="string" and giftBases["gift_"..key]~=nil or false end
function Rules.giftGrant(key)
    if not Rules.giftable(key) then return nil end
    local offer=expected[key]
    if offer.benefit=="paper_balance" then return {kind="purchasedPaper",wholePaper=offer.amount} end
    return {kind="boostIntent",resource=offer.benefit=="xp_seconds" and "xp" or "paper",action="duration",seconds=offer.amount}
end
for _, step in ipairs(Rules.MATCH_DOUBLE_STEPS) do
    expected["match_double_"..step] = {kind="developer_product", benefit="match_double", amount=step}
end
function Rules.paperPackAmount(key)
    local offer=type(key)=="string" and expected[key]
    return offer and offer.benefit=="paper_balance" and offer.amount or nil
end
function Rules.isMatchDoubleKey(key)
    local offer=type(key)=="string" and expected[key]
    return offer and offer.benefit=="match_double" or false
end
-- next is the row to earn on arrival (29 wraps to loop_from_day). waiting holds earned rows, oldest first.
-- During a missed-day question lastDay is adjusted for visits and playedDay records the most recent visit.
local Gift = EconomyConfig.daily_gift
Rules.MAX_WAITING_GIFTS = 400
local function giftWith(gift, changes)
	local copy = table.clone(gift)
	for k, v in pairs(changes) do copy[k] = v end
	return copy
end
function Rules.giftWaiting(gift)
	return gift.waiting and #gift.waiting or 0
end
local function upcoming(gift) return gift.next > #Gift.rewards and Gift.loop_from_day or gift.next end
function Rules.giftLadder(prestige) -- the prestige ladder's row: the last one whose rank is at most the player's
	local row = Gift.prestige_ladder[1]
	for _, entry in ipairs(Gift.prestige_ladder) do if entry.rank <= (prestige or 0) then row = entry end end
	return row
end
-- The gift's day by the player's own calendar (Alan 2026-12-23: played 3 p.m. yesterday, back at 8 p.m. today, "it should
-- still count because it's the next day"; days used to turn over at UTC midnight, 7 p.m. for him). offset: their clock's
-- seconds ahead of UTC (the DayOffset attribute). Never behind what is saved (a trip west, or a day saved by UTC).
function Rules.giftToday(gift, now, offset)
	return math.max((now + (offset or 0)) // 86400, gift.lastDay, gift.playedDay or -1)
end
local function skipped(gift, today) -- days without a visit; none while there's nothing to lose (day 1)
	if gift.lastDay < 0 or upcoming(gift) == 1 then return 0 end
	return math.max(0, today - gift.lastDay - 1)
end
-- The first missed day in a row is forgiven (Alan 2026-12-23: "it needs to be more forgiving ... there should be a grace
-- period"): alone, the streak goes on and nothing is asked; of more, only the ones after it count.
function Rules.giftMissed(gift, today) -- missed days waiting on an answer
	return math.max(0, skipped(gift, today) - Gift.grace_days)
end
-- Yesterday's open question must not charge for the day it was seen. The first visit back still owes every
-- genuinely missed day. This projection also prices a save correctly before today's arrival has been recorded.
function Rules.giftMissedOnVisit(gift, today)
	local missed = skipped(gift, today)
	if gift.playedDay > gift.lastDay and gift.playedDay < today then missed -= 1 end
	return math.max(0, missed - Gift.grace_days)
end
function Rules.dailyGiftReward(day)
	return Gift.rewards[day]
end
function Rules.dailyGiftDay(gift, today) -- the row's day to show: today's once earned, else the next one
	if today == gift.lastDay then return gift.next - 1 end
	return upcoming(gift)
end
-- Missed days that can be saved: (paid days, 1 if the free save covers one). nil when nothing waits or too many missed.
function Rules.giftSaveCost(gift, today)
	local missed = Rules.giftMissedOnVisit(gift, today)
	if missed < 1 or missed > Gift.max_saved_days then return nil end
	local free = today >= gift.freeSaveDay and 1 or 0
	return missed - free, free
end
function Rules.giftSaved(gift, today, prestige)
	local _, free = Rules.giftSaveCost(gift, today)
	if not free then return nil end
	return giftWith(gift, { lastDay = today - 1,
		freeSaveDay = free == 1 and today + Rules.giftLadder(prestige).free_save_days or gift.freeSaveDay })
end
function Rules.giftDropped(gift, today, prestige) -- missed days not saved: back back_days, never below day 1
	if Rules.giftMissed(gift, today) == 0 then return nil end
	return giftWith(gift, { next = math.max(1, upcoming(gift) - Rules.giftLadder(prestige).back_days), lastDay = today - 1 })
end
-- A gift in words, as the come-back note says it: "125 Paper", "15 minutes of 2x XP", "a Paper chest".
function Rules.giftWords(reward)
	if reward.paper then return reward.paper .. " Paper" end
	if reward.xp_seconds then return reward.xp_seconds // 60 .. " minutes of 2x XP" end
	if reward.paper_seconds then return reward.paper_seconds // 60 .. " minutes of 2x Paper" end
	if reward.chest then
		return "a " .. string.gsub(reward.chest, "(%w)(%w*)_?", function(first, rest) return first:upper() .. rest .. " " end):sub(1, -2) .. " chest"
	end
	return nil
end
-- The come-back note (Alan 2026-12-07, docs/plan/COMEBACK-REMINDERS-PLAN.md): only for a player who arrived today
-- before leaving at `leftAt` (unix), so tomorrow's day is exactly what waits. Sent about 23 hours after they left (their
-- usual time) but never before their next day starts (giftToday), and only while that day lasts. Returns {due, expires, day, prize} or nil.
function Rules.comebackNote(gift, leftAt, offset)
	offset = offset or 0
	local today = (leftAt + offset) // 86400
	if type(gift) ~= "table" or gift.lastDay ~= today or Rules.giftWaiting(gift) >= Rules.MAX_WAITING_GIFTS then return nil end
	local day = upcoming(gift)
	local reward = Gift.rewards[day]
	local prize = reward and Rules.giftWords(reward)
	if not prize then return nil end
	return { due = math.max(leftAt + 23 * 3600, (today + 1) * 86400 - offset + 60), expires = (today + 2) * 86400 - offset, day = day, prize = prize }
end
function Rules.giftAfter(gift, today, played, prestige)
	if not played or gift.lastDay >= today then return gift end
	local missed = Rules.giftMissedOnVisit(gift, today)
	if missed > Gift.max_saved_days then
		gift = Rules.giftDropped(gift, today, prestige)
	elseif missed > 0 then
		if gift.playedDay == today then return gift end
		return giftWith(gift, { playedDay = today, lastDay = today - missed - 1 - Gift.grace_days })
	end
	local day = upcoming(gift)
	local waiting = gift.waiting or {}
	if #waiting < Rules.MAX_WAITING_GIFTS then
		waiting = table.clone(waiting)
		table.insert(waiting, day)
	end
	return giftWith(gift, { next = day + 1, lastDay = today, playedDay = today, waiting = waiting })
end
function Rules.starterPackEnds(profile,now)
    local pack=profile.starterPack
    if pack.offeredAt==0 or pack.bought or next(profile.receiptIds)~=nil
        or profile.boosts.permanentXP or profile.boosts.permanentPaper then return 0 end
    local ends=pack.offeredAt+EconomyConfig.starter_pack.offer_seconds
    return now<ends and ends or 0
end
-- A part's Robux price. The part: its Paper price at the big pack's rate (approved table, docs/plan/SHOP-PRICES-PLAN.md).
-- Above your level, a skip cost on top (Alan 2026-12-05): 10% of the part's price for each level away, never more than
-- the part's price; the total rounded up to end in 9. Returns total, part, skip (skip = total - part, so the two add up).
local PART_ROBUX = { { 700, 49 }, { 1600, 79 }, { 2500, 129 }, { 4000, 199 }, { 6000, 279 }, { 8500, 449 }, { 13000, 599 } } -- Alan 2026-12-06: no part costs more than 799 at your level
function Rules.partBaseRobux(paperPrice)
    for _, row in PART_ROBUX do if paperPrice <= row[1] then return row[2] end end
    return 799
end
function Rules.partRobux(paperPrice, minLevel, level)
    local base = Rules.partBaseRobux(paperPrice)
    local away = math.max(0, minLevel - level)
    if away == 0 then return base, base, 0 end
    local total = math.ceil((base + math.min(base, base * away / 10) + 1) / 10) * 10 - 1
    return total, base, total - base
end
-- What a Robux part purchase says about Prestige before Roblox's buy box (Alan's words, 2026-12-12): the part is
-- yours for good; only a level skip runs out.
function Rules.prestigeWarning(minLevel, level)
    return string.format("You own this part forever. After Prestige, reach Level %d to use it again for free.", minLevel)
        .. (level < minLevel and " Only the level skip expires." or "")
end
function Rules.positiveInteger(n)
    return type(n)=="number" and n==n and n>0 and n<=MAX and n%1==0
end
function Rules.matchDoublePrice(paper)
    if not Rules.positiveInteger(paper) or paper<75 then return nil end
    local target=paper/10
    local price=Rules.MATCH_DOUBLE_STEPS[1]
    for _,step in ipairs(Rules.MATCH_DOUBLE_STEPS) do
        if math.abs(step-target)<math.abs(price-target) then price=step end
    end
    return price,math.round(2*paper/15)
end
function Rules.catalog(config)
    if type(config)~="table" or (config.mode~="mock" and config.mode~="live")
        or config.schema_version~=1 or type(config.live_sales_authorized)~="boolean"
        or config.allow_real_spend_tests~=false or config.offline_countdown~=false
        or config.loaded_online_menu_countdown~=true or config.multiplier_cap_per_resource~=2
        or config.permanent_hides_temporary_same_resource~=true or type(config.products)~="table"
        or type(config.mock_ui_label)~="string" or type(config.paper_pack_amounts_status)~="string"
        or type(config.source_of_live_display_price)~="string" then
        return nil,"invalid_commerce_config"
    end
    local allowedConfig={schema_version=true,mode=true,live_sales_authorized=true,allow_real_spend_tests=true,
        offline_countdown=true,loaded_online_menu_countdown=true,multiplier_cap_per_resource=true,
        permanent_hides_temporary_same_resource=true,products=true,paper_pack_amounts_status=true,
        mock_ui_label=true,source_of_live_display_price=true}
    for k in pairs(config) do if not allowedConfig[k] then return nil,"unknown_config_field" end end
    local byKey, byID, ordered, n = {}, {}, {}, 0
    for i in pairs(config.products) do
        if type(i)~="number" or i%1~=0 or i<1 then return nil,"invalid_offer_array" end
        n+=1
    end
    if n<45 then return nil,"offer_count" end
    local fields={key=true,kind=true,benefit=true,amount=true,roblox_product_id=true,approved_robux_price=true,enabled=true}
    local partFields={key=true,kind=true,benefit=true,catalog_id=true,roblox_product_id=true,approved_robux_price=true,skip_product_ids=true,enabled=true}
    local lookFields={key=true,kind=true,benefit=true,look_id=true,roblox_product_id=true,approved_robux_price=true,enabled=true}
    local emoteFields={key=true,kind=true,benefit=true,emote_id=true,roblox_product_id=true,approved_robux_price=true,enabled=true}
    for i=1,n do
        local p=config.products[i]
        if type(p)~="table" then return nil,"malformed_offer" end
        local part=p.benefit=="part_unlock"
        local look=p.benefit=="look_unlock"
        local emote=p.benefit=="emote_unlock"
        local allowedFields=part and partFields or look and lookFields or emote and emoteFields or fields
        for k in pairs(p) do if not allowedFields[k] then return nil,"unknown_offer_field" end end
        if part then
            if p.kind~="developer_product" or type(p.catalog_id)~="string" or #p.catalog_id==0
                or p.key~="part_"..p.catalog_id or type(p.enabled)~="boolean" then return nil,"invalid_part_offer" end
            -- skip_product_ids[n]: the part n levels early ("+ skip n levels"); the last one covers anything farther.
            local skips=p.skip_product_ids
            if skips~=nil then
                if type(skips)~="table" or #skips<1 or #skips>10 or p.roblox_product_id==JSON.Null then return nil,"invalid_part_offer" end
                for i,id in pairs(skips) do
                    if type(i)~="number" or i%1~=0 or i<1 or i>#skips or not Rules.positiveInteger(id) then return nil,"invalid_part_offer" end
                end
            end
        elseif look then
            local item=Looks.item(p.look_id)
            if p.kind~="developer_product" or not item or (item.kind=="trail" and not item.sold) or item.tier=="secret" -- a Secret is never sold
                or p.key~="look_"..p.look_id or type(p.enabled)~="boolean" then return nil,"invalid_look_offer" end
        else
            local e=expected[p.key]
            if not e or p.kind~=e.kind or p.benefit~=e.benefit or p.amount~=e.amount or p.emote_id~=e.emoteID or type(p.enabled)~="boolean" then
                return nil,"immutable_offer_mismatch"
            end
        end
        if byKey[p.key] then return nil,"duplicate_offer" end
        -- Nil, empty tables and arbitrary generated maps are NOT the JSON null sentinel.
        local idNull, priceNull = p.roblox_product_id==JSON.Null, p.approved_robux_price==JSON.Null
        if (not idNull and not Rules.positiveInteger(p.roblox_product_id))
            or (not priceNull and not Rules.positiveInteger(p.approved_robux_price))
            or (idNull~=priceNull and not ((look or chestKeys[p.key] or dealKeys[p.key] or p.key=="upgrade_token" or p.key=="unfold" or p.key=="pick_mode") and idNull and not priceNull and p.enabled==false))
            or (p.enabled and idNull) then return nil,"invalid_mapping" end
        local offer=table.freeze({key=p.key,kind=p.kind,benefit=p.benefit,amount=p.amount,catalogID=p.catalog_id,
            lookID=p.look_id,emoteID=p.emote_id,chestID=chestKeys[p.key],
            enabled=p.enabled,productID=not idNull and p.roblox_product_id or nil,
            approvedPrice=not priceNull and p.approved_robux_price or nil,
            skipIDs=p.skip_product_ids and table.freeze(table.clone(p.skip_product_ids)) or nil})
        if offer.productID then
            for _,id in ipairs({offer.productID,table.unpack(offer.skipIDs or {})}) do
                if byID[id] then return nil,"duplicate_mapping" end
                byID[id]=offer -- a skip's receipt grants its part
            end
        end
        byKey[p.key]=offer; ordered[i]=offer
    end
    for key in pairs(expected) do if not byKey[key] then return nil,"offer_count" end end
    return table.freeze({mode=config.mode,authorized=config.live_sales_authorized,
        byKey=table.freeze(byKey),byID=table.freeze(byID),offers=table.freeze(ordered)})
end
function Rules.resource(offer)
    if offer.benefit=="xp_seconds" or offer.benefit=="permanent_xp" then return "xp" end
    if offer.benefit=="paper_seconds" or offer.benefit=="permanent_paper" then return "paper" end
end
function Rules.owned(offer,boosts,profile)
    if offer.benefit=="look_unlock" then return Looks.owns(profile,offer.lookID) end
    if offer.benefit=="emote_unlock" then return Emotes.owns(type(profile)=="table" and profile.emotes,offer.emoteID) end
    if offer.benefit=="part_unlock" then return type(profile)=="table" and type(profile.ownership)=="table" and profile.ownership[offer.catalogID]==true or false end
    if offer.kind~="pass" then return false end -- (a timed boost goes on top of a pass: BoostClock)
    local resource=Rules.resource(offer)
    return resource and boosts[resource=="xp" and "permanentXP" or "permanentPaper"]==true or false
end
function Rules.operation(offer,source,version)
    if Rules.giftBase(offer.key) then return table.freeze({kind="giftSent"}) end
    if offer.benefit=="part_unlock" then return table.freeze({kind="partUnlock",catalogID=offer.catalogID}) end
    if offer.benefit=="look_unlock" then return table.freeze({kind="lookUnlock",lookID=offer.lookID}) end
    if offer.benefit=="emote_unlock" then return table.freeze({kind="emoteUnlock",emoteID=offer.emoteID}) end
    if offer.benefit=="chest_stock" then return table.freeze({kind="paidChest",chest=offer.chestID}) end
    if offer.benefit=="starter_pack" then return table.freeze({kind="starterPack"}) end
    if offer.benefit=="paper_jar" then return table.freeze({kind="paperJar"}) end
    if offer.benefit=="upgrade_token" then return table.freeze({kind="upgradeToken"}) end
    if offer.benefit=="mode_pick" then return table.freeze({kind="modePick"}) end
    if offer.benefit=="unfold" then return table.freeze({kind="unfold",paid=true}) end
    if offer.benefit=="streak_save" then return table.freeze({kind="streakSave",days=offer.amount}) end
    if offer.benefit=="match_double" then
        return table.freeze({kind="matchDouble",key=offer.key})
    end
    local op={sourceIdentity=source,expectedVersion=version}
    if offer.benefit=="paper_balance" then op.kind="purchasedPaper"; op.wholePaper=offer.amount; op.packKey=offer.key
    else
        op.kind="boostIntent"; op.resource=Rules.resource(offer)
        op.action=offer.kind=="pass" and "permanent" or "duration"
        if op.action=="duration" then op.seconds=offer.amount end
    end
    return table.freeze(op)
end
function Rules.preview(catalog,boosts,profile)
    local offers={}
    for i,p in ipairs(catalog.offers) do
        local owned=Rules.owned(p,boosts,profile)
        local retired=p.benefit=="part_unlock"
        local unlock=retired or p.benefit=="emote_unlock" or p.benefit=="look_unlock"
        offers[i]=table.freeze({key=p.key,kind=p.kind,benefit=p.benefit,amount=p.amount,catalogID=p.catalogID,
            lookID=p.lookID,emoteID=p.emoteID,owned=owned,
            label=catalog.mode=="mock" and "DEVELOPMENT ONLY - no real purchase" or "Live checkout unavailable",
            available=catalog.mode=="mock" and not retired and not owned,ownedPermanent=owned and not unlock,
            reason=owned and (unlock and "owned" or "permanent_owned") or (catalog.mode~="mock" and "live_request_unavailable" or nil),
            onlineTime=p.benefit=="xp_seconds" or p.benefit=="paper_seconds"})
    end
    return table.freeze({mode=catalog.mode,remainingTimeBasis="last_durable",label=catalog.mode=="mock" and "DEVELOPMENT ONLY - no real purchase" or "Live checkout unavailable",
        offers=table.freeze(offers),xp=table.freeze({remainingSeconds=boosts.xpSeconds,permanent=boosts.permanentXP,
            multiplier=1+(boosts.permanentXP and 1 or 0)+(boosts.xpSeconds>0 and 1 or 0)}),
        paper=table.freeze({remainingSeconds=boosts.paperSeconds,permanent=boosts.permanentPaper,
            multiplier=1+(boosts.permanentPaper and 1 or 0)+(boosts.paperSeconds>0 and 1 or 0)})})
end
return table.freeze(Rules)
