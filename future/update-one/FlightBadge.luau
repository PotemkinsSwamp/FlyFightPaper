-- Cosmetic only, kept out of the account, XP, loadout and grant paths.
return function(root,flight)
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local ranks=require(root.Shared.Ranks)
    local try=Instance.new("RemoteEvent")
    try.Name="TryBadge"
    try.OnServerEvent:Connect(function(player,index,tier)
        if typeof(index)~="number" or typeof(tier)~="number" then return end
        if index==0 and tier==0 then
            player:SetAttribute("TrialLevel",nil)
            player:SetAttribute("TrialTier",nil)
        elseif index%1==0 and tier%1==0 and index>=1 and index<=10 and tier>=1 and tier<=10 then
            player:SetAttribute("TrialLevel",math.max(1,(index-1)*5))
            player:SetAttribute("TrialTier",tier)
        else
            return
        end
        local pilot=flight.pilots[player]
        if not pilot then return end
        local level,n=ranks.pilot(pilot)
        local record=flight.records[pilot.id]
        if record then record.level,record.prestige=level,n end
        local badge=pilot.body and pilot.body:FindFirstChild("RankBadge",true)
        if badge then ranks.set(badge,level,n) end
    end)
    try.Parent=root.Trial
end
