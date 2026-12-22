-- Binds My profile to the flight server's existing Studio-only profile queue.
local root=game.ReplicatedStorage.FlyFightPaper
local rules=require(root.Trial.FlightEconomy)
local Album=require(root.Trial.PilotCollection)
local P=require(root.Trial.Progress)
return function(profiles,rounds)
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio() and profiles.mock)
    assert(require(root.Trial.Checks)())
    local pending,active={},{}
    local ep=Instance.new("RemoteFunction")
    ep.Name="Preview"
    game.Players.PlayerRemoving:Connect(function(player) pending[player],active[player]=nil,nil end)
    local function read(player)
        local p=profiles:view(player)
        if not p then return end
        local state=rules.describe(p)
        local active=p.presets[player:GetAttribute("SelectedPreset") or 1] or p.presets[1]
        state.albumLoadout=active.loadout
        state.albumSkin=p.looks.skin
        state.albumTrail=p.looks.trail
        return state
    end
    function ep.OnServerInvoke(player,verb,expected,title)
        local s=read(player)
        if not s then return nil end
        if verb=="read" or expected~=s.rev or active[player] then return s end
        if verb=="cancel" then pending[player]=nil return false end
        if player:GetAttribute("DevAll") and verb~="album" and verb~="wear" then return s end
        if verb=="album" then
            if not Album.indices(title) then return s end
        elseif verb=="wear" then
            if typeof(title)~="string" or (title~="" and not s.titleOwned[title]) then return s end
        elseif player:GetAttribute("InMatch") then return s end
        local spending=verb=="part" or verb=="gear"
        if verb=="respec" then
            if title~=nil or s.tokens.used==0 or s.tokens.pending then return s end
        elseif spending then
            if type(title)~="string" or #title>64 or s.tokens[verb]<=0 then return s end
            local found=false
            for _,item in s.tokens.items do
                if item.id==title and item.kind==verb and not item.kept then found=true break end
            end
            if not found then return s end
        end
        if verb=="arm" or verb=="armEarly" then
            if s.prestige>=P.max or (s.level<P.cap)~=(verb=="armEarly") then return false end
            pending[player]={start=os.clock(),rev=s.rev,rank=s.prestige,early=s.level<P.cap}
            return true
        end
        local hold=pending[player]
        pending[player]=nil
        if verb=="hold" then
            if not hold or hold.rev~=expected or hold.rank~=s.prestige or os.clock()-hold.start<2
                or os.clock()-hold.start>8 then return s end
        elseif not spending and verb~="respec" and verb~="cap" and verb~="round" and verb~="wear" and verb~="album" then return s end
        active[player]=true
        local op={kind=verb=="wear" and "trialTitle" or "trialProgress",mode=verb,rev=s.rev,user=player.UserId,
            early=verb=="hold" and hold.early or false,rank=s.prestige}
        if spending then op.item=title end
        if verb=="wear" then op.title=title end
        if verb=="album" then op.kind="trialAlbum" op.choice=title end
        local done,ok=false,false
        local queued=profiles:enqueue(player,op,nil,function(success)
            done,ok=true,success
        end)
        local limit=os.clock()+8
        while queued and not done and player.Parent and os.clock()<limit do task.wait() end
        active[player]=nil
        if ok and player.Parent then
            if verb=="hold" then
                player:SetAttribute("SelectedClass",nil)
                player:SetAttribute("TrialLevel",nil)
                player:SetAttribute("TrialTier",nil)
            end
            rounds:sendProfile(player)
        end
        return read(player)
    end
    ep.Parent=root.Trial
    root:SetAttribute("ChecksPassed",true)
end
