# The shop on Steam: real money, Paper, and how to keep them apart

**Status:** proposal of 2026-12-18, nothing built. Waiting for Alan's yes on the sorting, the prices and the Paper packs question.
Why Steam works this way and the other routes: [Steam plan, section 6](STEAM-PLAN.md).

Alan, 2026-12-18: "we have things that are sold only for money, like actual real dollars. And then we have things that you can buy from earning.
And then we have paper packs, 2 times XP ... how do we manage that?"

## The rule
**Every card in the shop has one kind of price.** A dollar price means real money. A Paper price means earned by playing. No coin in between.

| What | Price | Why |
|---|---|---|
| Starter pack | dollars | the first-buy offer |
| An exact skin, trail or emote | dollars | as on Roblox, where these are Robux only |
| 2x XP and 2x Paper, by the hour | dollars, and also earned | Alan's rule of 2026-12-15 |
| Parts and weapons | Paper | no paying to get a weapon early |
| Chests | Paper, and earned | a chest is a game of chance, so never for dollars |
| Paper packs | **open question, below** | |

Level skips, forever-2x passes and parts for money stay out, as decided for Steam before.

## How it looks and works
1. The same shop window with its tabs: Featured, Looks, Boosts, Parts, Chests. Dollar prices on one colour of plate, Paper prices on another with
   the Paper picture, so nobody presses a money button by mistake.
2. Press a dollar price: Steam's own window opens over the game with the price in the player's currency. They pay there. We never see a card.
3. Steam puts the item on the player's Steam account and tells the game, which shows it being unwrapped. Cancel brings them back to the card.

**Who keeps track.** Steam's item list holds everything bought with money: it can sell
[single items and bundles](https://partner.steamgames.com/doc/features/inventory/schema), and boosts that are used up. No server of ours is needed for that
([Valve](https://partner.steamgames.com/doc/features/inventory)). Paper, levels and parts stay in the game's own save. A new PC keeps what was bought.
A save on somebody's PC can be cheated; the list at Steam can't be changed from the game.

## Prices to start from
Our approved Robux prices in dollars (400 Robux cost $4.99), rounded to Steam's usual endings. Valve keeps 30%.

| Thing | Roblox | Steam, proposed | Others, looked up 2026-12-18 |
|---|---|---|---|
| Starter pack | 99 Robux ($1.25) | $4.99, with more in it | [THE FINALS](https://store.steampowered.com/dlc/2073850/THE_FINALS/) $7.99 and $9.99, [Splitgate](https://www.splitgate.com/news/splitgate-arena-reloaded-store-update/) $9.99, [Brawlhalla](https://store.steampowered.com/dlc/291550) $4.99 |
| Skin: Common, Rare, Legendary, Mythical | 49, 199, 599, 999 | $0.99, $2.99, $6.99, $11.99 | Splitgate's legendary set of three weapons about $15; THE FINALS' outfit sets $19.99 |
| Trail: Common, Rare, Legendary | 49, 149, 449 | $0.99, $1.99, $4.99 | none found |
| Three 1-hour 2x boosts | 25 each | $1.99 | Halo Infinite: a [small boost pack](https://www.haloinfinitenews.com/consumables/0c011a18-0f27-4ee5-be51-0afe2d0bf803) for 200 credits, [about $2](https://www.windowscentral.com/halo-infinite-shop) (2021) |

Emotes follow the same conversion from their [Roblox prices](EMOTE-SHOP-PLAN.md). The starter pack's Skin Chest becomes a skin you can see, because a chest
sold for money is paid chance. Proposed contents: one Rare skin with its trail, and three 1-hour 2x XP boosts (about $7 bought apart).

## The open question: Paper packs
Paper buys chests, and chests are chance. Sell Paper for dollars and the chests become paid chance in a roundabout way, the thing that brings the 16 rating
in most of Europe. So it is one or the other:
- **A. No Paper packs (proposed).** Chests keep their Paper price. Who is in a hurry buys 2x Paper: that Paper still has to be flown for.
- **B. Paper packs.** Then chests lose their Paper price and come only from play (missions, daily gift, levels).

Not settled by anything found: whether a paid 2x Paper boost counts too. Ask Valve's rating form when we fill it in.

## Building it
1. **Now, without an account or money:** the whole shop with practice purchases. Press $2.99, a stand-in for Steam's window says no money is taken, the skin
   is yours in that save. Seen, tapped and bought are counted, as for every offer.
2. **Later:** the same buttons connected to Steam. Needs Alan's Steamworks account and the $100 fee. Valve lets our own team test purchases
   [without being charged](https://partner.steamgames.com/doc/api/ISteamInventory) before release.
