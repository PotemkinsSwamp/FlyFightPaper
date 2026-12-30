local Scripts = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
local Light = require(Scripts.LightMode)
local InView = require(game.ReplicatedStorage.FlyFightPaper.Shared.InView)
local Looks = require(game.ReplicatedStorage.FlyFightPaper.Shared.LooksRules)
local Config = require(game.ReplicatedStorage.FlyFightPaper.Generated.LightTown)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

local function part(name, transparency)
	local p = Instance.new("Part")
	p.Name, p.Transparency = name, transparency or 0
	return p
end

function Spec.run()
	local result, test = Suite.new()
	test("the plain room for graphics set by hand to the middle or lower, never on Automatic", function()
		assert(not Light.short(0) and Light.short(1) and Light.short(5) and Light.short(6) and not Light.short(7) and not Light.short(10))
	end)
	test("light mode starts off", function() assert(not Light.on() and InView.reach == math.huge) end)
	test("it goes on for a slow device, not for a stutter", function()
		local steady, stutter, phone = table.create(120, 1 / 60), table.create(120, 1 / 60), table.create(60, 1 / 30)
		for i = 1, 40 do stutter[i] = 0.2 end
		assert(not Light.slow(steady) and not Light.slow(stutter) and Light.slow(phone) and not Light.slow({}))
		assert(Light.slow(table.create(90, 1 / 45)) and not Light.slow(table.create(90, 1 / 55)), "the bar is 50")
	end)
	test("Low is light mode, Medium and High never are, Auto is for a slow device", function()
		for _, slow in { true, false } do
			assert(Light.wanted("Low", slow) and not Light.wanted("Medium", slow) and not Light.wanted("High", slow) and Light.wanted("Auto", slow) == slow)
		end
		assert(Light.weak(6) and not Light.weak(1), "a cheap phone, a fast PC")
	end)
	test("a plane near you is always whole, one far off is plain, and it never flickers at the edge", function()
		assert(not Light.far(50, false) and not Light.far(299, true), "near")
		assert(Light.far(900, false) and Light.far(900, true), "far")
		assert(not Light.far(320, false) and Light.far(320, true), "in between it stays as it was")
	end)
	test("the copy stands in for walls and buildings, not for what moves, is clear, or can't be copied", function()
		assert(Light.covers(part("Wall")))
		assert(not Light.covers(part("desk-hangar")), "desks are switched one by one")
		assert(not Light.covers(part("Minutes")) and not Light.covers(part("DeskNorth1", 1)) and not Light.covers(Instance.new("Model")))
		local made = part("Sticker")
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType, mesh.MeshId, mesh.Parent = Enum.MeshType.FileMesh, "rbxassetid://1", made
		assert(not Light.covers(made), "somebody else's shape")
	end)
	test("a painted piece may leave for the hidden world, one that holds a lamp, a sign or another piece may not", function()
		local wall, lamp, sign = part("Wall"), part("Wall"), part("Wall")
		Instance.new("Decal").Parent = wall
		Instance.new("SurfaceAppearance").Parent = wall
		Instance.new("PointLight").Parent = lamp
		part("Knob").Parent = sign
		assert(Light.moves(wall) and not Light.moves(lamp) and not Light.moves(sign))
	end)
	test("the vents above the ceiling stay real, without their rivets", function()
		local wall, floor, rivet = part("DuctWall"), part("DuctFloor"), part("Rivet")
		wall.Size, wall.CFrame = Vector3.new(140, 8, 120), CFrame.new(0, 698, 0) * CFrame.Angles(0, 0, math.rad(90))
		floor.Size, floor.CFrame = Vector3.new(240, 2, 120), CFrame.new(0, 628, 0)
		rivet.CFrame = CFrame.new(0, 700, 0)
		assert(Light.aloft(wall) and not Light.aloft(floor) and not Light.aloft(rivet))
	end)
	test("every skin has a colour for far away", function()
		for _, skin in Looks.config().skins do assert(Config.colours[skin.id], skin.id) end
	end)
	test("decoration rests far off, and only in light mode", function()
		InView.look(CFrame.identity, 90, Vector2.new(1000, 1000))
		assert(InView.sees(Vector3.new(0, 0, -500), 10))
		InView.reach = 300
		local near, far = InView.sees(Vector3.new(0, 0, -200), 10), InView.sees(Vector3.new(0, 0, -500), 10)
		InView.reach = math.huge
		assert(near and not far)
	end)
	return result
end
return Spec
