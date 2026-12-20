-- Studio client regression. Everything stays in an unparented folder.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local R=game.ReplicatedStorage.FlyFightPaper
local me=game.Players.LocalPlayer
local root=Instance.new("Folder")
local target=Instance.new("Model")
target.Name="TestPlane"
target.Parent=root
target:SetAttribute("Trail","trail_crown")
local effects=require(me.PlayerScripts.FlyFightPaper.LegendaryTrailEffects)
local skin=require(R.Trial.Checkmate)
local wake=effects.new("captured_pieces",root,nil,nil,0,nil,nil,target)
local f=workspace.CurrentCamera.CFrame*CFrame.new(0,0,-70)
local function draw(t)
    effects.step(wake,t,f*CFrame.new(0,0,-t*85),1)
end
local function inspect()
    local b,n,visible,edge=0,0,0,false
    for _,o in wake.anchor:GetChildren() do
        if o:IsA("BasePart") and o.Transparency<1 then
            if o.Name=="SpectralSquare" then b+=1
            elseif o.Name=="GoldenWave" then edge=true
            elseif o.Name:sub(1,7)=="Capture" then n+=1
            elseif o:IsA("MeshPart") then visible+=1 end
        end
    end
    return {board=b,burst=n,wave=edge,normal=visible,brightness=wake.anchor:FindFirstChildOfClass("Beam").Brightness}
end
local function hit()
    target:SetAttribute("CheckmateHit",workspace:GetServerTimeNow()-1.29)
    task.wait()
    skin.step()
end
local function attach()
    target:SetAttribute("Skin","skin_crown")
    skin.attach(target,{k=1,origin=CFrame.identity},function(p,home)
        p.Parent=target
        return {C0=home}
    end,false)
end
local report={}
hit()
for i=0,60 do draw(i/50) end
report.plain=inspect()
target:SetAttribute("Skin","skin_ink")
hit()
draw(1.22)
report.other=inspect()
attach()
hit()
for i=62,81 do draw(i/50) end
report.paired=inspect()
-- Change the equipped ID before the outgoing skin is cleaned up.
target:SetAttribute("Skin","skin_ink")
draw(1.64)
report.changed=inspect()
skin.clear(target)
draw(1.66)
report.cleared=inspect()
attach()
draw(1.68)
report.reworn=inspect()
hit()
for i=85,103 do draw(i/50) end
report.second=inspect()
skin.clear(target)
draw(2.08)
report.detached=inspect()
effects.destroy(wake)
root:Destroy()
for key,state in report do
    assert(state.normal>0,key.." lost regular pieces")
    if key=="paired" or key=="second" then
        assert(state.board>0 and state.wave and state.burst==3,key.." missed the slam")
    else
        assert(state.board==0 and not state.wave and state.burst==0 and state.brightness==1,key.." leaked the slam")
    end
end
return report
