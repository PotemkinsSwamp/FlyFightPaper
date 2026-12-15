# Chests have a sure prize, with a countdown; repeats stay

**Decided:** 2026-12-15 (Alan, from a [reel on "pity"](https://www.instagram.com/reel/Dg9rzPmM0D2/))
**Status:** built and checked in Studio; not yet published or tried by him

## Decision
- Every chest counts its openings in a row without its good rarity, and the last one of the count is sure to give it
  (his numbers OK: "I agree with those numbers"):

| Chest | Sure prize | By the |
|---|---|---|
| Paper (skins, trails) | Rare or better | 10th |
| Sticker (skins, trails) | Legendary or better | 20th |
| Blue Ribbon (skins, trails) | Legendary or better | 8th |
| Golden Star (skins) | Mythical | 10th |

  The Golden Star trail chest is always Legendary, so it needs none.
- **It resets** (Alan, same day): getting that rarity or better, early by luck or on the sure chest, starts the count
  again and the odds go back to the original percentages. Seen in Play both ways: a Rare with 2 to go put Paper back to
  10, and the sure Legendary put Blue Ribbon back to 8 and its badge back to "1 in 4".
- **Repeats stay.** Claude proposed no repeats until a rarity is complete; Alan: "The whole point of a repeat ... is
  that there is a risk that you don't get the skin that you want", so players weigh the chest against buying the exact
  skin for Robux. Never propose removing repeats again.
- The player sees it as a countdown in plain words: "Rare or better in 4 more!", then "Next one: Rare or better!".

## Claude's smaller calls
- **Where:** a torn strip in the prize's rarity colour on every chest card in the Shop (cards made taller for it), under the
  odds on the chest page, above the buy button on the two buy pages and the prize list, and under the plane when a prize
  comes out (the count as it stands after that chest).
- Skin and trail chests count apart. Earned, Paper and Robux openings of one chest share its count. A repeat of the
  good rarity starts the count again too (the promise is the rarity, not a new skin).
- The percentages on screen are the player's true odds for the next chest, as
  [Roblox asks](https://create.roblox.com/docs/production/monetization/paid-random-items): on the sure one the lower
  rarities leave the list, and the shop badge says "SURE RARE!".

## Why
With 100,000 simulated players per chest, about 1 in 10 opened 10 Paper chests without a Rare, and 18 in 100 opened 20
Sticker chests without a Legendary. The sure prize ends those streaks and makes the good prizes about 10% cheaper to reach
on average (Sticker: about 20%). That unlucky players quit is the reel's guess, not a measurement; the beta's
`ChestOpened` counts will show how many chests players open.

## Code
`config/looks.json` (`sure`), `LooksRules` (`chestSure`, `countMiss`, `chestOdds`, `drawChest`, `sureWords`),
`ProfileService` `openChest`, the save's optional `chests.misses`, `ChestOpening.sure` (the strip). Rules:
[chests](../systems/economy-and-shop.md#classroom-treasure-chests). Pictures: `.planning/chest-sure/for-alan.jpg`.
