-- Filled in and run by trail-compare.py: twelve of the old, twelve of the new, turn and turn about; ms for one trail in one frame at 60. 2026-12-23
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
local r=settings().Rendering local q,eq=r.QualityLevel,r.EditQualityLevel
r.QualityLevel,r.EditQualityLevel=Enum.QualityLevel.Level01,Enum.QualityLevel.Level01
local cam=workspace.CurrentCamera local home=cam.CFrame
local MIDDLE=Vector3.new(0,400,350)
cam.CFrame=CFrame.lookAt(MIDDLE+Vector3.new(0,45,-160),MIDDLE)
local shapes=loadShapes()
local Old,New=module("old"),module("new")
local f=Instance.new("Folder") f.Name="TrailCompare" f.Archivable=false f.Parent=cam
local tot={}
local ok,err=pcall(function()
 -- twelve of each stand ready; one kind flies at a time, turn and turn about, so a slow moment of the PC hits both
 local sets={}
 for name,L in {old=Old,new=New} do local set={} sets[name]={L=L,set=set} for i=1,12 do PLANE=Instance.new("Model") local root=Instance.new("Part") root.Name="Root" root.Anchored=true root.Transparency=1 root.Size=Vector3.new(14,2,15) root.Parent=PLANE PLANE.Parent=f set[i]=L.new("@@KIND@@",f,shapes,Root:FindFirstChild("Assets"),os.clock(),nil,PALETTE,PLANE) set[i].anchor.Parent=f set[i].root=root end end
 for _,e in sets do for i=1,3 do e.L.step(e.set[1],os.clock(),CFrame.new(MIDDLE+Vector3.new(0,0,i)),1) task.wait() end end
 task.wait(2.5) -- (shapes built in code need a moment)
 local function fly(name,secs,keep)
  local e=name and sets[name] local t0,next=os.clock(),os.clock() local n,script,steps=0,0,0
  while os.clock()-t0<secs do
   if e and os.clock()>=next then next=math.max(next+1/60,os.clock()-1/60) steps+=1
    for i,one in e.set do local radius=45+(i%4)*24 local a=i*1.7+os.clock()*105/radius local at=MIDDLE+Vector3.new(math.cos(a)*radius,(i%3-1)*32,math.sin(a)*radius)
     local cf=CFrame.lookAt(at,at+Vector3.new(-math.sin(a),0,math.cos(a))) one.root.CFrame=cf cf*=CFrame.new(0,0,8) local c=os.clock() e.L.step(one,os.clock(),cf,1) script+=os.clock()-c end end
   RS.Heartbeat:Wait() n+=1 end
  local ms=(os.clock()-t0)/n*1000
  if keep then local t=tot[name or "none"] or {n=0,ms=0,script=0,steps=0,secs=0,frames=0} tot[name or "none"]=t t.n+=1 t.ms+=ms t.script+=script t.steps+=steps t.secs+=os.clock()-t0 t.frames+=n end
 end
 for _=1,6 do for _,name in {"none","old","new"} do local which=name~="none" and name or nil
  for k,e in sets do for _,one in e.set do one.anchor.Parent=if k==which then f else nil end end
  fly(which,0.5) fly(which,2,true) end end
 for _,e in sets do for _,one in e.set do e.L.destroy(one) end end
end)
cam.CFrame=home r.QualityLevel,r.EditQualityLevel=q,eq
for _,e in shapes do e.part:Destroy() end clear()
local o={ok and "" or "ERR "..tostring(err)}
local base=tot.none.ms/tot.none.n
for _,k in {"old","new"} do local t=tot[k] o[#o+1]=("%s: one trail redrawn once: %.2f ms in all, of it our script %.2f"):format(k,(t.secs*1000-t.frames*base)/t.steps/12,t.script/t.steps*1000/12) end
return table.concat(o,"\n")..("\nempty frame %.2f; levels %s %s"):format(base,tostring(r.QualityLevel),tostring(r.EditQualityLevel))
