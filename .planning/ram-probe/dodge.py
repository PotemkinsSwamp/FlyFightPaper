"""How often does a pilot who only tries to ram hit a bot, with the bots' old perfect dodge and the new one? Five pairs at once in
open air, the same starts for both: the attacker turns and flies like a player's plane, the victim is flown by its own brain.
  python dodge.py STUDIO_ID PRESSES SECONDS  (Studio in Play at the menu, muted; PRESSES of "Your bot level": 1 = rookies, 3 = the best; a 4th word turns on "Bots fly straight")"""
import sys, time
import drive
drive.SID = sys.argv[1]
from drive import lua
REFEREE = r'''
local D=game.ServerScriptService.FlyFightPaper local R=game.ReplicatedStorage.FlyFightPaper
local F,B=require(D.FlightService),require(D.BotService) local Rules=require(R.Shared.FlightRules)
F.damage=function() return 0 end F.ram=function() end F.destroy=function() end F.impact=function() end
local dodges,steer=B.dodges,B.steer local hunting,pairOf,seeing={},{},false
B.dodges=function(self,p,b,...) local k=pairOf[p] if k and k.mode~="new" then return k.mode=="old" end return dodges(self,p,b,...) end
local count={old={0,0},new={0,0},never={0,0}} local NEXT={new="old",old="never",never="new"} local rng=Random.new(7)
-- How close a miss was: the hunter's pieces grown by so many studs, against the victim's.
local MARGINS={0,1,2,3,4,6,8} local within={} for i in MARGINS do within[i]=0 end local tries=0
local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Include
local function grown(h,v,from)
 op.FilterDescendantsInstances={v.model.Colliders}
 for i,m in MARGINS do if i>=from then break end for _,piece in h.model.Colliders:GetChildren() do if #workspace:GetPartBoundsInBox(piece.CFrame,piece.Size+Vector3.one*2*m,op)>0 then return i end end end
 return from
end
local spots={Vector3.new(-750,370,-420),Vector3.new(-750,370,420),Vector3.new(0,370,0),Vector3.new(750,370,-420),Vector3.new(750,370,420)}
local function begin(k,now)
 k.mode=NEXT[k.mode] k.log={} if k.mode=="new" then k.a,k.b,k.c=rng:NextNumber(-math.pi,math.pi),rng:NextNumber(-math.pi,math.pi),rng:NextNumber(-30,30) end
 local head=CFrame.Angles(0,k.a,0).LookVector local from=k.spot+CFrame.Angles(0,k.b,0).LookVector*230+Vector3.yAxis*k.c
 local v,h=k.victim,k.hunter
 v.body.CFrame=CFrame.lookAlong(k.spot,head) v.body.AssemblyLinearVelocity=head*v.stats.speed
 local brain=k.brains[v.id] if brain then brain.heading=head brain.coming=nil brain.avoid=nil end
 k.heading=(k.spot-from).Unit h.body.CFrame=CFrame.lookAlong(from,k.heading) h.body.AssemblyLinearVelocity=k.heading*h.stats.speed
 k.at=now k.best=1e9 k.near=#MARGINS+1
end
B.steer=function(self,p,b,dt,now)
 p.keepLift=true
 local k=pairOf[p]
 if not k then
  for _,q in ipairs(hunting) do if not q.hunter then q.hunter=p pairOf[p]=q setmetatable(p,{__index=function(_,n) if n=="player" and seeing then return true end end}) break
   elseif not q.victim then q.victim=p pairOf[p]=q break end end
  k=pairOf[p]
  if not k and #hunting<5 then local q={spot=spots[#hunting+1],hunter=p,mode="never"} table.insert(hunting,q) pairOf[p]=q setmetatable(p,{__index=function(_,n) if n=="player" and seeing then return true end end}) k=q end
 end
 if not k then p.drive.VectorVelocity=Vector3.zero return end
 k.brains=self.brains
 if not (k.hunter and k.victim) then return steer(self,p,b,dt,now) end
 if not k.at then begin(k,now) end
 if p==k.victim then seeing=true local ok,err=pcall(steer,self,p,b,dt,now) seeing=false if not ok then warn(err) end return end
 -- the hunter: a player's plane at full speed, its own turn rate, straight at where the two would meet
 -- (as a person sees it: a quarter of a second old, carried on straight)
 local v=k.victim table.insert(k.log,{now,v.body.Position,v.body.AssemblyLinearVelocity}) while #k.log>1 and now-k.log[2][1]>=.25 do table.remove(k.log,1) end
 local old=k.log[1] local o,rel=old[2]+old[3]*(now-old[1])-p.body.Position,old[3]
 local t=o.Magnitude/p.stats.speed for _=1,4 do t=math.min((o+rel*t).Magnitude/p.stats.speed,2.5) end
 k.heading=Rules.turnDirection(k.heading,(o+rel*t).Unit,math.rad(p.stats.turn)*dt)
 p.drive.VectorVelocity=k.heading*p.stats.speed p.orientation.CFrame=CFrame.lookAlong(Vector3.zero,k.heading)
 local far=(v.body.Position-p.body.Position).Magnitude k.best=math.min(k.best,far)
 local hit=now-k.at>.3 and far<40 and self.flight:touching(p,v)
 if now-k.at>.3 and far<45 then k.near=grown(p,v,k.near) end
 if hit or now-k.at>4 or now-k.at>1 and far>k.best+60 then
  tries+=1 for i in MARGINS do if hit or k.near<=i then within[i]+=1 end end count[k.mode][2]+=1 if hit then count[k.mode][1]+=1 end
  script:SetAttribute("Out",("new dodge: %d of %d tries hit | old dodge: %d of %d | never dodging: %d of %d | all %d tries, within studs %s | bots %s"):format(count.new[1],count.new[2],count.old[1],count.old[2],count.never[1],count.never[2],tries,(function() local t={} for i,m in MARGINS do table.insert(t,m..": "..math.round(100*within[i]/tries).."%") end return table.concat(t,", ") end)(),tostring(R:GetAttribute("DevBotMix"))))
  begin(k,now)
 end
end
script:SetAttribute("Ready",true)'''
STRAIGHT = 'r:FireServer("devStraight") task.wait(.5)' if len(sys.argv) > 4 else ''
print(lua("Client", f'local R=game.ReplicatedStorage.FlyFightPaper local r=R:WaitForChild("RoundAction",30) task.wait(3) r:FireServer("mapReady") task.wait(2) r:FireServer("join") for i=1,20 do task.wait(1) local m=workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId)) if m and m:GetAttribute("State")=="DESK" and i>5 then break end end for i=1,{sys.argv[2]} do r:FireServer("devPilotLevel") task.wait(.5) end {STRAIGHT} return "straight "..tostring(R:GetAttribute("DevStraight")).." rule "..tostring(R:GetAttribute("ScreenRams")).." level "..tostring(game.Players.LocalPlayer:GetAttribute("DevPilotLevel"))'), flush=True)
time.sleep(8)
lua("Server", f'local s=Instance.new("Script") s.Name="ClaudeDodge" s.Source=[==[{REFEREE}]==] s.Parent=game.ServerScriptService return 1')
time.sleep(float(sys.argv[3]))
print(lua("Server", 'local s=game.ServerScriptService.ClaudeDodge return tostring(s:GetAttribute("Ready")).." "..tostring(s:GetAttribute("Out"))'))
