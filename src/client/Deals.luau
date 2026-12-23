-- This week's deals as a screen needs them (the shop, Customize): which looks, until when, and what one costs. The server
-- picks them (server/WeeklyDeals) and checks every buy again.
local Http = game:GetService("HttpService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Clock = require(Root.Shared.DevClock)
local Looks = require(Root.Shared.LooksRules)
local Prices = require(Root.Shared.RobuxPrices)
local Rules = require(Root.Shared.DealRules)
local studio = game:GetService("RunService"):IsStudio()
local Deals = {}

local text, read
-- The week's looks, dearest first ({ week, ends, ids }). Until the server's answer is here: looks drawn by the date, at
-- their usual price (`open` false: no deals to show).
function Deals.now()
	local week = Rules.week(Clock.now())
	local sent = Root:GetAttribute("WeeklyDeals")
	if sent ~= text then
		text = sent
		local ok, value = pcall(function() return Http:JSONDecode(sent or "") end)
		read = ok and type(value) == "table" and type(value.ids) == "table" and value or nil
	end
	if read and read.week == week then return read, true end
	return { week = week, ends = Rules.ends(week), ids = Rules.pick(week, {}, {}, {}) }, false
end
-- The week's looks as the shop shows them: the dearest first, what you have (`owns(id)`) at the end. Featured shows the first three,
-- and so does the stall in your hangar (HangarWalls).
function Deals.shown(owns)
	local list, have = {}, {}
	for _, id in Deals.now().ids do
		local item = Looks.item(id)
		if item then table.insert(owns(id) and have or list, item) end
	end
	return table.move(have, 1, #have, #list + 1, list)
end
-- Is this look on sale now? (A kind whose deal product isn't on Roblox yet never is, except in Studio's practice shop.)
function Deals.on(id)
	local now, open = Deals.now()
	if not open or not table.find(now.ids, id) then return false end
	return studio or Prices.forSale(Rules.key(id))
end
-- What it costs now, and its usual price: the same number twice when it isn't a deal.
function Deals.price(id)
	local item, key = Looks.item(id), Rules.key(id)
	local usual = Prices.robux("look_" .. id, item.robux)
	if not Deals.on(id) then return usual, usual end
	return Prices.robux(key), Prices.forSale(key) and usual or item.robux -- (the practice shop: both the approved prices)
end
-- What to ask the server for (its buyProduct).
function Deals.buyKey(id) return (Deals.on(id) and "deal:" or "look_") .. id end
function Deals.left() return math.max(0, math.floor(Deals.now().ends - Clock.now())) end

return Deals
