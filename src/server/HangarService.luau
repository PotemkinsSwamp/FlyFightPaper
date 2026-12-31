local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Root=game.ReplicatedStorage.FlyFightPaper
local Schema=require(Root.Shared.ProfileSchema)
local Economy=require(Root.Shared.EconomyRules)
local Missions=require(Root.Shared.Missions)
local Looks=require(Root.Shared.LooksRules)
local Upgrades=require(Root.Shared.PartUpgrades)
local Emotes=require(Root.Shared.EmoteRules)
local Commerce=require(Root.Generated.Commerce)
local EconomyConfig=require(Root.Generated.Economy)
local MOST_BOOSTS=20 -- started by one "Use all now"; the rest stay kept
local JAR_LOW=("Your Paper jar breaks at %s Paper. Play a match to fill it."):format((tostring(EconomyConfig.paper_jar.min_break_paper):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")))
-- Why Roblox's box didn't open (the owner's test account: ProfileRuntime:testAccount).
local DEAL_SAYS={deal_over="That deal has ended.",deal_busy="Your last deal is still on its way.",deal_unsaved="Try again in a moment."}
local function shopClosed(player)
 return player:GetAttribute("TestAccount") and "No Robux buys on the test account." or "Shop is closed for now."
end
local CommerceRules=require(Root.Shared.CommerceRules)
local Playtime=require(Root.Shared.PlaytimeRules)
local Telemetry=require(script.Parent.Telemetry)
local Codes=require(script.Parent.Codes)
local Testers=require(script.Parent.Testers)
local PresetCount=require(Root.Generated.Gameplay).menus.saved_loadouts
local Service={};Service.__index=Service
function Service.new(flight,profiles,commerce,deps)
 deps=deps or {}
 local self=setmetatable({wanted=setmetatable({},{__mode="k"}),flight=flight,profiles=profiles,commerce=commerce,catalog=flight.catalog,unix=deps.unix or os.time,
  now=deps.now or os.clock,users=deps.users or game:GetService("UserService"),giftClaims=setmetatable({},{__mode="k"}),giftChecks=setmetatable({},{__mode="k"})},Service)
 if commerce then commerce.onToken=function(player) self:useWanted(player) end end
 return self
end
-- The plane at the desk or in the Range takes the change at once; one in the air has it on its next plane.
function Service:refit(player)
 local p=self.flight.pilots[player]
 if not p or p.kind=="bot" or not p.model or self.flight:swapAtDesk(p) then return end
 local desk=p.model:GetAttribute("State")=="DESK"
 if not p.serviceBusy and (p.pin or desk) then self.flight:refold(p,p.loadout,not p.pin) end
end
function Service:upgrade(player,part,way,how)
 self:enqueue(player,{kind="upgradePart",part=part,way=way,how=how},function(ok,result)
  if ok then self:refit(player) end
  self:message(player,ok and self.catalog:get(part).name..(result.count%Upgrades.BAR==0 and " is "..Upgrades.CONDITIONS[result.count//Upgrades.BAR+1].." now."
    or string.format(": %d of %d to %s.",result.count%Upgrades.BAR,Upgrades.BAR,Upgrades.CONDITIONS[result.count//Upgrades.BAR+2]))
   or result=="part_mint" and "That part is Mint already." or result=="no_token" and "No tokens left."
   or result=="insufficient_paper" and "You need more Paper." or result=="level_locked" and "Reach the required level first, or use a token."
   or "That upgrade could not be saved. Try again shortly.")
 end)
end
-- A token bought for one upgrade goes on it the moment it arrives; unless it no longer can, then it waits with the others.
function Service:useWanted(player)
 local want=self.wanted[player];self.wanted[player]=nil
 local profile=want and self.profiles:view(player)
 if profile and not Upgrades.refuses(profile,self.catalog,Economy.levelForXP(profile.xpMilli),want.part,want.way,"token") then self:upgrade(player,want.part,want.way,"token")
 else self:message(player,"Your upgrade token is here.") end
end
-- Roblox's box for a token or an Unfold. Until the products are on Roblox, a practice buy in Studio.
function Service:buyUpgrade(player,key,after)
 if not self.commerce then return end
 local ok,why=self.commerce:prompt(player,key)
 if ok then return end
 if (why=="disabled" or why=="unmapped") and Run:IsStudio() and self.profiles.mock==true then
  self:enqueue(player,key=="unfold" and {kind="unfold",paid=true} or {kind="upgradeToken"},after)
 else self:message(player,why=="all_mint" and "Every part would be Mint already." or why=="nothing_used" and "No upgrades to take back." or shopClosed(player)) end
end
-- Every answer to a click also sends the fresh profile (Alan 2026-11-14: after Buy the screen waited for the 3-second
-- refresh, then redrew). onAnswer: RoundRuntime's sendProfile.
function Service:message(player,text)
 -- MenuAnswer: the same words with a count in front, so it changes every time. The same sentence twice in a row is
 -- no change to MenuMessage, so a screen waiting for its answer never got the second one (PickOne, Save & fly, Claim).
 self.answers=(self.answers or 0)+1
 player:SetAttribute("MenuMessage",text);player:SetAttribute("MenuAnswer",self.answers.."\n"..text)
 if self.onAnswer then self.onAnswer(player) end
end
function Service:giftSelf()
 return Run:IsStudio() and self.profiles.mock==true and workspace:GetAttribute("DevGiftSelf")==true
end
function Service:giftCheck(player,friend)
 if not CommerceRules.positiveInteger(friend) then return nil end
 local state=self.giftChecks[player]
 if not state then state={results={}};self.giftChecks[player]=state end
 local now=self.now()
 for id,check in pairs(state.results) do if now-check.at>120 then state.results[id]=nil end end
 local result={id=friend,status="error",waiting=0,ownsXP=false,ownsPaper=false}
 local function finish(status)
  -- n: a new answer always changes the attribute (the client waits for that change). A busy answer never replaces a good one.
  state.n=(state.n or 0)+1;result.status,result.n=status,state.n
  if status~="busy" then state.results[friend]={at=self.now(),result=result} end
  player:SetAttribute("GiftCheck",Http:JSONEncode(result));return result
 end
 if state.checking or (state.at and now-state.at<2) then return finish("busy") end
 state.at=now
 state.checking=true
 local ok,status=pcall(function()
  if not self.profiles:view(player) or not self.profiles.store or (self.profiles.giftsReady and not self.profiles:giftsReady()) then return "busy" end
  if player.UserId==friend and not self:giftSelf() then return "self" end
  if not (player.UserId==friend and self:giftSelf()) and not player:IsFriendsWith(friend) then return "not_friend" end
  local view=self.profiles.store:GetAsync("Player_"..friend)
  if not view then return "not_played" end
  result.ownsXP=view.Data.boosts.permanentXP==true;result.ownsPaper=view.Data.boosts.permanentPaper==true
  for _,update in ipairs(view.global_updates) do
   local message=type(update)=="table" and update[#update]
   if type(message)=="table" and message.kind=="gift" then result.waiting+=1 end
  end
  return result.waiting>=10 and "full" or "ok"
 end)
 state.checking=false
 return finish(ok and status or "error")
end
function Service:giftName(friend)
 local ok,infos=pcall(function()return self.users:GetUserInfosByUserIdsAsync({friend})end)
 local name=ok and type(infos)=="table" and infos[1] and infos[1].DisplayName
 return type(name)=="string" and #name>0 and name or "Your friend"
end
function Service:buyGift(player,value)
 if type(value)~="table" or not CommerceRules.giftable(value.key) then self:message(player,"That can't be gifted.");return end
 local friend,key=value.friend,value.key
 if not CommerceRules.positiveInteger(friend) then self:message(player,"Gifts are busy. Try again shortly.");return end
 local state=self.giftChecks[player];local check=state and state.results[friend]
 local result=check and self.now()-check.at<=120 and check.result or self:giftCheck(player,friend)
 local status=result and result.status or "error"
 if friend==player.UserId and not self:giftSelf() then status="self" end
 local name=self:giftName(friend)
 if status~="ok" then
  self:message(player,status=="not_played" and name.." hasn't played yet. Invite them first!"
   or status=="full" and name.." has 10 gifts waiting! Try again after they play."
   or (status=="not_friend" or status=="self") and "You can only send gifts to friends."
   or "Gifts are busy. Try again shortly.");return
 end
 local grant=CommerceRules.giftGrant(key)
 if grant.kind=="boostIntent" and (grant.resource=="xp" and result.ownsXP or grant.resource=="paper" and result.ownsPaper) then
  self:message(player,name.." already has 2x "..(grant.resource=="xp" and "XP" or "Paper").." forever.");return
 end
 if not self.profiles:view(player) or (self.profiles.giftsReady and not self.profiles:giftsReady()) then self:message(player,"Gifts are busy. Try again shortly.");return end
 if Run:IsStudio() and self.profiles.mock==true and Commerce.mode=="mock" and Commerce.live_sales_authorized==false then
  local id="mock:"..Http:GenerateGUID(false)
  local ok,sent=pcall(function()return self.profiles.store:MessageAsync("Player_"..friend,{kind="gift",giftId=id,from=player.UserId,fromName=player.DisplayName,key=key})end)
  if not ok or not sent then self:message(player,"Gifts are busy. Try again shortly.");return end
  if not self.profiles:enqueue(player,{kind="receipt",receiptId=id,grant={kind="giftSent"}},nil,function(applied)
   self:message(player,applied and "Sent! (practice gift, no real purchase)" or "Gifts are busy. Try again shortly.")
  end) then self:message(player,"Gifts are busy. Try again shortly.") end
 elseif self.commerce then
  self.commerce:rememberGift(player,friend,name,key)
  if not self.commerce:prompt(player,"gift_"..key) then self:message(player,shopClosed(player)) end
 else self:message(player,"Shop is closed for now.") end
end
-- Player-typed names go through Roblox's text filter (shown only to their owner); a failed filter keeps the fallback.
local NAME_MAX=20
local function filtered(player,name,fallback)
 if type(name)~="string" or name=="" or not utf8.len(name) or utf8.len(name)>NAME_MAX or name:find("%c") then return fallback end
 local ok,text=pcall(function() return game:GetService("TextService"):FilterStringAsync(name,player.UserId):GetNonChatStringForUserAsync(player.UserId) end)
 return ok and text~="" and text or fallback
end
local function slotOf(value) return type(value)=="table" and type(value.slot)=="number" and value.slot%1==0 and value.slot>=1 and value.slot<=PresetCount end
-- The picked build is the one the next pit stop or fresh plane flies; picking one ends a Studio test build.
function Service:select(player,slot)
 player:SetAttribute("SelectedPreset",slot);player:SetAttribute("SelectedClass",nil)
 local p=self.flight.pilots[player]
 if p then p.testLoadout=nil end
end
-- Says what happens to the plane just picked, swapping it onto the desk when that's free.
function Service:picked(player,name)
 local p=self.flight.pilots[player]
 if p and self.flight:swapAtDesk(p) then self:message(player,name.." is on your desk.")
 elseif p and p.model:GetAttribute("State")=="DESTROYED" then self:message(player,name.." is your next plane.")
 elseif p then self:message(player,name.." picked. Fly it from Pit stop at your desk.")
 else self:message(player,name.." picked for your next flight.") end
end
function Service:enqueue(player,input,callback)
 if not self.profiles:enqueue(player,input,nil,callback) then self:message(player,"Saving is busy. Try again shortly.") end
end
-- The shop's Codes page. The answer goes to that page only (CodeReply: a count, then the words, as MenuAnswer).
function Service:useCode(player,text,profile)
 local function reply(words)
  self.answers=(self.answers or 0)+1
  player:SetAttribute("CodeReply",self.answers.."\n"..words)
 end
 local crew=player:GetAttribute("Dev")==true or player:GetAttribute("TestAccount")~=nil or Testers.has(player) or Testers.creator(player)
 local used=type(profile.extensions)=="table" and profile.extensions.code
 local code,why=Codes.check(player,text,used,not crew,self.unix())
 if not code then reply(why);return end
 if not self.profiles:enqueue(player,{kind="codeGift",code=code},nil,function(ok,result)
  if ok and result.given then
   reply("Code used! Your gifts are here.") -- (the client offers the chest at these words: MenuController)
   if self.onAnswer then self.onAnswer(player) end
   local matches=profile.statistics.matches
   if not crew then Telemetry.event(player,"CodeUsed",1,"Code - "..code,"Player - "..(matches==0 and "new" or matches<=3 and "1 to 3 matches" or "4 matches or more")) end
  else reply(ok and "You've already gotten your creator code gift." or "That didn't work. Try again soon.") end
 end) then reply("That didn't work. Try again soon.") end
end
function Service:doubleMatch(player,match)
 if player:GetAttribute("TestAccount") then self:message(player,shopClosed(player));return end
 if player:GetAttribute("MatchDoubled")==match.matchId then self:message(player,"You already doubled this match.");return end
 local price=CommerceRules.matchDoublePrice(match.paper);if not price then return end
 local key="match_double_"..price
 local lock={kind="doubleLock",key=key,matchId=match.matchId,paper=match.paper,xp=match.xp}
 if Run:IsStudio() and self.profiles.mock==true and Commerce.mode=="mock" and Commerce.live_sales_authorized==false then
  player:SetAttribute("MatchDoubled",match.matchId)
  local function completed(ok)
   if not ok then player:SetAttribute("MatchDoubled",nil) end
   self:message(player,ok and "Development simulation complete. No real purchase." or "Development simulation failed.")
  end
  if not self.profiles:enqueue(player,lock,nil,function(ok)
   if not ok then completed(false);return end
   if not self.profiles:enqueue(player,{kind="matchDouble",key=key},nil,completed) then completed(false) end
  end) then completed(false) end
 elseif self.commerce then
  local function locked(ok)
   if not ok then self:message(player,"Saving is busy. Try again shortly.");return end
   if not self.commerce:prompt(player,key) then self:message(player,shopClosed(player)) end
  end
  if not self.profiles:enqueue(player,lock,nil,locked) then locked(false) end
 else self:message(player,"Shop is closed for now.") end
end
local function missionSlot(value)
 if type(value)~="table" or getmetatable(value)~=nil or not Missions.validSlot(value.list,value.index) then return false end
 for field in pairs(value) do if field~="list" and field~="index" then return false end end
 return true
end
local function missionRewardText(reward)
 local units={}
 if reward.paper then table.insert(units,"+"..reward.paper.." Paper") end
 if reward.xp then table.insert(units,"+"..reward.xp.." XP") end
 local chest=reward.sticker and "Sticker chest" or reward.blue_ribbon and "Blue Ribbon chest"
 if chest then
  table.insert(units,chest)
  return "Claimed: "..table.concat(units,", ").."!"
 end
 return "Claimed: "..table.concat(units,", ")
end

local giftEmpty="Today's gift is already open. Back tomorrow!"
local function claimedText(rewards)
 local paper,seconds,chests=0,{xp=0,paper=0},{}
 for _,reward in ipairs(rewards) do
  paper+=reward.paper or 0
  if reward.resource then seconds[reward.resource]+=reward.seconds end
  if reward.chest then chests[reward.chest]=(chests[reward.chest] or 0)+1 end
 end
 if #rewards==1 and rewards[1].chest then
  return Looks.chest(rewards[1].chest).name.." earned! Open it under Chests."
 end
 local parts={}
 if paper>0 then table.insert(parts,"+"..paper.." Paper") end
 for _,resource in {"xp","paper"} do
  if seconds[resource]>0 then
   table.insert(parts,seconds[resource]//60 .." minutes of 2x "..(resource=="xp" and "XP" or "Paper"))
  end
 end
 for _,chest in ipairs(Looks.config().chests) do
  local n=chests[chest.id]
  if n then
   local name=CommerceRules.giftWords({chest=chest.id}):sub(3)
   table.insert(parts,(n>1 and n.." x " or "")..name)
  end
 end
 return (#rewards==1 and "Gift claimed: " or "Gifts claimed: ")..table.concat(parts,", ").."."
end

function Service:claimGifts(player,day,session)
 if self.giftClaims[player] then return end
 self.giftClaims[player]=true
 local function finish(message)
  self.giftClaims[player]=nil
  self:message(player,message)
 end
 local busy="Saving is busy. Try again shortly."
 local function afterArrival(ok)
  if not ok then finish("That didn't work. Try again shortly.");return end
  -- The arrival callback is deferred. A test-account switch can replace the active profile in between.
  local view=self.profiles:view(player)
  if not view or view.lease.nonce~=session then finish(busy);return end
  local count=math.min(CommerceRules.giftWaiting(view.dailyGift),60)
  local remaining=count
  if remaining==0 then finish(giftEmpty);return end
  local rewards,failure={},nil
  local function answered(paid,result)
   if paid then table.insert(rewards,result)
   else failure=result=="nothing_waiting" and giftEmpty or result=="busy" and busy or "That didn't work. Try again shortly." end
   remaining-=1
   if remaining==0 then
    local message=#rewards>0 and claimedText(rewards) or ""
    if failure then message=message..(message~="" and " " or "")..failure end
    finish(message)
   end
  end
  for _=1,count do
   if not self.profiles:enqueue(player,{kind="dailyGift",day=day,claim=true},nil,answered) then answered(false,"busy") end
  end
 end
 if not self.profiles:enqueue(player,{kind="dailyGift",day=day,played=true},nil,afterArrival) then finish(busy) end
end

local REFUSALS={savePreset="Loadout could not be saved.",saveRangePreset="Loadout could not be saved.",settings="Settings could not be saved.",
 claimDailyGift="That didn't work. Try again shortly.",takePlaytime="That prize could not be taken. Try again shortly."}
function Service:handle(player,action,value)
 -- The shop funnel's "Pressed Buy" (Telemetry: counted only inside a shop visit).
 if action=="purchasePart" or action=="buyProduct" or action=="buyGift" or action=="openChest" and type(value)=="table" and value.source=="paper" then Telemetry.shopStep(player,3) end
 if action=="giftCheck" then self:giftCheck(player,value);return end
 if action=="buyGift" then self:buyGift(player,value);return end
 if action=="giftSeen" then self.profiles:giftSeen(player,value);return end
 local profile=self.profiles:view(player);if not profile then return end
 -- Studio only (Dev > Account > "Refuse next", devRefuse below): the next save, gift claim or prize is refused in the
 -- server's own words, to see where each screen says them. Nothing else sets DevRefuse.
 if REFUSALS[action] and self.refuse==player then self.refuse=nil;player:SetAttribute("DevRefuse",nil);self:message(player,REFUSALS[action]);return end
 if action=="selectPreset" then
  if type(value)~="number" or value%1~=0 or value<1 or value>PresetCount then return end
  self:select(player,value)
  self:picked(player,"Loadout "..value)
 elseif action=="selectClass" then
  local class=self.catalog:classById(value)
  if not class then return end
  if not self.catalog:classLoadout(value,Economy.levelForXP(profile.xpMilli)) then self:message(player,class.name.." opens at level "..class.min_level..".");return end
  player:SetAttribute("SelectedClass",value)
  local p=self.flight.pilots[player]
  if p then p.testLoadout=nil end
  self:picked(player,class.name)
 elseif action=="savePreset" then
  if not slotOf(value) then return end
  local candidate=Schema.copy(profile);local preset=Schema.copy({name=profile.presets[value.slot].name,loadout=value.loadout}) -- renaming is its own action
  if not candidate or not preset then return end
  candidate.presets[value.slot]=preset
  local _,reason=self.catalog:validateLoadout(preset.loadout,profile.ownership,Economy.levelForXP(profile.xpMilli))
  if reason=="two weapon types per plane" then self:message(player,"Two weapon types per plane: one for left click, one for right click.");return end
  if not Schema.validate(candidate,self.catalog) then self:message(player,Run:IsStudio() and "Not saved: saving keeps only parts you own at your level. Use Fly this build to test any parts." or "Build refused. Check ownership, level, capacity and mount types.");return end
  self:enqueue(player,{kind="preset",slot=value.slot,name=preset.name,loadout=preset.loadout},function(ok)
   if not ok then self:message(player,"Loadout could not be saved.");return end
   self:select(player,value.slot)
   local p=self.flight.pilots[player]
   local atDesk=p and p.model and p.model:GetAttribute("State")=="DESK"
   -- The mechanic bolted a gun on at the workbench (HangarBench): on the plane now, its health and wear as they are.
   if value.bolt==true and atDesk and not p.serviceBusy then self.flight:refold(p,Schema.copy(preset.loadout),true);return end
   if p and self.flight:swapAtDesk(p) then self:message(player,"Saved. It's on your desk.")
   elseif value.fly==true and atDesk and self.flight.onService then self:message(player,"Saved. Folding it at your desk.");self.flight.onService(p,"refold")
   else self:message(player,not p and "Saved. You fly this loadout next." or atDesk and "Saved. Fly it from Pit stop." or "Saved. Land at your desk to fly it.") end
  end)
 elseif action=="saveRangePreset" then
  -- The Range's own builds (TUTORIAL-PLAN "Range loadouts"): any part, still a legal plane; saving swaps your plane
  -- there at once.
  if not slotOf(value) or not profile.rangePresets then return end
  local loadout=Schema.copy(value.loadout)
  local ok,reason
  if loadout then ok,reason=self.catalog:validateLoadout(loadout,nil,1000000000) end
  if not ok then self:message(player,reason=="two weapon types per plane" and "Two weapon types per plane: one for left click, one for right click." or "That plane can't be built. Check capacity and mount types.");return end
  self:enqueue(player,{kind="rangePreset",slot=value.slot,name=profile.rangePresets[value.slot].name,loadout=loadout},function(saved)
   if not saved then self:message(player,"Loadout could not be saved.");return end
   local level=Economy.levelForXP(profile.xpMilli)
   pcall(Telemetry.tried,player,loadout,function(id) return self.catalog:owns(profile.ownership,id,level) end)
   local p=self.flight.pilots[player]
   if p and p.pin then
    player:SetAttribute("RangeSlot",value.slot);self.flight:refold(p,loadout)
    self:enqueue(player,{kind="rangeSlot",slot=value.slot})
    self:message(player,"Saved. You're flying it now.")
   else self:message(player,"Saved.") end
  end)
 elseif action=="renamePreset" then
  if not slotOf(value) then return end
  local list=value.range==true and profile.rangePresets or profile.presets
  local entry=list and list[value.slot]
  local name=entry and filtered(player,value.name,nil)
  if not name then self:message(player,"Names are 1 to "..NAME_MAX.." letters.");return end
  self:enqueue(player,{kind=value.range==true and "rangePreset" or "preset",slot=value.slot,name=name,loadout=entry.loadout},function(saved)
   self:message(player,saved and ("Renamed to "..name..".") or "Name could not be saved.")
  end)
 elseif action=="upgradePart" or action=="buyUpgrade" then
  if type(value)~="table" or type(value.part)~="string" then return end
  local how=action=="upgradePart" and value.how=="paper" and "paper" or "token"
  local why=Upgrades.refuses(profile,self.catalog,Economy.levelForXP(profile.xpMilli),value.part,value.way,how)
  if why=="unknown_part" or why=="invalid_upgrade" then return end
  if action=="buyUpgrade" and why=="no_token" then
   self.wanted[player]={part=value.part,way=value.way}
   self:buyUpgrade(player,"upgrade_token",function(ok) if ok then self:useWanted(player) end end)
  else self:upgrade(player,value.part,value.way,how) end
 elseif action=="unfold" then
  -- Every upgrade back (Alan 2026-12-25): in the Hangar, never in a match. value "robux": Roblox's box instead of Paper.
  local p=self.flight.pilots[player]
  if p and not p.pin then self:message(player,"Unfold in the Hangar, between matches.");return end
  local function done(ok,result)
   if ok then self:refit(player) end
   self:message(player,ok and "Every part is Crumpled again. You got it all back." or result=="insufficient_paper" and "You need more Paper."
    or result=="nothing_used" and "No upgrades to take back." or "That didn't work. Try again shortly.")
  end
  if value=="robux" then self:buyUpgrade(player,"unfold",done) else self:enqueue(player,{kind="unfold"},done) end
 elseif action=="purchasePart" then
  if type(value)~="string" or not self.catalog:get(value) then return end
  local legal,reason=Economy.validateEquipmentPurchase(Schema.economicView(profile),self.catalog,value,"preview")
  if not legal then
   if reason.code=="insufficient_paper" then Telemetry.paperShort(player,"part "..value,self.catalog:get(value).paper_price-profile.paperMilli/Economy.MILLI) end
   self:message(player,reason.code=="level_locked" and "Reach the required level first." or "You need more Paper.");return
  end
  self:enqueue(player,{kind="equipmentPurchase",catalogID=value},function(ok)
   self:message(player,ok and "Part unlocked. You can use it on every legal mount." or "Part purchase was not completed.")
  end)
 elseif action=="openChest" then
  if type(value)~="table" or type(value.chest)~="string" or not Looks.chest(value.chest) or not Schema.integer(value.opened) then return end
  if value.source~="earned" and value.source~="paper" and value.source~="paidStock" then return end
  for key in pairs(value) do if key~="chest" and key~="opened" and key~="source" then return end end
  self:enqueue(player,{kind="openChest",chest=value.chest,opened=value.opened,source=value.source},function(ok,result)
   if ok and result and result.type=="ChestOpened" then
    -- (no words: the prize's own sheet says it, and a line on the page behind gave it away before the chest popped)
    if self.onAnswer then self.onAnswer(player) end -- (the new save at once: the chest waits for it)
    -- Opened the chest a friend's invite brought (Alan 2026-11-30): that friend's thank-you chest (RoundRuntime wires `reward`).
    if value.source=="earned" and self.firstMinutes then self.firstMinutes(player,8) end
    if result.thank and self.reward and not player:GetAttribute("TestAccount") then self.reward(result.thank,"invite:thanks:"..player.UserId,{kind="inviteReward",friend=player.UserId}) end
   elseif result=="stale_chest" then
    if self.onAnswer then self.onAnswer(player) end
   else
    if result=="insufficient_paper" then Telemetry.paperShort(player,"chest "..value.chest,Looks.chest(value.chest).cost-profile.paperMilli/Economy.MILLI) end
    local reasons={no_paid_chest="You have no purchased chest of this kind.",no_earned_chest="You have no earned chest of this kind.",insufficient_paper="You need more Paper.",
     chest_paper_unavailable="You can earn this chest by playing matches."}
    self:message(player,reasons[result] or "The chest could not open. Try again.")
   end
  end)
 elseif action=="buyLook" then
  if type(value)~="string" or #value>160 then return end
  local item=Looks.item(value)
  if Looks.owns(profile,value) then self:message(player,"You already own it.")
  elseif not item then self:message(player,"That can't be bought.")
  elseif item.kind=="trail" and not item.sold then self:message(player,"That trail comes with its skin.")
  else self:message(player,"Find that look in treasure chests.") end
 elseif action=="wearLook" then
  if type(value)~="table" or getmetatable(value)~=nil then return end
  local skinID,trailID,operation
  if value.kind~=nil then
   if (value.kind~="skin" and value.kind~="trail") or type(value.id)~="string" or #value.id>160 then return end
   for field in pairs(value) do if field~="kind" and field~="id" and field~="planes" then return end end
   if value.kind=="skin" then skinID=value.id else trailID=value.id end
   operation={kind="lookWear",slot=value.kind,lookID=value.id}
  else
   if type(value.skin)~="string" or #value.skin>160 or type(value.trail)~="string" or #value.trail>160 then return end
   for field in pairs(value) do if field~="skin" and field~="trail" and field~="planes" then return end end
   skinID,trailID=value.skin,value.trail
   operation={kind="lookWear",skinID=skinID,trailID=trailID}
  end
  -- planes: the planes it goes on (LooksRules.plane keys): the one open in the Hangar, or those ticked for a chest prize.
  local planes=value.planes
  if type(planes)~="table" or getmetatable(planes)~=nil or #planes==0 or #planes>3*PresetCount then return end
  for key,plane in pairs(planes) do
   local kind,which=Looks.plane(plane)
   if type(key)~="number" or not kind or (kind=="class" and not self.catalog:classById(which)) or (kind~="class" and which>PresetCount) then return end
  end
  planes=table.clone(planes);operation.planes=planes
  if not Looks.wear(Schema.economicView(profile),planes,skinID,trailID,"preview") then self:message(player,"You don't own that yet.");return end
  self:enqueue(player,operation,function(ok,result)
   if not ok then self:message(player,"Could not save that look. Try again.");return end
   if Run:IsStudio() then player:SetAttribute("DevSkin",nil) end
   -- The plane being flown changes at once when it is one of them.
   local p=self.flight.pilots[player]
   if p and (p.lookKey==nil or table.find(planes,p.lookKey)) then
    if skinID=="" then skinID=Looks.flown(nil,p.lookKey) end -- (taken off a preset: its own paint is under it)
    self.flight:wear(p,if skinID==nil then p.skin elseif skinID~="" then skinID else nil,if trailID==nil then p.trail elseif trailID~="" then trailID else nil)
   end
   if self.onAnswer then self.onAnswer(player) end
  end)
 elseif action=="buyEmote" then
  if type(value)~="string" or #value>128 then return end
  if not Emotes.get(value) then self:message(player,"That can't be bought.")
  elseif not Emotes.price(value) or Emotes.owns(profile.emotes,value) then self:message(player,"You already own it.")
  else self:message(player,"Emotes are bought with Robux.") end
 elseif action=="wearEmote" then
  if type(value)~="string" or #value>128 then return end
  if not Emotes.wear(profile.emotes,value) then self:message(player,"You don't own that yet.");return end
  self:enqueue(player,{kind="emoteWear",emoteID=value},function(ok,result)
   if not ok then
    self:message(player,(result=="unknown" or result=="not_owned") and "You don't own that yet." or "Could not save that emote. Try again.")
   elseif self.onAnswer then self.onAnswer(player) end
  end)
 elseif action=="settings" then
  local settings,why=Schema.copy(value);local candidate=Schema.copy(profile);local valid=settings and candidate
  if type(settings)=="table" then settings.testAccount=profile.settings.testAccount end -- (the server's own note: ProfileRuntime:testAccount)
  if valid then candidate.settings=settings;valid,why=Schema.validate(candidate,self.catalog) end
  if not valid then warn("Settings refused for player "..player.UserId..": "..tostring(why));self:message(player,"Settings could not be saved.");return end
  self:enqueue(player,{kind="settings",settings=settings},function(saved)
   if not saved then self:message(player,"Settings could not be saved.");return end
   -- Telemetry: which settings players change (a default worth changing). Keys come from the schema-checked save.
   for key,new in pairs(settings) do if profile.settings and profile.settings[key]~=new and type(new)~="table" then pcall(Telemetry.event,player,"SettingChanged",1,"Setting - "..key,"To - "..(type(new)=="number" and ("%.1f"):format(new) or tostring(new))) end end
  end)
 elseif action=="missionClaim" or action=="missionSwap" then
  if not missionSlot(value) then return end
  self:enqueue(player,{kind=action,list=value.list,index=value.index},function(ok,result,details)
   local message
   if ok then
    if result.type=="MissionClaimed" then message=missionRewardText(result.reward)
    elseif result.type=="MissionSwapped" then message="Mission swapped."
    else message="Mission action already applied." end
   elseif result=="not_enough_paper" and details then message="Need "..details.shortfall.." more Paper to swap."
   elseif result=="not_claimable" then message="Not finished yet."
   elseif result=="not_swappable" then message="Finished missions can't be swapped."
   elseif result=="swap_limit" then message="You've used all your swaps for this list."
   elseif result=="invalid_mission" then message="That mission is unavailable."
   else message="Mission action could not be completed. Try again shortly." end
   self:message(player,message)
  end)
 elseif action=="missionClaimAll" and value==nil then
  -- Claim all (Alan 2026-12-18): one ordinary claim for each finished goal that pays at once (Missions.payNow: a goal
  -- with a chest keeps its own Claim!), told to the player as one sum.
  local slots=Missions.payNow(profile.missions)
  local left,paper,xp=#slots,0,0
  for _,slot in slots do
   self:enqueue(player,{kind="missionClaim",list=slot[1],index=slot[2]},function(ok,result)
    if ok and result.type=="MissionClaimed" then paper+=result.reward.paper or 0;xp+=result.reward.xp or 0 end
    left-=1
    if left==0 then
     self:message(player,paper+xp>0 and missionRewardText({paper=paper>0 and paper or nil,xp=xp>0 and xp or nil})
      or "Mission action could not be completed. Try again shortly.")
    end
   end)
  end
 elseif action=="devFinishMissions" and value==nil and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  -- Pressed mid-match: missions finished during the match get the report card's gold star at its end (Alan 2026-11-18),
  -- through "Dev: mission next match"'s path.
  if player:GetAttribute("InMatch") then player:SetAttribute("DevMissionNextMatch",true) end
  self:enqueue(player,{kind="devFinishMissions"},function(ok)
   self:message(player,ok and "Missions ready to claim." or "Missions could not be finished.")
  end)
 elseif action=="devFinishOneDaily" and value==nil and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  self:enqueue(player,{kind="devFinishMissions",one=true},function(ok)
   self:message(player,ok and "One daily mission done." or "No daily mission left to finish.")
  end)
 elseif action=="devCapsule" and (value=="next" or value=="all" or value=="reset") and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  -- Studio only: the beta time capsule's goals (shared/Capsule) without the matches: the next one, all eight, or none.
  self:enqueue(player,{kind="devCapsule",step=value},function() if self.onAnswer then self.onAnswer(player) end end) -- (the box at the desk comes and goes at once)
 elseif action=="devRefuse" and value==nil and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  self.refuse=player;player:SetAttribute("DevRefuse",true) -- (the attribute is for the Dev menu's "(set)")
 elseif action=="devRefold" and value==nil and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  -- Studio only (Dev > Room > "Refold show"): the desk's 3 s refold on the plane as it is, nothing changed or charged,
  -- to watch the plane press flat and spring up (client RefoldShow) without flying out and back first.
  local p=self.flight.pilots[player]
  if p and p.model:GetAttribute("State")=="DESK" and not p.serviceBusy then
   p.serviceBusy=true;p.model:SetAttribute("Service","refold");p.model:SetAttribute("ServiceBusy",true)
   p.model:SetAttribute("Message","Folding your new plane, crease by crease.")
   task.delay(3,function() p.serviceBusy=false;if p.model.Parent then p.model:SetAttribute("Message","Refold done. (Dev: nothing changed.)");p.model:SetAttribute("ServiceBusy",false) end end)
  end
 elseif action=="devMissionNextMatch" and value==nil and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  -- RoundRuntime reads and clears this at the player's next match end: that match finishes one daily mission.
  player:SetAttribute("DevMissionNextMatch",true)
  self:message(player,"Your next match will finish a mission.")
 elseif action=="devTally" and (value==0 or value==1 or value==20) and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  -- Studio only (Alan 2026-12-02: no two hours of matches to try them): +1 tally mark, all 20, or rub them out (0).
  if value==0 then self:enqueue(player,{kind="tally",add=-EconomyConfig.tally.max_marks})
  else for _=1,value==1 and 1 or 10 do self:enqueue(player,{kind="tally",add=value==1 and 1 or 2}) end end
 elseif action=="devWelcomeChest" and value==nil and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  -- Studio only: one more welcome chest every press (the dev menu then plays the moment and its prize).
  self:enqueue(player,{kind="welcomeChest",again=true})
 elseif action=="devNextDay" and (value==nil or value==7) and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  -- Studio only: the game's clock jumps a day (shared/DevClock), for the daily gift, missed days and new missions.
  Root:SetAttribute("DevDays",(Root:GetAttribute("DevDays") or 0)+(value or 1))
  self:message(player,"Studio clock: "..Root:GetAttribute("DevDays").." day(s) ahead.")
 elseif action=="devBoosts" and value==nil and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  for resource,seconds in {xp=900,paper=1800} do
   self:enqueue(player,{kind="boostIntent",resource=resource,action="duration",seconds=seconds},function()if self.onAnswer then self.onAnswer(player) end end)
  end
 elseif action=="devPlaytime" and value==nil and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  -- Studio only: one box's worth of playtime, so the treasure map can be tried without playing for it.
  local day=self.profiles:playtimeMap(player);if not day then return end
  self:enqueue(player,{kind="playtimeAdd",day=day,seconds=EconomyConfig.playtime.box_seconds},function(ok,result)
   if ok and #result.earned>0 then player:SetAttribute("PlaytimeStickers",(player:GetAttribute("PlaytimeStickers") or 0)+#result.earned) end
   self:message(player,ok and "Playtime added." or "Playtime could not be added.")
  end)
 elseif action=="dayOffset" then
  -- The player's own clock against UTC, for the daily gift's day (CommerceRules.giftToday). Once a visit, so moving the
  -- clock back and forth can't earn days: the saved day only ever goes forward, a real day at a time.
  if type(value)~="number" or value~=value or player:GetAttribute("DayOffset") then return end
  player:SetAttribute("DayOffset",math.clamp(math.round(value/900)*900,-12*3600,14*3600))
  if self.onAnswer then self.onAnswer(player) end
 elseif action=="claimDailyGift" then
  if value~="arrive" and value~="claim" and value~="save" and value~="drop" then return end
  local day=CommerceRules.giftToday(profile.dailyGift,self.unix(),player:GetAttribute("DayOffset"))
  if value=="claim" then self:claimGifts(player,day,profile.lease.nonce);return end
  -- A paid save arrives through its receipt. Every save queues today's gift for a later claim.
  local paid=value=="save" and CommerceRules.giftSaveCost(profile.dailyGift,day)
  if paid and paid>0 then
   if Run:IsStudio() and self.profiles.mock==true and Commerce.mode=="mock" and Commerce.live_sales_authorized==false then
    self:enqueue(player,{kind="streakSave",days=paid},function(ok)
     self:message(player,ok and "Development simulation complete. No real purchase." or "Development simulation failed.")
    end)
   elseif not (self.commerce and self.commerce:prompt(player,"streak_save_"..paid)) then self:message(player,shopClosed(player)) end
   return
  end
  self:enqueue(player,{kind="dailyGift",day=day,choice=value~="arrive" and value or nil,played=true},function(ok,result)
   if not ok then
    self:message(player,result=="robux_needed" and "Saving these days takes Robux." or result=="nothing_missed" and "Your streak is safe." or "That didn't work. Try again shortly.")
   elseif value=="arrive" then
    if self.onAnswer then self.onAnswer(player) end
   else
    self:message(player,"Your gifts are waiting. Press Claim to open them.")
   end
  end)
 elseif action=="takePlaytime" then
  -- A box number 1-15, or the chest's choice. The server supplies the map's number and the wheel's roll.
  local box,choice=value,nil
  if value=="paper" or value=="boosts" or value=="spin" then box,choice=Playtime.BOX_COUNT,value end
  local day=self.profiles:playtimeMap(player)
  if not Schema.integer(box) or not day then return end
  if box==Playtime.BOX_COUNT then
   -- The treasure starts the next map, so the stops still waiting are taken first (queued before it, in order).
   local chart=Playtime.forDay(profile.playtime,day)
   for stop=1,Playtime.BOX_COUNT-1 do
    if chart and Playtime.canTake(chart,stop) then self:enqueue(player,{kind="playtimeBox",day=day,box=stop}) end
   end
  end
  self:enqueue(player,{kind="playtimeBox",day=day,box=box,choice=choice},function(ok,result)
   if not ok then
    self:message(player,result=="taken" and "Already taken." or result=="not_earned" and "Keep playing to reach this one."
     or result=="stale_day" and "A new map has started." or "That prize could not be taken. Try again shortly.")
    return
   end
   -- The map and the wheel show what was won. `at` makes every prize a change, even the same prize twice: the chest's
   -- screen waits for this to change (the treasure starts a new map, so there is no ticked-off chest to wait for).
   local shown=table.clone(result);shown.at=os.clock()
   player:SetAttribute("PlaytimePrize",Http:JSONEncode(shown))
   local parts={}
   if result.paper then table.insert(parts,"+"..result.paper.." Paper") end
   if result.paperSeconds then table.insert(parts,string.format("%d",result.paperSeconds/60).." min 2x Paper") end
   if result.xpSeconds then table.insert(parts,string.format("%d",result.xpSeconds/60).." min 2x XP") end
   if result.chest then table.insert(parts,Looks.chest(result.chest).name.."! Open it under Chests") end
   self:message(player,table.concat(parts," + ").."!")
  end)
 elseif action=="takePlaytimeAll" and value==nil then
  -- Collect all, as ONE action: sent prize by prize, the click budget (a burst of 6, then one per 0.25 s) dropped
  -- every prize after about the sixth (Alan 2026-11-28: "misses sometimes"). The chest is left: it asks for a choice.
  local day=self.profiles:playtimeMap(player);if not day then return end
  local chart=Playtime.forDay(profile.playtime,day);if not chart then return end
  local left,taken=0,0
  for box=1,Playtime.BOX_COUNT-1 do
   if Playtime.canTake(chart,box) then
    left+=1
    self:enqueue(player,{kind="playtimeBox",day=day,box=box},function(ok)
     left-=1;if ok then taken+=1 end
     if left>0 then return end
     self:message(player,taken==0 and "Those prizes could not be taken. Try again shortly." or taken==1 and "Prize collected!" or taken.." prizes collected!")
    end)
   end
  end
 elseif action=="useCode" then
  if type(value)=="string" then self:useCode(player,value,profile) end
 elseif action=="useBoost" then
  -- A kept boost's Use (BoostsScreen): value is its name in the save, "xp_900". "Use all now" sends them as one list: a
  -- press each would run into the click budget (as Collect all did).
  if type(value)=="table" then
   if #value<1 or #value>MOST_BOOSTS then return end
   for _,key in ipairs(value) do if not CommerceRules.boostOf(key) then return end end
   local left,started=#value,0
   for _,key in ipairs(value) do
    self:enqueue(player,{kind="useBoost",boost=key},function(ok)
     left-=1;if ok then started+=1 end
     if left==0 then self:message(player,started==0 and "Those boosts couldn't start. Try again shortly." or started==1 and "Your boost is on!" or "Your "..started.." boosts are on!") end
    end)
   end
   return
  end
  local resource,seconds=CommerceRules.boostOf(value)
  if not resource then return end
  self:enqueue(player,{kind="useBoost",boost=value},function(ok,result)
   local what="2x "..(resource=="xp" and "XP" or "Paper")
   self:message(player,ok and what.." is on! "..CommerceRules.boostLength(seconds).." added."
    or result=="no_boost" and "That boost is already used." or result=="boost_covered" and what.." is yours forever already."
    or "That boost couldn't start. Try again shortly.")
  end)
 elseif action=="buyProduct" and type(value)=="string" then
  if CommerceRules.giftBase(value) then self:message(player,"That can't be gifted.");return end
  if value=="starter_pack" and CommerceRules.starterPackEnds(profile,self.unix())==0 then self:message(player,"The starter pack has ended.");return end
  if value=="paper_jar" and profile.paperJarMilli<EconomyConfig.paper_jar.min_break_paper*Economy.MILLI then self:message(player,JAR_LOW);return end
  if self.commerce then
   local ok,why=self.commerce:prompt(player,value)
   local deal=value:match("^deal:(.+)$")
   if deal and not ok and (why=="disabled" or why=="unmapped") and Run:IsStudio() and self.profiles.mock==true then
    -- The deal products aren't on Roblox yet: in Studio a deal is a practice buy.
    self:enqueue(player,{kind="lookUnlock",lookID=deal},function(done)self:message(player,done and Looks.item(deal).name.." is yours! (practice)" or "You already own it.")end)
    return
   end
   if not ok then self:message(player,DEAL_SAYS[why] or why=="starter_pack_ended" and "The starter pack has ended." or why=="jar_low" and JAR_LOW or shopClosed(player)) end
  end
 elseif action=="devSkin" and Run:IsStudio() and player:GetAttribute("Dev")==true then
  -- The Studio "Dev: skin" button: the server wears it too (not saved), so a shape skin's hits and crashes follow it
  -- (Alan 2026-11-16: under the Dragon the server was still hitting his plain plane). FlightService reads DevSkin for new planes.
  if type(value)~="string" or (value~="" and not Looks.item(value)) then return end
  player:SetAttribute("DevSkin",value)
  local p=self.flight.pilots[player]
  if p then self.flight:wear(p,value~="" and value or nil,p.trail) end
 elseif action=="devAll" and Run:IsStudio() and self.profiles.mock==true and player:GetAttribute("Dev")==true then
  self.profiles:devSwitch(player) -- Alan's Studio-only button: his level account <-> everything unlocked
  local p=self.flight.pilots[player];if p then self.flight:swapAtDesk(p) end -- (the desk's plane is the other account's)
 elseif action=="mockProduct" and Run:IsStudio() and self.profiles.mock==true and Commerce.mode=="mock" and Commerce.live_sales_authorized==false then
  if type(value)~="string" or value:match("^match_double_") or value:match("^streak_save_") or CommerceRules.giftBase(value) then return end
  local product
  for _,item in ipairs(Commerce.products) do if item.key==value then product=item;break end end
  if not product then return end
  local input
  if product.benefit=="chest_stock" then
   input={kind="paidChest",chest=product.key:sub(7)}
  elseif product.benefit=="paper_balance" then input={kind="purchasedPaper",wholePaper=product.amount,packKey=product.key}
  elseif product.benefit=="starter_pack" then
   if CommerceRules.starterPackEnds(profile,self.unix())==0 then self:message(player,"The starter pack has ended.");return end
   input={kind="starterPack"}
  elseif product.benefit=="paper_jar" then
   if profile.paperJarMilli<EconomyConfig.paper_jar.min_break_paper*Economy.MILLI then self:message(player,JAR_LOW);return end
   input={kind="paperJar"}
  elseif product.benefit=="part_unlock" then
   self:message(player,"Part checkout is unavailable in the practice shop.");return
  elseif product.benefit=="look_unlock" then
   if Looks.owns(profile,product.look_id) then self:message(player,"You already own it.");return end
   input={kind="lookUnlock",lookID=product.look_id}
  elseif product.benefit=="emote_unlock" then
   if Emotes.owns(profile.emotes,product.emote_id) then self:message(player,"You already own it.");return end
   input={kind="emoteUnlock",emoteID=product.emote_id}
  else
   local resource=product.benefit:find("xp") and "xp" or "paper"
   local permanent=product.benefit:find("permanent")~=nil
   local view=self.profiles.service:liveBoostView(self.profiles.entries[player].account)
   local boosts=view.status=="ok" and view.value.boosts or profile.boosts
   if boosts[resource=="xp" and "permanentXP" or "permanentPaper"] then self:message(player,"Permanent 2x already covers this resource. Remaining temporary time is preserved.");return end
   input={kind="boostIntent",resource=resource,action=permanent and "permanent" or "duration"}
   if not permanent then input.seconds=product.amount end
  end
  self:enqueue(player,input,function(ok,result)
   -- A look's reply sits on Customize's one-line tape (Alan 2026-12-05): short, and still says no Robux were spent.
   local look=input.kind=="lookUnlock" and Looks.item(input.lookID)
   self:message(player,ok and (look and look.name.." is yours! (practice)" or "Development simulation complete. No real purchase.")
    or result=="jar_low" and JAR_LOW
    or result=="owned" and "You already own it." or "Development simulation failed.")
  end)
 end
end
return Service
