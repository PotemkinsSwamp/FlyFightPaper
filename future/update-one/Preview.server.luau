local Run=game:GetService("RunService")
assert(Run:IsStudio() and game.PlaceId==0,"This practice place must stay offline")
local root=game.ReplicatedStorage.FlyFightPaper
local P=require(root.Trial.Progress)
local S=require(root.Trial.Samples)
assert(require(root.Trial.Checks)())
local sessions={}
local endpoint=Instance.new("RemoteFunction")
endpoint.Name="Preview"
local function fresh()
    return {p=S.untilLevel(S.fresh(),9),rev=0}
end
game.Players.PlayerRemoving:Connect(function(player) sessions[player]=nil end)

function endpoint.OnServerInvoke(player,verb,expected)
    local s=sessions[player] or fresh()
    sessions[player]=s
    if expected==s.rev then
        if verb=="arm" and P.level(s.p)==P.cap and s.p.prestige<P.max then
            s.start=os.clock()
            return true
        elseif verb=="cancel" then
            s.start=nil
            return false
        elseif verb=="hold" then
            local elapsed=s.start and os.clock()-s.start
            s.start=nil
            if elapsed and elapsed>=2 and elapsed<=8 then
                s.p=assert(P.prestige(s.p,false))
                s.rev+=1
            end
        elseif verb=="round" or verb=="cap" or verb=="reset" then
            s.start=nil
            if verb=="round" then s.p=S.round(s.p)
            elseif verb=="cap" then s.p=S.untilLevel(s.p,P.cap)
            else s.p=fresh().p end
            s.rev+=1
        end
    end
    local state=P.describe(s.p)
    state.rev=s.rev
    return state
end
endpoint.Parent=root
root:SetAttribute("ChecksPassed",true)
