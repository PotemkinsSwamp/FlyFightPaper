# Chests show their best prize and what it is worth

**Decided:** 2026-12-13 (Alan)
**Status:** his pick A built and checked in Play (PC and phone) with a Studio-only picture; the upload waits on his go

## Decision
- Every chest sold for Robux says what it might give and what that is worth, so it reads as worth it beside the skin
  bought outright (Alan: "1 in 5 chance to get a rare ... worth 199 Robux ... we have to put to like get the people to
  be like, oh, it's actually, it might be worth it to buy the chest").
- The line names the chest's most valuable prize with at least a 1-in-5 chance, the chance rounded down to a small
  fraction (never up), at Roblox's price for that player: "1 in 5: a Rare skin / worth 199 R$"; the trail Golden Star
  says "Always a Legendary trail".
- Where (first build): a value sticker over each shop chest card's corner, and a pinned slip over Buy with Robux on
  the chest's confirm page. Only for players who can buy chests with Robux.
- No price changed.

## Later the same day (his notes on the first build)
- **Wording short and punchy** ("too robotic"): the headline is the rarity, "1 in 5 RARE!" / "ALWAYS LEGENDARY!", with
  "Worth 160 R$" smaller under it; the confirm slip reads the same on one line. Built.
- **The look must pop** ("blue on white doesn't really do that"): loud colours, tilted right, moving. Three looks
  were built behind Dev > Looks > Chest sticker (yellow with rays, rainbow, pink with stars); he turned down the torn
  smear shape they share ("I just don't like this smudge look"), and wants the badge ON the card's paper at a corner,
  close to the card, not on the chalkboard (shops put it above the buy button, but here that covers the name).
- **Stars only from our own 2D star art** (`tab-star.png`, `gold-star.png`), never new ones.
- **Codex concepts** (run by me; Alan: "you are the one who is supposed to use Codex"): A a red die-cut sticker with
  a white wavy border, B a price tag on a string, C a folded ribbon (`.planning/chest-pitch/concepts/badge-options.png`).
  **He picked A.** Built by the concept-to-screen method (his word: "it's a layered picture so you need to build it
  from 2D assets"): Codex drew its two paper layers alone (`concepts/badge-a-piece1.png` white backing,
  `badge-a-piece2.png` red paper); the game lays the red on the white with an even rim, each with its own soft shadow,
  then the words (`.planning/chest-pitch/badge-a-layered-vs-concept.jpg`); on each card's top-right corner, tilted right, wobbling, with a soft shadow; the words in white with a dark edge; the chest's name, stock line
  and picture moved down so nothing is covered (`.planning/chest-pitch/badge-a-in-play.jpg`). The trial looks and their
  Dev row are gone. The two layers are Studio-only stand-ins (`UIAssets.shop.chestBadgeBack/Red`, `rbxasset://`): **they must be uploaded before any publish** (his go).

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
