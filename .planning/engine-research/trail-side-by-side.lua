-- Filled in and run by trail-compare.py: today's trail (left) and the new one (right) fly loops in Edit, no Play; 25 minutes at most. 2026-12-23
local RS=game:GetService("RunService") local AS=game:GetService("AssetService")
local Root=game.ReplicatedStorage.FlyFightPaper local C=game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
local Cfg=require(Root.Generated.Trails)
local NEW=@@NEW@@
local STEM="@@STEM@@" -- the module the new file replaces: the trails' own, or one of the two they call
local function clear() for _,d in workspace.CurrentCamera:GetChildren() do if d.Name=="TrailCompare" then d:Destroy() end end for _,d in C:GetChildren() do if d.Name=="LTEnew" or d.Name=="LTEpart" then d:Destroy() end end end
local function module(which) local m=C.LegendaryTrailEffects:Clone() m.Name="LTEnew" m.Archivable=false
 if which=="new" then if STEM=="LegendaryTrailEffects" then m.Source=NEW else
  local p=C[STEM]:Clone() p.Name="LTEpart" p.Archivable=false p.Source=NEW p.Parent=C
  local src,n=m.Source:gsub("script%.Parent%."..STEM,"script.Parent.LTEpart") assert(n==1,"where is it called?") m.Source=src end end
 m.Parent=C return require(m) end
local function loadShapes() local shapes={} local left=0 for model,id in Cfg.meshes do if type(id)=="number" and id>0 then left+=1 task.spawn(function() pcall(function() local p=AS:CreateMeshPartAsync(Content.fromUri("rbxassetid://"..id)) p.Anchored=true local s=p.Size local m=math.max(s.X,s.Y,s.Z) shapes[model]={part=p,unit=s/m,long="Z"} end) left-=1 end) end end while left>0 do task.wait() end return shapes end

clear()
local PALETTE,PLANE -- (paint and dye want their colours: set them here)
local Old,New=module("old"),module("new") local shapes=loadShapes()
local f=Instance.new("Folder") f.Name="TrailCompare" f.Archivable=false f.Parent=workspace.CurrentCamera
local pair={}
for i,row in {{"TODAY",Old,-40},{"NEW",New,40}} do
 local dart=Instance.new("Model") dart.Parent=f
 local wing=Instance.new("WedgePart") wing.Anchored=true wing.CanCollide=false wing.Color=Color3.new(1,1,1) wing.Size=Vector3.new(0.6,12,14) wing.Name="Root" wing.Parent=dart PLANE=dart
 local sign=Instance.new("Part") sign.Anchored=true sign.CanCollide=false sign.Transparency=1 sign.Size=Vector3.one sign.Position=Vector3.new(row[3],437,345) sign.Parent=f
 local b=Instance.new("BillboardGui") b.Size=UDim2.fromOffset(220,60) b.AlwaysOnTop=true b.Parent=sign
 local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Text=row[1] t.Font=Enum.Font.GothamBlack t.TextSize=40 t.TextColor3=Color3.new(1,1,1) t.TextStrokeTransparency=0 t.Parent=b
 local e=row[2].new("@@KIND@@",f,shapes,Root:FindFirstChild("Assets"),0,nil,PALETTE,PLANE) e.pencilSeed=4242 e.phase=1
 pair[i]={L=row[2],s=e,wing=wing,x=row[3]}
end
workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(0,418,228),Vector3.new(0,402,350))
task.wait(1)
task.spawn(function()
 local t0=os.clock()
 while f.Parent and os.clock()-t0<1500 do
  local now=os.clock()-t0 local a=now*110/32
  for _,p in pair do
   local at=Vector3.new(p.x+math.cos(a)*32,402+9*math.sin(a*2),345+math.sin(a)*32)
   local cf=CFrame.lookAt(at,at+Vector3.new(-math.sin(a),0.4*math.cos(a*2),math.cos(a)))*CFrame.Angles(0,0,-0.7)
   p.wing.CFrame=cf*CFrame.Angles(0,0,math.pi/2) p.s.nextPose=0
   p.L.step(p.s,now,cf*CFrame.new(0,0,7),1)
  end
  RS.RenderStepped:Wait()
 end
 for _,p in pair do pcall(p.L.destroy,p.s) end for _,e in shapes do e.part:Destroy() end clear()
end)
workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(0,414,238),Vector3.new(0,402,345)) task.wait(3) return "flying"
