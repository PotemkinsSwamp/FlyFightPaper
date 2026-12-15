# A chest's chance climbs with bad luck, on a bar you can see; repeats stay

**Decided:** 2026-12-15 (Alan, from a [reel on "pity"](https://www.instagram.com/reel/Dg9rzPmM0D2/))
**Status:** built and checked in Studio; not yet published. His first look at the speeds (first +10, Sticker +3): "they all seem a little fast"; then Ribbon and Golden "okay cause they are expensive" at +5, Paper "slightly too fast" (now +3), Sticker "clearly lagging behind" (kept at +3, not the slower +2 offered)

## Decision
- **The chance creeps up only while you are unlucky.** Every opening without the chest's good rarity raises its chance;
  getting it (early or late, a repeat too) goes back to the starting percentages (his words: "it resets the creep. So
  you're back at the starting percentage rates").
- **No guarantee and no "by chest 10".** A version with a guaranteed chest and the words "Legendary or better in 8 more!"
  was built the same day and replaced before any publish: it read as "the 8th one pays", and "guaranteeing is not a
  good thing".
- **The player sees it:** a "visually distinctive, well-designed bar that continuously goes up", with the percentage,
  "preferably going up a lot". How much it goes up is not said on it.
- **A win says so:** it must read as "you got what you needed, now it's resetting", not as another countdown.
- **The bar stays the good rarity and better together** ("Legendary+"): a miss raises both in proportion (Blue Ribbon 26% + 2%
  becomes 30.6% + 2.4%). Claude offered one rarity per bar; Alan: "keep as is i think its good".
- **Repeats stay.** Claude proposed no repeats until a rarity is complete; Alan: "The whole point of a repeat ... is
  that there is a risk that you don't get the skin that you want", so players weigh the chest against buying the exact
  skin for Robux. Never propose removing repeats again.

| Chest | Good rarity | Starts at | Each miss adds | Of 100 players, have it after 1 / 3 / 5 / 10 chests |
|---|---|---|---|---|
| Paper (skins, trails) | Rare or better | 20.25% | 3 | 20 / 55 / 78 / 99 |
| Sticker (skins, trails) | Legendary or better | 8.1% | 3 | 8 / 30 / 54 / 92 |
| Blue Ribbon (skins, trails) | Legendary or better | 28% | 5 | 28 / 70 / 91 / over 99 |
| Golden Star (skins) | Mythical | 20% | 5 | 20 / 58 / 84 / over 99 |

The Golden Star trail chest is always Legendary: no bar.

## Claude's smaller calls
- **Show speeds as "of 100 players, how many have it by chest N"** and in matches, never only an average ("i'm not
  getting an accurate view based on the average wait"). On match Paper alone a chest is about 3 matches (Paper), 9
  (Sticker), 20 (Blue Ribbon) and 36 (Golden Star).
- **Why Sticker starts low:** it is the cheap chest whose usual good prize is a Rare (48% Rare or better), and its bar
  follows the Legendary. At +3 a Legendary or better costs about 16,900 Paper through it and 18,400 through Blue Ribbon;
  Blue Ribbon's is a Mythical 1 time in 14, Sticker's 1 in 81. Much faster and Blue Ribbon loses its point.
- **The bar** (`ChanceBar`, all from art already loaded): cream crayon bar with an ink outline, coloured in with the
  rarity's colour, "Legendary+ chance" and the number on it, a star at the far end. On every chest card in the Shop, the
  chest page, the buy pages and the prize list. After an opening, under the plane: a miss says "Your chance went up!"
  and the bar climbs; a win says "You got a Legendary!", the bar fills to the star, then drains with "Chance starts over".
- The shop's red badge follows the true chance too ("1 in 5 RARE!" becomes "2 in 5 RARE!").
- Skin and trail chests count apart. Earned, Paper and Robux openings of one chest share its count.
- [Roblox](https://create.roblox.com/docs/production/monetization/paid-random-items) asks for the player's true odds
  and for anything that moves them to be explained in numbers, so the prize lists show the current odds and one small
  line there says what a miss adds. The bar itself doesn't.

## Why
Flat odds leave a long unlucky tail (1 in 10 players opened 10 Paper chests without a Rare, in 100,000 simulated). That
those players quit is the reel's guess, not a measurement; the beta's `ChestOpened` counts will show how many chests
players open.

## Code
`config/looks.json` (`climb`), `LooksRules` (`chestChance`, `chanceWon`, `countMiss`, `chestOdds`, `drawChest`),
`ProfileService` `openChest`, the save's optional `chests.misses`, `ChanceBar`, `ChestOpening`. Rules:
[chests](../systems/economy-and-shop.md#classroom-treasure-chests). Pictures: `.planning/chest-sure/for-alan-2-bar.jpg`.
To see it: Dev menu > Rewards > Welcome chest gives a Paper chest every press.
