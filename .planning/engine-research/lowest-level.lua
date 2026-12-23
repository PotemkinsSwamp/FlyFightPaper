-- Play client at Roblox's level 1 (settings().Rendering.QualityLevel set in Edit first): today against no town, planes' looks or signs. 2026-12-23
local S,RS=game:GetService("Stats"),game:GetService("RunService")
local pl=game.Players.LocalPlayer local pg=pl.PlayerGui
local function each(roots,class,prop,off) local kept={} return function(h) if h then table.clear(kept) for _,r in roots() do for _,d in r:GetDescendants() do if d:IsA(class) and d[prop]~=off then kept[d]=d[prop] d[prop]=off end end end else for d,v in kept do pcall(function() d[prop]=v end) end end end end
local function out(list) local kept={} return function(h) if h then table.clear(kept) for _,d in list() do kept[d]=d.Parent d.Parent=nil end else for d,p in kept do pcall(function() d.Parent=p end) end end end end
local function all(...) local t={...} return function(h) for _,f in t do f(h) end end end
local W=function() return {workspace} end
local arena=workspace.Arena
local groups={
 {"nothing",function() end},
 {"HUD words and buttons",each(function() return {pg} end,"ScreenGui","Enabled",false)},
 {"signs in the world",all(each(W,"LayerCollector","Enabled",false),each(function() return {pg} end,"SurfaceGui","Enabled",false),each(function() return {pg} end,"BillboardGui","Enabled",false))},
 {"the town's and room's pieces",out(function() local t={workspace.CityRug} for _,n in {"CityToys","ClassroomDecor","Ducts","Schoolyard"} do if arena:FindFirstChild(n) then t[#t+1]=arena[n] end end return t end)},
 {"the other planes' looks",out(function() local t={} for _,p in workspace.Planes:GetChildren() do if p.Name~=tostring(pl.UserId) and p:FindFirstChild("Appearance") then t[#t+1]=p.Appearance end end return t end)},
 {"particles, ribbons, beams",all(each(W,"ParticleEmitter","Enabled",false),each(W,"Trail","Enabled",false),each(W,"Beam","Enabled",false))},
 {"outlines",all(each(W,"Highlight","Enabled",false),each(function() return {pg} end,"Highlight","Enabled",false))},
}

local G=groups
local A={"today at the lowest level",function() end}
local B={"no town pieces, no planes' looks, no signs",all(G[4][2],G[5][2],G[3][2])}
local C={"the same, and no particles, ribbons, beams",all(G[4][2],G[5][2],G[3][2],G[6][2])}
groups={A,B,C}
local tot={}
local function flying() local p=workspace.Planes:FindFirstChild(tostring(pl.UserId)) return p and p:GetAttribute("State")=="FLYING" end
local t00=os.clock()
local ok,err=pcall(function()
 for round=1,3 do for i,g in groups do
  if os.clock()-t00>46 then break end
  g[2](true) task.wait(1)
  local t=tot[i] or {} tot[i]=t local t0=os.clock()
  while os.clock()-t0<3 do local dt=RS.RenderStepped:Wait() if flying() then t[#t+1]={dt*1000,S.RenderCPUFrameTime*1000,S.SceneDrawcallCount} end end
  g[2](false) task.wait(0.8)
 end end end)
local o={ok and "" or "ERR "..tostring(err)}
for i,g in groups do local t=tot[i] if t and #t>10 then local a,b,c={},0,0 for _,x in t do a[#a+1]=x[1] b+=x[2] c+=x[3] end table.sort(a) local s=0 for _,x in a do s+=x end
 o[#o+1]=("without %s: average %.2f ms, middle %.2f, slow 5%% %.2f, render %.2f, draws %.0f (%d frames)"):format(g[1],s/#a,a[math.ceil(#a/2)],a[math.ceil(#a*0.95)],b/#t,c/#t,#t) end end
groups[3][2](true) workspace:SetAttribute("L1Light",true) return table.concat(o,"\n")
