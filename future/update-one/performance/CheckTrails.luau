-- In a local ThreeMaps client at the desk. Alternate front and back,
-- testing the first frame of each reappearance, including dragon smoke.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local rs=game:GetService("RunService")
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
 for _,name in {"star","heart","curl","drawing_pencil"} do
  local o=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://"..cfg.meshes[name]),{CollisionFidelity=Enum.CollisionFidelity.Box})
  o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false o.CastShadow=false
  shapes[name]={part=o,unit=o.Size/math.max(o.Size.X,o.Size.Y,o.Size.Z)}
 end
 for _,kind in {"pencil","lava","dragon_embers"} do
  local s=lib.new(kind,scene,shapes,root.Assets,0,nil,nil,nil)
  table.insert(ready,s)
  lib.step(s,0,workspace.CurrentCamera.CFrame*CFrame.new(0,0,150),1)
 end
 task.wait(1.6)
 local stamp=.03
 local clock=os.clock
 for _,k in {1,2,3,4} do
  local bins={{},{},{}}
  local skips={0,0,0}
  for i=1,148 do
   if i%3==1 then rs.RenderStepped:Wait() end
   local q=(i-1)/60
   local time=stamp+q
   local frame=workspace.CurrentCamera.CFrame*CFrame.new(14*math.sin(q*4),3,if k%2==0 then 340-q*70 else -43-q*3)*CFrame.Angles(.3*q,.4*q,.2*q)
   for j,s in ready do
    local previous=s.nextPose
    local t=clock()
    lib.step(s,time,frame,1)
    if i==1 and k==3 then assert(s.seen and s.nextPose~=previous,"return view remained stale") end
    if previous==s.nextPose then skips[j]+=1 end
    if i>94 then table.insert(bins[j],(clock()-t)*1000) end
   end
  end
  stamp+=148/60
  for j,b in bins do
   assert(if k%2==1 then skips[j]==0 else skips[j]>25,ready[j].kind)
   table.sort(b)
   table.insert(samples,{ready[j].kind,k,math.round(b[27]*1000),math.round(b[52]*1000),skips[j]})
  end
 end
end
local ok,e=pcall(make)
for _,s in ready do lib.destroy(s) end
for _,s in shapes do s.part:Destroy() end
scene:Destroy()
assert(ok,tostring(e))
return samples
