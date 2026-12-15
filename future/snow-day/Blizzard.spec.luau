-- Server or client, local Snow Day rehearsal. No clocks or game objects changed.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local B=require(game.ReplicatedStorage.FlyFightPaper.Trial.Blizzard)
local wet,warnings,runs=0,0,0
local before=0
for k=0,4800 do
	local t=k/10
	local power,n,sign=B.sample(t)
	assert(power>=0 and power<=1 and math.abs(power-before)<.055,t)
	if n>0 then
		assert(n<=8 and power==0 and (math.ceil(100-t)==n or math.ceil(300-t)==n))
		warnings+=1
	end
	if power>0 then
		if before==0 then runs+=1 end
		assert(sign==(t<200 and 1 or -1))
		wet+=1
	end
	before=power
end
assert(runs==2 and wet==998 and warnings==160)
assert(B.sample(nil)==0 and B.sample(-10)==0 and B.sample(480)==0)
assert(B.range(.95)>=280 and B.range(.95)<350 and B.range(0)>=800)
local sky={}
local air={Parent=sky}
local clear={start=1,finish=20000,color=Color3.new(.2,.4,.6)}
local fog=B.visibility(sky,air,clear,Color3.new(1,1,1))
fog(false,.92)
assert(not air.Parent and sky.FogEnd>480 and sky.FogEnd<610)
fog(true,.96)
assert(sky.FogEnd==380)
fog(false,.9)
assert(sky.FogEnd>500 and not air.Parent)
fog(true,0)
assert(not air.Parent and sky.FogEnd==380)
fog(false,0)
assert(air.Parent==sky and sky.FogColor==clear.color and sky.FogEnd==clear.finish and sky.FogStart==1)
return "Passed"
