# Economy and shop

## What the player sees
You earn **Paper** (money) and **XP** (levels) from points in every match. Paper buys plane parts and weapons; levels unlock them. The shop sells Paper packs and 2x XP / 2x Paper boosts, but real sales are switched off until Alan approves products and prices.

## The shop screen and its weekly deals (2026-12-19)
Built to [his list](../decisions/2026-12-19-roblox-shop-follows-the-steam-look.md) and checked in Studio at PC, laptop and phone size
([Featured](../../.planning/roblox-shop/1-featured.jpg), [Deals](../../.planning/roblox-shop/2-deals.jpg), [Chests](../../.planning/roblox-shop/3-chests.jpg),
[the starter pack](../../.planning/roblox-shop/4-starter-pack.jpg), [a phone](../../.planning/roblox-shop/5-phone-featured.jpg)). It replaces the chalkboard window
of the [shop screen plan](../plan/SHOP-SCREEN-PLAN.md). **His look, 2026-12-19: "Looks good."** **The nine pictures are uploaded (2026-12-19, his go)** and load from Roblox; the seven deal products are on sale since the same evening (his go), all with one "Weekly deal" picture.
Claude has pressed no Robux button on it.

- **The week's eight:** 1 Mythical, 2 Legendary, 1 Rare and 1 Common skin, 1 Legendary, 1 Rare and 1 Common trail; new ones on Monday at 12:00 UTC. The looks the fewest
  players own come first (`CosmeticOwners`' count) and the best seller of the last four weeks takes its own place; a look rests three weeks after its week.
  The first server of a week picks and saves them, so every server shows the same eight.
- **The price:** the deal's and the crossed-out usual one are both Roblox's price for that player. Customize asks the same deal price.
- **Parts page with upgrades** (built and pressed through in FFP Test's Studio 2026-12-25, in no game yet; [plan](../plan/PART-UPGRADES-PLAN.md),
  [picture and game](../../.planning/part-upgrades/shop-picture-vs-game.jpg)): the four parts of the loadout you fly, their condition and one button each: Paper,
  a token or 49 Robux (`PartUpgrades.pay`), Done at Mint. It opens `PartBuyNote.upgrade`: each choice, what it adds to that plane, its own button. Under them guns and
  boosters: your next one, then two of the five nearest your level, new each day. The starter pack holds an upgrade token where the Swept Wings were; like every
  first purchase, a bought token ends the starter offer (`CommerceRules.starterPackEnds`).
- **One click to buy (2026-12-20, [the fewest steps](../decisions/2026-12-20-fewest-steps.md)):** the green price on Featured's small cards, on every deal and on the starter pack starts the buy; the rest of the card shows the thing bigger (a deal: a pop-up over
  the Deals). "Your next part" is bought from its card when you have the Paper; extra quick clicks don't buy the one after it. The starter pack's chest has a "Prizes & odds" button and opens by itself when it comes. Chests keep their chances page before the buy: a tap on a chest's card opens that page itself, never the shelf of all chests ([decision](../decisions/2026-12-20-fewest-steps.md)).
- **Buying:** seven products, one for each kind and rarity, used again every week. The look you press is saved before Roblox's box opens (the receipt names only the
  product), so it arrives even after a crash; while a paid deal is on its way another of its kind can't be started. A receipt whose look isn't known waits, it is never swallowed.
- **On sale since 2026-12-19, about 20:40** (his go): the seven on Roblox, and `enabled` for each `deal_...` in `config/commerce.json`. Roblox's own answer was read for all eight looks of the week, deal and usual price, and the page shows the same numbers (PC size, level account). Where a kind's product is off, players see no deal on it, and no Deals tab when none is on. In Studio a deal is a practice buy.
- **Gift a friend** (redone 2026-12-19, Alan: the yellow note "looks really horrible"): the shop's cream paper on a blue one; ten friends to a page, each on a card with their head on crayon sky; More and Back instead of scrolling; then the gift large on the sky, who gets it, the green button. Who can get one, the search and the buying are as before. The Paper jar's "Are you sure?" has the same paper now.
- **Counted:** the Deals page seen and a look opened (`Deals`), each look's box shown, bought or cancelled (`RobuxBox`, `deal_<look>`), and what sold each week.
- **Not built:** a discount that follows the sales. Each other price needs seven more products; worth it once there are sales to read.
- **Try it:** Dev > Rewards > **Next week (shop deals)**.

## Boosts you keep (2026-12-19)
Alan: "You should get to choose when you apply them" ([decision](../decisions/2026-12-19-boosts-wait-until-you-use-them.md)). In First Fold's code, not published.
[Pictures](../../.planning/boosts/2-page-one-running.jpg).
- **Every timed boost is kept first**, wherever it came from: the gift calendar, the Treasure Map and its wheel, the starter pack, a friend, the shop. The save
  holds how many of each kind and length (`keptBoosts`, `xp_900` = 15 minutes of 2x XP; names made and read by `CommerceRules.boostKey` / `boostOf`).
- **"You got a boost!"** asks Use now or Keep, over the menu it came in at, once the prize's own show is over; several at once make one note. Never over a match.
- **The Boosts page** (`BoostsScreen`): what is running with its time, then a card per kind and length with its count and Use; ten to a page. Doors: the main
  menu's Boosts strip and the in-match Menu's, each with a green count (green = ready to use; red marks are things to collect). Get more opens the shop's Boosts.
- **Use** (`useBoost`: one name, or up to 20 at once for "Use all now") takes one off the save and adds its time to the running clock in the same save change.
  The clock itself did not change ([below](#offline-pausing-timer)).
- **"2x forever" owners** ([decision](../decisions/2026-12-30-a-bought-boost-goes-on-top-of-a-pass.md); built 2026-12-30, not published): a bought boost (Robux: their own, a friend's gift, the
  Starter Pack's) goes on top of the pass, 3x while it runs, never 4x. A free one pays Paper instead, and buying the pass turns the free kept ones into Paper.
  How many of the kept ones were bought: `extensions.paidBoosts` (older saves: told once from the purchase records as they load; a friend's gift from before isn't in those); without a pass the free ones are used first. `BoostClock` counts 1, 2 or 3; while a pass is only being tried a boost stands still.
- **Counted:** `Boosts` (Step - kept / used, kind, length) and `BoostNote` (seen / used / kept). Watch used against kept.
- **Try it:** the dev switch to the level account (Alan's own Roblox account owns both passes), or, in FFP Test too, Dev > Account > **2x passes and bought boosts (test)**; then Dev > Rewards >
  **Get two boosts**.

## Classroom treasure chests

The **Chests** tab in the Shop sells four Skin chests and four Trail chests. Each card's blue sticker, and a slip over the Robux price, names its best prize with at least a 1-in-5 chance and its Robux price ([decision](../decisions/2026-12-13-chests-show-their-best-prize.md)). Tap a chest to inspect its possible prizes. Rarity dividers show the total chance of each tier. Each prize has its own chance, duplicate refund and collection status. The brown Paper price and green Robux button open separate confirmation pages. You can also reach these choices through Customize in the Hangar. Each opening draws one prize. A Mythical skin also grants its matching trail.

**An exact skin or trail is Robux only** ([decision](../decisions/2026-12-05-looks-robux-or-chests-emotes-earned.md)):
trying on one you don't own in Customize shows a yellow **Find in chests** button (the Paper route), a green Robux button
at its tier's price (Common 49, Rare 199, Legendary 599, Mythical 999; trails: Common 49, Rare 149, Legendary 449) and Cancel, in the
places of a part's Paper / Robux / Cancel row (`HangarCustomize` `lookControls`). Every skin and every sold trail has a
`look_<id>` product in `config/commerce.json`, switched off until live sales; in Studio the button is a practice buy
(`mockProduct` queues a `lookUnlock`, refused outside the practice shop as `studio_only`). A Mythical's bundled trail
has no product of its own: its button says "See skin".

| Chest | Paper | Robux skin / trail | Common | Rare | Legendary skin / trail | Mythical skin |
|---|---:|---:|---:|---:|---:|---:|
| Paper | 1,000 | 45 / 45 | 79.75% | 20% | 0.24% / 0.25% | 0.01% |
| Sticker | 3,000 | 135 / 99 | 51.9% | 40% | 8% / 8.1% | 0.1% |
| Blue Ribbon | 6,500 | 295 / 179 | 18% | 54% | 26% / 28% | 2% |
| Golden Star | 12,000 | 539 / 399 | | | 80% / 100% | 20% |

Golden Star holds only Legendaries and Mythicals, and trail chests cost less Robux, since Alan's call of 2026-12-06
([decision](../decisions/2026-12-06-shop-live-prices-and-beta-account.md)): each Robux chest sits under its average
prize at the exact-look prices.

**The climbing chance (2026-12-15, [decision](../decisions/2026-12-15-chest-chance-climbs.md)):** every opening in a row without a chest's good rarity adds to its chance, and getting it goes back to the start (`climb` in `config/looks.json`; the steps are on the decision page). The table above is the starting odds. The crayon bar with the percentage shows on the Shop's cards, the chest pages and under the prize, and every odds list shows the player's current odds.

**After the prize (2026-12-15, [decision](../decisions/2026-12-15-chest-prize-page.md)):** Done and Wear return to the page the chest was opened from; Buy another (Paper, Robux under it) opens the same chest again, with the odds beside it.

Items in a rarity have equal chances. Each prize's own chance is written with four places past its first digit that isn't 0 (0.0016667%), as Roblox's rule asks (2026-12-15, not yet seen on screen). Each list on screen shows only possible outcomes. Trail chests draw from five Common, six Rare and five Legendary trails. Dragon Embers and Folded Petals come exclusively with their Mythical skins. A duplicate returns 5% of the item's reference Paper value (`duplicate_refund_percent`). That pays 140, 280, 1,500 or 3,000 for a skin by rarity, and 45 for a Common trail or 95 for a Rare or Legendary trail.

The old weekly three-match Sticker chest has retired. Three matches can now come up as a daily goal, and weekly cards award Sticker and Blue Ribbon chests. [Daily and weekly mission rules](../decisions/2026-11-18-daily-and-weekly-missions.md). The daily gift gives a Paper chest on consecutive day 7, Sticker on day 14, Blue Ribbon on day 21 and Golden Star on day 28. A missed UTC day restarts the gift row on day one. Earned chests of a given tier can be saved and spent on either family.

Buying with Paper pays for an immediate opening. A Robux purchase delivers an unopened chest of the exact family and tier bought. The direct Robux prices are below the cost of the same Paper at the largest pack's rate (skin chests about 10%, trail chests more). The first-buy Paper bonus can change that comparison. The server checks paid-random-item eligibility for paid openings and purchases, including the starter pack. Earned openings remain available if the check fails or the account is restricted. Real checkout is switched off. [Roblox paid random item guidance](https://create.roblox.com/docs/production/monetization/paid-random-items).

## Where it stands (2026-11-18; daily gift screens 2026-12-02; earning halved 2026-12-05; products on Roblox 2026-12-06)
**Small pay for simple flying (built 2026-12-26 on the `part-upgrades` branch, in FFP Test 196, not in the public game):** `economy.json` `flight_pay`, counted by the
server (`RoundRuntime:flightEarn`), saved every 5 seconds and as a flight ends; full for a pilot's first 3 matches, faded out by the 11th. The finish
bonus goes from 45 to 30 Paper with the same fade. Going down shows what the flight brought ([menus and HUD](menus-and-hud.md)). The match record has
`refills` and `pay` for each player.

**Welcome chest (built 2026-12-07, [plan](../plan/PROGRESS-EVERY-DAY-PLAN.md) item 1; made bigger the same day on
Alan's look at a film, "all kind of small"; OK'd by Alan in Studio the same day; the banner is a Studio-only local
picture until his go to upload it).** Every new save gets one Paper skin chest: saved at its first takedown (`Runtime:combatDeath`, so leaving early keeps it) or, with none, at the end of its first match ever;
shown only at that end (since 2026-12-24, [why](../decisions/2026-12-24-one-lit-thing.md))
(`ProfileService` `welcomeChest`, `economy.json welcome_chest`; saved as the `welcomeChest` lesson; a save already past
its first match when this came in is only marked). On a first visit's first match, over the game once the report card
is read and before the unlock card (the Gift Calendar's old place; `MenuController` `Menu.welcome`; the calendar then shows
from the next visit), `WelcomeChest` plays: the main menu's paper plane swoops in from the left with the chest swinging
on a string (a real pendulum hung from the plane), lets it go, the chest is tossed up and comes at you as it falls,
lands with a squash and bounces, star sparkles puff out, light rays open behind it, the crayon banner "Welcome, pilot!"
unrolls above it and the green "Open your gift!" paper slides up under it and breathes; the chest hops and wiggles while
it waits. A tap (button or chest) squeezes it and the normal chest opening shows the prize. Sounds: the game's whoosh,
thump, shine (at a third, Alan) and rustle; music turned down. The plane keeps one steady speed; the banner opens over 1.4 s from the first touchdown. Opening it counts as onboarding step 8. Studio: dev **Rewards > Welcome
chest** gives one more chest every press (`again`) and plays it all, the prize included.

**Products on Roblox (2026-12-06, [shop live plan](../plan/SHOP-LIVE-PLAN.md)):** every offer in `config/commerce.json`
has its Roblox number and price (all off sale, `enabled` false, mode mock; the 14 emotes since later the same day, Skeet
Shoot renamed Trick Shot because Roblox's filter hid its name); each part also lists its
"+ skip n levels" products (`skip_product_ids`, the last one for anything farther), and `CommerceService:prompt` picks
the one for the player's level; a skip's receipt grants its part. An exact skin or trail is now prompted for Robux
(it was still switched off from before the [5 December decision](../decisions/2026-12-05-looks-robux-or-chests-emotes-earned.md)), never when owned.
Every Robux number on screen now comes from `RobuxPrices` (Roblox's price for that player); while products are off sale
Roblox gives none, so screens show the approved prices as before. Live mode shows the same numbers as Studio: the
starter pack's crossed-out worth and every chest button's price (`HangarChests.purchaseLabel`; 2026-12-06, before they
said "View" / "Robux").

**Earning halved (Alan 2026-12-05, [decision](../decisions/2026-12-05-beta-own-game-robux-carry-over.md)):** about 330
Paper a match (`paper_per_point` 0.182, completion 45, win 20, podium 15/10/5), the map's small boxes, daily gift and
weekly card Paper halved, treasure 2,000 and daily missions kept, refold 60, duplicate refund 5%, jar 5,000 / 1,500.
`python tools/pacing.py`: an average hour about 3,800 Paper.

**Daily gift, map and wheel screens (2026-12-02):** Alan approved the daily gift page and its "save your streak?" note
(`DailyGiftScreen`, pictures `.planning/daily-gift/`), the cream "Daily gift" button on the Treasure Map (hidden until
the menus open the page) and the wheel redrawn to the real chances (uploaded). **Wired 2026-12-02:** the map's button
opens the page (its X goes back to the map); missed days open it with the note once a visit at the main menu; Save and
No thanks send `claimDailyGift`, and the server's answer shows in red on the note; the Shop's old gift row is gone; the
report card's teacher's note says "Day 3 gift: +300 Paper" on the match that opened it (`DailyGiftOpened` carries the
match id). **Changed the same day** (ninth round of the [decision](../decisions/2026-12-01-aim-for-the-charts-loop.md)):
the gift opens on joining. The page pops up at the main menu once a day (`MenuController`, `DevClock` day) and Claim
sends `claimDailyGift` "claim"; Save / No thanks open today's too (all send `played`). The match-end opening and the
report card's gift line are gone. The page's look is to be redone (concepts first). **Tally marks on the report card
built:** your card's top box shows all 20 faint, the ones held in pencil and "+N% Paper"; new marks fill in a moment
after the card shows; in team rounds your card's note gives the score. **Studio dev menu** (Rewards): +1 / 20 /
rub out tally marks (`devTally`), next day (`devNextDay`, `DevDays` on the shared folder moves `DevClock`); the
in-match "end" buttons count as a properly played match for the presser (`devFull`, `MatchService`).

The Shop and Hangar share the chest prize list and the opening animation. A look bought or given outside a chest shows
the same paper without the chest (`ChestOpening.unlock`, from `MenuController`'s profile update): skins and trails
alike since 2026-12-13 (Alan: "they're both shown the same way"); a trail that came with a new skin shows only the
skin's paper. **The prize (`ChestOpening`, OK'd by Alan 2026-12-07,
[decision](../decisions/2026-12-07-prize-card-hangar-rarity-card.md)):** one cream torn sheet over the dimmed screen
holds everything: the live plane on its left; on its right the Hangar's printed rarity card (the fold cam's prints,
`ChestOpening.print`) laid on cardboard of its tier's colour with an even border, "Common Skin" overlapping the name's
plate as one label, the owners count and the award on a charcoal plate, Wear / Done under it. The sheet is the shop's
item square widened from its own torn ends (`.planning/prize-card/make_paper.py`); uploaded 2026-12-12 on Alan's go
(`UIAssets.ingame.prizePaper`; with the welcome chest's banner, `welcomeBanner`). Until then both were local files in
Studio's own folder, which a Studio update wiped: the prize showed with no paper, in the published game too. Sound as the lid pops: a crumpled newspaper flutter
(`chestPaper`, his pick; it replaced the chime he called "horrible"). The Shop keeps the player in its own window. Light lettering, including the white Paper price on a disabled purchase, has a black outline.

**Gift a friend** is built to the [approved gift rules](../decisions/2026-11-13-gift-a-friend.md) (Studio only until
go-live): the shop's friend note with search, the server check, "A gift for Sam", the practice gift, and the plane that
brings it over the main menu. Checked in Studio Play 2026-11-13 by gifting to yourself (`DevGiftSelf`): tests 599/0, the
friend got +5,000 Paper (not doubled), the giver's first-buy 2x stayed unused, one buy counted. **The arrival was redone
to Alan's story the same day** ([how it plays](#the-gift-arriving)); he played it in Studio, tuned its sounds by ear
and ended on "Yeah, that's it" ([playtest](../playtests/2026-11-13-gift-a-friend.md)). Not checked on a phone size, nor
with a real gift sent through the shop. All 15 gift products are disabled with no Roblox IDs yet. Server contract: [Friend gifts](#friend-gifts).
**Pacing (Alan, 2026-11-08):** Paper is the long wait, levels just open things up. An average player (12 folds a
match, ~660 Paper and ~1,190 XP) reaches level 50 in about 18 hours of play and could own everything (167,400 Paper)
in about 36; for the first 6 hours ~13 unlocked things are always waiting to be saved for. Prices scale up with level
(Pencil 32,000, Cardboard 18,500, first parts 700; table in the
[decision](../decisions/2026-11-08-unlock-ladder-and-bot-builds.md)). Paper packs and Robux part prices were re-scaled to
match (Alan 2026-11-11, [shop prices plan](../plan/SHOP-PRICES-PLAN.md): each part's Robux price comes from its Paper
price; current packs are listed below). The server save rules for the daily gift, starter bundle, Paper jar, first-buy doubles and daily buy count are built with unit
tests and run through the Shop window. Other personal shop offers remain in the
[picks](../decisions/2026-11-12-personal-shop-picks.md).
Earning, levels and part purchases work. Prestige is out of the game until Update 1 ([decision](../decisions/2026-12-04-prestige-in-update-1.md)):
its save rules stay (checked in Studio Play before), the menu button and the server action are gone. [The shop screen](#the-shop-screen-and-its-weekly-deals-2026-12-19). The real Roblox purchase code is built for the fixed products, chest products and part unlocks
and is switched off: with `mode` "mock" it never talks to Roblox's shop.
- **Receipts:** a paid boost or Paper pack is added together with its receipt ID in one save change, then the game
  waits for that save to reach Roblox before telling Roblox "granted". A failed save means "not yet": Roblox resends
  and the receipt ID stops a second payout. A product switched off after someone paid is still delivered.
- **Passes:** ownership is asked from Roblox on join and after a pass purchase; an error grants nothing.
- **Buying:** the server opens Roblox's buy window (`buyProduct`), only when live, enabled and mapped; never for an
  owned pass, or an ended starter offer. The shop window shows the approved prices from the plan; live, they must come from Roblox's product info.
- **To switch on (Alan's go):** create the products and passes on Roblox, put their IDs and approved prices in
  `config/commerce.json`, set `enabled`, `mode` "live" and `live_sales_authorized` true, then test on a private server.
- **Plane parts are free and upgraded** (2026-12-25, on the branch `part-upgrades`, not in the public game; the rules, numbers and prices are in
  [the plan](../plan/PART-UPGRADES-PLAN.md)): price 0, level 1, `upgrades` on each part in `config/catalog.json`, `part_upgrades` in
  `config/economy.json`. A small upgrade costs Paper from its condition's level on; a token fills the bar and skips both, and
  five come free with levels, never saved (`PartUpgrades.tokens`). Server actions: `upgradePart` ({part, way, how}: way 1 Stronger, 2 Steadier; how "paper" or "token") and `buyUpgrade`, `unfold` ("robux" for Roblox's box). A token bought for one upgrade goes on it when it arrives. `buyProduct` keys `upgrade_token` and
  `unfold` have their products on Roblox (made 2026-12-27, off sale until the new version is published). Plane parts' old products are off in the config; a late receipt pays its worth in tokens, and the update pays old buyers back once (`PartUpgrades.credit`, told by `PartBuyNote.paidBack`).
- **Free gear** (2026-11-08): anything with a Paper price of 0 is yours from its level on (`Catalog:owns`), with
  nothing written to the save, so a prestige takes it away until you level again. Today: the starter parts and the
  first four weapons (Pellet, Popper, Staple, Thumbtack); everything after costs Paper
  ([decision](../decisions/2026-11-08-unlock-ladder-and-bot-builds.md)). Its Hangar card says "Free at level N".
- **Early part unlocks:** one Roblox product per part that costs Paper (29, `part_<id>` in `config/commerce.json`;
  free gear has none), all off; Robux prices in the [shop prices plan](../plan/SHOP-PRICES-PLAN.md). A part you own flies at any level; Paper purchases still need the level. Buying an owned part is refused.
  Above your level a part's Robux price is the part plus a skip, 10% of the part a level away, capped at the part
  (`CommerceRules.partRobux`; Hangar, shop and the fold cam's buy note show it); the skip products are not made yet, so the server
  refuses a locked part's product ([decision](../decisions/2026-12-05-hangar-buy-row-and-skip-level-price.md)).
- **Not built yet:** VIP pass (benefits not chosen), private
  servers (Roblox setting, Alan) and their match settings, special planes, drawing pass (paid outside check).

## Economy details
- **Creators who make our videos** get everything unlocked once, from the live list `creators` (`economy.json` `creator_gift`, `creatorGift` in `ProfileService`; [the decision](../decisions/2026-12-27-creators-get-everything-unlocked.md); 2026-12-27, not published). Their looks are in no owner count.
- **200 Paper once, in Build your plane** (`lesson_gift.build_paper`; [how](tutorial.md); 2026-12-29, not published): what a first upgrade costs.
- **A lesson pays 1,000 Paper the first time it is finished** (`economy.json` `lesson_gift`, `lessonGift` in `ProfileService`; [which lessons and how](tutorial.md); 2026-12-24, not published).
All values here are initial tuning. They are not optimal prices, observed willingness to pay, or a forecast.
The supplied research describes evidence limitations. The current source of numeric truth is `config/`.

## Contribution and payout
Fold 100 points. An eligible fold assist pays its share of all attacker damage in the ten-second window
times 100, rounded to five and clamped to 10-80. Eligibility still requires at least 10% of the victim's
original maximum health. In Airspace only, if both the credited pilot and victim were outside the current
zone, a fold pays 40 and an assist pays 40% of its normal points, rounded to five with a five-point minimum.
Each fold from the third onward in a life earns a separate 25-point streak bonus. Revenge earns 25 once
for folding your most recent folder; the first fold of a round earns 100. A fold by a shot already falling past its
range earns 50 more, shown as FOLD AT A DISTANCE (Alan 2026-11-07). These bonuses are never reduced.
Airborne uncontested zone contribution is 20 per five eligible seconds, capped at 1,920 per match so a full
480-second round can pay throughout. Paper targets pay 50 each with their own 500-point cap per participation.
Small props stay at 2 each with a separate 20-point cap. Team victory score is separate. Human and AI
contributions have identical base rates and multiplier eligibility. No hidden bot-specific cap/discount.

Base Paper = 0.363 x contribution points (previously 0.4). Base XP = 0.680 x contribution points
(previously 0.75). Exact reference preservation would require312/860 Paper and585/860 XP per point.
The payout code only accepts exact milliunit rates, so these rounded rates are the closest supported values.
Completion90 Paper/120 XP;
win40/60; podium Paper30/20/10 and XP45/30/15. Apply bonuses only to eligible real accounts under match rules.
A normal completed bot-supported match is eligible, but developer/practice/debug scenarios are not. Winning
team's top three or FFA podium may contain bots; do not fabricate account wallets or shift ranks for payment.

Completion eligibility: at least120 active seconds AND three real qualifying combat/objective events in this
match. Substantial damage events are counted with anti-spam grouping, not every automatic pellet. A real
fold/fold assist, one meaningful damage engagement, or ten eligible zone seconds can qualify; zone payments
every five seconds do not double qualifying events. Target/prop-only activity
cannot unlock completion. Do not award repeated completions for restarted or rapidly cancelled rounds.
Staying to the end with the120 active seconds but without the three events pays 60 XP and no Paper (Alan 2026-11-07,
`stayed_xp`): a struggling new player never ends a full match with nothing, and a plane left idle still earns nothing.
Leaving the game forfeits final bonuses even after a rejoin to the same round, not already-earned valid contribution; a trip to the menu forfeits nothing ([rule](modes-and-scoring.md)).

Keep economic subunits internally so fractional base earnings and boosts do not change outcome through
rounding order. Initial precision1000 subunits per currency/XP unit; credit integers with residual retained.
Ordinary UI shows whole units. Event identities prevent duplicate rewards on retries. XP and Paper boost
multipliers are captured independently at earning time. Final bonus events use eligibility at finalization,
not retroactive multiplication of the full ledger.

**Showing up counts, gifts wait (Alan 2026-12-18, [decision](../decisions/2026-12-18-daily-gift-showing-up-counts.md)):** the first profile of a day (the player's own calendar day since 2026-12-23, [decision](../decisions/2026-12-23-your-own-day-launch-at-once.md): the device says how far its clock is from UTC, once a visit, kept within -12 to +14 hours as `DayOffset`; `CommerceRules.giftToday`; the day never goes back) tells the server the player is here (`claimDailyGift` "arrive", `MenuController`); the row moves on and that day's gift joins `dailyGift.waiting` (row days, oldest first), unpaid. Claim on the calendar pays every waiting gift, one save step each, in one summed message; waiting gifts survive a miss. A missed day is a day never joined; the first in a row is forgiven (`grace_days`, Alan 2026-12-23), and every count of missed days below means the ones after it; while the "save your streak?" question is open, a visited day is not counted as one more miss. The main menu's Rewards and the map's "Daily gift" button wear a red "!" while a gift waits (`GiftWaiting` on the player, client-side). The sentences below describe the rest (the 28 days, saves, the ladder), which did not change.

The free daily gift ([plan](../plan/DAILY-GIFT-PLAN.md), server built 2026-12-01; page and note wired 2026-12-02) opens with the day's first properly played match (the match-finish check), once a day: `RoundRuntime` sends `dailyGift` with `played`. The 28 days climb (`daily_gift.rewards`; 200 Paper on day 1, a chest every 7th day) and then go round from day 15 (`next` 29 means that). Missed days wait for an answer (`claimDailyGift` "save" or "drop"): the free save covers one (every 14 days, sooner with prestige); paid days (25 R$ each, up to 7) are a Robux buy: Save opens Roblox's box for `streak_save_N` (N paid days, sold only while exactly N wait), and its receipt saves them and opens today's gift (a UTC day passing in between is saved free); a receipt with nothing waiting is refused, so Roblox keeps it and retries on a later join (Studio: a practice save, `streakSave`); a miss not saved, or more than 7, moves the row back by the `prestige_ladder`. The rules are pure functions in `CommerceRules` (`giftAfter`, `giftSaved`, `giftDropped`). Gift Paper is earned Paper; a boost a pass covers pays Paper at the playtime map's rate. [Chest milestones](#classroom-treasure-chests).

**Tally marks** ([plan](../plan/TALLY-MARKS-PLAN.md), server built 2026-12-01; the report-card line and the desk drawing wait on pictures): at settlement `RoundRuntime` adds `EconomyRules.tallyBonusPaper` (1% of the match's Paper a mark, up to 20) to the final bonus, then sends a `tally` reward (+1, +2 in the top half of the scoreboard). `seenAt` is saved on leaving (`seen`) and with playtime; a join after more than `away_seconds` (900) rubs the marks out (`ProfileService:attach`). The report card payload carries `tally` = marks, Paper, marks added.

**Playtime map** ([plan](../plan/PLAYTIME-REWARDS-PLAN.md); the look, a treasure map, runs in Studio behind **Dev: treasure map**, [decision](../decisions/2026-11-28-treasure-map-moves.md)): 16 stops, one every 4 minutes, the treasure at 64 (`playtime` in `config/economy.json`; 2026-12-01). It starts over when the treasure is opened (the stops still waiting are taken first; time past it carries to the next map) or on a join after more than 15 minutes away with no treasure waiting (`ProfileRuntime:load` takes the earned stops first). `day` in the save is the map's number. The treasure pays 2,000 Paper, 30 + 30 minutes of boosts, or a spin ([decision](../decisions/2026-11-25-playtime-chest.md)). The wheel's face picture still shows the old slice sizes: redraw and upload wait on Alan. `RoundRuntime` counts every second a player is in the game (menus, building, matches) while they have pressed, moved or tapped something in the last 2 minutes: the client sends a "here" note on input, at most every 20 s (`Bootstrap.client.luau`). Counted time is saved (`playtimeAdd`) every 30 s and at a box's time; up to 30 s is lost when a player quits. An auto-clicker passes as a player, as in any Roblox game. The chart's day is the day the session started (`ProfileRuntime` `playtimeDay`), so it never resets mid-session. The menu takes a box with the `takePlaytime` action (a box number, or the chest's "paper", "boosts" or "spin"); the server draws the wheel. Player attributes for the screen: `PlaytimeSeconds`, `PlaytimeTaken` (one bit a box), `PlaytimeReady`, `PlaytimePending` (counted, not yet saved), `PlaytimeStickers` (goes up when a box is reached) and `PlaytimePrize` (the last prize, JSON, stamped `at` so the same prize twice is still a change: the chest's screen waits for it, since taking the treasure starts a new map with nothing ticked). Studio: **Dev: +7.5 min playtime** adds one box's time. Checked in Studio Play from the menu (adding time, taking boxes, refusals, a spin; nothing counted before a touch, 40 s counted in the menu after one).

## Levels and purchases
XP to advance level L: the curve in [Rules](#rules-progression-and-purchases) (it replaced 200+40*(L-1)), initial cap 50. Maintain cumulative earned XP even at cap for statistics;
no implied future level or refund. Unlock requires both current level and Paper balance, validated together.
Bought Paper never grants levels. An owned weapon permits multiple legal mounted copies. Loadout legality
is validated again at spawn/service; client UI validation alone is insufficient.

The seed contains24 structure choices, six weapon types and three optional boost modules. Starter parts and
pellets are free/owned; other initial prices are in the catalog. Prices and target pacing can be changed in
one place without editing transaction logic. Full refold initially costs120 Paper with a free fresh-plane
alternative. No spending prompt appears on death, firing input, or automatic landing.

## Prestige
Alan's idea is in the [shop plan](../decisions/2026-10-18-shop-plan.md); the details below are Claude's. Alan,
2026-10-18: keep them for now, they will change later; he is not set on working on prestige yet, so don't go deeper.
- **When:** at the level cap (50), from the menus only (never in a match). Ranks 1-10; at rank 10 you stay at 50.
- **Takes back:** your level (back to 1, XP 0; XP earned past 50 is not carried over) and every part and weapon
  except the free starter ones, bought ones too. Saved builds keep their names; a build that uses a part you no
  longer own (or can't use at level 1) becomes the starter build.
- **Keeps:** Paper, cosmetics, boosts and passes, settings, statistics, and how many matches you've played (so the
  bots stay at your old difficulty instead of going back to beginner bots).
- **Gives:** a gold star with your rank on your level bar (main menu, desk hangar, results); other players will see
  it with your name once name tags come with the Stage 10 cosmetics. Plus one prestige-only cosmetic per rank (trail,
  sticker, skin...), made with those cosmetics. Levelling speed is the same as before.
- **Warnings:** the Prestige button sits on the main menu's stats card at max level; its confirm sheet lists what
  goes (how many parts) and what stays (your Paper); you hold the button for 2 seconds to confirm. Part purchases with Robux will say "prestige takes this back".
- Can't prestige while a refold is still being paid out.

## Emotes

Everyone starts with Toy Pilot for first place and Good Game for second or third. Each player keeps their paid
emotes and one pick of each kind through prestige. Emotes are Robux only (Alan 2026-12-05, [decision](../decisions/2026-12-05-looks-robux-or-chests-emotes-earned.md)):
`buyEmote` only answers "Emotes are bought with Robux." and a queued `emotePurchase` is refused (`robux_only`); a receipt grants through `emoteUnlock`. `wearEmote` takes an owned emote ID and updates its kind's pick.
`EmotesOwned` lists the paid IDs in sorted, comma-separated order. `EmoteLeader` and `EmoteRunnerUp` publish the two
picks as Player attributes, with the free emote as the fallback for each. Paid `emote_<id>` products are disabled
and unmapped. Studio's `mockProduct` can grant a paid emote. Prices are in `config/emotes.json`.

## Reference economy check
The reference match uses six folds, four assists at an assumed 40% damage share (40 points each), no zone
points, and two paper targets (100 points), with full completion, 50% average winning frequency, ten expected
podium Paper and 15 expected podium XP. That is 860 contribution points, compared with 780 under the old
rules with 20 prop points. Old base earnings were 312 Paper and 585 XP; the supported rates now pay 312.18
Paper and 584.8 XP before final bonuses. Including expected final bonuses gives 432.18 unboosted Paper and
749.8 XP (previously 432 Paper and 750 XP). Streak, revenge and first-fold bonuses are excluded from this
illustration. This is a hypothetical example, not measured telemetry.
The configured complete mechanical collection costs40,900 Paper. At that rate and510 seconds per cycle,
raw currency collection takes about13.4 hours, or about14.8 hours with one120-Paper refold every three matches.
This does not include skill variance, queue time, required XP gates or every user's behavior. Check both
currency and the maximum level gate separately. Low/ordinary/high scenarios must be re-modeled after tests.

The first500-Paper purchase takes two such reference matches; unusually strong play can buy earlier.
A permanent2× modifier does not imply exactly half collection time because XP and Paper gates differ.
Do not extend the free grind solely to justify a costly permanent product. Real pricing remains owner-approved.

## Products
Ten distinct temporary products: XP and earned Paper separately for900,1800,3600,10800,18000 online seconds.
Five Paper packs (1,500 / 5,000 / 7,500 / 15,000 / 40,000), one starter bundle, one Paper jar and two permanent passes. The new
packs, bundle and jar follow the approved [money plan](../plan/SHOP-MONEY-PLAN.md). 2x boosts cost 10/15/25/69/99 R$
(2026-11-12). Eleven **Double this match** products (`match_double_10` ... `match_double_299`, one per price step;
[decision](../decisions/2026-11-12-double-this-match.md), built 2026-11-12): the report card's button pays this match's
Paper and XP once more. `CommerceRules.matchDoublePrice` gives the price (nearest step to 25% off the worth, worth =
2 x Paper / 15 R$; none under 75 Paper). Pressing it (`doubleMatch`, only in the results phase) writes a lock into the
player's save (`doubleLocks`, Alan 2026-11-12: exact on any server): that match's Paper and XP under the price's
product key. The lock pays nothing; Roblox's buy window opens only once the lock is confirmed stored
(`ProfileRuntime:confirmDoubleLock`). The receipt reads the lock in the same save change as its receipt ID, pays
exactly those amounts as bought Paper plus XP (no Paper jar share), deletes the lock and sets the player's
`MatchDoubled` to the match (stops a second press). A receipt with no lock pays what its price was set for (price x 10
Paper and matching XP). One lock per price, so a second unpaid press at the same price replaces the first. Studio's
practice buy runs the same lock-then-pay path at once. The shop's clocks
(daily gift, Today's parts, starter pack) run on the server's time; pictures sit on mint green circles (Alan 2026-11-12, was faded chalk green), except the coloured cards (the passes and Your next part), which have a soft shadow instead (`PaperUI.shadow`, Alan 2026-11-12); the starter pack's items float on a shadow with their words on a dark plate (Alan 2026-11-12). The Paper jar is the last
card in the Paper section: a glass jar that fills to the Paper inside (two drawings, empty and full, the full one cut at
the level), the amount, and 199 R$ from 3,000 (below: "Breaks at 3,000"); "Full!" at 10,000; before full, an "Are you
sure?" note offers Break it now or Keep filling ([jar rules](../decisions/2026-11-12-paper-jar-rules.md)). The report
card's jar piece (Alan's pick, [jar rules](../decisions/2026-11-12-paper-jar-rules.md); Studio only until go-live) shares
a row with Double this match, all inside the card's width (Alan 2026-11-12, third look): on the left the Double panel
(yellow paper, since two greens clashed; sliced so its tacks keep their shape; heading, amounts and time left in big
words, and the "Worth" sticker, pulsing, above the buy button with the price, bouncing; the buy button and See your jar are the green paper the panel used
to be, so the two buttons read as buttons, Alan 2026-11-12); on the right the glass jar (no card),
a little smaller, with a short green button under it. Six torn scraps drop in
(the Range's scrap picture, cut with `ImageRectOffset`), the level rises from before the match to now
(`ShopScreen.jarLevel`), a yellow "+165!" (or "Full!") pops out to rest above the jar's right shoulder, turned 30 degrees, just under the level bar, and the
green button pulses ("Break the jar!" from 3,000, else "See your jar"; both open the shop on the jar card). It sits on the card frame, not
the page, because a turned page (team rounds) switches off the clipping that draws the level. 3D part pictures are centred as seen, not on their box's middle (the near end looks bigger; `UnlockMoment.view`'s `turn`). Robux prices are the
[shop prices plan](../plan/SHOP-PRICES-PLAN.md)'s, typed in on Roblox when the products are made; no live product IDs
are assigned yet. The shop's mock state is explicitly
DEVELOPMENT ONLY, cannot prompt real checkout, and cannot write mock purchases into production profiles.

The first buy of each Paper pack gives twice its Paper, whether bought through a receipt or the Studio practice
shop. Later buys of that pack give its normal amount. The pack key travels with the grant; the save operation
decides and records its first buy together with the purchased Paper. Receipt replays give nothing extra. This
bonus does not apply to the starter bundle, daily gifts or other purchased Paper.

The starter bundle gives Swept Wings (`wings_1`), 1,500 purchased Paper, 3,600 seconds of 2x XP and a Paper Skin chest together in one
save operation. Its card shows the real total crossed out (218 R$: 49 + 99 + 25 + 45, added up from the live prices;
[real prices only](../decisions/2026-11-25-real-prices-only.md)). Owning the wings already is fine. Its hour of 2x XP is
[kept until used](#boosts-you-keep-2026-12-19); with 2x XP forever too: it was bought, so it goes on top. The offer starts on the first server load that sees no saved start time and
lasts 259,200 real seconds, including time away. It never restarts. It is offered only before any purchase, with
no receipt history or permanent pass, and only once. An expired or previously used offer cannot open checkout;
a paid receipt still grants the entire bundle after expiry or a racing purchase. The practice shop applies the
same bundle and availability rules, only to Studio mock profiles. It explicitly refuses individual part products.
Practice buys record simulated receipt history in mock profiles so an earlier buy closes this offer there too.

The Paper jar fills with an extra 25% of the Paper actually credited by match contribution and final-bonus
operations, after 2x Paper boosts, capped at 10,000 Paper; ordinary earnings stay unchanged. Gifts, purchases
and refunds never fill it. Breaking it (`paper_jar`, planned 199 R$, disabled and unmapped) grants its whole
Paper as purchased Paper without first-buy doubling, keeping any fractional remainder so it can fill again.
A jar under 3,000 Paper (`min_break_paper`, [Alan 2026-11-12](../decisions/2026-11-12-paper-jar-rules.md)) refuses
checkout and practice buys with `jar_low`; paid receipts still grant and record whatever remains, including zero.
The shop card and its "Are you sure?" note are built (above). [Saved field](saving.md#where-it-stands-2026-11-18).

Every newly granted developer-product receipt and every practice buy adds one to the current UTC day's buy
count. Replaying an operation or receipt adds nothing. A new day's first buy resets the saved count; until then
the displayed count is zero. At three buys, client offer lines and pop-ups should stop; the server still accepts
ordinary checkout and receipts. Pass ownership restoration is not a developer-product receipt and does not add
to this count. Claiming a daily gift does not count as a buy.

Schema 9 adds these saved fields; older saves receive the defaults without losing existing progress:

| Field | Meaning and default |
|---|---|
| `dailyGift` | `{next=1,lastDay=-1}`; next step 1-7 and last claimed day (the player's own, as a day number), with -1 meaning never |
| `starterPack` | `{offeredAt=0,bought=false}`; first offer Unix time (0 before first load) and whether the bundle was bought |
| `firstBuys` | Empty map initially; each used Paper pack key maps to `true` |
| `buysToday` | `{day=-1,count=0}` initially; UTC day and number of granted receipts/practice buys that day |
| `doubleLocks` | `{}` initially (schema 11); Double this match locks: product key -> `{matchId, paper, xp}`, removed when its receipt pays |

`ProfileRuntime` refreshes these Player attributes on load, after operations, and on its normal one-second
status update, including UTC midnight and starter expiry. Clients read them; clients cannot set saved rewards.

| Player attribute | Meaning |
|---|---|
| `DailyGiftNext` | Next gift step, 1-7 |
| `DailyGiftReady` | Whether the player's own day (`DayOffset`) is later than the saved last claim |
| `DailyGiftSecondsLeft` | Seconds to the player's next midnight when claimed; 0 when ready |
| `StarterPackEnds` | Saved offer start plus 259,200 seconds while available; otherwise 0 |
| `PaperJar` | Whole Paper currently held in the jar, rounded down |
| `FirstBuysUsed` | Comma-separated used pack keys, sorted by key; empty string before any pack buy |
| `BuysToday` | Saved buy count when its UTC day is today; otherwise 0 |

The new Hangar action is `claimDailyGift`, with no client date or reward. Existing `buyProduct` and `mockProduct`
accept `starter_pack`, `paper_jar` and both new pack keys. Successful claims report the actual Paper or timed reward. A repeat
claim says "Already claimed today. Come back tomorrow." An unavailable starter offer says "The starter pack has ended."
An empty jar says "Your Paper jar is empty. Play a match to fill it."

Same-resource multipliers add up to 3× at most (a pass and a boost). Timed purchases are kept and add their duration when used; five hours is not a balance cap. On permanent upgrade
running seconds go on at 3×, free kept boosts of that kind turn into Paper, no automatic refund; resolve already-in-flight receipts. No changing
benefits because a player previously spent more. Native price display must use actual platform product info
when live commerce is eventually authorized [P8]. Do not invent a dollars-per-Robux conversion.

### Bring friends (2026-11-30, being built)
[Decision](../decisions/2026-11-30-bring-friends.md). Rules and numbers: `config/economy.json` `friends`.
- **Friends' Paper bonus (counted live):** pairs are asked once as players arrive (`friendPairs`; a friendship made
  mid-session counts after a rejoin). `RoundRuntime:earnings` gives each piece of Paper +10% per friend in the match at
  that moment (`friendsHere`, up to 5), kept at 1x in `friendPaper`; `queueSettlement` adds the end bonus's 10% for
  friends still there and pays it all with the final bonus (`EconomyRules.friendBonusPaper`), so a 2x boost doubles it and
  a player who left gets theirs. The report card says "N friends +P" (the friends who counted, the Paper they added).
- **Invites:** `InviteFriends.invite` opens Roblox's invite window (launch data = the inviter's id). `RoundRuntime:firstJoin`
  reads `ReferredByPlayerId` (or that launch data) and queues `inviteJoin`; the save keeps it only for a new player
  (`profile.friends.invitedBy`). After their first real match (`qualified`: flew and fought) `inviteGift` puts a Paper
  chest in their stock; after an idle one the report card's teacher's note says "Fly and fight a whole match for your
  gift!" (`giftWaiting`). The chest arrives on the
  gift plane ("X invited you!") and opens at Thanks. Opening it returns `thank` (ProfileService `openChest`), and
  HangarService queues `inviteReward` for the inviter (offline too, by message): chests in `inviter_chests` order, starting over
  after the 5th (forever, Alan 2026-11-30; `EconomyRules.inviterChestIndex`), each friend once, arriving as "Thanks for
  inviting X!". The thanked list keeps every friend's id, capped at `ProfileSchema.MAX_INVITED_FRIENDS` (200 = 40 rounds)
  so the save can't grow without end.
- **Welcome note (Alan's pick B):** while the chest waits, `RoundRuntime:inviteChest` sets the player attributes
  `InviteChest` (friend's name) and `InviteFace` (their id), cleared by ProfileRuntime when `InviteGift` pays; `Welcome`
  for a new player with the friend here. `InviteWelcome` pins the Paper chest, taped shut with a "From Sam / 1 whole
  match opens it" tag, in the main menu's top-left drawing's place (tap it to see the note again), and once shows a
  sticky note ("Sam invited you!", the friend's face, "Let's fly!") with the chest big beside it, which then flies to its
  pin. The tutorial question waits for it (`Tutorial`, on `Welcome`).
- **Rooms:** an invited beginner goes to the inviter's room (`Matchmaking:admit`, `MatchmakingAdapter:find` reads where each
  player is, written on every advertise). Their tutorial offer comes there.
- **Group:** `group_id` 0 = off. `InviteFriends.joinGroup` opens Roblox's join window; the server checks membership
  (`RoundRuntime:checkGroup`, on join and on `groupJoined`, which asks 3 times 3 s apart; `IsInGroupAsync` keeps its
  first answer for the server's whole session, so a "no" is checked again in the player's fresh group list,
  `GroupService:GetGroupsAsync`: without it a player who joined mid-visit got nothing, Alan's sister's phone 2026-12-07;
  a failed check warns "Group chest: ..." in the server log; the client lets a second tap retry after 20 s; Roblox's "already a member" counts too; a group that needs approval answers
  "request pending" and pays nothing until the next visit after approval) and pays
  `groupReward` once. The **Free chest** on the main menu (`MenuBoard`, Alan's pick C of three, 2026-12-07,
  `.planning/free-chest/looks-close.jpg`): under Chests (the board's chest and Chests moved up 95), the Paper trail chest
  in turning rays with a pulsing FREE! burst, a green "Join our group" strip and "Ideas · Feedback · News" on a torn
  plate, the rays drawn over the strip (light from behind the chest); on a phone the same, 1.15x, with the friends tag
  moved down under Rewards (Alan: keep the reasons there too; they come out about 10 points). Any tap opens the
  join window; when one more Paper chest arrives the board opens it as `trail_paper` (earned): the chest prize alone,
  no gift note (Alan 2026-12-07: the "Thanks for joining our group!" note piled up with "You have a chest waiting!",
  "ugly"; the group's reward no longer goes to `GiftMoment`'s inbox). The piece is gone for good. A member paid on
  arrival finds the chest in Chests (the "chest waiting" note says so). The "chest waiting" note never opens over a gift
  moment. Queued rewards are sent every server step, match or not
  (they used to go only while a round ran, so the chest never came at the main menu: Alan's sister's phone). Studio: Dev menu > Rewards > Free chest (group) shows it again; a tap skips Roblox's window (Studio can't join)
  and sends `groupJoined` as the join box does (with `true`: the real membership check, then `groupReward` with
  `again`, Studio only), so everything after Roblox's window is the live path.
- **Invite buttons:** on the main menu a pinned note in the bottom-left drawing's place (`MenuBoard`: "Bring a friend!", a blue "See how it works" strip, the 5 `inviter_chests` of the current round, pale until that round reaches each (a full round stays full until the
  next friend), and an Invite strip; tapping the note flips it over (Alan's pick C, 2026-11-30): the back, drawn bigger
  (x1.15 PC, x1.65 phone), lists the 3 steps, each friend's chest in order, "After 5 it starts again.", the friends' +10%,
  Invite and an X to turn it back); at the desk an "Invite friends" strip under Missions (`DeskHangar`). Both call `InviteFriends.invite` and
  show only where `InviteFriends.canInvite()` (and in Studio, for checking).
- **Friends tag (Alan 2026-11-30):** a cream paper scrap with a crayon smiley and the friends' bonus, "0%" to "+50%"
  (`FriendsTag`, from the player attribute `FriendsHere` that `RoundRuntime:friendsTag` keeps: friends flying in the match
  with them, or before they fly, friends in the server). Main menu: pinned on the board (`MenuBoard`), under the photo on
  a PC (the photo drawn a little smaller, 520 x 390) and under the right-hand strips on a phone (they're 380 x 96, 122
  apart, for it). At the desk it is the Invite friends button's scrap, bottom-right (`DeskHangar`, Alan 2026-12-18:
  "overlapping with the match timer"). Flying, it floats, 70% see-through and taking no touches: PC just above the top paper of the bars in the
  bottom-left corner (Boost, or Lift with no booster), sized to it (his second ruling that night: in the top bar it still
  lay over the match timer on an average window; not yet seen in Play); phone, iPad and touch screens 100 x 38, bottom-left. A tap, where it takes one, opens Roblox's invite window. Hidden in the tutorial room and the winners' moment.
- **Not done yet:** a live invite test with two real friend accounts (needs the game reachable). Tests: 819 passing (2026-11-30).

### Friend gifts
The [decision](../decisions/2026-11-13-gift-a-friend.md) lists giftable items and product limits. Their separate
developer-product keys are `gift_` plus the base item key; `CommerceRules.giftBase` and `giftable` enforce the list.
These 15 offers use benefit `gift`, with no amount field; the base catalog supplies the grant amount.

| Hangar action | Server response |
|---|---|
| `giftCheck`, positive friend user ID | `GiftCheck` JSON: `{id,status,waiting,ownsXP,ownsPaper}`. Status is `self`, `not_friend`, `not_played`, `full`, `busy`, `error` or `ok`. One saved-profile read after friendship passes; waiting counts only gift messages. Checks are limited to one per giver every two seconds and remembered per friend for 120 seconds. |
| `buyGift`, `{friend=userId,key=baseKey}` | Refreshes an absent/expired check, refuses its failed status, then sends a practice gift or prompts the separate live gift product. Display names use Roblox UserService with `Your friend` as fallback. |
| `giftSeen`, count | Removes that many entries from the session inbox; granted Paper and boosts stay granted. |

Live checkout remembers `{friend,friendName,key,at}` only in server memory. A matching receipt less than an hour
later sends ProfileStore's gift message before recording `giftSent` on the giver, then waits for the giver's
saved receipt before acknowledging payment. Failed sends return `NotProcessedYet`. Retries in the same server
keep the original recipient even when a newer selection replaces it. Replayed recorded receipts do not send again.
Without a matching selection the base item goes to the giver, with no Paper first-buy bonus or first-buy mark.
Practice gifts use the same mailbox followed by a `mock:` receipt and never prompt Roblox.

Successful delivery says `Sent! <Name> gets it next time they play.`; practice says
`Sent! (practice gift, no real purchase)`. Fallback says `Your gift couldn't be sent, so it's yours instead.`
The receiver's grant and `GiftInbox` attribute are described on [Saving](saving.md#friend-gift-delivery).

### The gift arriving
Alan's story ([playtest 2026-11-13](../playtests/2026-11-13-gift-a-friend.md)), played over the main menu when it shows
with gifts waiting:
1. The board's own pinned plane pops its pin, flies right, loops round and comes at you getting bigger, then away over
   the top (the moment waits for the board's plane to be pinned first, then swaps in its own copy on the same spot).
2. The wrapped box falls in, squashes and bounces; a sticky note slides up: "A gift from Sam!", "What's inside?",
   **Open it!** (the box itself can be tapped too).
3. The lid pops off, the box shakes for most of a second (a rummage: Alan wanted a little wait before the gift), then
   the gift pops out of the open box onto its rays; the note says what it is, with **Thanks!**.
   The rays are sixteen separate strokes: the ring turns while every other ray moves out and grows as its neighbours
   move in and shrink, then they trade places with a bounce.
4. Each Thanks! sends one `giftSeen`; the gift comes at you and is gone, the note names the next friend with "What's
   inside?", the box shakes again and the next gift pops out of it.
   After the last one the note and box go and the plane flies back to its pin.

A second tap within a second of the last is ignored (the buttons share a spot). No new pictures were uploaded: the
lid, box and its inside are parts of the one gift box picture, and each ray is a stroke cut from the rays picture.
Sounds (Alan by ear, 2026-11-13): the paper whoosh as the plane passes over you and as it comes back; the box
thump as the box lands; for each gift a paper rustle while the box shakes, a soft pop as the gift comes out, and a
shine while it sits on its rays ("a radiating sound, something shiny, brand new": his pick of three), fading when the
next gift comes or the moment ends. He turned down the backpack's ding and coin here ("too strong") and picked the
rustle of three too. The music turns right down while the moment is up
([sound rules](sound-and-effects.md#rules)).

## Offline-pausing timer
Both resources pause offline. Loaded online menus, desk time, spectating and intermission count under the
retained default; loading, transfer gaps and unavailable profile recovery do not. Another Roblox experience
is not this game's online session. Maintain separate durable remaining-second balances, not expiry dates.

Product wording example: “2× XP — 30 online minutes. Doubles earned XP. Pauses when you leave this game;
time in its menus still counts. It starts when you use it; another one adds time, not a larger multiplier.” Use matching earned-
Paper language. Show calm remaining-time indicators, not pressure to stay online. Purchased Paper is excluded.

## Delivery and operational boundaries
Use official server receipt handling for repeatable developer products and checked ownership for passes [P8].
Add value once, persist before acknowledging, and handle replays/races/outages. Never use purchase-window
closure as proof. Test delayed delivery and a previously active boost expiring during checkout. Failed
storage/entitlement checks keep sales unavailable rather than guessing.

No real spending or public sale activation is authorized by this handoff. Codex implements full mocks and
real adapters, documents actual missing IDs/prices, and continues independent work. The launch checklist
requires separate approved catalog, terms, price display, entitlement tests and applicable platform review.
Model/asset budget remains zero extra; fictional in-game Paper transactions during tests are not real charges.

## Measurement
Track actual actor source internally, verified reward/grant events, error/delivery recovery, first unlock,
match completion, return visits, earned-versus-bought Paper, refold drain, product comprehension and refunds/
complaints when available. Do not count bot activity as human retention or sales. Research informs hypotheses;
conversion and profitability require first-party evidence and actual receipts/costs.

**Counted today** (Roblox's free analytics, `RoundRuntime`; recorded only in the published game, never in Studio;
charts fill about a day after the first event; bots never count):
- **A new player's first minutes** (Alan 2026-11-30): the onboarding funnel, Creator Dashboard > the game > Analytics >
  Funnels. Steps: 1 Joined, 2 Classroom loaded, 3 Pressed Play, 4 Took off, 5 First fold, 6 First match finished,
  7 Second match finished, 8 Opened the welcome chest (any earned chest opened before the second match ends; since 2026-12-23 in the first match too: the welcome chest, or an invited player's friend chest). Only first-time milestones count (a player with a finished match never counts in steps
  1-5); the tutorial room never counts. The drop between two steps shows where new players quit (1 to 2 is the
  loading screen). Step numbers never change meaning: a new step goes on the end.
- **TutorialStarted** (custom event, field `Lesson - flight` etc.): a player with no finished match starts a lesson.
  Its users against step 1's show how many new players take the tutorial.
- **MatchFinished** (custom event, field `Mode - FFA` etc.): every human still in a match at its end; matches per
  player per day ([ranks decision](../decisions/2026-11-30-ranks-by-level.md)).
- **The beta's telemetry, step 1 of the [telemetry plan](../plan/TELEMETRY-PLAN.md)** (2026-12-05, `Telemetry`):
  each human's six match numbers at a match's end (MatchFolds, MatchAssists, MatchDamage, MatchZonePoints,
  MatchTargets, MatchPlace; labels: mode, level band, the number's band 0, 1, 2-3, 4-7 ...); per weapon used:
  WeaponFolds, WeaponDamage, WeaponSeconds; every Paper and XP change in or out (Economy page; item: match, mission,
  daily gift, treasure map, chest, part, refold, Robux ...; the part or chest as a label), from `ProfileRuntime:process`;
  LevelReached (label `Level 12`, value: matches played by then; matches, not minutes: no lifetime minutes are saved).
  In Studio nothing is sent; the last 300 records sit on ServerStorage's `TelemetryRecent` attribute (JSON).
- **One record per match** (2026-12-20, `MatchRecord`): every pilot, plane, fold and escape, for balance ([what is in it and how it is read](../plan/TELEMETRY-PLAN.md#the-match-record-2026-12-20)). In Studio the last one sits on
  ServerStorage's `MatchRecord` attribute (JSON). Since then WeaponSeconds counts a gun carried twice as two, WeaponHits leaves out soaking spitballs, leavers' weapon numbers are sent, and BuildFlown sends every plane flown.
- **Step 2, the shop** (2026-12-06): the **Shop funnel**, one run per shop visit (the shop board, Customize or the
  chests open; it ends on any other screen): 1 Opened shop, 2 Looked at an item, 3 Pressed Buy, 4 Bought. Buys outside
  a visit (fold cam, report card's Double) are not in it. Roblox's purchase box is the **RobuxBox** event instead
  (labels: the offer, `Shown` / `Bought` / `Cancelled`), since Paper buys never show it and a skipped funnel step counts
  as done. **ItemLooked** (value: seconds): a card you don't own tried on in Customize; **ItemTried** (`How - range`):
  a Range build flown with parts you don't own; **PaperShort** (value: Paper short, its band): a part, chest or refold
  refused for too little Paper. **ScreenSeconds** (label `Screen - shop` etc.): seconds on each menu screen, `game` when
  no menu is up (the start of step 3). Screens and looks come from the client (`Report`, the `TelemetryReport` remote):
  only known screen names and items count, at most 40 reports a minute a player.
- **Step 3, first part** (2026-12-06): at a match's end, per weapon **WeaponShots** and **WeaponHits**; **Deaths**
  (`Cause - crash / ram / fan / weapon / bounds ...`; fresh planes and leaving don't count); **StateSeconds** (seconds
  at the desk, taking off, flying, landing, folded: `State - DESK` ...); **BuildFlown** (body, wings, tail); **MatchEnd**
  (value: minutes active; `Won` / `Top half` / `Bottom half`; humans in the match, banded; in Free-for-all a tie on
  most folds counts as a win, the game's own rule). **MatchLeft** (minutes in; `How - menu` or `How - left game`).
  **LeftGame** (`Doing - flying / desk / shop / joining` ...: the menu screen, else the plane's state; `joining`: left
  before the first menu). **Idle** (a minute with no press, move or tap; `Where - ...`, once per idle stretch).
  **JoinSeconds** (`Step - Menu` / `Play-ready`, `Device - phone / tablet / pc`, from the load report).
  **LessonFinished** (`Lesson - ...`, Match Tips too) and **SettingChanged** (`Setting - ...`).
- **Step 3, second part** (2026-12-06): **ZoneSeconds** at a match's end (seconds flying in each of the town's named
  areas, Airspace Control's spots: `Zone - Centre towers` ... `Ceiling`, `Open air`). Rewards from each save's result:
  **GiftClaimed** (value and label: the calendar day), **GiftStreak** (`Choice - save / drop`), **MapBox** (`Box 1-6`;
  the last is the treasure), **ChestOpened** (chest, what came out, `New` / `Duplicate`), **MissionClaimed**
  (`List - daily / weekly`), **TallyMarks** (marks held after a match). **Friends** (`Step - invite prompt / joined by
  invite / played with a friend`), **Desk** (2026-12-18: `What - desk invite`, `Step - seen / tapped / how / invited`: the button shown with the desk, pressed, then its paper's How it works and Invite; `What - desk rewards`, `Step - seen / tapped`: the hangar's treasure chest, shown with the desk and tapped (or X); `What - mechanic`, `Step - tapped`; `What - shop stall` and `What - escape shop`, `Step - tapped`: the shop's two doors in a match, 2026-12-23), **Missions** (2026-12-18: `What - claim all`, `Step - seen / tapped`: the planner's Claim all button, seen once each time the planner shows with it), **FoldWeapon** (the fold cam's weapon card: `Step - seen / tapped / bought`; the desk's fold card it replaced was removed 2026-12-13) and
  **FoldLook** (its skin and trail cards, 2026-12-13: `Step - seen / find in hangar / buy now / bought`, `Kind - skin /
  trail`; bought = a buy started there that arrived, told by the client) are events, not funnels: the steps happen
  to different players or need no order, and it keeps funnel slots free. The starter pack needs nothing new: shop visits
  plus its RobuxBox records. **ScreenSeconds** also times the report card and the fold cam (`Screen - report card`).
- **The combo chain** (2026-12-08, [decision](../decisions/2026-12-08-combo-chain-6s-doubling.md)): **TimeToFold**
  (a human's fold: seconds from their first hit on that life of the victim, its band, the mode), **Combo** (each
  fold that grows a chain: its step, `Chain x3`; chains reaching x3 = the x3 count), and **MatchBestCombo** at a match's end (longest chain, 0 if none, banded) beside
  the match numbers: how many players chain, and how far.
- **The pilot rating** (2026-12-08, [decision](../decisions/2026-12-08-bots-at-players-skill.md)): **PilotLevel** at a
  match's end (the player's bot level in tenths, `Room 2.5` = the room's level in halves): whether bots sit at the
  players' skill.

## Rules (progression and purchases)
*Moved word for word from the old rulebook (GAME_SPEC.md section 8).*

Use `economy.json` and the economy details above. Contribution pays exactly the same for AI/humans.
Level L needs 200 + floor(22*(L-1)^1.5) XP to reach L+1 (a curve; was 200+40*(L-1)); cap 50. Paper prices and minimum levels both apply. No
buying levels. Starting ownership contains baseline structures and pellets; starting wallet/XP is zero.
The daily gift follows the [consecutive-day chest schedule](#classroom-treasure-chests). Paid ammunition and premium revives are outside the shop design.

Two independent remaining-seconds boost balances. Consume trusted loaded online intervals, not calendar
elapsed time; pause offline/loading/transfer/unavailable recovery. Menu/desk/intermission counts under the
retained default, disclosed before purchase. At an earning event determine XP/Paper multiplier independently.
No retroactive doubling earlier actions after buying at match end. Add duration once per verified grant;
cap multiplier at2, not accumulated seconds at5h. Permanent pass stops that balance consumption and preserves
it dormant; disable new redundant temporary offers and safely settle in-flight receipts.

Actual developer-product grants require verified server receipts and durable idempotency [P8]. Pass ownership
uses authoritative checks; no optimistic UI flag grants permanent power. Failed profile load never creates
writable defaults over an existing account. Storage failures require retries/backoff and protected sessions
rather than silent loss [P9]. Final commerce remains disabled until approved IDs/prices, reliable delivery,
and applicable permissions are verified. Mock UI is unambiguously development-only.

## Creator codes
In FFP Test since version 314 (2026-12-30), not in the public game. The Shop's **Codes** page, also opened by the Codes button beside Boosts on the main menu. A code gives 600 Paper, a Sticker chest and a 15-minute 2x XP boost (`config/economy.json`, `code_gift`).
- **One code per player, ever** ([why](../decisions/2026-12-30-one-creator-code-per-player.md)); kept in the save (`extensions.code`), so a save an older server reads stays whole.
- **Trying it again:** the owner's Dev > Account > **Try a code again (test)**, live too, opens the Codes page on the test account as if no code was ever used and without the 2x XP pass (so the boost is asked about); "Back to my real account" ends it.
- **Capitals** come letter by letter with a real keyboard; on a phone only once the box is left, because changing the box under a phone's keyboard doubled letters (Alan, 2026-12-30).
- **Right after a code works** (Alan, 2026-12-30; in FFP Test since 317, not in the public game): "You got a Sticker chest!", Open now or Keep. Open plays the usual opening; Keep or the X shows for 5 seconds that it waits in Chests on the main menu. Then the boost asks "Use now" or "Keep", and a kept one shows where Boosts is.
- **With 2x XP forever** the boost is paid as 500 Paper ([ruling](../decisions/2026-11-25-pass-owners-get-paper-for-boost-prizes.md)), and since 2026-12-30 a note says so in the boost question's place (built, not published).
- **The list is in the live settings,** Creator Hub > Configs, key `codes`, for the public game and FFP Test each: `{ "THECODE": true }`. `false` = made, but not on. A change needs no publish. Never in this repo: a code names its creator.
- **Three weeks from the first use** by a real player, each code its own (data store `CreatorCodes`). Tries by Alan, testers and creators don't start it. Not used in Studio, and Alan's own tries don't start it, so this part is checked by tests only.
- Capitals, spaces and dashes don't matter; the box shows capitals. The server decides; 5 tries a minute.
- Counted: event `CodeUsed`, with the code and whether the player was new.
- In Studio the code TEST always works.

## Free try of a 2x pass
Roblox can let a player try a pass for one visit (a switch per pass in the Creator Hub, off for ours). Built 2026-12-30:
- **Bought:** 2x for good, in the save, as before. **Only trying:** 2x while the try lasts, never in the save (`BoostClock:setTrial`).
- Nothing tells the game that a try is over, so the server asks Roblox again every 30 seconds while one runs (`CommerceService:checkPasses`). An error gives nothing, and it asks again.
- A running 2x boost stands still during a try. The Shop still sells the pass, and a friend can still gift a boost.
- **The switch stays off** until this is live and has been tried once for real in Studio; then on Alan's go.

## Code
| File | What it does |
|---|---|
| `src/shared/EconomyRules.luau` | Points to Paper and XP, bonuses, levels, purchases |
| `src/shared/FlightPay.luau` | Small pay for simple flying: air time, damage, Lift refills, landings, bolts, going down; limits and the fade |
| `src/shared/PartUpgrades.luau` | Part upgrades: conditions, what each upgrade adds, how one is paid (Paper, token, Robux), tokens, what is refused, Unfold's price, parts bought before. Test: `tests/unit/PartUpgrades.spec.luau` |
| `tools/pacing.py` | The pacing test (backlog D9): Paper and XP a day for a sparing, average and keen player, when each weapon, all parts and a skin come within reach; `--match`, `--boxes`, `--treasure`, `--gift`, `--missions`, `--weekly`, `--xp` and `--parts` try other numbers; it also prints the longest wait for something new |
| `src/client/CodeGift.luau` | After a code: the chest offered at once, and where a kept chest or boost waits |
| `src/server/Codes.luau` | Creator codes: the list, the three weeks, the tries. Tests: `tests/unit/HangarService.spec.luau`, `tests/unit/FriendsSave.spec.luau` |
| `src/shared/CommerceRules.luau` | Shop products and 2x passes |
| `src/shared/RobuxPrices.luau` | The Robux price Roblox gives this player (Plus, countries, price tests), read once at join; every screen's Robux number goes through it, the approved price until then or while off sale. Also the one shop switch (`selling`, `buyAction`; [shop live plan](../plan/SHOP-LIVE-PLAN.md)) |
| `src/shared/PlaytimeRules.luau` | Playtime map stops, claims, starting over and treasure chest prizes |
| `src/shared/Capsule.luau` | The beta time capsule's eight goals: what counts, what is saved, when it is earned ([plan](../plan/BETA-TESTER-REWARD-PLAN.md#the-time-capsule-in-the-game)). Tests are in `tests/unit/Capsule.spec.luau`. |
| `src/shared/TallyMarks.luau` | Draws the 20 tally marks (four bundles of five, the fifth across) as thin tilted strokes, returns `set(marks, faint)` and each mark's frames: pencil on the report card's top box (`RoundEnd`); `carve`: only the marks held, scratched rough into a desk (each stroke its own angle, a kink, a shadow line inside and a lit lip; `DeskTally`) |
| `src/shared/DevClock.luau` | The game's day clock: `unix()` (server) and `now()` (client). In Studio the shared folder's `DevDays` attribute moves it on whole days ("Dev: next day") |
| `src/client/TreasureMap.luau` | The Treasure Map screen (playtime): the concept's pieces put back in place, prize words in Kalam, the teal ribbon growing with the paper plane, stars landing, ready stops hopping, a stamped tick on a take, Collect all (one word to the server, `takePlaytimeAll`, which takes every stop reached; the ticks are stamped one after another); `TreasureMap.notify` puts the hopping red "!" on a **Rewards** strip while a prize waits. The daily gift's door at the map's foot is the Gift Calendar's gold chest beside a torn "Daily gift" plate (the calendar's own pictures); while a gift waits it hops, shakes, swells over a glow and wears the red mark (Alan 2026-12-18: the taped strip "just looks like a piece of tape"). **Paper packs, first buy (Alan 2026-12-19):** `ShopScreen`'s pack card says its usual amount crossed out in red, with the doubled amount tilted above its corner ("+10,000 Paper" beside "First buy 2x!" read as 20,000); the Steam shop uses this same code. Opened by the Rewards strips on the main menu (`MenuBoard.luau`) and the desk (`DeskHangar.luau`); its X goes back to where it was opened Opened from the desk it floats over the live game (`float`): no board, no dimming, the sheet cut out without cork or tape (`.planning/playtime/cut_sheet.py`). |
| `src/client/TreasureMapLayout.luau` | Where every Treasure Map piece sits and its spot on the upload sheets; made by `.planning/playtime/pack_map.py` (after `cut_map.py` and `path_map.py` cut the concept) |
| `src/client/PickOne.luau` | "Pick one!", the treasure chest's choice, over the dimmed map: the wide wooden chest (nearly as wide as the screen) comes up from under it (about its bottom quarter stays off it), rattles and bursts open on two mounds of coins, coins flying; the notebook paper and light come in and 3,000 Paper, the wheel and the boost pair pop out and sit in it (the notes on the mounds, their feet behind the chest's front coins; the wheel in the dip). A side note is tapped, then taken with a Take strip; Spin! turns the wheel about 4 s onto the slice the server rolled, the pencil ticking; the prize shows alone on a plain yellow sheet (a won chest: Open now or Later); "?" lists the exact chances |
| `src/client/DailyGiftScreen.luau` | The daily gift as a **Gift Calendar** (Alan's concept `assets/ui/dailygift/concept/calendar.png`, 2026-12-02): torn blue paper, a strip per week, all 28 days' prizes, day 28's Golden Star chest big on the right; claimed days scratched out in red crayon. Pops up on joining (`MenuController`) as an overlay over the menu or map that opened it, catching every tap (only its X goes back); approved in Play 2026-12-02. Hand-torn plates at their own shape (`.planning/daily-gift/build/roughen.py`), soft shadows, white lettering with a dark edge; tapping today's day claims too. Moves like the Treasure Map: days pop in, today hops until claimed, the chest's star bobs and its rays pulse; Claim pops today up, settles it and a red crayon scratches it out. Claim / Save / No thanks go to the server (`HangarService` `claimDailyGift`); the "Save your streak?" note sits over the lower weeks. |
| `src/client/GiftCalendarLayout.luau` | Where each Gift Calendar piece is on its upload sheet and where the paper's tiles sit; made by `.planning/daily-gift/build/pack.py` (after `cut.py` cuts the Codex sheets) |
| `src/client/PickOneLayout.luau` | Where every "Pick one!" piece sits and its spot on the upload sheet; made by `.planning/playtime/pack_pick.py` (after `cut_pick.py` cut Codex's sheets and `wheel_face.py` drew the wheel's face, each slice as wide as its chance in `config/economy.json`) |
| `src/shared/Missions.luau` | Generates daily and weekly missions and handles progress, claims, swaps and rollover. Tests are in `tests/unit/Missions.spec.luau`. |
| `src/shared/LooksRules.luau` | Skin and Trail chest pools, duplicate values, wearing and bot cosmetics ([skins plan](../plan/SKINS-PLAN.md)) |
| `src/client/EmoteShop.luau` | The Emotes page: the box TV your character plays an emote on, the Leader and Runner-up cards with Robux prices, the Robux button (Studio practice until sales go live), Use ([plan and what is built](../plan/EMOTE-SHOP-PLAN.md)) |
| `src/shared/EmoteRules.luau` | Winners' emote catalog, tier prices, ownership and wear rules |
| `src/generated/Emotes.luau` | Game copy of `config/emotes.json`, produced by `tools/generate_config.py` |
| `src/shared/BoostClock.luau` | The running 2x time (counts only while online); kept boosts join it when used |
| `src/client/BoostsScreen.luau` | The Boosts page, its counts on the menus, and the "Use now or Keep" note ([above](#boosts-you-keep-2026-12-19)) |
| `src/server/HangarService.luau` | Buying parts, buying and wearing emotes, the practice shop |
| `src/client/ShopScreen.luau` | The shop: its tabs and pages, the live planes, the gift note ([above](#the-shop-screen-and-its-weekly-deals-2026-12-19)) |
| `src/client/PaperPieces.luau` | The shop's drawn papers: strips, cards, the big sheet, crossed-out prices, never stretched; `tools/art/shop_papers.py` cuts them from `assets/ui/shopdeals` (the Steam shop's drawings) |
| `src/client/Deals.luau` | This week's deals for a screen: which looks, until when, the price and the usual price |
| `src/shared/DealRules.luau` | Which eight looks a week gets, when it ends, which product a deal is bought with |
| `src/server/WeeklyDeals.luau` | Picks and saves the week's eight, remembers the look a player pressed, counts what sells. `tests/unit/WeeklyDeals.spec.luau` |
| `src/server/CommerceService.luau` | Real Roblox purchases: receipts, pass checks, buy prompts (off) |
| `src/server/Telemetry.luau` | The beta's analytics records: match numbers, Paper and XP in and out, levels reached, the shop funnel, looks and tries, Paper short, seconds on screens, match-end extras, leaving, idle, joins ([plan](../plan/TELEMETRY-PLAN.md)) |
| `src/server/MatchRecord.luau` | One record per match for balance, in the data store `MatchRecords` ([what is in it](../plan/TELEMETRY-PLAN.md#the-match-record-2026-12-20)); fed by `RoundRuntime:note`. `tests/unit/MatchRecord.spec.luau` |
| `src/client/Report.luau` | Tells the server's telemetry the menu screen shown and how long an unowned card was tried on (MenuController, Hangar); in a match, the input and frame rate every 30 s |
| `src/client/InviteFriends.luau` | [Bring friends](#bring-friends-2026-11-30-being-built): Roblox's invite window and group join window |
| `src/client/InviteWelcome.luau` | [Bring friends](#bring-friends-2026-11-30-being-built): an invited player's taped-shut chest on the main menu board and their one-time welcome note |
| `src/client/FriendsTag.luau` | [Bring friends](#bring-friends-2026-11-30-being-built): the friends tag (crayon smiley and the friends' bonus, 0% to +50%), in one spot per screen; a tap invites on the menu and at the desk (there it is part of `DeskHangar`'s Invite friends button); flying it only shows |
| `src/client/ChestPapers.luau`, `src/client/ChestPapersLayout.luau` | The layered papers round a chest's prize, made like the chest that was opened, and where each piece sits on its sheet ([decision](../decisions/2026-12-15-chest-prize-page.md)) |
| `src/client/ChanceBar.luau` | A chest's climbing chance as a crayon bar with its percentage ([chests](#classroom-treasure-chests)): Shop cards, chest pages, under a chest's prize |
| `src/client/WelcomeChest.luau` | [The welcome chest](#where-it-stands-2026-11-18-daily-gift-screens-2026-12-02-earning-halved-2026-12-05-products-on-roblox-2026-12-06) after a first visit's first match: the plane carries the Paper chest in on a string, drops it, banner and Open your gift!, then the normal chest opening; Studio `DevWelcomeChest` (the dev button) |
| `src/server/ComebackNotes.luau` | [Come-back notes](../plan/COMEBACK-REMINDERS-PLAN.md): a player who opened today's gift is booked on leaving (MemoryStore list shared by every server; `CommerceRules.comebackNote` says when and what); joining takes it off; each server claims and sends due notes through `OpenCloudService` (no API key). Off until `economy.json comeback.message_id` is set |
| `src/client/GiftMoment.luau` | [A friend's gift arriving](#the-gift-arriving) over the main menu: the board's plane leaves its pin and flies over, the box falls in, Open it!, each Thanks! brings the next gift out, the plane is pinned again (Alan's story 2026-11-13); Studio `DevGiftMoment` / `DevGiftTime` |
| `tests/unit/CommerceService.spec.luau` | Receipts paid once, saved before granted; passes; prompts; late starter bundles |
| `tests/unit/Emotes.spec.luau` | Emote IDs, kinds, tier prices, defaults and pure rules |
| `tests/unit/ShopSave.spec.luau` | Gift rows, starter timing and bundles, first-buy doubles, buy counts, emote purchases refused, schema migration and Player attributes |
| `tests/unit/Playtime.spec.luau` | Box timing, claims, wheel odds and boost rewards |
| `tests/unit/PlaytimeSave.spec.luau` | Saving counted time and claims, paying prizes, the next map, tally marks, the away time, the gift op, migrations |
| `tests/unit/DailyGift.spec.luau` | The 28 days, missed days, saves, the prestige ladder, tally mark rules |
| `tests/unit/MockShop.spec.luau` | Practice-only guards, typed grants including emotes, and refusal of individual part products |
| `tests/unit/GiftSave.spec.luau` | Gift catalog, sender receipts, receiver grants, duplicates and schema migration |
| `tests/unit/GiftCheck.spec.luau` | Friend checks, waiting count, check lifetime, gift refusals and Studio practice sends |

## Tuning numbers
`config/economy.json` (points, Paper and XP per point, bonuses, levels, refold price, daily gifts, starter bundle and jar); `config/commerce.json` (product mappings and proposed chest prices, currently in mock mode); part prices in `config/catalog.json`. See `config/looks.json` for chest prices, prize weights and duplicates.

## Related
- [Points system decision](../decisions/2026-10-14-points-system.md)
- [Modes and scoring](modes-and-scoring.md)
- [Saving](saving.md)
- [Milestones, Stage 10](../plan/MILESTONES.md)

Back to [HOME](../HOME.md)
