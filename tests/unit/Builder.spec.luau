-- Pure candidate rules and Catalog parity. Run through tests/unit/TestRunner in Studio.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Catalog = require(Root.Shared.Catalog)
local Config = require(Root.Generated.Catalog)
local BuilderModel = require(Root.Shared.BuilderModel)
local Suite = require(game:GetService("ServerStorage").FlyFightPaperTests.fixtures.Suite)

local function allOwned()
	local ownership = {}
	for _, entry in ipairs(Config.structures) do ownership[entry.id] = true end
	for _, entry in ipairs(Config.weapons) do ownership[entry.id] = true end
	for _, entry in ipairs(Config.utilities) do ownership[entry.id] = true end
	return ownership
end

local Spec = {}

function Spec.run()
	local result, test = Suite.new()
	local catalog = Catalog.new(Config)
	local ownership = allOwned()
	local starter = catalog:starterLoadout()
	test("a third weapon type is refused without changing the local draft",function()
		local model=BuilderModel.new(catalog,starter,ownership,50)
		assert(model:selectMount(2,"staple") and model:selectMount(1,"spitball"))
		local before=model.candidate
		local ok,reason=model:selectMount(3,"rubber")
		assert(not ok and reason=="two weapon types per plane" and model.candidate==before)
		assert(model:selectMount(3,"staple") and model:selectMount(2,"spitball"))
	end)
	test("Clear all empties every gear spot and nothing else", function()
		local model = BuilderModel.new(catalog, starter, ownership, 50)
		assert(model:selectMount(2, "staple") and model:clearMounts())
		for _, id in model.candidate.weapon_mounts do assert(id == false, "a spot kept its gear") end
		assert(model.candidate.body == starter.body and model.candidate.wings == starter.wings and model.changed)
	end)
	test("starter stats exactly match Catalog and legal candidate", function()
		local model = BuilderModel.new(catalog, starter, ownership, 50)
		local stats = assert(model:stats())
		local expected = assert(catalog:deriveStats(starter))
		assert(stats.health == expected.health and stats.speed == expected.speed and stats.turn == expected.turn and stats.lift == expected.lift)
		assert(stats.health == 120 and stats.speed == 102 and math.abs(stats.turn - 114.8) < 1e-6 and stats.lift == 92)
	end)
	test("trying on any body from any build gives that body's own stats", function()
		-- The gear a lighter body can't carry comes off, as Select does (a Swift or Racing Fold showed no numbers of its own).
		local full = BuilderModel.new(catalog, starter, ownership, 1e9)
		assert(full:selectMount(1, "crayon") and full:selectMount(2, "thumbtack"))
		for _, build in { starter, full.candidate } do
			for _, part in Config.structures do
				if part.slot == "body" then
					local model = BuilderModel.new(catalog, build, ownership, 1e9)
					assert(model:selectStructure("body", part.id), part.id)
					local stats = assert(catalog:deriveStats(model.candidate), part.id)
					assert(stats.capacity == part.capacity, part.id)
				end
			end
		end
	end)
	test("ordered three-mount heavy body pads every empty position with false", function()
		local model = BuilderModel.new(catalog, starter, ownership, 50)
		assert(model:selectStructure("body", "body_heavy"))
		assert(#model.candidate.weapon_mounts == 3)
		assert(model.candidate.weapon_mounts[3] == false)
		assert(catalog:validateLoadout(model.candidate, ownership, 50))
	end)
	test("standard-to-heavy and heavy-to-slim normalize ordered mounts and report local clears", function()
		local model = BuilderModel.new(catalog, starter, ownership, 50)
		assert(model:selectStructure("body", "body_heavy"))
		assert(model:selectMount(1, "crayon") and model:selectMount(2, "crayon") and model:selectMount(3, "pellet"))
		assert(#model.candidate.weapon_mounts == 3)
		assert(model:selectStructure("body", "body_slim")) -- (no heavy mounts: both Crayons go)
		assert(#model.candidate.weapon_mounts == 3)
		assert(string.find(model.message, "2 incompatible or excess", 1, true), model.message)
		assert(model:validate(model.candidate))
	end)
	test("capacity, mount compatibility, unowned and level restrictions reject", function()
		local model = BuilderModel.new(catalog, starter, ownership, 50)
		local lowCapacityConfig = table.clone(Config)
		lowCapacityConfig.structures = table.clone(Config.structures)
		for index, entry in ipairs(lowCapacityConfig.structures) do
			if entry.id == "body_standard" then
				local changed = table.clone(entry); changed.capacity = 1
				lowCapacityConfig.structures[index] = changed
			end
		end
		local lowCapacityCatalog = Catalog.new(lowCapacityConfig)
		local tooHeavy = lowCapacityCatalog:starterLoadout()
		local ok, reason = lowCapacityCatalog:validateLoadout(tooHeavy, ownership, 50)
		assert(not ok and string.find(reason, "capacity", 1, true))
		local incompatible = BuilderModel.clone(starter)
		incompatible.weapon_mounts[3] = "pencil"
		ok, reason = model:setCandidate(incompatible)
		assert(not ok and string.find(reason, "incompatible", 1, true))
		local gun = BuilderModel.clone(starter)
		gun.weapon_mounts[2] = "rubber"
		model.level = 1; model.ownership = table.clone(model.ownership); model.ownership.rubber = nil
		ok, reason = model:setCandidate(gun)
		assert(not ok and string.find(reason, "requires level", 1, true))
		model.level = 50
		ok, reason = model:setCandidate(gun)
		assert(not ok and string.find(reason, "not owned", 1, true))
		model.level = 1; model.ownership.body_slim = nil
		assert(model:selectStructure("body", "body_slim"), "every plane part is free from the start")
	end)
	test("unchanged refresh preserves staged edits; revision and preset selection reset explicitly", function()
		local model = BuilderModel.new(catalog, starter, ownership, 50)
		local vm = { selectedLoadout = starter, selectedRevision = 7, profile = { ownership = ownership, level = 50 } }
		model:update(vm)
		local edited = BuilderModel.clone(starter); edited.nose = "nose_1"
		assert(model:setCandidate(edited))
		model:update(vm)
		assert(model.candidate.nose == "nose_1", "snapshot refresh erased draft")
		local reflected = { selectedLoadout = edited, profile = { ownership = ownership, level = 50 } }
		model:update(reflected)
		assert(model.candidate.nose == "nose_1" and model.changed, "onSelect reflection was treated as a committed build")
		vm.selectedRevision = 8
		model:update(vm)
		assert(model.candidate.nose == starter.nose, "explicit selection revision did not reset draft")
		assert(model:selectPreset(edited))
		assert(model.candidate.nose == "nose_1")
	end)
	test("heavy reference stats stay identical to Catalog calculation", function()
		local heavy = { body = "body_heavy_mk2", nose = "nose_0", wings = "wings_0", tail = "tail_0", utility = nil,
			weapon_mounts = { "pencil", "pellet", false } }
		local model = BuilderModel.new(catalog, heavy, ownership, 50)
		local stats = assert(model:stats())
		assert(stats.health == 178 and stats.speed == 69 and math.abs(stats.turn - 87.85) < 1e-6 and stats.lift == 81.5)
	end)
	test("smart placing: a weapon too big for the chosen mount goes where it fits and moves what was there", function()
		local heavy = { body = "body_heavy", nose = "nose_0", wings = "wings_0", tail = "tail_0",
			weapon_mounts = { "pellet", "pellet", false } }
		local model = BuilderModel.new(catalog, heavy, ownership, 50)
		local ok, index = model:placeWeapon("pencil", 3) -- a medium mount is chosen; the heavy mounts hold pellets
		assert(ok and index == 1 and model.candidate.weapon_mounts[1] == "pencil", tostring(index))
		local pellets = 0
		for _, w in model.candidate.weapon_mounts do if w == "pellet" then pellets += 1 end end
		assert(pellets == 2, "both pellets kept, one moved to another mount")
	end)
	test("a weapon that can't go on says why: no mount of its size, or no room", function()
		local slim = { body = "body_slim", nose = "nose_0", wings = "wings_0", tail = "tail_0", weapon_mounts = { false, false, false } }
		local _, why = BuilderModel.new(catalog, slim, ownership, 50):findPlace("pencil", 1)
		assert(why == "No heavy mount", tostring(why))
		local full = { body = "body_standard", nose = "nose_0", wings = "wings_0", tail = "tail_0", weapon_mounts = { false, false, "pellet", "pellet" } }
		local model = BuilderModel.new(catalog, full, ownership, 50)
		_, why = model:findPlace("pencil", 2)
		assert(why == "Make room for a heavy", tostring(why))
		assert(not model:placeWeapon("pencil", 2) and model.candidate.weapon_mounts[3] == "pellet", "a refused pick changes nothing")
		assert(model:findPlace("staple", 1), "a light weapon still fits")
	end)
	test("a weapon with no place says which gun could come off for it", function()
		local plane = { body = "body_standard", nose = "nose_0", wings = "wings_0", tail = "tail_0", weapon_mounts = { "pellet", "pellet", false, false } }
		local model = BuilderModel.new(catalog, plane, ownership, 50)
		assert(not model:findPlace("eraser", 1) or #model:swaps("eraser") > 0)
		-- Two kinds on: a third has no place until one of them goes.
		plane.weapon_mounts = { "pellet", "staple", false, false }
		model = BuilderModel.new(catalog, plane, ownership, 50)
		assert(not model:findPlace("rubber", 3), "a third kind has no place on an empty spot")
		local swaps = model:swaps("rubber")
		assert(#swaps == 2 and swaps[1].out == "pellet" and swaps[2].out == "staple", "either kind can go")
		assert(swaps[1].build.weapon_mounts[1] == "rubber" and swaps[1].build.weapon_mounts[2] == "staple", "it takes the spot of the one that goes")
		for _, swap in swaps do assert(model:validate(swap.build), "every swap offered can fly") end
		assert(model.candidate.weapon_mounts[1] == "pellet", "asking changes nothing")
		-- Too big for every spot: nothing to swap.
		local slim = { body = "body_slim", nose = "nose_0", wings = "wings_0", tail = "tail_0", weapon_mounts = { "pellet", false, false } }
		assert(#BuilderModel.new(catalog, slim, ownership, 50):swaps("pencil") == 0)
	end)
	test("the saved build changed under it: it is shown, unless a change here waits to be saved", function()
		local function plane(...) return { body = "body_standard", nose = "nose_0", wings = "wings_0", tail = "tail_0", weapon_mounts = { ... } } end
		local function show(model, loadout) model:update({ selectedLoadout = loadout, selectedRevision = 1, profile = { ownership = ownership, level = 50 } }) end
		local model = BuilderModel.new(catalog, plane("pellet", false, false, false), ownership, 50)
		show(model, plane("eraser", false, false, false)); assert(model.candidate.weapon_mounts[1] == "eraser")
		show(model, plane("pellet", false, false, false)); assert(model.candidate.weapon_mounts[1] == "pellet", "another account's build")
		assert(model:selectMount(2, "pellet"))
		show(model, plane("pellet", false, false, false)); assert(model.candidate.weapon_mounts[2] == "pellet", "the change waits")
		show(model, plane("staple", false, false, false)); assert(model.candidate.weapon_mounts[2] == "pellet", "still waiting")
		show(model, plane("pellet", "pellet", false, false)); assert(model:clearMounts())
		for _, gun in model.candidate.weapon_mounts do assert(gun == false, "all off") end
	end)
	return result
end
return Spec
