-- Edit, through tools/studio_cli.py: what each big trail costs to build from nothing (LegendaryTrailEffects.new and its first steps). 2026-12-23
local RS=game:GetService("RunService")
local Root=game.ReplicatedStorage.FlyFightPaper
local C=game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
local L=require(C.LegendaryTrailEffects) local Cfg=require(Root.Generated.Trails)
local AS=game:GetService("AssetService")
local shapes={}
for model,id in Cfg.meshes do if type(id)=="number" and id>0 then pcall(function() local p=AS:CreateMeshPartAsync(Content.fromUri("rbxassetid://"..id)) p.Anchored=true local s=p.Size local m=math.max(s.X,s.Y,s.Z) shapes[model]={part=p,unit=s/m,long="Z"} end) end end
for _,m in {"ball","square","soft"} do local p=Instance.new("Part") p.Anchored=true p.Size=Vector3.one shapes[m]=shapes[m] or {part=p,unit=Vector3.one,long="X"} end
local f=Instance.new("Folder") f.Name="TrailCost" f.Archivable=false f.Parent=workspace.CurrentCamera
local kinds={} for id,t in Cfg.trails do if t.effect and not kinds[t.effect] then kinds[t.effect]={id,t} end end
local out={} local start=os.clock()
local eye=workspace.CurrentCamera.CFrame
local base={} for i=1,30 do base[i]=RS.Heartbeat:Wait()*1000 end table.sort(base)
for kind,v in kinds do
 if os.clock()-start>50 then break end
 local best
 for round=1,2 do -- the second one: the shape's data already loaded, as in a match
  local plane=Instance.new("Model") local r=Instance.new("Part") r.Name="Root" r.Anchored=true r.Transparency=1 r.Size=Vector3.new(14,2,15) r.Parent=plane plane.Parent=f
  local now=os.clock() local t0=os.clock()
  local ok,s=pcall(L.new,kind,f,shapes,Root:FindFirstChild("Assets"),now,nil,kind=="paint" and v[2].pieces[1].colors or v[2].colors,plane)
  local call=(os.clock()-t0)*1000 local worst,script,errs=0,0,nil
  if ok then
   local at=eye*CFrame.new(0,0,-150)
   for i=1,40 do local dt=RS.Heartbeat:Wait() worst=math.max(worst,dt*1000) local a=os.clock() local good,e=pcall(L.step,s,os.clock(),at*CFrame.new(0,0,-i*2),1) script=math.max(script,(os.clock()-a)*1000) if not good then errs=tostring(e):sub(1,60) end end
   pcall(L.destroy,s)
  else errs=tostring(s):sub(1,60) end
  best=("%s (%s): new %.2f ms, worst step %.2f, worst frame %.1f %s"):format(kind,v[1],call,script,worst,errs or "")
  plane:Destroy() task.wait(0.05)
 end
 out[#out+1]=best
end
f:Destroy() for _,s in shapes do s.part:Destroy() end
table.sort(out) return ("plain frame %.1f ms (Edit)\n"):format(base[15])..table.concat(out,"\n")
