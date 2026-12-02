# Playtime rewards plan

**Status:** how it works, the chart's prizes and the treasure chest approved (2026-11-25); building. His words: "lets tackle playtime rewards and we will bundle it
with the treasure chest because at the end of the playtime rewards you could get a treasure chest". The idea and his
first numbers: [ideas](IDEAS.md) (playtime rewards, treasure chest for buyers).

**Alan's changes to the first draft (2026-11-25):** the chest comes much later, "probably like 4-5 hours of total
playtime for the day"; "large rewards at every hour mark and then small rewards between", three between every hour mark.
Before the prizes are set: "we really have to consider how much we give away and whats worth the player retention vs
what we give away because we also want people to pay with robux, but also we need to look at how much player retention
is worth and what it pays us in the long game. after that we can consider whats in the chest." (The first draft had five
boxes from 5 minutes to a chest at 2 hours.)

**Settled (Alan 2026-11-25):** "chest at 4 hours", then the same day "4 hours is a bit excessive ... we drop it down to 2. We just fit everything back into 2 hours": the same 16 boxes, one every 7½ minutes ([decision](../decisions/2026-11-25-playtime-chart-two-hours.md)); prices shown are always real ([decision](../decisions/2026-11-25-real-prices-only.md)). The look: he likes the treasure map idea (concept pictures in progress).

**Changed (Alan 2026-12-01, [decision](../decisions/2026-12-01-aim-for-the-charts-loop.md)):** a 1-hour map that starts
over, smaller prizes, wheel odds Golden Star 1 in 200 and Blue Ribbon 2 in 100. The numbers below wait on his OK; the
sections after them describe the 2-hour map built in Studio, which they replace once he OKs.

## The 1-hour map (proposed 2026-12-01, waiting on Alan)
**Rules**
- **One hour, then it starts over:** play 3 hours, fill it 3 times. The same map and prizes every hour (my lean: one
  map players learn; the open question from the handoff).
- **Starts over each join, with a 15-minute grace:** leave and come back within 15 minutes and it carries on (a dropped
  connection costs nothing); away longer and it starts at Start. The same 15 minutes as the [tally marks](TALLY-MARKS-PLAN.md).
- **What counts stays:** all time in the game; 2 minutes without a press, move or tap stops the clock.
- **An earned prize is never lost** (replaces "lost at the day's end"; the map no longer cares about the day): small
  prizes not taken when the map starts over are added for you; the treasure waits on its X. The next map starts when
  the treasure is opened, and the time played meanwhile still counts toward it (up to one more hour).
- **Even times (Alan, 2026-12-01: 3¾ and 11¼ minutes "I don't like those numbers"; a rebuild is fine if it makes more
  sense).** My lean: **12 stops, one every 5 minutes**, a landmark (★) at 15, 30 and 45 minutes, the treasure at the
  hour. The map's stops are placed again along the same path with the same pictures (a picture for Alan's OK first;
  about half a session). Without a rebuild: the drawn 16 stops every 4 minutes puts the treasure at 64 minutes, so a
  1-hour player misses it. The stops' times are written live. The wheel's face is redrawn by `wheel_face.py` (slice
  sizes follow the odds): one upload, preview first, Alan's go.

**The stops** (Paper a match: about 550 with the jar, about 4,000 an hour; [pacing](../systems/economy-and-shop.md))

| Quarter hour | 5 min | 10 min | ★ 15 min |
|---|---|---|---|
| 0-15 | 50 Paper | 5 min 2x XP | **100 Paper** |
| 15-30 | 50 Paper | 5 min 2x XP | **5 min 2x Paper** |
| 30-45 | 75 Paper | 5 min 2x XP | **150 Paper** |
| 45-60 | 75 Paper | 5 min 2x XP | **Treasure** |

An hour's stops: 500 Paper, 20 minutes 2x XP, 5 minutes 2x Paper (about 330 Paper if played).

**The treasure** (same opening and "Pick one!"): `[ 2,000 Paper ]  [ Spin! ]  [ 30 min 2x Paper + 30 min 2x XP ]`
(Alan: 15 minutes was "a stark drop-off" from today's hour; 30 minutes, and the Paper side to match. Was 3,000 Paper
and 1 hour + 1 hour.) With both passes the boost side pays 2,000 Paper.

| Wheel prize | Was | Now | A player opening one treasure a day gets it about |
|---|---|---|---|
| 2,000 Paper (was 3,000) | 30% | 45% | 1 day in 2 |
| 30 min 2x Paper + 30 min 2x XP (was 1 h + 1 h) | 27% | 35% | 1 day in 3 |
| 4,000 Paper (was 5,000) | 10% | 10% | once in 10 days |
| Sticker chest | 25% | 7.5% | once in 13 days |
| Blue Ribbon chest | 6% | **2% (Alan)** | once in 50 days |
| Golden Star chest | 2% | **0.5%, 1 in 200 (Alan)** | once in 200 days |

A spin averages about 2,400 Paper (was 3,900), a little above the sure prizes, so most players spin. Per 1,000
treasures opened: 5 Golden Star, 20 Blue Ribbon and 75 Sticker chests.

**What a player gets, old map and new** (Paper and what the boosts and chests are worth in Paper)

| Plays in a day | Today's 2-hour map | The 1-hour map |
|---|---|---|
| 17 minutes (the median player) | 100 Paper, 5 min 2x XP | 150 Paper, 5 min 2x XP (reaches the first ★) |
| 1 hour | about 1,900 | about 3,200 (the treasure now comes at the hour) |
| 2 hours | about 6,700 | about 6,400 |
| 3 hours | about 6,700 (done at 2 hours) | about 9,600 |

About the same per hour as today's map (+80% on top of the matches), but every hour, as long as they play (Alan: reward
long play generously, it's what holds us on the charts). Wings Fight adds about 1% and a jet. If it's too much, the
levers are the 2,000 slice's odds and the stops' Paper. Owning every part (167,400 Paper) takes about 20 hours with the
map every hour, about 36 without it.

**Why it should work**
- *The moment:* between matches, deciding whether to play one more. *The feeling:* "the next thing is close".
- An end always near (P10, medium: people speed up near a goal): a ★ every 15 minutes, a treasure every hour. The
  median player's day now reaches a ★.
- The wheel (P1, medium): opening is exciting; that it brings players back is unproven. The player chooses (Take or
  Spin), which P1 says matters.
- Roblox counts playtime for Home only to 60 minutes a day; past that only the players-online count (Top Playing Now
  and our tile's number) moves, which is what a map that starts over is for
  ([discovery research](../research/ROBLOX-DISCOVERY-2026-12-01.md)).

**How we'll know:** session length (Roblox's dashboard, once public); the share of sessions past 1 and 2 hours and
treasures opened per player (not counted today: the build's first step); Paper pack buys. Rethink if sessions don't
lengthen or pack buys drop.

**Building it (after Alan's OK):** `config/economy.json` (stops, treasure, wheel); the server's start-over, grace and
never-lost rules, each a tested function; the 12 stops placed again (picture first); the wheel face redrawn and
uploaded (his go). About one and a half sessions; one upload.

## What the player sees
A **sticker chart** for today, like the ones on a classroom wall: a row of boxes for each hour, each box with its time
and its prize. Playing fills the chart; when a box's time is reached it gets a gold star sticker and a "!" shows on its
menu strip. Tap the box to take the prize. The hour boxes are bigger, with bigger prizes; the last one is a **treasure
chest**. When the chart is full: "Come back tomorrow for a new chart."

- On the main menu: a **Playtime** strip with the others (Shop, Missions, Emotes) shows the next box and how long to go.
- In a match: a small paper note when a sticker is earned ("Sticker earned! Take it from the menu."). The prize is taken
  from the menu, also the in-match menu.

## The look (Alan 2026-11-25; concept pictures in `.planning/playtime/`)
- **A treasure map** in place of the sticker chart ("I kind of like the idea of the treasure map"): a path from Start to an
  X with the chest, 16 stops, the three half-hour stops drawn as landmarks, a paper plane where you are. On **light blue
  craft paper** with cut-paper pieces (his pick of three papers: "it should be on the blue craft paper"), with the
  notebook-hole edge and tape of the Missions sheet.
- **Built to look exactly like the concept pictures** (Alan 2026-11-25, on a first assembly made from the game's
  loaded art with the path turned round, mint circles, time flags, "Open!" bursts and greyed stops: "that looks a lot
  different from the concept images so no to that, make it look exactly like the concept image or dont do it at all").
  The way to do it ([decision](../decisions/2026-11-25-concept-to-screen.md)): break `map-c.png` and `chest-open.png`
  into 2D pieces; use art the game already has only where nobody would notice the difference; make every other piece
  from the concept as drawn; put them together in Studio at the concept's positions and compare with the concept.
  **How the pieces are made (Alan 2026-11-28):** Codex draws the same items again, each alone and whole on a see-through
  cut-out sheet (`assets/ui/playtime/sheets/`); cutting the concept itself by script left ragged edges and smudges
  ("poorly cropped assets"). The concept gives every place and size; the blue sheet keeps the concept's own paper and
  dashes; the teal ribbon is the concept's own crayon ribbon laid along the trail (`.planning/playtime/cut_map.py`,
  `path_map.py`, `pack_map.py`; check picture `.planning/playtime/treasure-map-concept-vs-rebuilt.jpg`: "it actually looks
  pretty good"). Words sit centred inside their labels with room round them (his one fault: the landmarks' two lines
  poked out). One paper-stack circle and one star-clock circle serve all such stops.
  **In Studio (2026-11-28):** the six sheets are uploaded (his go) and the screen runs in Play behind **Dev: treasure
  map** (picture: `.planning/playtime/treasure-map-concept-vs-studio.jpg`). The changing words are Kalam Bold in plain
  dark ink, each as wide as the concept's lettering, without the game's cream edge and shadow (the concept has none).
  **How it moves (Alan 2026-11-28, [decision](../decisions/2026-11-28-treasure-map-moves.md); video
  `.planning/playtime/treasure-map-moving.mp4`):** the stops pop in from Start to the chest once the map's pictures are
  drawn; the ribbon grows with the plane at its tip from where it was last seen (Start, the first time in a visit) to
  where play has got, in 0.5 to 1.8 s, a star landing on each stop it reaches; a stop with a prize waiting hops and
  shakes every 1.7 s; a press squashes it; taking stamps the tick on, jolts the stop, throws six gold bits, plays the
  coin and lifts the prize's words off it; a stop that isn't ready shakes its head; **Collect all** (the Missions'
  green strip, bottom right, only while a prize waits) takes them one after another, never the chest. The plane flies
  behind the stops' pictures (my call). His look in Play: "movement is good". The chest cannot be opened yet.
  **The Rewards strips (built 2026-11-28):** main menu: Shop and Missions left, Emotes and Rewards right, 180 x 46 each,
  two by two under the stats card and centred on it; desk: green, between the switch and Missions, the missions list
  drawn at 82% so all of it still shows. A red "!" hops on a Rewards strip while a prize waits; the map's X goes back
  to where it was opened. Not yet looked at by Alan on a picture of mine (he was in the Play when they went in).
  **The chest's opening and "Pick one!" (built 2026-11-28; `src/client/PickOne.luau`; video
  `.planning/playtime/pick-one-in-studio.mp4`):** his calls that evening ([decision](../decisions/2026-11-28-treasure-map-moves.md)):
  one chest, the map's wooden one; not squished, its bottom quarter off the screen, everything coming out of it; a side
  prize is tapped, then taken with a Take strip. **The wide chest (built that night, his yes to
  [its picture](../../.planning/playtime/pick-one-wide-chest.jpg); [in Studio](../../.planning/playtime/pick-one-wide-chest-in-studio.jpg)):**
  nearly as wide as the screen, lid tipped back, coin mounds at both ends, a dip in the middle; the notes sit on the
  mounds 40 lower than the concept with a baked shadow, and `pack_pick.py` cuts the chest's own whole coins out again
  to draw in front of the notes' feet (never over their words); the open chest is two half pictures. The ready chest hops off its X and drops out of the bottom; the map
  dims; the chest comes up big, rattles and bursts open on piles of coins, coins flying; the notebook paper and the
  light come in and the yellow note (3,000 Paper), the wheel and the cream note (the boost pair) pop out of it, then
  the title, Spin!, the X and a "?" (the exact chances). Spin! drops the notes back in and turns the wheel about 4 s
  onto the slice the server rolled, the pencil ticking; the prize shows alone on a plain yellow sheet with Done (a won
  chest: Open now or Later; the chests' ruled prize paper doubled the notebook's margin line, so it is not used). Closing before choosing puts the chest back on its X. The wheel's face is drawn by
  `.planning/playtime/wheel_face.py` from `config/economy.json`: each slice exactly as wide as its chance, pictures
  from the concept, names written live where the slice has room, the 2% slice's chest on the plate's rim. Pieces:
  Codex sheets in `assets/ui/playtime/sheets/` (the "Pick one!" pieces, the coins, the chest closed and half open,
  the chest open and full of coins, the blank notebook paper), cut and packed by `cut_pick.py` and `pack_pick.py`;
  ten pictures uploaded, six of them again for the wide chest (two sheets, the open chest's halves, closed, half
  open; three Codex drawings, about 111,000 Codex tokens). The in-match "prize ready" note is not to be built (Alan 2026-11-28). Collect all is one server action
  (`takePlaytimeAll`). Phone, tablet and 16:9 sizes checked in Studio's emulator: all fits; the main menu's four strips
  and the "?" are too small to tap on a phone (next: [decision](../decisions/2026-11-28-treasure-map-moves.md)). Not checked: the
  Open now on a won chest, sound (runs were muted). Run in Play: Spin twice (3,000 Paper; a Blue Ribbon chest) and
  Take once (Paper went 3,000 to 6,000). One reviewer pass; fixed from it: the wheel keeps its size in the spin, the
  prize sheet stands alone; left: wheel words small on a small window, "?" sits alone, no chest picture on the prize sheet.
  Codex's cut-outs are in `assets/ui/playtime/concept/` (its two whole-picture layers there are position guides only,
  not screen art); the first set in `assets/ui/playtime/raw/` was a restyle and is not the look. No change to the
  approved look without asking him first.
- **The wheel shows chances by slice size, with no percentages written on it** (Alan: "the spots need to just indicate
  the percentage like all other spin wheels do"): 3,000 Paper 108 degrees, the boost pair 97, Sticker chest 90, 5,000
  Paper 36, Blue Ribbon chest 22, Golden Star chest 7. A small "?" opens the list of exact chances, as our chests' prize
  lists do (Alan: yes).
- **The treasure chest opens with the same animation as every other chest** (Alan: "the treasure chest is an animation
  like all the other chests"; `ChestOpening.luau`: the screen dims, the chest rises, rattles, the lid pops with sparkles).
  Steps from map to prize (Alan: yes, 2026-11-25): tap the bouncing chest on the X; the map dims and the chest
  plays that opening; three things rise out and settle in a row above it (3,000 Paper, the wheel in the middle and
  biggest, the boost pair), each with its button (Take, Spin!, Take); a taken prize shows on the chests' prize note with
  Done; Spin! drops the side prizes back in, the wheel grows, spins about 4 seconds with the pencil ticking and stops,
  then the same prize note (a won chest: "Open now" plays that chest's opening, or "Later"); closing before choosing
  shuts the chest and it waits on the map until the day ends.

## Rules
- **What counts:** all time in the game: matches, the menus, building planes, training (Alan 2026-11-25: "if you are in
  the menu building planes or doing other stuff that play time should count"; first set to match time only). Time away
  from the keyboard does not: a player who has pressed, moved or tapped nothing for 2 minutes stops counting until the
  next touch, so nobody can leave the game running, or rejoin and leave it again, for a chest.
- **Today's chart:** time adds up over the day, so leaving and coming back keeps your stars. A new chart starts the
  first time you join on a new day (UTC, like the daily gift); it never resets while you are playing.
- A boost prize that a "2x forever" pass already covers pays Paper instead: 2,000 Paper for each hour of boost (166 for
  5 minutes, 500 for 15, 1,000 for 30; the chest's boost pair pays 4,000 with both passes;
  [decision](../decisions/2026-11-25-pass-owners-get-paper-for-boost-prizes.md)).
- Each box can be taken once a day; a box not taken by the day's end is lost (the chart page says so).
- The server counts and saves the time; the game on your screen only shows it.

## What keeping players is worth (looked up 2026-11-25)
- **A kid who never pays earns us nothing directly, however long they play.** Since July 2025 Roblox pays creators
  (Creator Rewards) 5 Robux a day for each *Active Spender* (about $10 spent on Roblox in the last 60 days) who plays 10+
  minutes, if ours is one of the first three games they play that day; and 35% of a new or returning player's first $100
  of purchases in 60 days when they came through our link or a search for our name. Roblox changed it because long,
  passive and AFK sessions were taking too big a share. ([Creator Rewards](https://create.roblox.com/docs/en-us/creator-rewards),
  [announcement](https://devforum.roblox.com/t/creator-rewards-is-live/3838257))
- **What keeping players does pay: being shown to more players.** Roblox's recommendations rank first by how often people
  who see the game go on to play it, and track each player's playtime and **days played** over the first day, days 2-7
  and days 8-28 (moved to 28 days in June 2026 to measure long-term retention). Players who come back on more days help
  the game's ranking; nothing official says one very long day helps more than several short ones.
  ([discovery](https://create.roblox.com/docs/en-us/discovery),
  [Roblox, June 2026](https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox))
- **What players usually do:** in big Roblox games the median player plays about 17 minutes a day in 2 sessions; the
  median game keeps about 10% of new players to the next day, 1.6% to a week and 0.5% to a month (the top 1%: 22%, 9%
  and 4.7%). ([GameAnalytics 2025](https://www.gameanalytics.com/cn/reports/2025-roblox-report),
  [summary](https://gamedevreports.substack.com/p/gameanalytics-key-roblox-and-roblox)) So most players will only ever
  see the chart's first box or two; the hour boxes and the chest are for the few who play a lot.
- **Money:** a player pays about 1.25 cents a Robux; we get 0.38 cents through DevEx, about 30 cents of each dollar
  ([DevEx](https://create.roblox.com/docs/en-us/production/monetization/developer-exchange)).
- **No numbers anywhere** on how much timed rewards raise playtime or retention, or how much free currency cuts sales;
  only opinions (daily rewards help retention more than spending; free currency teaches players the shop).
- **Rules:** a chest earned without Robux needs no odds shown (ours shows them anyway); one that can also be bought
  with Robux must show every prize and its exact odds, which our chests already do
  ([paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items)). No Roblox rule found
  on time-played rewards for under-13s.

**What that means for the chart:**
1. Giving away costs us only when it replaces something a player would have bought. Most kids never buy, so for them
   the prizes cost nothing and keep them around, which gets the game shown to more kids.
2. For players who do buy, plain Paper is what a free gift replaces most (Paper packs). **Boost time** is better to give:
   it only pays while you play (so it brings you back), it's a taste of a 10-Robux product, and it adds a lot of Paper
   for little Robux value. The free chest shows off the chest collection the same way.
3. The first box matters most: it's the one most players ever reach (15 minutes is about the median player's whole day).
4. A 4-hour chest gets almost all of a 5-hour one's benefit: very few kids play either, Roblox no longer pays for long
   sittings, and 5 hours is a very long day for a kid. Recommended: **4 hours** (Alan later chose 2).

## What the chart gives away (approved 2026-11-25: "Bigger", the small boxes' Paper doubled)
Sixteen boxes over 2 hours: one every 7½ minutes (about one a match), a big one every half hour (★). The prizes grow through the day.

| Half hour | 7½ min | 15 min | 22½ min | ★ the half hour |
|---|---|---|---|---|
| 0:00-0:30 | 100 Paper | 5 min 2x XP | 100 Paper | **15 min 2x Paper** |
| 0:30-1:00 | 150 Paper | 5 min 2x XP | 150 Paper | **400 Paper** |
| 1:00-1:30 | 200 Paper | 5 min 2x XP | 200 Paper | **30 min 2x XP** |
| 1:30-2:00 | 250 Paper | 5 min 2x XP | 250 Paper | **Treasure chest** (see below) |

How much that is, next to what playing earns (about 550 Paper an 8.5-minute match, **about 4,000 Paper an hour**;
[pacing](../systems/economy-and-shop.md)) and to the shop (Paper packs give 15-20 Paper a Robux; 2x boosts 10 Robux for 15
minutes, 15 for 30; the cheapest chest 45 Robux):

| A player who plays today | Gets from the chart | About | Worth in the shop |
|---|---|---|---|
| 15 minutes (the median player) | 100 Paper, 5 min 2x XP | 10% on top of their Paper | about 9 Robux |
| 1 hour | 900 Paper, 10 min 2x XP, 15 min 2x Paper | 1,900 Paper (+48%) if they keep playing | about 70 Robux |
| 2 hours, the whole chart | 1,800 Paper, 20 min 2x XP, 15 min 2x Paper, 30 min 2x XP, the chest | 2,800 Paper (+35%) plus the chest (about 3,900 more on average: +80% in all) | about 145 Robux plus the chest (about 150), about $3.70 a player pays; about $1.10 to us |

The daily gift (100-300 Paper a day, a chest every 7th day in a row) stays as it is; the two add up. (Proposed first
with half the small boxes' Paper, 1,100 for the day; Alan chose "Bigger".)

**The treasure chest (decided 2026-11-25):** Alan first asked for "a few equal options or a spin wheel roll for good
prizes and a small chance at a Great prize". Two drafts were shown (pick one of three; a wheel with a 2% Legendary
skin); he chose a mix: "it's still a choice", sure prizes on each side and the wheel in the middle, and "let's just
remove the paper chest" from the wheel. [Decision](../decisions/2026-11-25-playtime-chest.md).

The chest opens and three choices rise out, left to right:

`[ 3,000 Paper ]   [ Spin the wheel! ]   [ 1 hour 2x Paper + 1 hour 2x XP ]`

The two sure prizes are equal in Alan's eyes. Spinning gives one of six prizes, odds printed on the wheel. Worth is what
the prize costs in our shop today (dollars at 400 R$ = $4.99):

| Wheel prize | Chance | Spinning every day, about | Paper price | Robux price | Dollars |
|---|---|---|---|---|---|
| 3,000 Paper | 30% | 2 days in 7 | 3,000 | no 3,000 pack; 150-198 in packs | $1.87-2.47 |
| 1 hour 2x Paper + 1 hour 2x XP | 27% | 1 day in 4 | about 4,000 extra over that hour of play | 50 | $0.62 |
| A Sticker chest | 25% | 1 day in 4 | 3,000 | 135 | $1.68 |
| 5,000 Paper | 10% | once in 10 days | 5,000 | 299 (the 5,000 pack) | $3.73 |
| A Blue Ribbon chest | 6% | once in 17 days | 6,500 | 295 | $3.68 |
| **Great:** a Golden Star chest | 2% | once in 7 weeks | 12,000 | 539 | $6.72 |

A spin averages about 3,900 Paper (about 150 R$), a little above the sure prizes. With the Paper chest gone the wheel
never pays less than a sure prize, so most kids will spin; the side cards are for a kid who wants that exact prize.
The 2% for the great prize is higher than the 0.1% other wheels use because ours turns once a day at most, not every
20 minutes. Boosts stay at 1 hour: 3 hours of 2x Paper a day would be a near-free copy of the 999 R$ "2x Paper forever"
pass for the players most likely to buy it.

*What other games do* (fan wikis and guides, unofficial): Bubble Gum Simulator Infinity's wheel gives a free spin every
20 minutes and sells more (19 R$ a spin): coins 45%, more coins 20%, potions and keys 14% and 10%, a mystery box 3%,
5 spins 2.9%, a rare pet 0.1% ([Roonby](https://roonby.com/2025/04/15/wheel-spin-guide-bubble-gum-simulator-infinite-rewards-location-and-how-it-works/),
[Ginx](https://www.ginx.tv/en/bgsi-wheel-spin-rewards-ticket-price)). Durian Garden: one free spin a day, its most
common prize about 31%, a jackpot 0.1% ([game.guide](https://www.game.guide/durian-garden/rewards)). Tower Defense
Simulator's playtime chests (5 to 120 minutes) hold rare towers at about 1%; Toilet Tower Defense's last crates, after
up to 6 hours, can hold units found nowhere else (links above).

*Rules:* earned without Robux, so Roblox needs no odds shown; ours shows them anyway. The decision promises impatient
players "a chest now instead of at the end of the chart": if that is ever sold, the wheel inside it makes it a paid
random item, so the odds are shown before buying and Roblox's eligibility check runs, as our chests already do.

Other games: Tower Defense Simulator gives playtime rewards at 5, 15, 30, 60, 90 and 120 minutes; Toilet Tower Defense
gives nine crates over up to 6 hours in one sitting ([TDS wiki](https://tds.fandom.com/wiki/Playtime_Rewards),
[Sportskeeda](https://www.sportskeeda.com/roblox-news/toilet-tower-defense-rewards-update-daily-rewards-toilet-man)).

**The treasure chest for buyers** (the idea of a chest earned by buying) becomes the chart's last box, earned by playing.
Nothing in the chart is tied to spending.

## Why not Roblox's own playtime package
Roblox's Engagement Rewards package forgets all progress when a player leaves ("Time tracking starts at 0 for each
session"), brings its own plain screen and does nothing about idle players
([docs](https://create.roblox.com/docs/resources/feature-packages/engagement-rewards)). The daily gift already does
the saving, the UTC day and the chest and boost prizes; the chart uses those.

## Questions for Alan
1. ~~The chest at 4 hours or 5~~: 4 hours, then 2. 2. ~~The prizes~~: bigger (the table above). 3. ~~What counts~~: all time in
the game except time away from the keyboard (all Alan, 2026-11-25).
4. ~~The treasure chest~~: sure prizes either side of a spin wheel (above).

## Build order (after his OK)
1. The rules (which boxes a number of seconds earns, the new day, one take per box) with unit tests: a Codex job (on
   Alan's ChatGPT plan; no other cost).
2. The server: count seconds in the game (pausing for idle players), save with the profile, take a box, give the prize through
   the daily gift's code.
3. The chart's look: two or three options built from our loaded art, put together in the scene, for Alan to pick
   before anything new is uploaded.
4. Check in Play; tests.

Back to [HOME](../HOME.md)
