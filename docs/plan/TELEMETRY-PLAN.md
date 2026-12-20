# Telemetry plan: what the beta records and why

**Status:** approved by Alan 2026-12-05 ([decision](../decisions/2026-12-05-telemetry-plan.md)); being built. The list of things to record is the
[beta roadmap's §3](BETA-ROADMAP.md#3-telemetry-record-as-much-behaviour-as-we-can); this page is how. Back to
[HOME](../HOME.md).

## What the player sees
Nothing. No screen, no button, no wait (no thumbs up or down on the report card: Alan 2026-12-05).

## How it works
- **Roblox's own analytics** (`AnalyticsService`, server only). It works only in the published game; in Studio the
  same calls print to Output so I can check them. Roblox shows totals and groups, never one person.
- **Three kinds of record:** *Paper* (every Paper earned and spent, with where from or where to), *funnels* (a row of
  steps, to see where people stop) and *events* (a name, a number and up to 3 labels).
- **One collector on the server** adds up each player's numbers during a match and sends them in one batch when the
  match ends, when they leave the match and when they leave the game. Nothing is sent per click.
- **Spread, not only averages:** each per-match number also carries a label for its band (for folds: 0, 1, 2, 3-4,
  5-7, 8+), so the dashboard's split by label gives the spread (average, good, top) the emote tasks and missions need.
- **The rule (Alan 2026-12-05):** the basic per-match numbers are a given; every other record names its use below.
  A record with no use is not built.

## The records
| Record | Sent as | What it is for |
|---|---|---|
| Folds, assists, damage, zone points, targets, place, per player per match (mode and level band as labels) | 6 events | Given. Emote earning tasks and missions' "average match"; the profile page later |
| Paper in and out (match, gift, treasure, mission, chest, refund, refold, part, chest buy, Robux pack) | Paper records | Real hours per level replace the bots' hours in the pacing test (fair progression); which earning to trim |
| Level reached, minutes played to reach it | 1 event | Where the Eraser 22 to Pencil 40 gap stalls players |
| Seconds on each screen (menu, Hangar, Customize, shop tabs, Rewards, gift, map, missions, emotes, settings, report card, fold cam, loading) | 1 event, screen as label | Which screens are skipped or stuck on; where to put offers |
| Seconds at the desk before LAUNCH, flying, folded waiting | 1 event, phase as label | Whether waiting is too long (refold timer, desk) |
| Idle 60 s+ and where | 1 event, place as label | Where people put the game down |
| Seconds in each town zone | 1 event, zone as label | Dead parts of the map; where the second map should differ |
| Shots, hits, folds per weapon | 3 events, weapon as label | Too strong / unused weapons (balance) |
| Deaths by cause | 1 event, cause as label | Crashes and rams that feel unfair |
| Build flown (body, wings, tail) | 1 event, 3 labels | Which parts sell themselves; dead parts |
| Match finished or left early (minutes in), win or lose, top or bottom half, real players vs bots | 1 event | Matches too long; bot-only rooms |
| Looked at an item (opened its card, seconds) and tried it (preview, Range test) | 2 events, item as label | Items looked at but never bought: price or picture problem |
| Shop steps: opened shop, opened a card, pressed Buy, Roblox's box shown, bought or cancelled | 1 funnel | Where buying stops (price, box, picture) |
| Paper buy without enough Paper | 1 event, item as label | Prices out of reach |
| Fold card Buy strip and starter pack: seen, tapped | 1 funnel each | Whether the in-match offers earn their place |
| First minutes: today's 7 steps plus gift claimed, opened Customize, third match | the existing funnel | The first-three-minutes bar after strangers arrive |
| Lessons started and finished | 1 event (2 exist) | Lessons people quit |
| Last thing a player was doing when they left | 1 event, state as label | What makes people leave |
| Join time to the menu and to Play-ready, per device | 1 event | The phone join bar, measured on strangers' phones |
| Gift claimed (which day), streak saved, map stops, treasure, chests opened (which, what came out), missions finished, tally marks held | 6 events | Whether each reward loop is used; chest odds felt |
| Boosts kept and used (kind, length); the "Use now or Keep" note seen, used, kept (built 2026-12-19) | 2 events | Whether kept boosts get used or forgotten |
| A plane the server put back where it last flew properly (milliseconds it had stood still; why; scraping or flying; ping) (built 2026-12-19) | 1 event | A playtester's freeze: how common, on what connection, and whether scraping has to do with it |
| Feedback sent: bug or idea, from a match or the menu (built 2026-12-19) | 1 event | Whether the button is found and used; the words themselves go [elsewhere](BUG-REPORT-PLAN.md) |
| Friend invited, joined by invite, played with a friend | 1 funnel | Whether the friends' bonus brings players |
| Settings changed (which) | 1 event, setting as label | Defaults to change |

Free already (no code): new players, day 1/7/30 returns, minutes a visit, sales per product, devices, countries, frame
rate, errors, icon shown versus clicked.

## Limit budget (Roblox's caps, per game)
| Cap | Planned | Room |
|---|---|---|
| 100 event names | about 35 (2 exist) | 65 |
| 10 funnels (one is first minutes) | 5 | 5 |
| 10 currencies | 2 (Paper, XP) | 8 |
| 3 labels per event, 8,000 label combinations in all | biggest: build flown, about 200; items about 120 | fine |
| 120 + 20 per player online records a minute, across the game | about 40 a player per match end, about 6 a minute per player | fine (one player alone may send 140 a minute) |

## Checks
- Unit test: the collector's adding up, bands and batch sizes (no Roblox calls).
- Play: one bot match in Studio, the batch printed to Output, read against the match's own numbers.
- After Alan's publish: Creator Dashboard > each page > View Events shows them (charts fill about a day later).

## Build order after Alan's OK
1. **Built 2026-12-05** ([what is sent](../systems/economy-and-shop.md#measurement)): the per-match numbers, weapon folds,
   damage and seconds, Paper and XP records, levels reached (with matches played, not minutes). Shots and hits per
   weapon come with step 3.
2. **Built 2026-12-06** ([what is sent](../systems/economy-and-shop.md#measurement)): the Shop funnel (4 steps; Roblox's
   box is the RobuxBox event, since Paper buys never show it), ItemLooked, ItemTried (Range flights), PaperShort.
   Seen in Play: screens, a shop visit, a look, a too-dear part; the Robux box by unit test only (the shop isn't live).
3. Time on screens (menu screens done in step 2), idle, zones, leaving, joins; rewards; friends; settings.
   **First part built 2026-12-06** (shots and hits, deaths by how, time per plane state, build flown, match end and
   left early, leaving the game, idle, join times, lessons finished, settings changed): seen in a Studio match except
   shots and hits (unit test). **Second part built 2026-12-06** (zones, rewards, friends, the fold card offer, report
   card and fold cam time; friends and the fold card as events, the starter pack from shop visits and its Robux box):
   seen in a Studio match (zones, tally marks, the report card's seconds); the rest by unit test.
4. A small reader for the dashboard numbers, once Alan makes an Open Cloud key with analytics read. **Built
   2026-12-06:** `python tools/read_telemetry.py UNIVERSE_ID EVENT [DAYS]` prints one event's totals split by its labels
   (Open Cloud's `analytics-query-api`, metric `CustomEventSumValue`). Tried with today's key: Roblox answers "Scope not
   authorized", and the request was wrong too (a filter needs `operation: "In"`). **Both fixed 2026-12-19: the live numbers come back** ([what has arrived](#seen-arriving-from-the-live-game-read-2026-12-19-the-last-30-days)). It reads `ROBLOX_ANALYTICS_API` from
   `.env` (else `ROBLOX_API`). On this PC Python needs the Norton certificate bundle ([lessons](../workshop/lessons.md)).

## Seen arriving from the live game (read 2026-12-19, the last 30 days)
`python tools/read_telemetry.py 10771424231 --all 30` asks Roblox for every record the code sends, the funnels and the Paper and XP flows.
- **52 of 64 events have arrived**, both funnels (first minutes: 5 joined, 4 took off, 2 got a fold, 1 finished a match; Shop: 4 opened, 3 looked, 2 pressed Buy, 2 bought) and both
  currencies. So the pipe works from end to end; these are Alan and his testers, too few to learn from.
- **Roblox was two days behind:** nothing after 2026-12-17 was in yet. Eight of the twelve missing were built on the 18th or 19th and could not show: `Boosts`, `BoostNote`, `Deals`, `Desk`,
  `Missions`, `GiftArrived`, and `FeedbackSent` and `PutBack`, which wait for the next publish.
- **Four older ones nobody has set off live:** `ItemTried` (fly a part you don't own in the Range), `PaperShort` (press Buy with too little Paper), `ComebackNote` (the come-back notification),
  `TutorialStarted` (a brand-new account opens a lesson). They are steps for the live test, then the same command again two days later.

## Alan's answers
- **2026-12-20: "We need maximum telemetry", for balance:** is a weapon, system, mechanic or combination too strong. Today's records give totals per weapon and per body, wings and tail, not results per build or per pair of weapons. The review and its plan are the next step, for his yes; nothing is built yet.
- 2026-12-05: build it as written; the six per-match numbers go to analytics only, not the save; no report card thumbs.
- Open: **no new key needed** (Roblox's own answer about today's key, FFP, 2026-12-19: it uploads and makes products, but can't read analytics or saved data). He adds [these permissions](BUG-REPORT-PLAN.md#what-the-key-needs) to FFP (analytics read, and data-store read for the bug reports, the purchase
  record and the live load log) for the beta game.

## Cost
Building: one session of mine (Opus), about the size of the missions work; no Codex, no uploads, no money. Reading the
numbers later: almost nothing (a script pulls them; I write a short note).
