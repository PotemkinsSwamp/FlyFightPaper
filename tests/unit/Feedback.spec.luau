local Feedback = require(game.ServerScriptService.FlyFightPaper.Feedback)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	test("a report keeps the words as typed, its pick and the facts", function()
		local entry = assert(Feedback.entry("bug", "  my plane got stuck  ", { device = "phone touch 800x400", fps = 58.6, screens = "home > pause", errors = { "oops" } }, { version = 7 }, 100))
		assert(entry.text == "my plane got stuck" and entry.kind == "bug" and entry.at == 100 and entry.version == 7)
		assert(entry.device == "phone touch 800x400" and entry.fps == 59 and entry.errors[1] == "oops")
	end)
	test("nothing, too much, an unknown pick and broken letters are refused", function()
		assert(not Feedback.entry("bug", "  a ", nil, nil, 1) and not Feedback.entry("bug", string.rep("a", Feedback.MOST + 1), nil, nil, 1))
		assert(not Feedback.entry("spam", "hello there", nil, nil, 1) and not Feedback.entry("bug", 12, nil, nil, 1))
		assert(not Feedback.entry("bug", "abc\255def", nil, nil, 1))
		assert(Feedback.entry("idea", string.rep("é", Feedback.MOST), nil, nil, 1), "letters, not bytes")
	end)
	test("facts from a cheating client can't break or fill the save", function()
		local entry = assert(Feedback.entry("bug", "hello", { device = string.rep("é", 500), fps = 0 / 0, errors = { {}, 5, string.rep("x", 999), "ok" } }, nil, 1))
		assert(#entry.device <= 60 and utf8.len(entry.device) and entry.fps == nil)
		assert(#entry.errors == 2 and #entry.errors[1] == 200)
		assert(Feedback.entry("bug", "hello", "not a table", nil, 1))
	end)
	test("ten a day, one entry per player per day", function()
		local list
		for i = 1, Feedback.A_DAY do list = assert(Feedback.added(list, { i }), i) end
		assert(#list == 10 and Feedback.added(list, { 11 }) == nil and #list == 10)
		assert(Feedback.key(42, 0) == "1970-01-01_42" and Feedback.key(42, 86400) == "1970-01-02_42")
	end)
	return output
end
return Spec
