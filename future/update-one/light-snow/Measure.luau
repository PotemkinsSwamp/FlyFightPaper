-- Run manually in the private Studio client during a 12-plane match.
assert(game.GameId==10797881360 and game.PlaceId==133648410552438 and game:GetService("RunService"):IsStudio())
assert(workspace:GetAttribute("ActiveRoom")=="Snow")
local R=game.ReplicatedStorage.FlyFightPaper
local me=game.Players.LocalPlayer
local function pilot()
    local plane=workspace.Planes:FindFirstChild(tostring(me.UserId))
    return plane and plane:GetAttribute("State")
end
local rs=game:GetService("RunService")
local stats=game:GetService("Stats")
local looks=require(R.Shared.LooksRules)
local weather=require(R.Trial.Blizzard)
local f={ms={},cpu={},gpu={},tris={},calls={}}
local report={min=20,max=0,air=0,miss=0,power=0,low=R:GetAttribute("Quality"),camera=tostring(workspace.CurrentCamera.ViewportSize),age=workspace:GetServerTimeNow()-R:GetAttribute("SnowRound"),minimumPower=1,peakPower=0}
local now=os.clock()
local n=0 local total=0 local sampled=0
repeat
 local dt=rs.RenderStepped:Wait()
 n+=1 total+=dt
 f.ms[n]=dt*1000 f.cpu[n]=stats.RenderCPUFrameTime*1000 f.gpu[n]=stats.RenderGPUFrameTime*1000 f.tris[n]=stats.SceneTriangleCount f.calls[n]=stats.SceneDrawcallCount
 if n%10==1 then
  sampled+=1
  local models=workspace.Planes:GetChildren() local air=0
  for _,p in models do
   local item=looks.item(p:GetAttribute("Skin") or "")
   if not item or item.tier~="mythical" or item.trail~=p:GetAttribute("Trail") then report.miss+=1 end
   if p:GetAttribute("State")=="FLYING" then air+=1 end
  end
  if pilot()=="FLYING" then report.pilot=(report.pilot or 0)+1 end
  report.air+=air report.min=math.min(report.min,#models) report.max=math.max(report.max,#models)
  local power=weather.current()
  report.minimumPower=math.min(report.minimumPower,power) report.peakPower=math.max(report.peakPower,power)
  report.power+=power
 end
until total>=5 or workspace:GetAttribute("ActiveRoom")~="Snow"
for k,list in f do table.sort(list) report[k]=math.round(list[math.ceil(n*.5)]*100)/100 end
report.p95=math.round(f.ms[math.ceil(n*.95)]*100)/100 report.fps=math.round(n/total*10)/10 report.air=math.round(report.air/sampled*10)/10 report.power=math.round(report.power/sampled*100)/100
report.sampled=sampled
report.mem=math.round(stats:GetTotalMemoryUsageMb()) report.frames=n
return report
