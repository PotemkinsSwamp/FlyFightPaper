-- Run on Server through Studio's project connection in SnowDay-FlightTest.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local F = require(game.ReplicatedStorage.FlyFightPaper.Trial.Frost)
local c=F.sites[1]
local far=Vector3.new(0,400,0)
for t=0,4800 do
 local n=0
 for i=1,4 do if F.phase(i,t/10) then n+=1 end end
 assert(n>=2 and n%2==0)
end
assert(F.phase(1,41) and F.phase(2,41) and not F.phase(1,42))
assert(F.contact(c,c,47,.1)==0)
assert(F.contact(c-Vector3.xAxis*220,c+Vector3.xAxis*220,4,.1)==1)
for _,hz in {10,30,60,144} do
 local s={seconds=120}
 for k=-hz,hz do F.travel(s,c+Vector3.new(220*k/hz,0,124.02),1/hz,8+k/hz) end
 assert(math.abs(s.seconds-60)<1)
end
assert(F.phase(3,nil)==false)
assert(F.contact(c+Vector3.yAxis*195,c+Vector3.yAxis*195,4,.1)==0)
local m=Instance.new("Model")
m:SetAttribute("Lift",20)
m:SetAttribute("Health",3)
local p={life=1,model=m,body={Position=far}}
local function step(dt) return F.step(p,dt,12,1,false) end
assert(step(30)==1 and math.abs(step(45)-.94)<1e-6 and step(100)==.88)
m:SetAttribute("Lift",0)
assert(step(1)==1 and F.step(p,1,12,1,true)==.88)
p.body.Position=c
assert(step(.1)==1 and m:GetAttribute("SnowHeat")=="Warm" and p.snow.seconds==0)
assert(m:GetAttribute("Lift")==0 and m:GetAttribute("Health")==3)
p.life+=1
p.body.Position=far
p.spawnProtectionUntil=16
assert(step(40)==1 and p.snow.seconds==0)
p.spawnProtectionUntil=0
m:SetAttribute("Lift",20)
assert(step(120)==.88)
p.life+=1
assert(step(.05)==1)
assert(F.step(p,12,12,nil,false)==1)
p.body.Position=Vector3.new(-453,640,-379)
assert(step(120)==1)
-- A fresh life during peak snow has ten unprotected seconds at full speed.
for _,at in {45,160,275,390} do
 p.life+=1
 p.body.Position=far
 for i=1,10 do assert(F.step(p,1,at+8+i,0,false)==1) end
 assert(F.step(p,1,at+19,0,false)<1)
 assert(F.step(p,29,at+21,0,false)==.78 and m:GetAttribute("SnowLoss")==.22)
 m:SetAttribute("Lift",0)
 assert(F.step(p,.1,at+22,0,false)==1 and m:GetAttribute("SnowLoss")==0)
 m:SetAttribute("Lift",20)
 assert(F.step(p,.1,at+41,0,false)==.88)
 local active=F.phase(1,at+42)
 p.body.Position=F.sites[active and 1 or 2]
 assert(F.step(p,.1,at+42,0,false)==1 and p.snow.seconds==0)
 assert(m:GetAttribute("Health")==3 and m:GetAttribute("Lift")==20)
end
m:Destroy()
return "Passed"
