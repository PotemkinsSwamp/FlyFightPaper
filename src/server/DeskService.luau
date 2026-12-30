local Root=game.ReplicatedStorage.FlyFightPaper
local Rules=require(Root.Shared.ServiceRules)
local Config=require(Root.Generated.Gameplay).service
local Builder=require(Root.Shared.BuilderModel)
local Lines=require(Root.Shared.Lines)
local Service={};Service.__index=Service
function Service.new(flight,profiles)
 local self=setmetatable({flight=flight,profiles=profiles},Service)
 flight.onService=function(p,action) self:perform(p,action) end
 return self
end
function Service:valid(p,life)
 return self.flight.byId[p.id]==p and p.life==life and p.model:GetAttribute("State")=="DESK"
end
-- A job that keeps the desk busy for `seconds`; a launch before that finishes it at once (p.finishService: FlightService).
function Service:job(p,seconds,done)
 local life=p.life
 p.serviceBusy=true;p.serviceAfter=nil;p.model:SetAttribute("ServiceBusy",true)
 local function finish()
  if p.finishService~=finish then return end
  p.finishService=nil
  if self:valid(p,life) then done();p.model:SetAttribute("ServiceBusy",false) end
  p.serviceBusy=false
 end
 p.finishService=finish
 task.delay(seconds,function()
  if p.finishService~=finish then return end
  local after=p.serviceAfter -- (read before finish; a launch that cut the job short drops it)
  finish();p.serviceAfter=nil
  if after and self:valid(p,life) then self:perform(p,after) end
 end)
end
function Service:perform(p,action)
 if p.model:GetAttribute("State")~="DESK" then return end
 if p.serviceBusy then
  -- Repair pressed while the plane is still refilling waits its turn (2026-12-24: the press was lost).
  if action=="repair" and p.model:GetAttribute("Service")=="refill" then p.serviceAfter=action end
  return
 end
 if action=="fresh" then self.flight:destroy(p,{kind="fresh"},"fresh");return end
 if action=="refill" or action=="repair" then
  p.model:SetAttribute("Service",action) -- which job, for the desk's greyed LAUNCH (client DeskHangar) and the plane's refold (RefoldShow)
  p.model:SetAttribute("Message",Lines.pick(action=="refill" and "refilling" or "repairing"))
  self:job(p,action=="refill" and Config.refill_seconds or Config.repair_seconds,function()
   if action=="repair" or p.model:GetAttribute("Health")>=p.stats.health then p.healed=nil end -- (whole at the desk: the air heals to full again)
   if action=="refill" then p.model:SetAttribute("Lift",p.stats.lift);p.model:SetAttribute("Boost",p.model:GetAttribute("BoostMax") or 0)
   else
    local repaired=assert(Rules.repair(p.stats.health,p.model:GetAttribute("MaxHealth"),p.model:GetAttribute("Health")))
    p.model:SetAttribute("Health",repaired.health);p.model:SetAttribute("MaxHealth",repaired.lifeMaxHealth)
    p.repairedAt=workspace:GetServerTimeNow() -- earlier damage no longer counts toward a fold or assist (Alan 2026-10-17)
   end
   p.model:SetAttribute("Message",Lines.pick("serviceDone"))
  end)
 elseif action=="refold" and p.player then
  -- The pit stop (Alan 2026-12-17/18, docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md): free, the plane you picked
  -- folded in refold_seconds (RefoldShow), health and wear kept as a share, streak and hangar safety untouched.
  -- (The paid Full refold's saved intents are only settled now: ProfileService refunds any left from before.)
  local loadout=self.flight.selectedLoadout and self.flight.selectedLoadout(p.player) or p.loadout
  -- (already on the desk: a pick before the first launch swaps at once. Two planes with the same parts are still two
  -- planes: each wears its own skin and trail, Alan 2026-12-19.)
  local key=self.flight.selectedLooks and self.flight.selectedLooks(p.player)
  if Rules.onDesk(Builder.equal(loadout,p.loadout),key,p.lookKey) then return end
  p.model:SetAttribute("Service",action)
  p.model:SetAttribute("Message",Lines.pick("refolding"))
  self:job(p,Config.refold_seconds,function()
   self.flight:refold(p,loadout,true)
   p.model:SetAttribute("Message",Lines.pick("refoldDone"))
  end)
 end
end
return Service
