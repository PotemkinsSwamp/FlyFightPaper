-- Run on a single Studio client, with no profiler or saved test code.
local rs=game:GetService('RunService')
assert(game.PlaceId==0 and rs:IsStudio() and rs:IsClient())
local stats=game:GetService('Stats')
local ui=game:GetService('UserInputService')
local view={rows={},focused="unknown",done=false}
_G.battleMemory=view
local f=ui.WindowFocused:Connect(function() view.focused=true end)
local b=ui.WindowFocusReleased:Connect(function() view.focused=false end)
local function sample()
 -- Studio's command environment has its own Lua state. Use engine tags
 -- to compare the whole Studio process across samples.
 local prev=gcinfo()
 local function tag(k) return stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[k]) end
 for i=1,64 do
  local start=os.clock()
  local n,up,drop,long,peak,moves,over,draws,cpu,gpu,largest=0,0,0,0,0,0,0,0,0,0,0
  local frames=table.create(140)
  repeat
   local dt=rs.RenderStepped:Wait()*1000
   local heap=gcinfo()
   local diff=heap-prev
   if diff>0 then up+=diff else
    drop-=diff
    if diff< -64 then long=math.max(dt,long) end
   end
   if dt>20 then over+=1 end
   peak=math.max(peak,dt)
   largest=math.max(largest,diff)
   prev=heap
   n+=1
   frames[n]=dt
   cpu+=stats.RenderCPUFrameTime*1000
   gpu+=stats.RenderGPUFrameTime*1000
   draws+=stats.SceneDrawcallCount
   moves+=stats.MovingPrimitivesCount
  until os.clock()-start>=2
  local dur=os.clock()-start
  table.sort(frames)
  local rocks,planes=0,0
  for _,o in workspace:GetChildren() do if o.Name=="Flying clinker" then rocks+=1 end end
  for _,o in workspace.Planes:GetChildren() do if o:GetAttribute("State")=="FLYING" then planes+=1 end end
  local function r(x) return math.floor(x*10+.5)/10 end
  table.insert(view.rows,{at=math.round(workspace:GetServerTimeNow()),win=view.focused,rocks=rocks,air=planes,fps=r(n/dur),p95=r(frames[math.ceil(n*.95)]),p50=r(frames[math.ceil(n*.50)]),peak=r(peak),dropMax=r(long),heap=r(prev/1024),up=r(up/n),down=r(drop/n),jump=r(largest),total=r(stats:GetTotalMemoryUsageMb()),lua=r(tag("LuaHeap")),instances=r(tag("Instances")),parts=r(tag('GraphicsParts')),particles=r(tag('GraphicsParticles')),gui=r(tag('Gui')),tex=r(tag("GraphicsTexture")),meshes=r(tag('GraphicsMeshParts')),draws=math.round(draws/n),moving=math.round(moves/n),cpu=r(cpu/n),gpu=r(gpu/n),slow=over,n=n})
 end
end
task.spawn(function()
 local ok,e=pcall(sample)
 f:Disconnect() b:Disconnect()
 view.done=true view.err=if ok then "" else tostring(e)
end)
return {game.PlaceId,stats.MemoryTrackingEnabled}
