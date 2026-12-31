-- Only server receipts grant products; only Roblox ownership grants passes.
-- Mock/unauthorized catalogs never even acquire MarketplaceService or bind events.
local Root=game.ReplicatedStorage.FlyFightPaper
local Rules=require(Root.Shared.CommerceRules)
local LooksRules=require(Root.Shared.LooksRules)
local Upgrades=require(Root.Shared.PartUpgrades)
local EconomyConfig=require(Root.Generated.Economy)
local MAX_RECEIPTS=require(Root.Generated.Server).schema.max_receipts
local Profile=require(script.Parent.ProfileService)
local Telemetry=require(script.Parent.Telemetry)
local DealRules=require(Root.Shared.DealRules)
local Service={};Service.__index=Service
local Decisions=Enum.ProductPurchaseDecision
local POLL_SECONDS=0.1
local SAVE_SECONDS=2
local TRY_SECONDS=30 -- a free try of a pass is looked at again this often: no event says that it is over

function Service.new(profiles,deps)
 deps=deps or {}
 local catalog,why=Rules.catalog(deps.config or require(Root.Generated.Commerce))
 local self=setmetatable({profiles=profiles,deals=deps.deals,dealWaits=setmetatable({},{__mode="k"}),dealReceipts={},catalog=catalog,live=catalog~=nil and catalog.mode=="live" and catalog.authorized==true,
  wait=deps.wait or task.wait,later=deps.later or task.delay,tryLooks=setmetatable({},{__mode="k"}),tried=setmetatable({},{__mode="k"}),now=deps.now or os.clock,unix=deps.unix or os.time,timeoutSeconds=deps.timeoutSeconds or 20,
  gifts=setmetatable({},{__mode="k"}),giftReceipts={},receiptBusy={}},Service)
 if not catalog then warn("Commerce disabled: "..tostring(why)) end
 if not self.live then return self end
 local parts=profiles.catalog or deps.catalog
 for _,offer in ipairs(catalog.offers) do
  if offer.benefit=="part_unlock" and (type(parts)~="table" or type(parts.get)~="function" or not parts:get(offer.catalogID)) then
   warn("Commerce disabled: unknown part "..tostring(offer.catalogID));self.live=false
   return self
  end
 end
 self.parts=parts
 self.saveAfter=setmetatable({},{__mode="k"})
 self.marketplace=deps.marketplace or game:GetService("MarketplaceService")
 self.players=deps.players or game:GetService("Players")
 self.marketplace.ProcessReceipt=function(info)return self:processReceipt(info)end
 self.marketplace.PromptGamePassPurchaseFinished:Connect(function(player,passID,purchased)
  if purchased then self:checkPasses(player) end
  if purchased and self:trying(player,passID) then return end -- (a free try says "purchased" too; Roblox counts those)
  self:boxClosed(player,passID,purchased)
 end)
 self.marketplace.PromptProductPurchaseFinished:Connect(function(userID,productID,purchased)
  local player=self.players:GetPlayerByUserId(userID)
  if player then self:boxClosed(player,productID,purchased) end
 end)
 local function joined(player)
  task.spawn(function()
   if self:_waitProfile(player) then self:checkPasses(player) end
  end)
 end
 self.players.PlayerAdded:Connect(joined)
 for _,player in ipairs(self.players:GetPlayers()) do joined(player) end
 return self
end
function Service:rememberGift(player,friend,friendName,key)
 -- ponytail: memory only; a crash before the receipt falls back to granting the giver.
 self.gifts[player]={friend=friend,friendName=friendName,key=key,at=self.now()}
end

-- The owner is on the test account (ProfileRuntime:testAccount), which is never saved: nothing real may reach it.
function Service:_onTest(player)
 local entry=self.profiles.entries[player];return entry~=nil and entry.real~=nil
end
function Service:_waitProfile(player)
 local deadline=self.now()+self.timeoutSeconds
 while player.Parent do
  local view=self.profiles:view(player)
  if view then return view end
  if self.now()>=deadline then break end
  self.wait(POLL_SECONDS)
 end
 return nil
end

function Service:_processReceipt(info)
 local offer=self.catalog.byID[info.ProductId]
 if not offer or offer.kind~="developer_product" then
  warn("Receipt has an unknown developer product: "..tostring(info.ProductId))
  return Decisions.NotProcessedYet
 end
 -- Disabled offers still deliver payments that were already made.
 local player=self.players:GetPlayerByUserId(info.PlayerId)
 if not player or not self:_waitProfile(player) or self:_onTest(player) then return Decisions.NotProcessedYet end -- (Roblox asks again later)
 if type(info.PurchaseId)~="string" or #info.PurchaseId==0 then return Decisions.NotProcessedYet end
 local key=Profile.receiptKey(info.PurchaseId)
 local completed,granted,code=false,false,nil
 local grant=Rules.operation(offer)
 local base=Rules.giftBase(offer.key)
 local gift
 if base then
  gift=self.giftReceipts[info.PurchaseId]
  local pending=self.gifts[player]
  local view=self.profiles:view(player)
  if not view then return Decisions.NotProcessedYet end
  if not view.receiptIds[key] then
   if not gift and pending and pending.key==base and self.now()-pending.at<3600 then gift=pending end
   if gift then
    -- Bind retries to this recipient before MessageAsync yields or another pick replaces it.
    self.giftReceipts[info.PurchaseId]=gift
    local ok,sent=pcall(function()
     return self.profiles.store:MessageAsync("Player_"..gift.friend,{kind="gift",giftId=info.PurchaseId,
      from=player.UserId,fromName=player.DisplayName,key=base})
    end)
    if not ok or not sent then return Decisions.NotProcessedYet end
   else grant=Rules.giftGrant(base) end
  end
 end
 -- A weekly deal's product stands for a kind and a rarity; the look is the one the player pressed (WeeklyDeals).
 local deal
 if offer.benefit=="look_deal" then
  local view=self.profiles:view(player)
  deal=self.dealReceipts[info.PurchaseId] or view and self.deals and self.deals:picked(info.PlayerId,offer.key,view)
  if not deal then warn("Deal receipt without its look: "..offer.key);return Decisions.NotProcessedYet end
  self.dealReceipts[info.PurchaseId]=deal -- (Roblox asking again gets the same one)
  grant={kind="lookUnlock",lookID=deal}
 end
 -- The purchase record (docs/decisions/2026-12-06-shop-live-prices-and-beta-account.md): the product bought (a skip's
 -- own key), the Robux actually paid and when, saved with the receipt for the full game's carry-over.
 local item=deal and "deal_"..deal or offer.key
 local skip=offer.skipIDs and table.find(offer.skipIDs,info.ProductId)
 if skip then item=item.."_skip_"..skip end
 local record=string.format("%s,%d,%d",item,math.max(0,math.floor(tonumber(info.CurrencySpent) or 0)),self.unix())
 -- No source dedupe: ProfileRuntime suppresses callbacks for seen sources.
 -- Receipt IDs inside Profile.Data provide the durable dedupe instead.
 local queued=self.profiles:enqueue(player,{kind="receipt",receiptId=info.PurchaseId,grant=grant,record=record},nil,function(ok,value)
  if ok and type(value)=="table" and value.type=="MatchDoubled" and value.matchId then
   player:SetAttribute("MatchDoubled",value.matchId)
  end
  if ok and type(value)=="table" and value.type=="UpgradeTokenGranted" and self.onToken then pcall(self.onToken,player) end
  if ok and type(value)=="table" and value.type=="ModePickBought" and self.onPick then task.defer(self.onPick,player) end
  granted=ok;code=value;completed=true
 end)
 if not queued then return Decisions.NotProcessedYet end
 local deadline=self.now()+self.timeoutSeconds
 while not completed and player.Parent and self.now()<deadline do self.wait(POLL_SECONDS) end
 if not completed then return Decisions.NotProcessedYet end
 if not granted then
  warn("Receipt grant refused: "..tostring(code))
  return Decisions.NotProcessedYet
 end
 local entry=self.profiles.entries[player]
 local profile=entry and entry.profile
 if not profile then return Decisions.NotProcessedYet end
 deadline=self.now()+self.timeoutSeconds
 while true do
  local saved=profile.LastSavedData
  if saved and saved.receiptIds and saved.receiptIds[key]~=nil then
   if base then
    if gift and self.gifts[player]==gift then self.gifts[player]=nil end
    self.giftReceipts[info.PurchaseId]=nil
    if code.type~="ReceiptAlreadyGranted" then
     player:SetAttribute("MenuMessage",gift and "Sent! "..gift.friendName.." gets it next time they play."
      or "Your gift couldn't be sent, so it's yours instead.")
    elseif gift then player:SetAttribute("MenuMessage","Sent! "..gift.friendName.." gets it next time they play.") end
   elseif code.type=="EmoteGranted" and code.alreadyOwned then
    player:SetAttribute("MenuMessage","You already own this emote. The purchase was recorded.")
   end
   if deal then
    self.dealReceipts[info.PurchaseId]=nil
    if self.dealWaits[player] then self.dealWaits[player][offer.key]=nil end
   end
   if self.deals and grant.kind=="lookUnlock" and code.type~="ReceiptAlreadyGranted" then self.deals:sold(grant.lookID) end
   return Decisions.PurchaseGranted
  end
  if not profile:IsActive() or self.profiles.entries[player]~=entry or self.now()>=deadline then return Decisions.NotProcessedYet end
  -- Concurrent receipts share this cooldown for the same ProfileStore session.
  if self.now()>=(self.saveAfter[profile] or 0) then
   self.saveAfter[profile]=self.now()+SAVE_SECONDS
   profile:Save()
  end
  self.wait(POLL_SECONDS)
 end
end

function Service:processReceipt(info)
 if not self.live then return Decisions.NotProcessedYet end
 if type(info)~="table" or type(info.PurchaseId)~="string" then return Decisions.NotProcessedYet end
 local offer=self.catalog.byID[info.ProductId]
 local gift=offer and Rules.giftBase(offer.key)
 if gift and self.receiptBusy[info.PurchaseId] then return Decisions.NotProcessedYet end
 if gift then self.receiptBusy[info.PurchaseId]=true end
 local ok,decision=pcall(self._processReceipt,self,info)
 if gift then self.receiptBusy[info.PurchaseId]=nil end
 if not ok then
  warn("Receipt processing failed: "..tostring(decision))
  return Decisions.NotProcessedYet
 end
 return decision
end

-- Is this player on a free try of this pass?
function Service:trying(player,passID)
 local offer,entry=self.catalog.byID[passID],self.profiles.entries[player]
 return offer~=nil and offer.kind=="pass" and entry~=nil and self.profiles.service:trying(entry.account,Rules.resource(offer))
end
function Service:_lookAgain(player)
 if self.tryLooks[player] then return end
 self.tryLooks[player]=true
 self.later(TRY_SECONDS,function() self.tryLooks[player]=nil;self:checkPasses(player) end)
end
-- A pass that was bought is saved for good. Roblox's free try of one (Active without Owned; Alan 2026-12-30) gives the 2x
-- only while it lasts and never reaches the save: it is looked at again every TRY_SECONDS until it is over.
function Service:checkPasses(player)
 if not self.live then return false,"off" end
 if player:GetAttribute("DevAll")==false then return false,"dev_level" end -- (Studio's level account has no passes)
 if not player.Parent or not self.profiles:view(player) or self:_onTest(player) then
  if player.Parent and self.tried[player] then self:_lookAgain(player) end -- (on the test account: the real one's try still has to end)
  return false,"profile_unavailable"
 end
 local allChecked,again=true,false
 for _,offer in ipairs(self.catalog.offers) do
  if offer.kind=="pass" and offer.productID then
   local ok,pass=pcall(function()return self.marketplace:GetPassOwnershipAsync(player,offer.productID)end)
   ok=ok and type(pass)=="table"
   local owned=ok and pass.Owned==true
   local entry=player.Parent and not self:_onTest(player) and self.profiles.entries[player]
   if entry and entry.profile then
    local resource,was=Rules.resource(offer),self:trying(player,offer.productID)
    local try=ok and pass.Active==true and not owned
    -- Bought during the try: the 2x stays on until the pass is in the save. An error gives nothing, but is asked again.
    local keep=try or owned and was and not entry.profile.Data.boosts[resource=="xp" and "permanentXP" or "permanentPaper"]
    if keep or was then self.profiles.service:setTrial(entry.account,resource,keep==true) end
    if keep then self.tried[player]=true end
    again=again or keep or not ok and self.tried[player]
   end
   if not ok then
    allChecked=false;warn("Pass ownership check failed: "..tostring(offer.key))
   elseif owned==true then
    -- The ownership call yields. Read again in case this session ended or another check granted it.
    local view=player.Parent and not self:_onTest(player) and self.profiles:view(player)
    if view and not Rules.owned(offer,view.boosts) then
     if not self.profiles:enqueue(player,{kind="passGrant",resource=Rules.resource(offer)}) then
      allChecked=false;warn("Pass grant could not be queued: "..tostring(offer.key))
     end
    elseif not view then allChecked=false end
   end
  end
 end
 if not again then self.tried[player]=nil end
 if again then self:_lookAgain(player) end
 return allChecked,allChecked and "checked" or "pass_unavailable"
end

function Service:prompt(player,key)
 if not self.live then return false,"off" end
 local deal=type(key)=="string" and key:match("^deal:(.+)$") -- a weekly deal, named by its look
 if deal then
  if not (self.deals and self.deals:has(deal)) then return false,"deal_over" end
  key=DealRules.key(deal)
 end
 local offer=type(key)=="string" and self.catalog.byKey[key]
 if not offer or (offer.benefit=="look_deal" and not deal) then return false,"unknown_offer" end
 if not offer.enabled then return false,"disabled" end
 if not offer.productID then return false,"unmapped" end
 local view=player.Parent and self.profiles:view(player)
 if not view then return false,"profile_unavailable" end
 if self:_onTest(player) then return false,"test_account" end
 -- ponytail: a save holds 1,000 receipts; stop selling 10 short so buys already in Roblox's box can still be saved.
 -- Ceiling: a player near 1,000 buys can't buy more (the saving page's upgrade path).
 local receipts=0;for _ in pairs(view.receiptIds) do receipts+=1 end
 if receipts>=MAX_RECEIPTS-10 then return false,"receipt_cap" end
 local base=Rules.giftBase(key)
 if base then
  local gift=self.gifts[player]
  if not gift or gift.key~=base or self.now()-gift.at>=3600 then return false,"gift_unchecked" end
 end
 if offer.benefit=="starter_pack" and Rules.starterPackEnds(view,self.unix())==0 then return false,"starter_pack_ended" end
 if offer.benefit=="chest_stock" or offer.benefit=="starter_pack" then
  local entry=self.profiles.entries[player]
  if not entry or not self.profiles.service:chestPaperAllowed(entry.account,player) then return false,"chest_paper_unavailable" end
 end
 -- An exact look is Robux only (docs/decisions/2026-12-05-looks-robux-or-chests-emotes-earned.md).
 if offer.benefit=="look_unlock" and Rules.owned(offer,view.boosts,view) then return false,"owned" end
 if deal then
  if LooksRules.owns(view,deal) then return false,"owned" end
  -- One already paid and not here yet: its receipt reads the remembered look, so nothing may replace it.
  local waits=self.dealWaits[player]
  if waits and waits[key] then return false,"deal_busy" end
  if not self.deals:remember(player.UserId,key,deal) or not player.Parent then return false,"deal_unsaved" end
 end
 if offer.benefit=="paper_jar" and view.paperJarMilli<EconomyConfig.paper_jar.min_break_paper*1000 then return false,"jar_low" end
 -- A streak save is sold only while exactly that many paid days wait on the daily gift's answer.
 if offer.benefit=="streak_save" and (Rules.giftSaveCost(view.dailyGift,Rules.giftToday(view.dailyGift,self.unix(),player:GetAttribute("DayOffset"))))~=offer.amount then return false,"no_streak_save" end
 if offer.benefit=="part_unlock" and view.ownership[offer.catalogID]==true then return false,"owned" end
 if offer.benefit=="unfold" and next(view.upgrades)==nil then return false,"nothing_used" end
 if offer.benefit=="upgrade_token" and not Upgrades.room(view,self.parts,player:GetAttribute("Level") or 1) then return false,"all_mint" end
 -- Above your level a part costs the part plus a skip (CommerceRules.partRobux): its "+ skip n levels" product, the
 -- last one for anything farther. Never sold at the part's own price there.
 local productID=offer.productID
 -- (eight is enough: the Paperclip has 8 since it moved to level 11, and the screen shows the price of the one it sells)
 local away=offer.benefit=="part_unlock" and self.parts:get(offer.catalogID).min_level-(player:GetAttribute("Level") or 1) or 0
 if away>0 then
  productID=offer.skipIDs and offer.skipIDs[math.min(away,#offer.skipIDs)]
  if not productID or (away>#offer.skipIDs and #offer.skipIDs<8) then return false,"skip_unmapped" end
 end
 if offer.benefit=="emote_unlock" and Rules.owned(offer,view.boosts,view) then return false,"owned" end
 if Rules.owned(offer,view.boosts) then return false,"owned" end
 local ok=pcall(function()
  if offer.kind=="pass" then self.marketplace:PromptGamePassPurchase(player,offer.productID)
  else self.marketplace:PromptProductPurchase(player,productID) end
 end)
 if ok then pcall(Telemetry.robuxBox,player,deal and "deal_"..deal or key,"Shown") end
 return ok,ok and "prompted" or "marketplace_error"
end
-- Roblox's box closed (Telemetry's RobuxBox: bought or cancelled). Analytics only: receipts grant, never this.
function Service:boxClosed(player,productID,purchased)
 local offer=self.catalog.byID[productID]
 local key=offer and offer.key
 if offer and offer.benefit=="look_deal" then
  if purchased then self.dealWaits[player]=self.dealWaits[player] or {};self.dealWaits[player][key]=true end
  local picks=self.deals and self.deals.picks[player.UserId]
  if picks and picks[key] then key="deal_"..picks[key] end
 end
 if offer then pcall(Telemetry.robuxBox,player,key,purchased and "Bought" or "Cancelled") end
end
return Service
