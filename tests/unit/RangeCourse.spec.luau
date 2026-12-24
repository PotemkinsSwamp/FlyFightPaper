local Root=game.ReplicatedStorage.FlyFightPaper
local Course=require(Root.Shared.TrainingCourse)
local Suite=require(script.Parent.Parent.fixtures.Suite)
local Spec={}
function Spec.run()
	local result,test=Suite.new()
	local spec=Course.RANGE.targets[3]
	test("difficulty scales speed and swoop without touching the shared spec",function()
		local slow,fast=Course.difficulty(spec,"noob"),Course.difficulty(spec,"veteran")
		assert(slow.speed<spec.speed and fast.speed>spec.speed,"noob slower, veteran faster")
		assert(Course.difficulty(spec,"maneuvers").speed<=fast.speed,"maneuvers is never faster than veteran")
		assert(Course.difficulty(spec,"challenge").speed==spec.speed,"challenge is the base speed")
		assert(spec.weave==nil and Course.difficulty(spec,"maneuvers").weave==true,"only maneuvers weaves")
		assert(Course.difficulty(spec,nil).speed==slow.speed,"no pick means noob")
	end)
	test("the weave's velocity matches how its position changes",function()
		local drill=Course.difficulty(spec,"maneuvers");local center,face,side=Vector3.zero,Vector3.new(0,0,100),Vector3.xAxis
		for _,t in {0,1.3,4.7} do
			local a,velocity=Course.pose(drill,center,t,face,side);local b=Course.pose(drill,center,t+1e-3,face,side)
			assert(((b.Position-a.Position)/1e-3-velocity).Magnitude<velocity.Magnitude*.01+.5,"velocity off at t="..t)
		end
	end)
	test("the Crash Course's gun steps fit its practice plane, whichever gun is chosen",function()
		local Crash=require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.CrashCourse)
		local catalog=require(Root.Shared.Catalog).new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay))
		assert(#Crash.offers()==3)
		for _,gun in Crash.offers() do
			local builder=require(Root.Shared.BuilderModel).new(catalog,Crash.base,nil,1e9);builder.ownership=nil
			for _,step in {{gun.id,gun.spot},{gun.swap,1},{gun.swap,gun.last}} do -- put on, swapped, one more
				assert(step[2]==1 or builder.candidate.weapon_mounts[step[2]]==false,"an empty spot")
				local ok,at=builder:placeWeapon(step[1],step[2]);assert(ok and at==step[2],gun.id.." "..step[1])
			end
			assert(builder.candidate.weapon_mounts[gun.spot]==gun.id and builder.candidate.weapon_mounts[4]==false,gun.id.." stays on")
		end
	end)
	test("a course balloon floats off in front, holds still under the aim and leads nobody up to the ceiling",function()
		local pilot,look=Vector3.new(0,300,0),-Vector3.zAxis
		local function drift(at,from) return Course.floatOff(at,from or pilot,look,50,4,200,math.huge) end
		assert(drift(Vector3.new(4,300,-100)).Z<-40,"caught up with: it moves off ahead")
		assert(drift(Vector3.new(4,300,150)).Z<-40,"flown past: it comes round in front")
		assert(drift(Vector3.new(4,300,-320)).Magnitude<.01,"further off than it keeps: it waits")
		assert(drift(Vector3.new(30,310,-200)).Magnitude<.01,"in its part of the view: still")
		assert(drift(Vector3.new(4,380,-200),Vector3.new(0,560,0)).Y<=.01,"a pilot up high: it doesn't follow them up")
	end)
	return result
end
return Spec
