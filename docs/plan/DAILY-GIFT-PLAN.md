# Daily gift plan

**Status:** how it works, waiting on Alan (2026-12-01). No code until he OKs this note. Comes before the
[come-back reminders](COMEBACK-REMINDERS-PLAN.md), which point at this gift.

## What's wrong today
- **Nobody in the live game can reach it.** The gift row sits only in the Shop, and the Shop button shows only in
  Studio until go-live. Built 2026-11-12 with the shop money plan; chests added 2026-11-18.
- **It's small next to the playtime map** (Alan: "very, very weak"). The gift pays 100-300 Paper a day, 800 a week;
  one match pays about 550 and an hour of the playtime map about 900 on top. Next to Wings Fight it isn't small (their
  day 1 is 500 coins, about a tenth of one flight; ours is about a fifth of a match); next to our own map it is.
- **You only have to join.** Alan wants it earned by playing.

## What the player sees
1. **Today's gift opens after the day's first properly played match.** The game says only "Play a match to open
   today's gift". Behind it is the check the game already uses for the match-finish bonus: at least 2 minutes active
   and 3 real fight moments (a fold, an assist, real damage or zone time; targets and props don't count). A player
   who sits idle or leaves early gets nothing and the gift stays waiting. The rule is never shown.
2. **It lands on the report card** of that match as its own line ("Day 3 gift: +400 Paper"); a chest goes to the
   earned chests as today.
3. **Rewards shows the week's row:** today's gift (waiting or opened), the streak, tomorrow's gift, the day-7 chest.
   It moves out of the Shop. A picture comes for Alan's OK before it's built (design-theory first).
4. **A missed day starts the row over, as today.** Two leans from the [release backlog](RELEASE-BACKLOG.md) (E6, E7),
   Alan's call, not in this plan unless he says: a way to rescue one missed day (P2: keeps more players than a hard
   restart; Duolingo's company number); the day-7 chest drawn bigger.

## The numbers (Alan's call)
| Day | Today | A: about a match's worth | B: bigger |
|---|---|---|---|
| 1 | 100 Paper | 300 Paper | 500 Paper |
| 2 | 150 Paper | 400 Paper | 750 Paper |
| 3 | 15 min 2x XP | 30 min 2x XP | 30 min 2x XP |
| 4 | 250 Paper | 500 Paper | 1,000 Paper |
| 5 | 300 Paper | 600 Paper | 1,250 Paper |
| 6 | 15 min 2x Paper | 30 min 2x Paper | 30 min 2x Paper |
| 7 | the chest | the chest | the chest |
| A week's Paper | 800 | 1,800 | 3,500 |

The chest stays: Paper on day 7, Sticker on 14, Blue Ribbon on 21, Golden Star on 28. 30 minutes of 2x Paper is worth
up to 2,000 Paper to a player who flies the whole time. In the shop's terms (15-20 Paper a Robux), A's week is about
90-120 Robux of Paper, B's about 175-230; more free Paper means fewer reasons to buy a Paper pack.

## Why it should work
- **The moment:** the first visit of the day. **The feeling we want:** "playing today paid me, and tomorrow pays more".
- **A streak holds players by what they'd lose** (P2: medium for games): the row shows the streak and the next day's
  gift, and grows to the chest.
- **Best prize last** (P10, the coffee-card study: people speed up near the end): the chest on day 7.
- Built on what exists: the gift row's saving and the match-finish check; no new daily system.
- Opinion, not research: tying the gift to a match plays better than a log-in gift. It turns "come back" into "come
  back and fly", which is the habit we want.

## How we'll know
- Not counted today: gift opens by streak day. First step of the build is counting them (Roblox analytics), so
  there's a before.
- Roblox's Day 1 and Day 7 return numbers, before and after.
- Rethink if few players get past day 2, or Paper pack buys drop after B.

## Building it (after Alan's OK)
- Server: the gift opens at match end when the existing finish check passes and today's gift is unopened (one
  function with unit tests); new numbers in `config/economy.json`.
- Client: the report-card line; the week's row on Rewards (picture first).
- Cost: about half a session of Claude's time; no uploads, no Codex.

## Related
[Come-back reminders](COMEBACK-REMINDERS-PLAN.md) · [Playtime rewards](PLAYTIME-REWARDS-PLAN.md) ·
[Economy and shop](../systems/economy-and-shop.md) · [Wings Fight teardown](../research/WINGS-FIGHT-TEARDOWN-2026-11-29.md)
