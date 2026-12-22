-- Throwaway probe (Play only): where every plane is drawn, each frame; afterwards the exact shapes are laid over those poses.
local RS=game:GetService("ReplicatedStorage");local H=game:GetService("HttpService");local Run=game:GetService("RunService")
local player=game:GetService("Players").LocalPlayer
local planes=workspace:WaitForChild("Planes")
local frames,on={},true
do -- a lap above the town, from wherever the takeoff leaves the plane
 local state=require(player.PlayerScripts:WaitForChild("FlyFightPaper"):WaitForChild("FlightController")).state
 local pts={Vector3.new(-1000,340,700),Vector3.new(-1000,340,-700),Vector3.new(1000,340,-700),Vector3.new(1000,340,700)}
 local i,first=nil,nil
 state.aimOverride=function(body)
  if not first then local l=body.CFrame.LookVector;first=body.Position+Vector3.new(l.X,0,l.Z).Unit*260;first=Vector3.new(first.X,340,first.Z) end
  local goal=i and pts[i] or first
  if (goal-body.Position).Magnitude<(i and 100 or 60) then
   if i then i=i%4+1 else local near=math.huge;for k,q in pts do local d=(q-body.Position).Magnitude if d<near then near=d;i=k end end end
   goal=pts[i]
  end
  return (goal-body.Position).Unit
 end
end
Run:BindToRenderStep("ClaudeGap",Enum.RenderPriority.Last.Value+1,function(dt)
 if not on then return end
 local mine=planes:FindFirstChild(tostring(player.UserId));local root=mine and mine:FindFirstChild("Root")
 if not root or mine:GetAttribute("State")~="FLYING" then return end
 local f={t=workspace:GetServerTimeNow(),dt=dt,me=root.CFrame,b={}}
 for _,m in planes:GetChildren() do local r=m~=mine and m:FindFirstChild("Root")
  if r then local ram=m:GetAttribute("ClaudeRam") if (r.Position-root.Position).Magnitude<330 then f.b[m.Name]={r.CFrame,ram} end end end
 table.insert(frames,f)
end)
local function ghost(model)
 local folder=Instance.new("Folder");local pieces={}
 for _,c in model.Colliders:GetChildren() do if c.Name:find("sticker") then continue end
  local g=c:Clone();for _,x in g:GetChildren() do if x:IsA("WeldConstraint") then x:Destroy() end end
  g.Anchored=true;g.CanCollide=false;g.CanTouch=false;g.CanQuery=true;g.Parent=folder
  table.insert(pieces,{g,model.Root.CFrame:ToObjectSpace(c.CFrame)})
 end
 folder.Parent=workspace;return {folder=folder,pieces=pieces}
end
script:GetAttributeChangedSignal("Analyse"):Connect(function()
 on=false
 local ok,err=pcall(function()
 local log=H:JSONDecode((function() local f=RS:WaitForChild("ClaudeServerLog");local t={} for i=1,f:GetAttribute("Parts") do t[i]=f:WaitForChild("p"..i).Value end return table.concat(t) end)())
 local base=CFrame.new(0,4000,0)
 local mineModel=planes[tostring(player.UserId)]
 local mine=ghost(mineModel);for _,x in mine.pieces do x[1].CFrame=base*x[2] end
 local ghosts={};local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Include
 local function place(g,cf) for _,x in g.pieces do x[1].CFrame=base*cf*x[2] end end
 local function touch(g,cf) place(g,cf);params.FilterDescendantsInstances={g.folder}
  for _,x in mine.pieces do if #workspace:GetPartsInPart(x[1],params)>0 then return true end end return false end
 local function gap(g,rel) -- studs the other plane must slide towards mine before paper meets paper
  local d=rel.Position.Magnitude;local u=rel.Position/math.max(d,1e-6);local last=0
  if touch(g,rel) then return 0 end
  for s=1.5,d,1.5 do if touch(g,rel-u*s) then
   for f=last+.25,s,.25 do if touch(g,rel-u*f) then return f end end return s end last=s end
  return d
 end
 -- where the frames of each pass are
 local rows={}
 for i,p in log.passes do
  local model=planes:FindFirstChild(p.id)
  if model and model:FindFirstChild("Colliders") then
   local g=ghosts[p.id] or ghost(model);ghosts[p.id]=g
   local pts={};local near=math.huge;local newsGap,newsAt
   local prev
   for _,f in frames do if f.t>p.start+.7 and f.t<p.fin and f.b[p.id] then
    local rel=f.me:ToObjectSpace(f.b[p.id][1])
    if prev then
     local steps=math.clamp(math.ceil((rel.Position-prev.Position).Magnitude/1.5),1,40)
     for k=1,steps do local c=prev:Lerp(rel,k/steps);table.insert(pts,{c.Position.Magnitude,c,f.t}) end
    end
    if p.ram and not newsAt and f.b[p.id][2]==p.n then newsAt=f.t;newsGap=gap(g,rel) end
    prev=rel
   end end
   local touched=false;local best=math.huge;local bestAt
   table.sort(pts,function(a,b) return a[1]<b[1] end)
   for _,q in pts do if q[1]>32 then break end if touch(g,q[2]) then touched=true;bestAt=q[3];break end end
   if touched then best=0 else for k=1,math.min(6,#pts) do local v=gap(g,pts[k][2]);if v<best then best=v;bestAt=pts[k][3] end end end
   if #pts>0 then table.insert(rows,{n=p.n,gap=best,at=bestAt,centre=pts[1][1],newsAt=newsAt,newsGap=newsGap,check=p.rel0 and gap(g,CFrame.new(unpack(p.rel0))) or nil}) end
  end
  if i%10==0 then script:SetAttribute("Done",i);task.wait() end
 end
 -- lag: when my screen showed each spot the server wrote down
 local lags={}
 local function when(pos,t,get,lo,hi)
  local bestD,bestT=math.huge,nil;local pa,pt
  for _,f in frames do if f.t>t+lo and f.t<t+hi then local q=get(f)
   if q then if pa then local ab=q-pa;local L=ab:Dot(ab);local k=L>0 and math.clamp((pos-pa):Dot(ab)/L,0,1) or 0
     local d=(pa+ab*k-pos).Magnitude;if d<bestD then bestD=d;bestT=pt+(f.t-pt)*k end end pa,pt=q,f.t else pa=nil end end end
  return bestT,bestD end
 for i,s in log.samples do
  lags[s.cond]=lags[s.cond] or {up={},down={}};local up,down=lags[s.cond].up,lags[s.cond].down
  local t,d=when(Vector3.new(unpack(s.me)),s.t,function(f) return f.me.Position end,-.6,.2);if t and d<2 then table.insert(up,s.t-t) end
  for id,q in s.bots do local t2,d2=when(Vector3.new(unpack(q)),s.t,function(f) return f.b[id] and f.b[id][1].Position end,-.1,.7);if t2 and d2<2 then table.insert(down,t2-s.t) end end
  if i%10==0 then task.wait() end
 end
 local dts={};for _,f in frames do table.insert(dts,f.dt) end;table.sort(dts)
 local function pc(t,q) return #t>0 and t[math.clamp(math.ceil(#t*q),1,#t)] or -1 end
 local lag={};for k,x in lags do table.sort(x.up);table.sort(x.down);lag[k]={up={pc(x.up,.1),pc(x.up,.5),pc(x.up,.9)},down={pc(x.down,.1),pc(x.down,.5),pc(x.down,.9)}} end
 local text=H:JSONEncode({rows=rows,lag=lag,frame={pc(dts,.5),pc(dts,.95),#dts},pieces=#mine.pieces})
 local v=Instance.new("Folder");v.Name="ClaudeResult";v:SetAttribute("Parts",math.ceil(#text/90000))
 for i=1,#text,90000 do local q=Instance.new("StringValue");q.Name="p"..(i//90000+1);q.Value=text:sub(i,i+89999);q.Parent=v end
 v.Parent=RS
 end)
 script:SetAttribute("Finished",ok and "ok" or tostring(err))
end)
script:SetAttribute("Ready",true)
