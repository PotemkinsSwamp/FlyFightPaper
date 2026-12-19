-- The client sends only the effect ID. Recheck ownership inside the profile write.
  elseif action=="wearFold" and Run:IsStudio() and game.PlaceId==0 and self.profiles.mock then
   local actor=flight.pilots[player]
   if player:GetAttribute("InMatch") and (not actor or not actor.model or actor.model:GetAttribute("State")~="DESK") then return end
   if type(value)~="string" then return end
   local data=self.profiles:view(player)
   if not data or not require(Root.Trial.FlightPass).ownsFold(data,value) then return end
   local pass=data.extensions and data.extensions.flightPass
   local queued=self.profiles:enqueue(player,{kind="trialPass",mode="fold",effect=value,user=player.UserId,rev=pass and pass.rev or 0,binder=true},nil,function(ok)
    if not player.Parent then return end
    if not ok then self.hangar:message(player,"Reopen Looks and try again.") return end
    player:SetAttribute("MintTrial",false)
    local current=flight.pilots[player]
    if current and current.model then current.model:SetAttribute("FoldEquipped",combat.foldFor(current)) end
    self:sendProfile(player)
   end)
   if not queued then self.hangar:message(player,"Saving is busy. Try again shortly.") end
