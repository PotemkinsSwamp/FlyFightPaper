"""Does a bot decide by its health whether to swerve from a player's plane (Tactics.breakOff, 2026-12-25), and how often do the two
still meet, beside the rule before it (a roll of 0.2 rookie to 0.8 ace, whatever the health)? Five pairs at once in open air.
joust: the player's plane flies straight at a bot that is chasing it. hunt: it steers to hit the bot, a quarter second late.
  python standing.py STUDIO_ID PRESSES SECONDS  (Studio in Play at the menu, muted; PRESSES of "Your bot level": 1 = rookies, 3 = the best)"""
import sys, time
import drive
drive.SID = sys.argv[1]
from drive import lua
REFEREE = r'''
local D=game.ServerScriptService.FlyFightPaper local R=game.ReplicatedStorage.FlyFightPaper
local F,B=require(D.FlightService),require(D.BotService) local Rules,Tactics=require(R.Shared.FlightRules),require(R.Shared.BotTactics)
F.damage=function() return 0 end F.ram=function() end F.destroy=function() end F.impact=function() end
local OLD={rookie=.2,regular=.4,experienced=.6,ace=.8} local steer,breakOff=B.steer,Tactics.breakOff
local hunting,pairOf,current,tier={},{},nil,"rookie" local rng=Random.new(7)
Tactics.breakOff=function(bots,profile,nerve,mine,theirs,roll)
 if current and current.rule=="old" then return roll<OLD[tier] and profile.dodge_ahead_seconds or 0 end
 return breakOff(bots,profile,nerve,mine,theirs,roll)
end
local cells={} for _,kind in {"joust","hunt"} do for _,st in {"weaker","even","stronger"} do for _,rule in {"old","new"} do table.insert(cells,{kind=kind,st=st,rule=rule,n=0,hit=0,close=0}) end end end
local HEALTH={weaker={60,100},even={100,100},stronger={100,60}} local turnOf=0
local spots={Vector3.new(-750,370,-420),Vector3.new(-750,370,420),Vector3.new(0,370,0),Vector3.new(750,370,-420),Vector3.new(750,370,420)}
local function begin(k,now)
 turnOf=turnOf%#cells+1 k.cell=cells[turnOf] k.rule=k.cell.rule k.log={}
 local v,h=k.victim,k.hunter local a=rng:NextNumber(-math.pi,math.pi)
 local toward=CFrame.Angles(0,a,0).LookVector local joust=k.cell.kind=="joust"
 local head=joust and toward or CFrame.Angles(0,rng:NextNumber(-math.pi,math.pi),0).LookVector
 local from=k.spot+toward*(joust and 420 or 230)+Vector3.yAxis*rng:NextNumber(-20,20)
 v.body.CFrame=CFrame.lookAlong(k.spot,head) v.body.AssemblyLinearVelocity=head*v.stats.speed
 local x=HEALTH[k.cell.st] v.model:SetAttribute("Health",x[1]) h.model:SetAttribute("Health",x[2])
 k.heading=(k.spot-from).Unit h.body.CFrame=CFrame.lookAlong(from,k.heading) h.body.AssemblyLinearVelocity=k.heading*h.stats.speed
 local b=k.brains[v.id]
 if b then b.heading=head b.coming=nil b.avoid=nil b.evadeUntil=nil b.extendUntil=nil b.move=nil if joust then b.target=h b.mode="chase" b.direct=true b.goal=from b.route={from} b.samples=nil b.lastSeen=now b.lastKnown=from b.lastVelocity=h.body.AssemblyLinearVelocity b.pursueUntil=now+9 end end
 k.at=now k.best=1e9
end
local function asPlayer(p) setmetatable(p,{__index=function(_,n) if n=="player" and current then return true end end}) end
B.steer=function(self,p,b,dt,now)
 p.keepLift=true
 local k=pairOf[p]
 if not k then
  for _,q in hunting do if not q.victim then q.victim=p pairOf[p]=q k=q break end end
  if not k and #hunting<5 then k={spot=spots[#hunting+1],hunter=p} table.insert(hunting,k) pairOf[p]=k asPlayer(p) end
 end
 if not k then p.drive.VectorVelocity=Vector3.zero return end
 k.brains=self.brains
 if not (k.hunter and k.victim) then return steer(self,p,b,dt,now) end
 if not k.at then begin(k,now) end
 if p==k.victim then current=k tier=b.tier local ok,err=pcall(steer,self,p,b,dt,now) current=nil if not ok then warn(err) end return end
 local v=k.victim
 if k.cell.kind=="hunt" then
  table.insert(k.log,{now,v.body.Position,v.body.AssemblyLinearVelocity}) while #k.log>1 and now-k.log[2][1]>=.25 do table.remove(k.log,1) end
  local old=k.log[1] local o,rel=old[2]+old[3]*(now-old[1])-p.body.Position,old[3]
  local t=o.Magnitude/p.stats.speed for _=1,4 do t=math.min((o+rel*t).Magnitude/p.stats.speed,2.5) end
  k.heading=Rules.turnDirection(k.heading,(o+rel*t).Unit,math.rad(p.stats.turn)*dt)
 end
 p.drive.VectorVelocity=k.heading*p.stats.speed p.orientation.CFrame=CFrame.lookAlong(Vector3.zero,k.heading)
 local far=(v.body.Position-p.body.Position).Magnitude k.best=math.min(k.best,far)
 local hit=now-k.at>.3 and far<40 and self.flight:touching(p,v)
 if hit or now-k.at>4 or now-k.at>1 and far>k.best+60 then
  local c=k.cell c.n+=1 c.close+=k.best if hit then c.hit+=1 end
  local o={tier} for _,c in cells do table.insert(o,("%s, bot %s, %s rule: %d of %d met, nearest on average %d"):format(c.kind,c.st,c.rule,c.hit,c.n,c.n>0 and c.close/c.n or -1)) end
  script:SetAttribute("Out",table.concat(o,"\n")) begin(k,now)
 end
end
script:SetAttribute("Ready",true)'''
print(lua("Client", f'local R=game.ReplicatedStorage.FlyFightPaper local r=R:WaitForChild("RoundAction",30) task.wait(3) r:FireServer("mapReady") task.wait(2) r:FireServer("join") for i=1,20 do task.wait(1) local m=workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId)) if m and m:GetAttribute("State")=="DESK" and i>5 then break end end for i=1,{sys.argv[2]} do r:FireServer("devPilotLevel") task.wait(.5) end return "level "..tostring(game.Players.LocalPlayer:GetAttribute("DevPilotLevel"))'), flush=True)
time.sleep(8)
lua("Server", f'local s=Instance.new("Script") s.Name="ClaudeStanding" s.Source=[==[{REFEREE}]==] s.Parent=game.ServerScriptService return 1')
time.sleep(float(sys.argv[3]))
print(lua("Server", 'local s=game.ServerScriptService.ClaudeStanding return tostring(s:GetAttribute("Ready")).."\\n"..tostring(s:GetAttribute("Out"))'))
