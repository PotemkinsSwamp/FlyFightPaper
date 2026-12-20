local rs=game:GetService("RunService")
assert(game.PlaceId==0 and rs:IsStudio() and rs:IsClient())
local player=game.Players.LocalPlayer
local root=game.ReplicatedStorage.FlyFightPaper
local lib=require(player.PlayerScripts.FlyFightPaper.LegendaryTrailEffects)
local cfg=require(root.Generated.Trails)
local shapes={}
local scene=Instance.new("Folder")
scene.Name="PerfSamples"
scene.Parent=workspace
local samples={}
local ready={}
local function make()
 for _,name in {"beam_ring","crystal_chip","spirit_soul","spirit_wisp"} do
  local o=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://"..cfg.meshes[name]),{CollisionFidelity=Enum.CollisionFidelity.Box})
  o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false o.CastShadow=false
  shapes[name]={part=o,unit=o.Size/math.max(o.Size.X,o.Size.Y,o.Size.Z)}
 end
 for _,kind in {"shard_dust","pixel_burst","spirit_wake","beam_rings","dragon_embers","blossom"} do
  local s=lib.new(kind,scene,shapes,root.Assets,0,nil,nil,nil)
  s.otherPilot=true table.insert(ready,s)
  lib.step(s,0,workspace.CurrentCamera.CFrame*CFrame.new(0,0,150),1)
 end
 task.wait(1.6)
 local stamp=.03
 local clock=os.clock
 for _,k in {1,2,3,4} do
  local bins={{},{},{},{},{},{}}
  local skips={0,0,0,0,0,0}
  for i=1,148 do
   if i%6==1 then rs.RenderStepped:Wait() end
   local q=(i-1)/60
   local time=stamp+q
   local frame=workspace.CurrentCamera.CFrame*CFrame.new(9*math.sin(q*4),3,({-54,400,-500,-1200})[k]-q*80)*CFrame.Angles(.3*q,.4*q,.2*q)
   for j,s in ready do
    local t=clock()
    lib.step(s,time,frame*CFrame.new(8*(j-3.5),0,0),1)
    if i==130 and k==3 and s.kind~="beam_rings" then
        assert(s.farActive and s.farView.host.Parent==scene and s.farView.shown>0,s.kind.." failed distant draw")
    end
    if i==130 and k==1 then assert(not s.farActive,"near pilot simplified") end
    if i==1 and k==3 then assert(not s.poseSkipped,"return view remained stale") end
    if s.poseSkipped then skips[j]+=1 end
    if i>94 then table.insert(bins[j],(clock()-t)*1000) end
   end
  end
  stamp+=148/60
  for j,b in bins do table.sort(b) table.insert(samples,ready[j].kind..k..' '..math.round(b[27]*1000)..' '..skips[j]) end
 end
 for _,s in ready do
    local home=workspace.CurrentCamera.CFrame*CFrame.new(0,0,-42)
    lib.step(s,10.2,home,1)
    assert(not s.farActive and not s.poseSkipped and s.anchor.Parent==scene,s.kind.." stale when approaching")
    s.otherPilot=false
    lib.step(s,10.3,home*CFrame.new(0,0,-1250),1)
    assert(not s.farActive and not s.poseSkipped,"changed local pilot")
 end
end
local ok,e=pcall(make)
for _,s in ready do lib.destroy(s) end
local orphan=#scene:GetChildren()
for _,s in shapes do s.part:Destroy() end
scene:Destroy()
assert(ok,tostring(e))
assert(orphan==0,"orphaned trail parts")
return samples
