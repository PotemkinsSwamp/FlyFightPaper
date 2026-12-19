-- Whitelisted Studio-only actions. The client never chooses XP or prizes.
local Pass=require(script.Parent.FlightPass)
local actions={skip=true,premium=true,useXP=true,usePaper=true,wear=true,remove=true,burst=true,jack=true,mint=true,emote=true,classic=true}
return function(profiles,rounds)
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio() and profiles.mock)
    local remote=Instance.new("RemoteFunction")
    remote.Name="PassRequest"
    local busy={}
    local function read(player)
        local p=profiles:view(player)
        if not p then return end
        return Pass.view(p,os.time())
    end
    function remote.OnServerInvoke(player,mode,revision,title)
        local s=read(player)
        if not s or mode=="read" then return s end
        if type(mode)~="string" or not actions[mode] or busy[player] or revision~=s.rev
            or (player:GetAttribute("DevAll") and mode~="wear" and mode~="remove" and mode~="burst" and mode~="jack" and mode~="mint" and mode~="emote" and mode~="classic")
            or player:GetAttribute("InMatch") then return s end
        if mode=="wear" and (type(title)~="string" or not s.unlocked[title]) then return s end
        if mode=="emote" and (type(title)~="string" or #title>128) then return s end
        busy[player]=true
        local done,success=false,false
        local queued=profiles:enqueue(player,{kind="trialPass",mode=mode,rev=s.rev,user=player.UserId,emoteID=mode=="emote" and title or nil,title=mode=="wear" and title or nil},nil,function(ok)
            done,success=true,ok
        end)
        local deadline=os.clock()+8
        while queued and not done and player.Parent and os.clock()<deadline do task.wait() end
        busy[player]=nil
        if player.Parent then
            if success then rounds:sendProfile(player) end
            local after=read(player)
            if after then after.applied=success end
            return after
        end
    end
    remote.Parent=script.Parent
end
