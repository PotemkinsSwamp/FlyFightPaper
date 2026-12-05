# Beta roadmap

**Status:** draft for Alan's OK (2026-12-05). Nothing built from it yet; every new mechanic or number still gets its
own go. Built on the [earning direction and beta idea](../decisions/2026-12-05-earning-direction-and-beta-idea.md),
the [release backlog](RELEASE-BACKLOG.md) (codes like F9 are its rows) and STATE's open items. Back to [HOME](../HOME.md).

## The idea in one paragraph
The beta is the real game made public, marked "Beta", with ads bringing in random players, so we learn what strangers
do: where they quit, whether they come back, what they buy. Roblox starts measuring returns from a game's first public
day (day 1, days 2-7, days 8-28; [decision](../decisions/2026-12-05-earning-direction-and-beta-idea.md)), so the beta's
numbers count toward how Roblox recommends us. That means "beta" is a label, not leave to be rough: the first visit
must already feel finished. What the beta does buy us: permission to change numbers fast, and a reason to ship a
first update quickly.

## 1. What the beta must have
**Already built and approved** (to check once more, not rebuild): the first visit and first match, the daily Gift
Calendar, the Treasure Map, tally marks, missions, ranks by level, bring friends, beginners' rooms, the report card,
skins, trails and chests, the shop screens, the first-minutes step counter (seven steps, A8).

**To do before going public:**
| # | What | Why it can't wait | State |
|---|---|---|---|
| 1 | **Earning numbers in the game** (about 330 Paper a match, treasure 2,000, refold, jar and refunds shrunk to match) | The beta should measure the economy we mean to keep, not the too-generous one | Pacing test ready; numbers to you first |
| 2 | **The shop live** (F9): every product made on Roblox with a picture (F8), Plus-member prices checked (F3), the skip-level products, the shop button on | Money is part of what we're measuring | Screens built; no products on Roblox yet |
| 3 | **A safety review of buying** (Roblox's own receipt-misuse check, plus a Codex second opinion) | A buying bug costs players Robux and us trust | Not done |
| 4 | **Starting Paper chest** for new players | Your rule: progress every day, from the first minute | Planned, not built |
| 5 | **The telemetry list below** | The whole point of the beta | Seven first-minute steps and two events exist |
| 6 | **Come-back reminders** (E1) | Returns are what Roblox ranks on and what we're measuring | Plan waiting on your OK |
| 7 | **The open "your look" items in STATE** (chests, map, emotes, trails, phone sizes) | Each is a first-impression risk | Waiting on your Play checks |
| 8 | **Full test suite passes, place saved, published** | Nothing ships untested | Suite not run since the server change |
| 9 | **Phone join speed** (A7) and 60 FPS with 12 planes | A slow phone join loses most new players | Built; your next phone join decides if more is needed |
| 10 | **Store page:** icon, pictures, title with "Beta", description (your rule: last) | Ads send people to this page first | Not started |
| 11 | **Roblox's maturity questionnaire and age rating** (you, in Creator Hub) | Roblox requires it before going public | Yours |
| 12 | **A cheater plan** (I2): what the server already refuses, and how a cheater is removed | Strangers include cheaters | Plan not written |

**My lean, your call (Ask):**
- **Combo chain** (B1, decided "take it"): beta or Update 1? I lean Update 1: it changes Paper numbers and needs its
  own balancing.
- **Mythicals worth $15-20** (H9, "before launch"): I read "launch" as the full launch, so Update 1.
- **"Where your Paper came from" on the report card** (C1-C4): I lean beta, small and it explains the new, lower earning.

## 2. What waits for Update 1
Already decided as later: prestige and the "My profile" page; the season pass (F1); weapon mastery (its own plan);
level-up reward numbers (they need the beta's real level speeds); more Common, Rare and Mythical skins (H10); the
weekly live event and surprise events; room liveliness (H8); bots at the players' average skill (I4); the kill-cam
moment and the fold card selling skins and trails (B6, F6); the winners' "check it out" link (F6b); moving the game to
a group (E2, "wait until the end"). Plus the asks above that land on Update 1.
**Rhythm after the beta opens:** something new every week or two (E5). Update 1 about 2-3 weeks in, aimed at whatever
the numbers say is weakest.

## 3. Telemetry: what we record
All through Roblox's own analytics (Creator Dashboard > Analytics). Roblox's limits shape the list: at most 10
funnels, 100 custom event names, 10 currencies, 3 extra details per event, and about 120 + 20 per player online
records a minute across the game ([Roblox docs](https://create.roblox.com/docs/production/analytics/event-types)).
So we send one summary per match instead of one record per shot.

**Free, no code (Roblox already counts it):** new players, day 1 / day 7 / day 30 returns, minutes a visit, visits a
day, who pays and how much, sales per product, devices, countries and age groups, frame rate and memory, script
errors, and on the discovery side how often our icon is shown versus clicked.

**Step lists (funnels), where people drop off:**
1. **First minutes** (exists): joined, classroom loaded, pressed Play, took off, first fold, first match finished,
   second match finished. Add: gift claimed, opened Customize, third match.
2. **Shop:** opened shop, looked at an item, pressed buy, Roblox's buy box shown, bought or cancelled.
3. **Fold card to buy:** saw the Buy strip, opened the Hangar from it, bought.
4. **Customize:** opened, changed a part, saved, flew it.
5. **Tutorial** (when chosen): each lesson started and finished.

**Paper (economy events):** every Paper earned and spent, with where it came from or went (match, daily gift,
treasure, mission, chest, refund, refold, part, chest, Robux pack). This answers "does the 330 a match feel right" with
real hours instead of bot hours. Robux sales Roblox counts itself.

**Progress:** each level reached and how long it took (Roblox's progression events).

**Per match (one summary each):**
- Finished or left early (and minutes in), mode, win or lose, your place in the top or bottom half.
- How many real players versus bots were in it.
- Your build (body, wings, tail, nose) and your weapons.
- Per weapon: shots, hits, folds. Deaths by cause (which weapon, crash, ram, floor, train).
- Average frame rate on that device, and for the first match, how long the join took to the menu and to Play-ready.
- An optional thumbs up or down on the report card (a tap, no typing).

**Other single events:** daily gift claimed (which day), streak saved, map stops reached, treasure claimed, chest
opened (which kind, what came out), friend invited, joined through an invite, played with a friend, reminder switched
on, and the last thing a player was doing when they left (menu, desk, flying, report card, shop).

**Within Roblox's rules:** nothing personal is recorded: no names, no chat, nothing typed, only what Roblox's own
analytics groups and counts. The per-player save keeps only game counts (matches, levels, Paper) under the Roblox user
ID, already linked so it can be deleted, and we honour Roblox's data-deletion requests (exact steps to confirm before
going public). Chest sales already respect Roblox's rule for countries where paid random items are restricted.

**How we read it:** once a week (daily in the first week), Claude reads the dashboard and writes a short "what the
players did" note in `docs/playtests/`, with one thing to fix next. Reading the dashboard needs your browser (read only)
or your screenshots; your pick. Roblox can also change numbers live without republishing (its "configs and
experiments" feature), which fits earning tweaks; each change still needs your go.

## 4. What "going well" means
Roblox's dashboard compares our numbers with similar games; **going well = the top half of similar games on day 1
returns and on minutes a visit.** Until we see that view, my rough bars (guesses, not Roblox figures): about 1 in 5
new players back the next day, about 1 in 14 a week later, 20+ minutes a visit, and most new players reaching the
first fold. **Enough players to trust it:** a few hundred new players. Ads cost Robux and are your decision; current
ad prices get looked up when we get there.

**Speed to the full launch:** if the bars hold for two weeks, the full launch is Update 1 plus a bigger ad push and a
Roblox Events listing (E4), about 3-4 weeks after the beta opens. If they don't, the first-minutes steps show where to
work first, and we fix that before spending more on ads.

## Open for Alan
1. OK this list of beta musts (and the three Asks above).
2. OK the telemetry list (anything to add or cut).
3. How Claude reads the dashboard: your browser, read only, or your screenshots.
4. Robux parts bought before Update 1 and prestige's re-locking; an exact look's Paper price (both already open).
