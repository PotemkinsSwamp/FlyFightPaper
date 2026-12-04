-- Where a plane is now (shared/PlaneSync): flying a pose on along its speed and turn, and the poses message.
local Root = game:GetService("ReplicatedStorage").FlyFightPaper
local Sync = require(Root.Shared.PlaneSync)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local result, test = Suite.new()
	test("a straight plane flies on along its speed; a turning one follows its arc, nose along the path", function()
		local start = CFrame.new(10, 200, 0)
		local straight = Sync.predict(start, Vector3.new(0, 0, -110), Vector3.zero, 0.2)
		assert((straight.Position - Vector3.new(10, 200, -22)).Magnitude < 1e-4)
		-- A level turn at 1 rad/s and 110 studs/s is a circle of radius 110: after 0.25 s it is on that circle.
		local w, v = Vector3.new(0, 1, 0), Vector3.new(0, 0, -110)
		local turned = Sync.predict(CFrame.new(), v, w, 0.25)
		local centre = Vector3.new(-110, 0, 0) -- turning left about +Y from heading -Z
		assert(math.abs((turned.Position - centre).Magnitude - 110) < 0.2, "on the arc: " .. tostring(turned.Position))
		assert(math.abs(turned.LookVector:Dot(CFrame.fromAxisAngle(w, 0.25).LookVector) - 1) < 1e-6, "nose turned 0.25 rad")
		assert((Sync.predict(start, v, w, 5).Position - Sync.predict(start, v, w, Sync.MAX_AHEAD).Position).Magnitude < 1e-6, "capped")
		local turnedV = Sync.velocity(v, w, 0.25)
		assert(math.abs(turnedV.Magnitude - 110) < 1e-3 and turnedV.Unit:Dot(turned.LookVector) > 0.9999, "the speed turns with the nose")
	end)
	test("the poses message carries every plane's pose within a hundredth of a stud and a millisecond", function()
		local cf = CFrame.new(123.25, 456.5, -789.75) * CFrame.Angles(0.3, -1.2, 0.7)
		local samples = {
			{ life = 4000000, at = 99.95, cf = cf, v = Vector3.new(101.5, -20.25, 3), w = Vector3.new(0.5, -1.25, 0.002) },
			{ life = 7, at = 100, cf = CFrame.new(), v = Vector3.zero, w = Vector3.zero },
		}
		local b = Sync.encode(100, samples)
		assert(buffer.len(b) == 8 + 42 * 2 and buffer.len(Sync.encode(100, table.create(20, samples[1]))) < 900, "fits")
		local back = Sync.decode(b)
		assert(#back == 2 and back[1].life == 4000000 and back[2].life == 7)
		assert(math.abs(back[1].at - 99.95) < 0.0011)
		assert((back[1].cf.Position - cf.Position).Magnitude < 0.01)
		assert(back[1].cf.LookVector:Dot(cf.LookVector) > 0.99999 and back[1].cf.UpVector:Dot(cf.UpVector) > 0.99999)
		assert((back[1].v - samples[1].v).Magnitude < 0.03 and (back[1].w - samples[1].w).Magnitude < 0.002)
		assert(#Sync.decode(buffer.create(5)) == 0 and #Sync.decode("junk") == 0, "a bad message is nothing")
	end)
	return result
end
return Spec
