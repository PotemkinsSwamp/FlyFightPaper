# Streak saves get their 7 products; live screens show Roblox's real price

**Decided:** 2026-12-06 (Alan, end of the products session)
**Status:** live screens built and checked in Play 2026-12-06; the 7 streak-save products made off sale and the paid save wired the same day (picture OK'd: a taped paper chain)

## Decision
- **Make the daily gift's 7 "save your streak" products** (25 R$ a missed day: 25, 50 ... 175 for 1-7 days), off sale like
  the rest. They need one new picture, shown to Alan before upload. Without them a paid streak save can't work once
  sales go live (`ProfileService` refuses paid days today: `robux_needed`).
- **Live screens show the number:** the starter pack's crossed-out "was" price and the chest buttons that say "View" /
  "Robux" when live show Roblox's price for that player (`RobuxPrices`), the same way Studio shows them today.

## Why
Both were left from before the game could read real prices and weren't on the approved list of 348 products
([shop live plan](../plan/SHOP-LIVE-PLAN.md)). The crossed-out price stays true because it adds up Roblox's own prices
([real prices only](2026-11-25-real-prices-only.md)).
