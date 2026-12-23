-- Edit, on the light-mode branch: every big trail flown, put to rest, woken 900 studs away: worst frame, and anything left behind. 2026-12-23
local RS=game:GetService("RunService")
local Root=game.ReplicatedStorage.FlyFightPaper
local C=game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
local fresh=C.LegendaryTrailEffects:Clone() fresh.Name="LTEfresh" fresh.Archivable=false fresh.Parent=C local L=require(fresh) local Cfg=require(Root.Generated.Trails)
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
 do
  local plane=Instance.new("Model") local r=Instance.new("Part") r.Name="Root" r.Anchored=true r.Transparency=1 r.Size=Vector3.new(14,2,15) r.Parent=plane plane.Parent=f
  local s0=L.new(kind,f,shapes,Root:FindFirstChild("Assets"),os.clock(),nil,kind=="paint" and v[2].pieces[1].colors or v[2].colors,plane)
  local errs={} local seen={}
  local function fly(at,n,tag) local w,sc,vis=0,0,0 for i=1,n do local cf=at*CFrame.new(0,0,-i*1.2) r.CFrame=cf local a=os.clock() local g,e=pcall(L.step,s0,os.clock(),cf,1) sc=math.max(sc,(os.clock()-a)*1000) if not g then errs[tag..tostring(e):sub(1,80)]=true end w=math.max(w,RS.Heartbeat:Wait()*1000) end
   for _,p in s0.anchor:GetDescendants() do if p:IsA("BasePart") and p.Transparency<1 and p.LocalTransparencyModifier<1 and math.abs(p.Position.Y)<5000 then vis+=1 local d=(p.Position-(at*CFrame.new(0,0,-n*1.2)).Position).Magnitude if d>260 then errs[tag.."left behind "..p.Name.." "..math.round(d)]=true end end end return w,sc,vis end
  local _,_,v1=fly(eye*CFrame.new(0,0,-150),250,"first ")
  while os.clock()-s0.start<2.05 do RS.Heartbeat:Wait() end
  local kept=L.rest(s0,os.clock()) task.wait(0.3)
  local a=os.clock() L.wake(s0,f) local wk=(os.clock()-a)*1000
  local w,sc,v2=fly(eye*CFrame.new(900,0,-150)*CFrame.Angles(0,1,0),110,"back ")
  pcall(L.destroy,s0)
  local e={} for k in errs do e[#e+1]=k end
  best=("%s: kept %s, back in: worst frame %.1f, our step %.2f, parts seen %d then %d %s"):format(kind,tostring(kept),w,sc+wk,v1,v2,#e>0 and "ERR "..table.concat(e,"; "):sub(1,200) or "")
  plane:Destroy()
 end
 out[#out+1]=best
end
fresh:Destroy() f:Destroy() for _,s in shapes do s.part:Destroy() end
table.sort(out) return ("plain frame %.1f ms (Edit)\n"):format(base[15])..table.concat(out,"\n")
