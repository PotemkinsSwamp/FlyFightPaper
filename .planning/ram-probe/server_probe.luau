-- Throwaway probe (Play only): real bots flown past the player's plane; the real server loop decides hits, logged silently.
local RS=game:GetService("ReplicatedStorage");local H=game:GetService("HttpService");local Run=game:GetService("RunService")
local dir=game:GetService("ServerScriptService").FlyFightPaper
local Flight,Bots=require(dir.FlightService),require(dir.BotService)
local cfg=H:JSONDecode(script:GetAttribute("Config"))
local rng=Random.new(cfg.seed)
local passes,samples,plans,n={},{},{},0
local live=true
local function me() for _,p in pairs(Flight.active.pilots) do if p.player then return p end end end
local oldRam,oldDamage,oldDestroy,oldImpact,oldSteer=Flight.ram,Flight.damage,Flight.destroy,Flight.impact,Bots.steer
Flight.damage=function() return 0 end
Flight.destroy=function() end
Flight.impact=function() end
Flight.ram=function(self,a,b,now)
 local bot=a.player and b or b.player and a
 if not bot then return end
 bot.lastContact=now -- as the real rule: this pair is quiet for 0.6 s
 local plan=plans[bot.id];if not plan or now<plan.start+.7 then return end
 if not plan.row.ram then
  plan.row.ram=now
  plan.row.closing=((a.previousVelocity or Vector3.zero)-(b.previousVelocity or Vector3.zero)).Magnitude
  plan.row.rel0={me().body.CFrame:ToObjectSpace(bot.body.CFrame):GetComponents()}
  bot.model:SetAttribute("ClaudeRam",plan.row.n)
 end
end
-- The new rule, silent (FlightService:rammed): what the player's screen said, and whether the server would agree.
RS.FlyFightPaper:SetAttribute("ScreenRams","silent")
local FR=require(RS.FlyFightPaper.Shared.FlightRules)
-- How long ago the server's record has the bot nearest to where the player's plane is about now.
local function nearestAgo(self,p,model,now)
 local best,ago=math.huge,nil
 local at=p.body.Position+p.body.AssemblyLinearVelocity*.12
 for _,s in self.trackOf(self.byId[model.Name]) do local d=(s.cf.Position-at).Magnitude if d<best then best=d;ago=now-s.at end end
 return ago
end
local oldRammed=Flight.rammed
Flight.rammed=function(self,p,model)
 local ok,near=oldRammed(self,p,model)
 local now=workspace:GetServerTimeNow()
 local plan=typeof(model)=="Instance" and plans[model.Name]
 if plan then
  local row=plan.row
  if now<plan.start+.75 then row.early=true
  elseif not row.claim then
   row.claim=now;row.agreed=ok
   if near then row.near=near-FR.planeReach(p.model)-FR.planeReach(model);row.ago=nearestAgo(self,p,model,now) end
  end
 end
 return ok,near
end
local function inside(v) return math.abs(v.X)<1330 and math.abs(v.Z)<1030 and v.Y>230 and v.Y<600 end
local function make(p,mine,now)
 local pp,pv=mine.body.Position,mine.body.AssemblyLinearVelocity
 local T=1.35
 for _=1,60 do
  local yaw,pitch=rng:NextNumber(0,2*math.pi),math.asin(rng:NextNumber(-.5,.5))
  local d=Vector3.new(math.cos(yaw)*math.cos(pitch),math.sin(pitch),math.sin(yaw)*math.cos(pitch))
  local speed=cfg.botSpeed or p.stats.speed
  local v=d*speed
  local rel=v-pv
  if rel.Magnitude>=30 then
   local set=rng:NextNumber()<.5 and "A" or "B"
   -- offset: even over a disc square to the way the two close
   local u=rel.Unit;local s=(math.abs(u.Y)<.9 and Vector3.yAxis or Vector3.xAxis):Cross(u).Unit;local w=u:Cross(s)
   local r,a=cfg.radius[set]*math.sqrt(rng:NextNumber()),rng:NextNumber(0,2*math.pi)
   local off=(s*math.cos(a)+w*math.sin(a))*r+(set=="B" and pv*cfg.lead or Vector3.zero)
   local meet=pp+pv*T+off
   local from=meet-v*T
   if inside(from) and inside(meet) and inside(meet+v*.5) then
    n+=1
    local row={cond=cfg.cond,n=n,id=p.id,set=set,start=now,tc=now+T,fin=now+T+.75,vb=speed,vp=pv.Magnitude,rel=rel.Magnitude,angle=math.deg(math.acos(math.clamp(d:Dot(pv.Unit),-1,1))),r=r}
    table.insert(passes,row)
    p.body.CFrame=CFrame.lookAt(from,from+v);p.body.AssemblyLinearVelocity=v
    return {start=now,tc=now+T,fin=now+T+.75,off=off,v=v,row=row}
   end
  end
 end
end
Bots.steer=function(self,p,b,dt,now)
 local mine=me();if not mine then return end
 mine.keepLift,p.keepLift=true,true
 mine.spawnProtectionUntil=math.huge -- (walls can't crumple the player's plane on their screen; WallsSafe would stop the new rule too)
 if mine.model:GetAttribute("State")~="FLYING" then return end
 if mine.stats.speed~=cfg.mySpeed then mine.stats.speed=cfg.mySpeed;mine.model:SetAttribute("Speed",cfg.mySpeed) end
 local plan=plans[p.id]
 if live and (not plan or now>plan.fin) then plan=make(p,mine,now);plans[p.id]=plan end
 if not plan then return end
 local left=plan.tc-now
 if left>.5 then
  plan.v=(mine.body.Position+mine.body.AssemblyLinearVelocity*left+plan.off-p.body.Position)/left
  plan.row.vb,plan.row.rel=plan.v.Magnitude,(plan.v-mine.body.AssemblyLinearVelocity).Magnitude
 end
 p.drive.VectorVelocity=plan.v;p.orientation.CFrame=CFrame.lookAt(Vector3.zero,plan.v)
end
local clock=0
Run.Heartbeat:Connect(function(dt)
 clock+=dt;if clock<.25 or not live then return end;clock=0
 local mine=me();if not mine or mine.model:GetAttribute("State")~="FLYING" then return end
 local now=workspace:GetServerTimeNow()
 local function v(p) local q=p.body.Position return {math.round(q.X*10)/10,math.round(q.Y*10)/10,math.round(q.Z*10)/10} end
 local row={cond=cfg.cond,t=now,me=v(mine),bots={}}
 for id,plan in pairs(plans) do local p=Flight.active.byId[id]
  if p and now>plan.start+.9 and now<plan.fin-.35 then row.bots[id]=v(p) end end
 table.insert(samples,row)
end)
script:GetAttributeChangedSignal("Stop"):Connect(function()
 live=false;task.wait(1.5)
 local text=H:JSONEncode({passes=passes,samples=samples,cfg=cfg})
 local out=Instance.new("Folder");out.Name="ClaudeServerLog";out:SetAttribute("Parts",math.ceil(#text/90000))
 for i=1,#text,90000 do local v=Instance.new("StringValue");v.Name="p"..(i//90000+1);v.Value=text:sub(i,i+89999);v.Parent=out end
 out.Parent=RS
 script:SetAttribute("Count",n)
end)
script:GetAttributeChangedSignal("Config"):Connect(function()
 live=false;task.wait(3);cfg=H:JSONDecode(script:GetAttribute("Config"));live=true
end)
script:SetAttribute("Ready",true)
while true do task.wait(1);script:SetAttribute("Count",n) end
