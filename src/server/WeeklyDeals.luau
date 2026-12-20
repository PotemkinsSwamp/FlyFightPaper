-- This week's eight deals (shared/DealRules picks them): the first server of a new week works them out from how many
-- players own each look (CosmeticOwners' count) and what sold in the last four weeks, and saves them; every other server
-- reads that. Shown to the players as the WeeklyDeals attribute on the FlyFightPaper folder ({ week, ends, ids }).
-- One Roblox product stands for every Legendary skin deal (and so on), so what a player picked is saved before Roblox's
-- box opens: the receipt only names the product.
local Http = game:GetService("HttpService")
local Root = game.ReplicatedStorage.FlyFightPaper
local Rules = require(Root.Shared.DealRules)
local Looks = require(Root.Shared.LooksRules)
local Deals = {}
Deals.__index = Deals
local OWNERS = "c6:0" -- CosmeticOwners' top row: every look's owners
local SALES_WEEKS = 4

-- store: CosmeticOwners' data store (in memory in Studio). unix: the game's day clock.
function Deals.new(store, unix)
	return setmetatable({ store = store, unix = unix, picks = {} }, Deals)
end

-- Reads or makes the week's eight. Yields, and errors when the store does (start() asks again).
function Deals:load(week)
	local ids = self.store:GetAsync("deals:" .. week)
	if not ids then
		local top = self.store:GetAsync(OWNERS)
		local recent, sales = {}, {}
		for back = 1, Rules.REST do
			for _, id in self.store:GetAsync("deals:" .. week - back) or {} do recent[id] = true end
		end
		for back = 1, SALES_WEEKS do
			for id, n in self.store:GetAsync("sales:" .. week - back) or {} do sales[id] = (sales[id] or 0) + n end
		end
		local mine = Rules.pick(week, top and top.totals or {}, sales, recent)
		self.store:UpdateAsync("deals:" .. week, function(theirs) -- another server may have been first
			ids = theirs or mine
			return if theirs then nil else mine
		end)
	end
	local still = {}
	for _, id in ids do if Rules.slot(id) then table.insert(still, id) end end -- (a look taken out of the game since)
	self.now = { week = week, ends = Rules.ends(week), ids = still }
	return self.now
end

function Deals:current()
	return self.now and self.now.week == Rules.week(self.unix()) and self.now or nil
end
function Deals:has(id)
	local now = self:current()
	return now ~= nil and table.find(now.ids, id) ~= nil
end

function Deals:start()
	task.spawn(function()
		while true do
			if not self:current() then
				local ok, why = pcall(self.load, self, Rules.week(self.unix()))
				if not ok then warn("Weekly deals not read: " .. tostring(why)) end
				Root:SetAttribute("WeeklyDeals", ok and Http:JSONEncode(self.now) or nil)
				if not ok then task.wait(20) end
			end
			task.wait(2)
		end
	end)
end

-- The look this player is about to buy at its deal price: saved, so the receipt finds it even after a crash. Yields.
function Deals:remember(userId, key, id)
	local ok = pcall(self.store.UpdateAsync, self.store, "pick:" .. userId, function(picks)
		picks = picks or {}
		picks[key] = id
		return picks
	end)
	if ok then
		self.picks[userId] = self.picks[userId] or {}
		self.picks[userId][key] = id
	end
	return ok
end
-- What a paid receipt for `key` buys: the remembered look, else (nothing remembered) this week's deal of that kind they
-- don't own. nil: unknown for now, so the receipt waits. May yield.
function Deals:picked(userId, key, profile)
	local id = self.picks[userId] and self.picks[userId][key]
	if not id then
		local ok, picks = pcall(self.store.GetAsync, self.store, "pick:" .. userId)
		if not ok then return nil end
		id = picks and picks[key]
	end
	if id and Rules.key(id) == key then return id end
	for _, deal in self:current() and self:current().ids or {} do
		if Rules.key(deal) == key and not Looks.owns(profile, deal) then return deal end
	end
	return nil
end

-- A look bought with Robux, at either price: next weeks' best seller is read from these.
function Deals:sold(id)
	task.spawn(function()
		local ok, why = pcall(self.store.UpdateAsync, self.store, "sales:" .. Rules.week(self.unix()), function(sales)
			sales = sales or {}
			sales[id] = (sales[id] or 0) + 1
			return sales
		end)
		if not ok then warn("Sale not counted: " .. tostring(why)) end
	end)
end

return Deals
