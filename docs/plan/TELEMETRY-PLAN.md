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

## The match record (2026-12-20)
Alan: "Is this thing too powerful? Is this combination of things overpowered?" Roblox's charts keep totals with three labels, so they can't hold combinations. So each match also leaves **one record of its own** in the
data store `MatchRecords` (a data store is the game's own online storage), written once, when the match ends or the server closes mid-match. Players see nothing.

| In the record | What it answers |
|---|---|
| The match: mode, length, game version, room, why it ended | Before and after a balance change; modes that run long |
| Each pilot, people and bots: level, matches played before, rating, device, how they play (touch, mouse, controller), frame rate, ping, place, points by source, Paper earned (as the report card shows it; from the publish after 2322), seconds flying, at the desk, folded, and with no fight for 15 s, landings, repairs, pickups, braking, when and how they left | What an average match pays, by level (Alan 2026-12-20: "extremely necessary"); whether a way of scoring wins matches; whether phones get too much aim help; waiting, boredom, quitting, controls nobody finds |
| Each plane a pilot flew: every part, all its guns, booster, skin, seconds, shots, hits, damage, folds, deaths | Too strong: a weapon, a part, a pair |
| Each fold: who, both planes, the weapon, each weapon's share of the damage, seconds, distance, the folder's health left, where, and what was in play (boost, eraser lock, stuck spitballs, a falling shot, help); for a crash, what it hit and whether Lift was gone (from the publish after 2414) | Which mechanic decides fights; folded right after taking off |
| Each escape: a plane that was hit, then not again for 15 s, with what it tried (boost, brake, speed pickup, desk, chalk cloud, ducts) | Whether an escape is too good |

- **No names, no account numbers:** a person is a throwaway code for one visit to one server, so there is nothing to find or delete for a player who asks. It also means the same person on two visits counts as two.
- **Reading it:** `python tools/read_matches.py` fetches new records to `match-records/` (never on GitHub) and prints the report; `--since DAY` after a change, `--bots` to count bot fights too. No two-day wait.
- **How it judges:** only fights where one side had the thing and the other didn't, against how often those two ratings should have won (`PilotRating`). "LOOK" needs 100 fights, 10 different people, 5 points off and three
  standard errors (dozens of things are tested at once, so a lower bar would cry wolf). **Its blind spot:** someone who always flies the same strong gun gets a higher rating from it, which hides part of its strength.
- **Size:** about 10 KB for a short match, at most about 100 KB; Roblox gives 500 MB plus 1 MB per player who ever joined ([limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits), read 2026-12-20). Nothing is deleted yet. The server's work: 0.009 ms ten times a second for 12 planes.
- **Live since version 2322 (2026-12-20, 16:22).** Checked 2026-12-20 in four muted Studio Plays: folds, deaths and assists equal the scoreboard for all 12 planes; three planes in one match kept apart; a leaver kept; boost, spitballs, pickups and the chalk cloud seen. **By unit test or not at all yet:** the ducts (unit test),
  the eraser's lock, landings and repairs (no fold or landing with them happened in those Plays), and the live store itself, which Studio never touches: read it back after the publish.
- A match ended by a dev button, the owner's test account and dev test builds are marked and left out of the report.

**Four faults in the older events, fixed with it:** `WeaponSeconds` counted two of the same gun once (doubled guns looked twice as good); `WeaponHits` counted each second a stuck spitball soaks; a player who left early lost all
their weapon numbers; `BuildFlown` sent only the last plane of a match. Numbers from before this publish carry those faults.

### What else would help players' experience (Alan's yes 2026-12-20: "build all seven, including the save stamp"; built the same day)
| Record | What it is | Read it as |
|---|---|---|
| `FirstMatch`, `CameBack` | The save's `firstMatch` stamp (save 26: folds, times folded, device, lessons first or not, the day), sent once when made; `CameBack` on each visit on a later day, value = days since | Unique users with CameBack over unique users with FirstMatch, per label: which first matches bring people back |
| `LessonLeft` | Lesson, step, and how: `menu`, `skipped` or `left game` (the client tells the step, `Tutorial`) | The step people give up on |
| `SettingChanged` | Now with `To - <value>` | What the default should be |
| `DeadTaps` | Three taps within 1.5 s and 60 px on one spot of a menu where nothing takes them, or a page's blocker does (`Report.taps`); not over the game, Hangar, Customize or Range | Screens that confuse people |
| `RoomMove` | `Step - sending / no room / send failed / failed / second try (Why - stuck or refused) / arrived`; arrived: value = seconds the last send took | Lost players between rooms |
| `BreakLaunch` | Seconds from the match's end to a player's Launch in the break (it replaced `ModeVote`; the vote is gone, 2026-12-26) | Whether the break keeps people |
| `FirstPart` | The first part that costs something, bought with Paper or Robux: value = matches played, the part | Whether early prices are too high |
| `PartUpgraded`, `TokenBought`, `Unfolded` | Each upgrade (part, Stronger or Steadier, with Paper, a token or free), each token bought, each Unfold (tokens back; free, Paper or Robux). The match record keeps every plane's conditions (`up`, body nose wings tail) | Whether new players make their first upgrade, and with what; Mint against none in real fights |

**Seen in a Studio Play 2026-12-20:** FirstMatch (and so the stamp in the save), LessonLeft, SettingChanged, ModeVote, DeadTaps. **By unit test only:** CameBack (needs a later day), FirstPart; **not at all:** RoomMove (Studio can't move between rooms). All wait for the live read.
**Fixed on the way:** Roblox drops an event whose label holds a comma or a quote (seen in Studio's Output), so every label is cleaned in `Telemetry.event`; FirstMatch would have been lost.

## Alan's answers
- **2026-12-20: "We need maximum telemetry", for balance:** is a weapon, system, mechanic or combination too strong. Today's records give totals per weapon and per body, wings and tail, not results per build or per pair of weapons. The same day he said yes to the [match record](#the-match-record-2026-12-20) and the four fixes, and asked what else to record for the players' experience.
- 2026-12-05: build it as written; the six per-match numbers go to analytics only, not the save; no report card thumbs.
- Open: **no new key needed** (Roblox's own answer about today's key, FFP, 2026-12-19: it uploads and makes products, but can't read analytics or saved data). He adds [these permissions](BUG-REPORT-PLAN.md#what-the-key-needs) to FFP (analytics read, and data-store read for the bug reports, the purchase
  record and the live load log) for the beta game.

## Cost
Building: one session of mine (Opus), about the size of the missions work; no Codex, no uploads, no money. Reading the
numbers later: almost nothing (a script pulls them; I write a short note).
