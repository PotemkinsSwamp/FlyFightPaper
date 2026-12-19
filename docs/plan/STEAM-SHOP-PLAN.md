# The shop on Steam: a bought coin, and Paper you earn

**Status:** second version of 2026-12-18, nothing built. Waiting for Alan's yes on the coin's name, the prices and starting to build.
What he ruled: [a coin, not dollar prices](../decisions/2026-12-18-steam-coin-not-dollars.md). Why Steam: [Steam plan, section 6](STEAM-PLAN.md).

## The rule
**Two kinds of money, as on Roblox.** A coin you buy (what Robux is there), and Paper you earn by playing. Dollars show in one place only: where you buy coins,
and on the starter pack.

| What | Price |
|---|---|
| Coin packs, starter pack | dollars |
| An exact skin, trail or emote | coins |
| 2x XP and 2x Paper, by the hour | coins, and also earned |
| Paper packs | coins |
| Chests | coins or Paper, and also earned |
| Parts and weapons | Paper only: no paying to get a weapon early |

Level skips and forever-2x passes stay out, as decided for Steam before.

**The coin's name:** proposed **Lunch Money**. It is what a kid in a classroom would really spend, and it can't be mistaken for Paper. Others: Crayons, Stickers.
(Gold stars already mean wins.)

## What other games do (looked up 2026-12-18)
- **A coin for single things is the norm.** 21 of the 50 most played games of 2023 had one
  ([European consumer groups](https://www.beuc.eu/sites/default/files/publications/BEUC-X-2024-068_A_legal_assessment_of_premium_in-game_currencies.pdf)): V-Bucks,
  Riot Points, Apex Coins; on Steam THE FINALS (Multibucks), Splitgate (Splitcoin), Brawlhalla (Mammoth Coins).
- **It sells better.** In one test 92.3% of players said paying in real money hurts more than paying in a game's coin
  ([Norway's consumer council](https://storage02.forbrukerradet.no/media/2024/08/get-played-240523-2.pdf)). That is also why these groups dislike it.
- **Dollars show on packs.** [THE FINALS on Steam](https://store.steampowered.com/dlc/2073850/THE_FINALS/) sells its starter packs ($7.99, $9.99) and outfit sets
  ($19.99) in dollars, each with coins inside.

## How it works on Steam, without a server of ours
1. Coins are an item on Steam's own list. THE FINALS sells its coin [that way](https://store.steampowered.com/itemstore/2073850/). Steam's window opens over the game,
   the player pays there, and the coins are on their Steam account.
2. Spending them is a swap that Steam does itself: "300 coins for this skin". The game asks, Steam checks the player has them, takes them and gives the skin, all or
   nothing ([Valve: recipes that "can be securely called from the client"](https://partner.steamgames.com/doc/features/inventory/schema)).
3. A chest for coins is opened by Steam too: it rolls the prize by our odds.
4. Boosts and Paper packs are items that are used up; the game then starts the boost or adds the Paper to the save.

Things bought with money can't be faked by changing a file on the PC. Paper, levels and parts sit in the save and can be. Without a server the game can't give out
free coins as a reward, only sell them.

## Prices to start from
1 coin is about 1 cent. Our approved Robux prices in coins (1 Robux is about 1.25 coins), rounded.

| Coin pack | Price | | Thing | Roblox | Coins |
|---|---|---|---|---|---|
| 100 | $0.99 | | Skin: Common, Rare, Legendary, Mythical | 49, 199, 599, 999 | 100, 300, 700, 1,200 |
| 500 | $4.99 | | Trail: Common, Rare, Legendary | 49, 149, 449 | 100, 200, 500 |
| 1,150 | $9.99 | | Three 1-hour 2x boosts | 25 each | 100 |
| 2,400 | $19.99 | | Paper: 1,500, 5,000, 15,000 | 99, 299, 799 | 125, 375, 1,000 |
| 6,250 | $49.99 | | Skin chest: Paper, Sticker, Blue Ribbon, Golden Star | 45, 135, 295, 539 | 60, 170, 375, 675 |

The packs from 500 up are THE FINALS' own sizes and prices; the small 100 pack is
[Splitgate's](https://www.splitgate.com/news/splitgate-arena-reloaded-store-update/), so nobody is stuck a few coins short. For scale: Splitgate's legendary set of three
weapons is 1,550 of its coins (about $15).

**Starter pack: $4.99**, once per player: what the Roblox one holds (wings, 1,500 Paper, an hour of 2x XP, a Paper Skin Chest) and 300 coins, enough for a Rare
skin of their choice. Others: THE FINALS $7.99 and $9.99, Splitgate $9.99, [Brawlhalla](https://store.steampowered.com/dlc/291550) $4.99.

## Paid chests: the rating, and two countries
Chests for coins bring a 16 rating in most of Europe. Alan: fine. A law is different from a rating, and two places have one:
- **Belgium** treats paid chests as unlicensed gambling; big publishers switch them off there.
- **Brazil** forbids them since 2026-03-17 in games that under-18s are likely to play, and allows a version without them
  ([both, with sources](https://playpexo.com/are-loot-boxes-illegal-where-you-live)).

So players there don't see coin prices on chests (and no Paper packs, since Paper buys chests). The Roblox game already has this switch. Read the rules again before
release, they change every year.

## Building it
1. **Now, without an account or money:** the whole shop with practice coins. A stand-in for Steam's window says no money is taken; coins arrive, buy things, and what you
   buy is yours in that save. Seen, tapped and bought are counted, as for every offer.
2. **Later:** the same buttons connected to Steam. Needs Alan's Steamworks account and the $100 fee. Valve lets our own team test purchases
   [without being charged](https://partner.steamgames.com/doc/api/ISteamInventory) before release. Valve keeps 30% of every sale.
