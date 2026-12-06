# Beta roadmap

**Status:** draft for Alan's OK, second version (2026-12-05, after his notes). Nothing built from it yet; every new
mechanic or number still gets its own go. Built on the
[earning direction and beta idea](../decisions/2026-12-05-earning-direction-and-beta-idea.md), the
[release backlog](RELEASE-BACKLOG.md) (codes like F9 are its rows) and STATE's open items. Back to [HOME](../HOME.md).

## The rule (Alan, 2026-12-05)
**What the game has today is the beta. Anything we've talked about adding that isn't built yet is Update 1.** The beta
"musts" are not new features; they are the bars the existing game has to meet before strangers see it: the first three
minutes right, everything working, prices that work and are fair, fair progression, enough content and enough
replayability, plus the telemetry to measure all of it.

## Beta as its own game? (Alan's idea, to check)
Alan has seen games release a "beta" version, then publish the full game separately, so the full game starts with
fresh numbers. What's sure: Roblox keeps its numbers (returns, visits, favourites) per game, and saves are per game too.
So a separate beta game would keep a weak start off the full game's record, but **beta players' progress would not
carry over** unless we copy their saves across (possible through Roblox's Open Cloud) or give them a "beta tester"
thank-you instead (a common move). Not yet checked: whether Roblox's rules on duplicate games say anything about this.
Claude checks before the beta goes public, then it's Alan's call.

## 1. What the beta must have (bars, not features)
| Bar | What it means in practice | State |
|---|---|---|
| **First three minutes right** | The first visit, first take-off, first fold, first match, "What next?" | Built and approved; your phone check passed |
| **Everything working** | Your open Play checks in STATE (chests, map, emotes, trails, phone sizes); the full test suite; place saved; 60 FPS with 12 planes; the phone join fast enough (A7) | Several Play checks and the suite are waiting on your go |
| **Prices that work** | The shop switched on; every product made on Roblox with a picture (F8, F9); Plus-member prices checked (F3); the skip-level products; a safety check of buying (Roblox's receipt-misuse check plus a Codex second opinion) | Screens built; no products on Roblox yet |
| **Fair prices** | Paper earning cut to about 330 a match, treasure 2,000, refold, jar and refunds shrunk to match; an exact look's Paper price settled | Pacing test ready; numbers to you first |
| **Fair progression** | Every player level reachable at a fair pace; the Eraser 22 → Pencil 40 gap looked at (D9) | Pacing test ready |
| **Enough content** | One map, the weapons and parts, 8 Common / 8 Rare / 5 Legendary / 2 Mythical skins with trails, the emotes | Your judgement: is it enough for a beta? |
| **Enough replayability** | Modes, daily Gift Calendar, Treasure Map, missions, tally marks, ranks, chests, friends' bonus | Built |
| **Telemetry** | The list below | Seven first-minute steps and two events exist |
| **Going public** | Store page (icon, pictures, title, description: your rule, last); Roblox's maturity questionnaire (you, Creator Hub); a cheater plan (I2) | Not started |

## 2. Update 1 (talked about, not built)
Prestige and the "My profile" page; the season pass (F1); weapon mastery (its own plan); level-up rewards; the
starting Paper chest; the combo chain (B1); come-back reminders (E1); Mythicals worth $15-20 (H9); more skins (H10);
weekly live and surprise events; room liveliness (H8); bots at the players' average skill (I4); the fold card selling
skins and trails (F6) and the winners' "check it out" link (F6b); moving the game to a group (E2, "at the end").
**A second map:** being planned in its own session now (science lab, observatory field trip, or recess outside), with
Tripo models made as references before the subscription ends. Alan said both "launch on day 1" and "a new map can come
after": which one is open.
**Rhythm after the beta opens:** something new every week or two (E5); Update 1 aimed at whatever the numbers say is
weakest.

## 3. Telemetry: record as much behaviour as we can
Alan: "telemetry for as much of everything as we can", not just buying: how people spend their time, how often they
launch, sit idle, open the shop, and how often they consider buying and don't.

**Roblox's limits shape how, not what:** at most 10 step lists, 100 event names, 10 currencies, 3 details per event
(8,000 different detail values in all), and about 120 + 20 per player online records a minute across the game
([Roblox docs](https://create.roblox.com/docs/production/analytics/event-types)). So one event name covers many
things through its details (for example "time on a screen", with the screen as the detail), and each player's
numbers are added up and sent in one batch at the end of each match and when they leave, not one record per click.

**Free, no code (Roblox counts it already):** new players, day 1 / 7 / 30 returns, minutes a visit, visits a day, who
pays and how much, sales per product, devices, countries, age groups, frame rate, memory, script errors, and how often
our icon is shown versus clicked.

**Where time goes**
- Seconds on each screen: main menu, Hangar, Customize, shop (each tab), Rewards, Gift Calendar, Treasure Map,
  Missions, Emotes, Settings, report card, fold cam, loading.
- Seconds at the desk before LAUNCH; seconds flying; seconds folded and waiting.
- **Idle (AFK):** no key, tap or mouse for 60 seconds counts as idle, with where they were idle and for how long.
- Where they fly: the town split into named zones (streets, rooftops, the room's floor, near fans), seconds in each.

**Flying and fighting**
- Launches, full refolds, quick refolds, repairs, fresh planes.
- Seconds alive per life; deaths by cause (each weapon, crash, ram, floor, train); folds and assists.
- Per weapon: shots, hits, folds, so we see which weapons are used and which are too strong.
- The build flown (body, wings, tail, nose), and how often people change it.
- Per match: finished or left early (minutes in), mode, win or lose, top or bottom half, real players versus bots.

**Thinking about buying (as close as we can get to "considered it")**
- Looked at an item: opened its card, and for how long.
- Tried it: previewed a skin or trail, tested a part in the Range.
- Pressed Buy; Roblox's buy box shown; **bought or cancelled** (Roblox tells the game which).
- Pressed a Paper buy without enough Paper.
- Saw the fold card's Buy strip / tapped it; saw the starter pack / tapped it; opened Paper packs.
- Every step in the shop as a step list, so we see exactly where people stop.
We can see looking, trying and walking away; we can't see a thought.

**Paper and progress**
- Every Paper earned and spent, with where from or where to (match, gift, treasure, mission, chest, refund, refold,
  part, chest, Robux pack), so real hours replace the bots' hours in the pacing test.
- Each level reached and how long it took; each part, skin and trail unlocked or bought.
- Daily gift claimed (which day), streak saved, map stops reached, treasure claimed, chests opened (which, what came
  out), missions finished, tally marks held.

**First minutes and leaving**
- The first-minutes steps (exist) plus: gift claimed, opened Customize, third match.
- The tutorial's lessons started and finished.
- **The last thing a player was doing when they left** (menu, desk, flying, folded, report card, shop, loading).
- Join time to the menu and to Play-ready, per device.

**Friends and settings**
- Friend invited, joined through an invite, played with a friend; settings changed (controls, launch throw,
  crosshair, sound).
- An optional thumbs up or down on the report card (a tap, no typing).

**Within Roblox's rules:** nothing personal: no names, no chat, nothing typed; Roblox's analytics only shows totals and
groups, never one person. The per-player save keeps only game counts under the Roblox user ID, already linked so it can
be deleted, and we follow Roblox's data-deletion requests (exact steps confirmed before going public). Chest sales
already follow Roblox's rule for countries where paid random items are restricted.

**How we read it:** daily in the first week, then weekly, Claude reads the dashboard and writes a short "what players
did" note in `docs/playtests/`, with one thing to fix next. Reading the dashboard needs your browser (read only) or
your screenshots: your pick. Roblox can also change numbers live without republishing (its "configs and experiments"),
handy for earning tweaks; each change still needs your go.

## 4. What "going well" means
Roblox's dashboard compares our numbers with similar games: **going well = the top half on day 1 returns and minutes a
visit.** Until we see that view, my rough bars (guesses, not Roblox figures): about 1 in 5 new players back the next
day, about 1 in 14 a week later, 20+ minutes a visit, most new players reaching the first fold. Enough players to trust
it: a few hundred new ones. Ads cost Robux and are your decision.
**Speed to the full launch:** if the bars hold for two weeks, the full launch is Update 1 plus a bigger ad push and a
Roblox Events listing (E4). If not, the step lists show where to fix first, before more ad spend.

## Open for Alan
1. OK the bars and the Update 1 list.
2. OK the telemetry list (anything to add).
3. Beta in this game, or a separate beta game (after Claude's rules check).
4. The second map: day 1 or Update 1.
5. How Claude reads the dashboard: your browser, read only, or your screenshots.
6. Already open: Robux parts bought before Update 1 and prestige's re-locking; an exact look's Paper price.
