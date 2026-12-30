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
	test("the Crash Course: eight parts for the chest's eight strings, its halves in order, its gun fits its plane",function()
		local Crash=require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.CrashCourse)
		local Chest=require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.CourseChest)
		local none=function() end
		local parts=Crash.lessons({approach=none,ringPart=none,ready=none},{})
		assert(#parts.quick.steps==#parts.crash.steps and parts.quick.back and not parts.quick.prize and not parts.quick.thenKey,"the first desk's half goes back to the match")
		local before,key=0,"crash"
		while key do
			local part=parts[key];assert(part.before==before,key.." begins after "..before)
			before+=#part.steps;key=part.thenKey
			assert(key or part.prize,"the last one pays")
		end
		assert(before==Chest.STRINGS and parts.crash.total==before)
		local catalog=require(Root.Shared.Catalog).new(require(Root.Generated.Catalog),require(Root.Generated.Gameplay))
		local builder=require(Root.Shared.BuilderModel).new(catalog,Crash.base,nil,1e9);builder.ownership=nil
		local ok,at=builder:placeWeapon(Crash.gun,1);assert(ok and at==1,"the new gun goes on")
	end)
	test("the small map's course stays inside its room",function()
		for name,map in require(Root.Shared.SmallMaps) do
			local course=type(map)=="table" and map.course
			if course then
				assert(course.away[course.again],name)
				for _,list in {course.away,course.over,{course.start}} do for _,at in list do
					assert(at[1]>-1260 and at[1]<160 and at[2]>90 and at[2]<520 and math.abs(at[3])<480,name.." "..table.concat(at," "))
				end end
			end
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
