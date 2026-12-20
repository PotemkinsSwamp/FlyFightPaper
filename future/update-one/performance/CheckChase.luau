-- ThreeMaps only. Start on launch. Read the client counters for at most
-- twelve seconds, preserving a separate count for the opening six.
-- This does not launch, move the camera or change the room or roster.
local rs=game:GetService("RunService")
assert(game.PlaceId==0 and rs:IsStudio() and rs:IsClient())
local stats=game:GetService('Stats')
local now=os.clock
local out={}
local frames={}
local function state()
 local p=workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId))
 return p and p:GetAttribute("State")
end
local begin=now()
repeat rs.RenderStepped:Wait() until state()=="FLYING" or now()-begin>=10
if state()~="FLYING" then return {fail=state()} end
local tick0=now()
local first6,at6,peakAir,over=0,0,0,0
local cpu,gpu,draw,shadow,tris,mv,slow,worst,phys,tooSlow=0,0,0,0,0,0,0,0,0,0
local when=tick0
local camera=workspace.CurrentCamera
local cf=camera.CFrame
local q=stats.FrameRateManager
out.res=tostring(camera.ViewportSize)
out.quality=q.AverageQualityLevel:GetValueString()
out.fov=camera.FieldOfView
out.track=stats.MemoryTrackingEnabled
local function timed(x) return math.round(x*100)/100 end
local air,n,rlo,rhi,rocks,peak,low,heap,pc,f,valid=0,0,10000,0,0,0,1e6,0,0,0,true
local lets={}
for _,v in require(game.ReplicatedStorage.FlyFightPaper.Generated.Looks).skins do if v.tier=="mythical" then lets[v.id]=v.trail end end
repeat
 local dt=rs.RenderStepped:Wait()*1e3
 table.insert(frames,dt)
 if dt>1000/60 then over+=1 end
 if dt>20 then slow+=1 end
 if dt>100/3 then tooSlow+=1 end
 cpu+=stats.RenderCPUFrameTime*1000 gpu+=stats.RenderGPUFrameTime*1000
 phys+=stats.PhysicsStepTime*1000
 draw+=stats.SceneDrawcallCount shadow+=stats.ShadowsDrawcallCount
 tris+=stats.SceneTriangleCount mv+=stats.MovingPrimitivesCount
 if now()>=when then
  when+=1
  local count=0
  for _,item in workspace:GetChildren() do if item.Name=="Flying clinker" then count+=1 end end
  local total=stats:GetTotalMemoryUsageMb()
  peak=math.max(peak,total) low=math.min(low,total)
  if stats.MemoryTrackingEnabled then
   heap+=stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.LuaHeap)
   pc+=stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsParticles)
  end
  n+=1
  local all=workspace.Planes:GetChildren()
  local ids={} local flying=0
  for _,p in all do
   local skin=p:GetAttribute("Skin") or ""
   if not lets[skin] or lets[skin]~=p:GetAttribute("Trail") then valid=false end
   ids[skin]=(ids[skin] or 0)+1
   if p:GetAttribute("State")=="FLYING" then air+=1 flying+=1 end
  end
  peakAir=math.max(peakAir,flying)
  if #all~=12 then valid=false end
  for _,j in ids do if j~=2 then valid=false end end
  rocks+=count rlo=math.min(rlo,count) rhi=math.max(rhi,count)
  f+=workspace:FindFirstChild("FireShots") and #workspace.FireShots:GetChildren() or 0
  worst=math.max(worst,(cf.Position-camera.CFrame.Position).Magnitude)
 end
 if first6==0 and now()-tick0>=6 then first6=#frames at6=now()-tick0 end
until now()-tick0>=12 or state()~="FLYING"
out.endState=state()
out.first6=first6
out.time6=timed(at6)
out.peakAir=peakAir
out.over=over
local duration=now()-tick0
local m=#frames
table.sort(frames)
out.frames=m out.secs=timed(duration) out.fps=timed(m/duration)
out.p50=timed(frames[math.ceil(m*.5)]) out.p95=timed(frames[math.ceil(m*.95)]) out.p99=timed(frames[math.ceil(m*.99)])
out.slow=slow out.slowest=tooSlow out.hitch=timed(frames[m])
out.cpu=timed(cpu/m) out.gpu=timed(gpu/m) out.phys=timed(phys/m)
out.draw=math.round(draw/m) out.shadows=math.round(shadow/m)
out.triangles=math.round(tris/m) out.moving=math.round(mv/m)
out.air=timed(air/n) out.allMythical=valid out.pos=timed(worst)
out.rocks=timed(rocks/n) out.minR=rlo out.maxR=rhi out.fires=timed(f/n)
out.peak=math.round(peak) out.low=math.round(low) out.lua=timed(heap/n) out.particles=timed(pc/n)
out.room=workspace:GetAttribute('ActiveRoom')
local emberCount=0
for _,c in workspace.Terrain:GetChildren() do if c.Name=="FireShotEmber" then emberCount+=1 end end
out.emitters=emberCount
out.size=stats:GetTotalMemoryUsageMb()
return out
