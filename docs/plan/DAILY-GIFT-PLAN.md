# Daily gift plan

**Status:** how it works, third draft after the reward and discovery research, waiting on Alan (2026-12-01). Earned by a match and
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
4. **A missed day can be saved** (Alan). The next time the player comes in after a miss, a note asks "You missed a
   day. Save your 12-day streak?" Free once every 14 days (Alan's lean: "maybe once every 2 weeks"), otherwise
   25 R$ a missed day, flat (Alan). The saved streak goes on; the missed day's gift isn't paid (my lean: Robux never
   buys Paper this way). **More than one missed day (Alan's call):** my lean is up to 3 missed days can be saved at
   25 R$ each (the free save pays for one of them), "Save your 12-day streak: 3 days, 75 R$"; 4 or more and the row
   starts over. Or simpler: only a single missed day can be saved.
5. **When "today" ends is shown:** the day turns over at UTC midnight (7 pm on the US east coast), so the row shows
   "New gift in 3:12:05". With a paid save, a player must never lose a day they thought they still had.

## The 28 days (second draft; Alan's call)
Alan: day 8 can't pay less than day 5 ("what's the point?"). So every kind of gift climbs and never steps back:
each Paper day is 50 more than the last, each boost is longer than the one before, each chest is bigger.

| Day of the week | Week 1 (days 1-7) | Week 2 (8-14) | Week 3 (15-21) | Week 4 (22-28) |
|---|---|---|---|---|
| 1st | 200 Paper | 400 Paper | 600 Paper | 800 Paper |
| 2nd | 250 Paper | 450 Paper | 650 Paper | 850 Paper |
| 3rd | 15 min 2x XP | 30 min 2x XP | 45 min 2x XP | 1 h 2x XP |
| 4th | 300 Paper | 500 Paper | 700 Paper | 900 Paper |
| 5th | 350 Paper | 550 Paper | 750 Paper | 950 Paper |
| 6th | 15 min 2x Paper | 30 min 2x Paper | 45 min 2x Paper | 1 h 2x Paper |
| 7th | Paper chest | Sticker chest | Blue Ribbon chest | Golden Star chest |
| Paper | 1,100 | 1,900 | 2,700 | 3,500 |

Over 28 days: 9,200 Paper (today 3,200), boosts from 15 minutes to an hour, and the same four chests (worth 22,500
Paper at shop prices). By day 20 a player has 750 Paper a day and the Golden Star chest a week away to lose: worth
25 R$ to save. **After day 28 (Alan's call):** start over at day 1 as today, or (my lean) stay on week 4's gifts with
the chests going round again, so the most loyal players never drop back to 200 Paper.

The 28 days match Roblox's own window: Home ranks a game by how many days each player plays on day 1, days 2-7 and
days 8-28 ([discovery research](../research/ROBLOX-DISCOVERY-2026-12-01.md)).

## The playtime map (Alan's call, after the discovery research)
It pays 1,800 Paper, four boosts and a chest (worth about 3,900 Paper on average) by 2 hours, a stop every 7.5 minutes:
about 80% on top of what two hours of matches pay; Wings Fight's play-time gifts add about 1% and a jet. Roblox counts
playtime only up to **60 minutes a player a day**, so the map's first hour helps the game's ranking and its second
hour only helps the economy.
- **My lean: stretch only the second hour.** Stops 1-8 stay every 7.5 minutes (the first hour; the median player
  plays about 17 minutes a day); stops 9-16 come every 15 minutes, so the chest lands at 3 hours. Same prizes,
  about a third less free value an hour for long players.
- Or halve the boxes' Paper and keep 2 hours (900 Paper; the first proposal, before Alan chose "Bigger").
- Or keep it.

## Why it should work
- **The moment:** the first visit of the day. **The feeling we want:** "playing today paid me, and tomorrow pays more".
- **A streak holds players by what they'd lose** (P2: medium for games): the row shows the streak and the next day's
  gift, and grows to the chest.
- **Best prize last** (P10, the coffee-card study: people speed up near the end): a chest every 7th day, the biggest
  on day 28, and every week paying more than the last.
- **Roblox ranks games by days played** (day 1, days 2-7, days 8-28) and counts playtime only to 60 minutes a day,
  so value moves from one long day (the map) to many days (the gift)
  ([discovery research](../research/ROBLOX-DISCOVERY-2026-12-01.md)).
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
