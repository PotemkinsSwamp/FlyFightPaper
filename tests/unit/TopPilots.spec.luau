local TopPilots = require(game.ReplicatedStorage.FlyFightPaper.Shared.TopPilots)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

function Spec.run()
	local result, test = Suite.new()
	test("numbers stay in full up to 99,999, then shorten to at most six characters without rounding up", function()
		local cases = { [0] = "0", [7] = "7", [999] = "999", [1000] = "1,000", [12450] = "12,450", [99999] = "99,999",
			[100000] = "100K", [120999] = "120K", [999999] = "999K", [1000000] = "1M", [1234567] = "1.2M",
			[1999999] = "1.9M", [12345678] = "12M", [3400000000] = "3.4B", [999999999999] = "999B" }
		for n, want in cases do
			local got = TopPilots.short(n)
			assert(got == want and #got <= 6, n .. " -> " .. got)
		end
	end)
	test("a place counts the higher numbers; ties share; a full list with all higher is 1000+", function()
		assert(TopPilots.place({}, 5) == 1)
		assert(TopPilots.place({ 9, 7, 7, 3 }, 7) == 2) -- yours (7) is in the list
		assert(TopPilots.place({ 9, 7, 7, 3 }, 8) == 2 and TopPilots.place({ 9, 7, 7, 3 }, 1) == 5)
		assert(TopPilots.place({ 9, 7, 7, 3 }, 10) == 1)
		local full = table.create(TopPilots.DEEP, 50)
		assert(TopPilots.ordinal(TopPilots.place(full, 49)) == "1000+")
		assert(TopPilots.ordinal(TopPilots.place(full, 50)) == "1st")
	end)
	test("places read 1st, 2nd, 3rd, 11th, 12th, 13th, 21st, 112th", function()
		local want = { [1] = "1st", [2] = "2nd", [3] = "3rd", [4] = "4th", [11] = "11th", [12] = "12th", [13] = "13th",
			[21] = "21st", [22] = "22nd", [57] = "57th", [101] = "101st", [112] = "112th", [1000] = "1000th" }
		for n, text in want do assert(TopPilots.ordinal(n) == text, n) end
	end)
	return result
end
return Spec
