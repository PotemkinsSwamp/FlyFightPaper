# Chests show their best prize and what it is worth

**Decided:** 2026-12-13 (Alan)
**Status:** built and checked in Play (PC and phone); waiting on his look

## Decision
- Every chest sold for Robux says what it might give and what that is worth, so it reads as worth it beside the skin
  bought outright (Alan: "1 in 5 chance to get a rare ... worth 199 Robux ... we have to put to like get the people to
  be like, oh, it's actually, it might be worth it to buy the chest").
- The line names the chest's most valuable prize with at least a 1-in-5 chance, the chance rounded down to a small
  fraction (never up), at Roblox's price for that player: "1 in 5: a Rare skin / worth 199 R$"; the trail Golden Star
  says "Always a Legendary trail".
- Where: a blue value sticker over each shop chest card's corner (the Paper packs' sticker style), and a pinned slip
  over Buy with Robux on the chest's confirm page. Only for players who can buy chests with Robux.
- No price changed.

## Why
His point (2026-12-13): a Paper chest at 36 R$ beside a Common skin at 40 R$ ("just to buy them and choose which one")
looks like no deal, though its average prize is 80 R$ (1.8 times its price). Players judge a price against the one
beside it (player psychology P3, medium), so the chest needs its own believable anchor: a real prize and its real price.

## Known
- The Blue Ribbon skin chest's average prize (292 R$) equals its price (295): the line is true, but the chest is still
  no deal on average. A price change is his call.
- How we'll know: chest Robux buys against Common skin buys, from the purchase record, in the beta.
- Code: `LooksRules.chestPitch` and `chanceWords` (tested in `tests/unit/Looks.spec.luau`), `HangarChests` (`Chests.pitch`,
  the confirm slip), `ShopScreen` (the sticker). Pictures: `.planning/chest-pitch/for-alan.jpg`.
