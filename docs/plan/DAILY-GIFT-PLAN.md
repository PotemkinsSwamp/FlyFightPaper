# Daily gift plan

**Status:** how it works, second draft after the research pass, waiting on Alan (2026-12-01). Earned by a match and
one free saved day are his ([decision](../decisions/2026-12-01-daily-gift-direction.md)); the numbers, the save's price
and the map change wait on his OK. No code until then. Comes before the
[come-back reminders](COMEBACK-REMINDERS-PLAN.md), which point at this gift.

## What's wrong today
- **Nobody in the live game can reach it.** The gift row sits only in the Shop, and the Shop button shows only in
  Studio until go-live. Built 2026-11-12 with the shop money plan; chests added 2026-11-18.
- **Its first weeks are small next to the playtime map** (Alan: "very, very weak"), and the Paper days repeat the same
  100-300 every week, so playing every day doesn't pay more until the chests. Next to Wings Fight it isn't small; the
  map is the outlier ([research](../research/DAILY-AND-PLAYTIME-REWARDS-2026-12-01.md)).
- **You only have to join.** Alan wants it earned by playing.

## What the player sees
1. **Today's gift opens after the day's first properly played match.** The game says only "Play a match to open
   today's gift". Behind it is the check the game already uses for the match-finish bonus: at least 2 minutes active
   and 3 real fight moments (a fold, an assist, real damage or zone time; targets and props don't count). A player
   who sits idle or leaves early gets nothing and the gift stays waiting. The rule is never shown.
2. **It lands on the report card** of that match as its own line ("Day 3 gift: +400 Paper"); a chest goes to the
   earned chests as today.
3. **Rewards shows the week's row:** today's gift (waiting or opened), the streak, tomorrow's gift, the week's chest.
   It moves out of the Shop. A picture comes for Alan's OK before it's built (design-theory first). The
   [release backlog](RELEASE-BACKLOG.md)'s lean E7 (the chest day drawn bigger) fits here.
4. **A missed day can be saved** (Alan). The next time the player comes in after missing one day, a note asks "You
   missed a day. Save your 12-day streak?" The first save is free; after that it costs Robux. The saved streak goes
   on; the missed day's gift isn't paid (my lean: Robux never buys Paper this way). Two or more missed days: the row
   starts over (my lean).

## The 28 days (proposed; Alan's call)
Every Paper day climbs a step each week, so a player who comes every day gets more each week. Today the same week
repeats four times (100, 150, 15 min 2x XP, 250, 300, 15 min 2x Paper, chest).

| Day of the week | Week 1 (days 1-7) | Week 2 (8-14) | Week 3 (15-21) | Week 4 (22-28) |
|---|---|---|---|---|
| 1st | 200 Paper | 300 Paper | 400 Paper | 500 Paper |
| 2nd | 250 Paper | 350 Paper | 450 Paper | 550 Paper |
| 3rd | 15 min 2x XP | 30 min 2x XP | 30 min 2x XP | 1 h 2x XP |
| 4th | 300 Paper | 400 Paper | 500 Paper | 600 Paper |
| 5th | 350 Paper | 450 Paper | 550 Paper | 650 Paper |
| 6th | 15 min 2x Paper | 30 min 2x Paper | 30 min 2x Paper | 1 h 2x Paper |
| 7th | Paper chest | Sticker chest | Blue Ribbon chest | Golden Star chest |
| Paper | 1,100 | 1,500 | 1,900 | 2,300 |

Over 28 days: 6,800 Paper (today 3,200), longer boosts, and the same four chests (worth 22,500 Paper at shop
prices). If it still feels small, the one knob is to double every Paper number (13,600). **After day 28 (Alan's call):**
start over at week 1 as today, or (my lean) stay on week 4's amounts with the chests going round again, so the most
loyal players never drop back to 200 Paper.

## Saving a missed day: the price (Alan's call)
Others: Snapchat does exactly this (first save free, then about $0.99); Wings Fight's Skip Day is 25 R$; Adopt Me's
subscription stops resets ([research](../research/DAILY-AND-PLAYTIME-REWARDS-2026-12-01.md)). A player pays about
1.25 cents a Robux.
- **Flat 25 R$** (about 31 cents), Wings Fight's price. My lean: easy to understand.
- **Climbing with what's at stake:** 25 R$ under day 7, 49 R$ (about 61 cents) for days 7-20, 79 R$ (about 99
  cents, Snapchat's price) from day 21.
- Also his call: the free save once ever (his words), or once every 28 days.

## The playtime map (Alan's call)
It pays 1,800 Paper, four boosts and a chest (worth about 3,900 Paper on average) by 2 hours, a stop every 7.5 minutes:
about 80% on top of what two hours of matches pay; Wings Fight's play-time gifts add about 1% and a jet.
- **My lean: stretch only the second hour.** Stops 1-8 stay every 7.5 minutes (what most players ever see: the median
  player plays about 17 minutes a day); stops 9-16 come every 15 minutes, so the chest lands at 3 hours. Same prizes,
  about a third less free value an hour for long players.
- Or halve the boxes' Paper and keep 2 hours (900 Paper; the first proposal, before Alan chose "Bigger").
- Or keep it.

## Why it should work
- **The moment:** the first visit of the day. **The feeling we want:** "playing today paid me, and tomorrow pays more".
- **A streak holds players by what they'd lose** (P2: medium for games): the row shows the streak and the next day's
  gift, and grows to the chest.
- **Best prize last** (P10, the coffee-card study: people speed up near the end): a chest every 7th day, the biggest
  on day 28, and every week paying more than the last.
- **Roblox ranks games by days played** (day 1, days 2-7, days 8-28), not hours, so value moves from one long day (the
  map) to many days (the gift). Opinion built on that fact.
- Built on what exists: the gift row's saving and the match-finish check; no new daily system.
- Opinion, not research: tying the gift to a match plays better than a log-in gift. It turns "come back" into "come
  back and fly", which is the habit we want.

## How we'll know
- Not counted today: gift opens by streak day. First step of the build is counting them (Roblox analytics), so
  there's a before.
- Gift saves, free and paid. Paper by where it came from (matches, map, gift): check whether it's counted; if not,
  count it first.
- Roblox's day 1, 7 and 28 return numbers, before and after.
- Rethink if few players get past day 2, or Paper pack buys drop.

## Building it (after Alan's OK)
- Server: the gift opens at match end when the existing finish check passes and today's gift is unopened (one
  function with unit tests); new numbers in `config/economy.json`.
- Server: the saved day (free once, then a Robux product made in the Creator Dashboard: Alan's step, like the other
  products); the map's new stop times.
- Client: the report-card line; the week's row on Rewards and the save note (pictures first).
- Cost: about one session of Claude's time; no uploads, no Codex.

## Related
[Come-back reminders](COMEBACK-REMINDERS-PLAN.md) · [Playtime rewards](PLAYTIME-REWARDS-PLAN.md) ·
[Economy and shop](../systems/economy-and-shop.md) · [Wings Fight teardown](../research/WINGS-FIGHT-TEARDOWN-2026-11-29.md) ·
[Daily and playtime rewards research](../research/DAILY-AND-PLAYTIME-REWARDS-2026-12-01.md)
