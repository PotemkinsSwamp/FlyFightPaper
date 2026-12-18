-- Server-owned choice. Only the local unlocked review can wear the review effects.
  elseif action=="wearFold" and Run:IsStudio() and game.PlaceId==0 and self.profiles.mock then
   local actor=flight.pilots[player]
   if player:GetAttribute("InMatch") and (not actor or actor.model:GetAttribute("State")~="DESK") then return end
   if type(value)~="string" then return end
   local function sync(mint,signature)
    player:SetAttribute("SignatureTrial",signature)
    player:SetAttribute("MintTrial",mint)
    local current=flight.pilots[player]
    if current and current.model then current.model:SetAttribute("FoldEquipped",combat.foldFor(current)) end
    self:sendProfile(player)
   end
   if value=="oof" or value=="soul_snare" or value=="crystallized" or value=="moofo" or value=="pixel_panic" or value=="blossom_break" or value=="dragonfire" or value=="toybox_mint_condition" then
    if player:GetAttribute("DevAll") and player:GetAttribute("Dev") then sync(value=="toybox_mint_condition",value~="toybox_mint_condition" and value or nil) end
    return
   end
   local mode=({classic="classic",toybox_stuffing_burst="burst",toybox_jack_in_the_box="jack"})[value]
   local data=self.profiles:view(player)
   local ext=data and data.extensions
   local owned=ext and ext.collectibles or {}
   if not mode or not data or (mode~="classic" and not owned[value]) then return end
   if mode=="classic" and not (owned.toybox_stuffing_burst or owned.toybox_jack_in_the_box) then return end
   local rev=ext and ext.flightPass and ext.flightPass.rev or 0
   local queued=self.profiles:enqueue(player,{kind="trialPass",mode=mode,user=player.UserId,rev=rev,binder=true},nil,function(ok)
    if not player.Parent then return end
    if ok then sync(false) else self.hangar:message(player,"Reopen Looks and try again.") end
   end)
   if not queued then self.hangar:message(player,"Saving is busy. Try again shortly.") end
