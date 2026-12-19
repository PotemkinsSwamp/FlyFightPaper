-- The Robux price Roblox gives this player (Roblox Plus, country prices, price tests), read from Roblox once when the
-- player joins (docs/plan/SHOP-LIVE-PLAN.md). Until it arrives, and for anything off sale (Roblox then gives no price),
-- the approved price the screen passes in. Display only: Roblox's buy box charges its own price either way.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.CommerceRules)
local catalog = Rules.catalog(require(Root.Generated.Commerce))
local known = {} -- product or pass id -> Robux
local Prices = {}

-- The one shop switch (docs/plan/SHOP-LIVE-PLAN.md): config/commerce.json mode "live" with live_sales_authorized sells
-- for real; mode "mock" keeps Robux buying to Studio's practice buys. Screens show buying where `selling` is true and
-- send `buyAction` (the server checks the same config again).
Prices.live = catalog ~= nil and catalog.mode == "live" and catalog.authorized == true
Prices.selling = Prices.live or game:GetService("RunService"):IsStudio()
Prices.buyAction = Prices.live and "buyProduct" or "mockProduct"

-- The product a key sells; for a part `away` levels early, its "+ skip n levels" product (the last for anything farther).
function Prices.id(key, away)
	local offer = catalog and catalog.byKey[key]
	if not offer then return nil end
	if away and away > 0 then return offer.skipIDs and offer.skipIDs[math.min(away, #offer.skipIDs)] end
	return offer.productID
end

-- Is it on Roblox and switched on?
function Prices.forSale(key)
	local offer = catalog and catalog.byKey[key]
	return offer ~= nil and offer.enabled and offer.productID ~= nil
end

function Prices.robux(key, approved, away)
	local id = Prices.id(key, away)
	return id and known[id] or approved or (catalog and catalog.byKey[key] and catalog.byKey[key].approvedPrice)
end

-- A part's price at this level: total, the part, the skip (the two halves add up to the total).
function Prices.part(part, level)
	local total, base = Rules.partRobux(part.paper_price, part.min_level, level)
	local key, away = "part_" .. part.id, part.min_level - level
	base = Prices.robux(key, base)
	total = away > 0 and Prices.robux(key, total, away) or base
	return total, base, total - base
end

-- ponytail: read once at join; a screen opened before it finishes shows the approved price. Re-read on a timer if
-- Roblox's price tests change prices mid-session.
function Prices.load(marketplace)
	marketplace = marketplace or game:GetService("MarketplaceService")
	local ok, pages = pcall(marketplace.GetDeveloperProductsAsync, marketplace)
	while ok and pages do
		for _, product in pages:GetCurrentPage() do
			if type(product.ProductId) == "number" and type(product.PriceInRobux) == "number" then known[product.ProductId] = product.PriceInRobux end
		end
		if pages.IsFinished then break end
		ok = pcall(pages.AdvanceToNextPageAsync, pages)
	end
	for _, offer in catalog and catalog.offers or {} do
		if offer.kind == "pass" and offer.productID then
			local got, info = pcall(marketplace.GetProductInfoAsync, marketplace, offer.productID, Enum.InfoType.GamePass)
			if got and type(info) == "table" and type(info.PriceInRobux) == "number" then known[offer.productID] = info.PriceInRobux end
		end
	end
end

return Prices
