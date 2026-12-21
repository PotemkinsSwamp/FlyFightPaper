# Wings Fight teardown (2026-11-29)

This page takes apart **Wings Fight [BOSS]**, the Roblox plane game Alan named as our closest rival, using Alan's own screen recording of one visit (6 min 47 s, recorded 29 Nov 2026). The recording was watched one frame a second, with extra frames wherever things moved fast, and its sound was measured. **Limits:** it is one visit by one player (Alan, rank 8 going to rank 9, who already owned the Robux plane Glue), on a PC with a very wide screen (2560 × 1072). We can't see their server or their code, and we only know odds and prices the game showed on screen. Anything marked "probably", "seems", "looks like" or "worked out" was not on screen. It builds on the [release analysis](RELEASE-ANALYSIS-2026-11-29.md), which worked only from their Roblox page.

Back to [HOME](../HOME.md).

**How to read it.** Times in brackets are seconds into the video, e.g. [117 s]. Plain statements were seen or measured. Guesses say so. Real players' usernames are replaced with letters. **Player A**, flying the Robux bee plane SWARM, had the best kill-to-death record (30 kills, 9 deaths at 113 s) and was credited with 4 of Alan's 8 deaths. **Player B** flies the Robux plane BLACK HOLE and had the most kills and points. **Player C** and **Player D** are two other real players, and **Player E** is a real player on the 113 s scoreboard, gone from Roblox's list by 381 s. Names of bots and probable bots (made-up callsigns such as REDKESTREL_2) are kept. Alan's own name in the game is PIBBLER. "R$" means Robux. Times with two decimals were measured on the video itself and are good to about 0.03 s (it runs at about 30 frames a second); whole-second times came from one-a-second pictures and can be up to 1 s early. Measurements Alan can't act on directly (colour codes, letter sizes, contrast, sound pitch and loudness) are in the [appendix](#appendix-measurements) at the end.

**The game itself** (its Roblox page, read 29 Nov): made by the Roblox group Clickingg (153,832 members). Out since 4 Nov 2026. 3,580,926 visits in 25 days, about 5,400 playing at once, 93% thumbs up, 24,340 favourites, 10 players a server, listed as Action > Battlegrounds & Fighting. The page promises "over 30+ unique airplanes", "Buy better airplanes and become strongest fighter!" and "Collect repairs and special abilities mid air!", plus free gifts, camos (plane paint jobs) and crates (random prize boxes). A live Roblox event (28 Nov to 5 Dec) adds a Flying Fortress boss that attacks every 30 minutes, with exclusive rewards for the top 5, plus new skins and a "Most Wanted" bounty. No game passes, no badges.

## The short answer

These are our reading of the evidence. Nobody can prove why a game succeeds from one recording.

- **There is almost no waiting.** You are flying under half a second after pressing TO BATTLE [121.4 → 121.7 s], and flying again 1.7–2.6 s after being shot down. There are no rounds, queues or loading screens, and there is always something to shoot: players, bots, warships, the boss and glowing pickups.
- **Something pays out about every second while you fight.** Damage pays in named steps (HIT, SEVERE DAMAGE, SET AFIRE…), each with +XP and +coins, but repeated hits on one target pay only now and then. Rewards chain into a combo that cashes in with a bonus. Staying alive seems to pay every 30 seconds. The last hit on a ship pays +1,000 coins, and the boss paid Alan (14% of the damage) +1,500 coins plus crates. One endless fight is chopped into many small endings, and each one points at the next goal.
- **There is always a next goal and a reason to come back.** We counted about 30 separate hooks in 7 minutes: ticking timers, nearly-full bars, red badges, a 7-day calendar ending in a plane, play-time gifts ending in a jet, a 100-level Sky Pass, military ranks, kill-count camos and a "next unlock" card.
- **The whole server shares the stories.** The boss has one shared health bar, a live top-5 damage list and crates for anyone who did at least 5% of the damage (a Golden one for the top 3). Bounties are announced to everyone. The kill feed runs even in the menus. Bots keep the sky full.
- **One template, used everywhere.** Every screen is the same dark panel, with one main job per colour and one loud button whose state explains itself. It looks professional enough to trust, and motion makes small rewards feel big.
- **Money feels generous and stays out of the fight.** Almost everything you can buy also comes free, the cheapest buy is 25 R$ (20 for Alan), and selling happens only in the hangar. But they do sell power: a 299 R$ plane matches the Legendary Glue on speed and toughness.
- **Simple art that holds together.** Nearly everything on the planes, crates and ships is simple Roblox blocks with the Studs surface; a few round pieces may be small meshes; the islands are Terrain (Roblox's built-in landscape). With Roblox's free lighting on top, it all looks like one toy set. Each plane says one idea with 2–3 big props. Alan's guesses hold up: basic Roblox parts with Roblox's stud texture, almost certainly assembled in Roblox. The sounds fit "AI-made" but that can't be proven. There is no music.
- **The core fight probably drew the crowd, not the boss.** The release analysis found most of the 3.6 million visits came before the boss went live on 28 Nov.

## How a session goes

**The loop:** hangar (the lobby) → TO BATTLE → flying half a second later inside a protective bubble → first danger 3–6 s later → fight → shot down → a "KILLED BY" card and kill cam, but only if your killer survived → press Space → flying again about 2 s later → … → if you don't press Space, it seems the game takes you to the hangar about 3 s later with **SORTIE RESULTS** → coins fly into your wallet → a promotion screen if you ranked up → TO BATTLE again.

**Alan's visit:**

| Time | What happened |
|---|---|
| 0–121 s | Menus. Daily Rewards was already open (probably shown on joining) and Alan claimed day 1. Then Free Reward, Boosts (opened 3 times), the scoreboard, looking at Swallow, Tesla (opened Roblox's buy box and closed it) and Ninja, the Sky Pass (claimed 6 levels), Free Gifts, Crates, Free Reward again, Daily Rewards again (opened the Skip Day buy box and closed it), the scoreboard, and the Coin Shop |
| 121.7–200.7 s | First flight, 3 lives, including the end of the boss fight |
| 203.8–213.2 s | Results, rank-up to rank 9, PROMOTED! screen |
| 213.2–379.5 s | Second flight, 5 lives |
| 382.7–386 s | Results |
| 386–406 s | Claimed a play-time gift, opened a Golden crate, tried the Free Reward without joining the group, looked at the other crates, claimed 2 Sky Pass levels |

**Alan's 8 lives** (just under 4 minutes in the air: 12 planes and 1 warship shot down, 8 deaths, lives of 6–40 s, about 29 s on average):

| Life | In the air | Length | What happened | How it ended |
|---|---|---|---|---|
| 1 | 121.7–127.9 s | 6 s | Stung, probably by Player A's homing stingers; lost the left wing | Crashed into the sea; the kill went to Player A |
| 2 | 130.3–158.8 s | 28 s | Attacked the boss while it was shielded; dropped 4 sticky bombs on it | Stung again, lost the right wing, crashed into the boss |
| 3 | 161.3–200.7 s | 39 s | 4 kills; the boss died with Alan 3rd on damage | Head-on ram with Player E, both died → results |
| 4 | 213.2–250.5 s | 37 s | An assist, then a kill on Player A | Missile, out of control, into the sea; credited to ALBATROSS (probably a bot) |
| 5 | 253.1–289.9 s | 37 s | Triple Shot pickup; last hit on a cruiser (+1,000 coins); killed Player A again | Missile, then the sea; credited to JETNIK (probably a bot) |
| 6 | 292.3–307.9 s | 16 s | A kill set up in his last life was credited; rammed CONDOR_SR | Flew into Player A's falling wreck; both died |
| 7 | 310.0–350.0 s | 40 s | Kills on CORSAIR_BEN and COMETWOLF, plus an assist | Dived into the sea at about 1,010 km/h; credited to Player A |
| 8 | 351.7–379.5 s | 28 s | Rapid Fire and Double Damage pickups; killed a bot | Collided with Player C's tumbling wreck; both died → results |

Player A was credited with 4 of Alan's 8 deaths, and 6 of the 8 went to real players (Player A four times, Player C, Player E); the other 2 went to pilots who were probably bots (ALBATROSS, JETNIK). Of Alan's 12 kills, 8 were on real players (Player A three times, Player D twice, Player B, Player C, Player E) and 4 on bots or probable bots (REDKESTREL_2 is tagged BOT on the scoreboard; SKYKNIGHT, CORSAIR_BEN and COMETWOLF are probably bots, see below).

**Pacing in numbers:**

| Moment | Time |
|---|---|
| TO BATTLE → flying | 0.35–0.5 s [121.37 → 121.72 s; 212.75 → 213.15 s] |
| Spawn → first danger | 3–6 s [124.6 s; 219.3 s] |
| Reward lines while fighting | about every 0.3–1 s |
| Kills in the server | every few seconds (6 in one 30-s stretch [216–245 s]) |
| One life | 6–40 s, about 29 s on average |
| Crash → flying again | 1.7–2.6 s |
| Results screen → flying again | 9.3 s, promotion included [203.8 → 213.2 s] |
| Survival bonus | about 30 s into each life [191.3, 243.0, 282.5, 340.1 s] |
| Boss | probably every 30 min ("FORTRESS IN 26:30" when it died [196.5 s]) |

## Every screen

### The look

- **A dark, flat, grown-up "military app" look, like War Thunder.** Two phrases come straight from War Thunder: "TO BATTLE!" and "AIR ARCADE" [19 s]. Near-black navy panels, a thin gold line on top, white tall narrow capitals and gold numbers.
- **The menus float over the real battle.** The hangar is a black disc with a glowing cyan ring hanging in the live sky. The boss, enemy planes, explosions and pickup beams pass behind the menus all the time [19–60 s], and the kill feed keeps running.
- **The world is a toy, but the frame is serious.** The world is studded bricks and blocky clouds; the menus look like a war game. Our [design research](DESIGN-RESEARCH-2026-11-12.md) says older kids find plastic-looking primary colours "babyish"; a dark grown-up frame is probably their answer to that. Ours is real paper and crayon.

### One popup template for everything

Daily Rewards, Free Reward, Boosts, Free Gifts, Crates, Coin Shop and Sky Pass all use the same recipe (Sortie Results shares the dark sheet and gold top line, but has no X, no one-line explanation and no footer):

1. A dark navy sheet in the middle, 40–55% of the screen wide, small rounded corners, a 1-pixel lighter border.
2. A thin gold line along the top.
3. A header: gold icon, big white title, one grey sentence saying what it's for ("Log in every day for a reward. Day 7: the PIRATE special aircraft!" [1 s]).
4. A square dark X, always top right.
5. A body: a row of equal cards (7 days, 7 gifts, 7 packs, 4 boosts) or a list with a preview.
6. A bottom row: status on the left (green headline plus grey small print), one big action button on the right.
7. A thin divider and one footer sentence (a rule, a reassurance or a thank-you).
8. The game behind dims to about 65% black.

It is probably one piece of code reused for every screen.

### Colour: one main job per colour

- Each colour has one main job. Near-black navy is the "paper" every panel is made of. Gold marks money, prices, spending and prizes (and also titles, ranks, LEGENDARY and the FREE! label). Green means free, claim, done, ready or owned. Red means the fight and danger. Light blue is XP. Bright cyan is for the big "go / you did it" flight words. Purple, blue and magenta mark Epic, Rare and Admin. Grey with a padlock means locked, and a yellow pill means "do this now". (Colour codes are in the appendix.)
- Panels are calm; strong colour goes on buttons, money and prizes. But in the hangar too many strong things compete at once: the red TO BATTLE!, the blinking FORTRESS banner, the rainbow FREE!, the gold SKY PASS frame, the green "+", 3–5 badges and the glowing ring [19 s, 386 s].
- **Two slips:** the Coin Shop's buy buttons are green [116 s] although buying is gold everywhere else (in Boosts, ACTIVATE is green and BUY is gold [28 s]). And "+100 COINS" shows green after a gift [388 s] but "+150 COINS" gold after the Sky Pass [405 s].

### Lettering

- **Three fonts, probably all Roblox's built-in ones:** a tall narrow bold font in capitals for almost everything (looks like Oswald), a plain font for sentences (looks like Roboto or Builder Sans), and a rounded heavy font only for pickup labels in the sky (looks like Fredoka One).
- Almost everything is in capitals. Words on panels have no outline; words floating over the 3D game get a dark outline. That is exactly our rule 3.6.
- Numbers are big and bold with a space as the thousands separator ("28 170"). Labels are small grey capitals with a thin line running off to the right.
- **Size:** big numbers and headings meet our 18-pixel minimum, but most labels and nearly all the small flight text are well under it.
- **Contrast** (how much the words stand out from what's behind them): the numbers that matter are crisp, but the small grey labels around them are faint, and many fall below our minimum. That works for a practised PC player glancing at numbers, less so for kids and phone players. (Sizes and contrast figures are in the appendix.)

### Buttons: the loudness ladder

| Loudness | Button | Look | Why it wins |
|---|---|---|---|
| 1 | TO BATTLE! | Biggest, the only red one, top centre | Size, a colour nothing else uses, centre spot, a shine every 3.4 s, printed Enter/Space shortcut |
| 2 | Spending: UNLOCK, BUY SPECIAL, SKIP DAY, GET PREMIUM, BUY | Wide gold-orange bar, dark letters, price | Brightest wide shape on its panel; most shine on a timer (the Boosts window's BUY buttons never do) |
| 3 | Claiming: CLAIM, CLAIM ALL, ACTIVATE | Green bar, white letters | Big, always bottom right |
| 4 | Switched off: CLAIMED TODAY, NOTHING TO CLAIM, NO CRATES, NONE LEFT, KEEP PLAYING | Flat dark grey, grey letters | Looks dead on purpose |
| 5 | Side tiles: GIFTS, CRATES, DAILY, SKY PASS | Dark squares, gold pictures | Badges and timers do the shouting |
| 6 | X close | Small dark square | Never moves |

- **Buttons change state instead of vanishing.** On a plane you own, TO BATTLE! is red and the left panel ends in green "IN YOUR HANGAR". On one you don't own, TO BATTLE! turns grey with a one-line reason ("THIS AIRCRAFT IS LOCKED", "SPECIAL AIRCRAFT — UNLOCK WITH ROBUX") and a gold UNLOCK or BUY SPECIAL bar becomes the brightest thing on screen [47 s, 58 s].
- **In Daily Rewards,** before the claim CLAIM is green and SKIP DAY grey. After it, CLAIM greys to "CLAIMED TODAY" and SKIP DAY lights up gold: the only bright button left is the paid one [16.3 s, 102 s].
- **Feel:** hover makes a button grow 3–8% and often lighter; pressing shrinks it 3–7%; the action happens on release. Some buttons grow from a corner instead of their centre (CLAIM grows out of its top-right corner [15.9 s]; the gold buttons only move their right edge) — a small sign of quick building. Hovers are silent; most clicks play one shared sharp click; most X closes are silent.

### Icons, badges and tags

- One flat gold icon set (gift, chest, calendar, ticket with star, lightning, list, crown, trophy, red skull). Three money icons so the currency is never in doubt: a gold coin with wings, a blue hexagon with a white star (XP), and Roblox's own Robux hexagon. Boosts add a white "2×" sticker.
- **Badges:** red circle with a number = "things are waiting" (SKY PASS 6, CRATES 3); green circle = "ready to use" (BOOSTS 3); red "!" = "go here" (FREE!, DAILY before claiming). Green words under tiles: "READY!", "3 TO OPEN", "LEVEL 13". By the end the hangar shows five badges at once [386 s], and Alan spent the last 20 seconds clearing them.
- **Tags:** gold "POPULAR" and "BEST VALUE" tabs stick up from card tops [116 s]; a yellow "READY!" pill; green "DONE"; a yellow "RANK UP!" [207 s]; gold "FREE!" with a dark outline (the only outlined word in the lobby).
- **A double-width "big prize" card ends each reward row,** with a gold border and light rays: the Day 7 Pirate plane [1 s] and the 60-minute Squadron jet [89 s].

### Prices, timers and progress

- **Prices:** a currency icon next to the number on every card or button, usually in gold (the Coin Shop's green buy buttons use a white Robux icon and a white number). A struck-out "was" price appears only inside Roblox's own buy box ("240" with "299" crossed out, "Saving 59 with Plus") [59 s].
- **Timers tick every second, in plain digits next to what they're for:** DAILY "16:44:30" and GIFTS "4:40" under the tiles; "NEXT FORTRESS IN 26:14" under TO BATTLE!; "IN 3:35" on the next gift card; in flight, pills like "RAPID FIRE 9", "STUNG x5 6", "OUT OF CONTROL 2". No clock graphics. Popup timers and tile timers run on separate clocks up to about 0.85 s apart [17.05 s, 88.6 s].
- **Progress:** thin bars always with "x / y" text: XP light blue, stats green, the pass gold. The NEXT UNLOCK card is a checklist: "RANK 2 — DONE", "COINS 2 500 / 2 500" with a full bar, "AFTER SPARROW — DONE" [19 s]. Counts everywhere: "AIRCRAFT 2 / 44", "CLAIMED 0 / 7", "STREAK 1 / 7", "0/25 KILLS TO BRONZE", "CLAIM ALL (6)".
- **Comparing with your plane:** "VS. GLUE (YOURS)" with green "+47" and red "−96"; each bar is stretched by a light-green piece or cut by a red one [47 s, 58 s, 65 s].
- **A flaw:** the XP bar shows progress inside the current rank (about 62% full) but the number beside it is total XP (10 746 / 11 710 = 92%) [19 s]. Bar and number disagree.

### Motion

- **Opening:** popups start at about 94% size, overshoot to about 101% and settle in about a quarter second, while the background dims. Every popup, even Crates with nothing to open, plays the same 2.6-second sparkly chime. **Closing** is instant, with no animation.
- **Attention loops, each on its own timer:** TO BATTLE! shine every 3.4 s; gold buy-bar shine every 2.6 s; coin "+" shine every 4.2 s; GET PREMIUM shine every 3.4 s; FREE!'s rainbow border turns every 3.0 s; a white highlight runs around the SKY PASS border; the FORTRESS banner hard-switches red/white every 0.52 s; the boss's red outline pulses about every 3 s. The rhythms never line up, so something is always moving — and only money, free stuff or the fight ever moves. Buttons you can't use never shine. TO BATTLE! never pulses in size.
- **Reward celebrations** [16–17 s, 387–388 s, 404–405 s]: the card pops and flashes; a green tick overshoots into place with "+500"; about 10 coins burst and fly in arcs to the counter; the counter rolls fast then slow (about 0.85 s); its coin icon bumps; XP stars fly to the XP bar, which slides and sparkles.

### The hangar (lobby)

```
 [name, rank, XP]          [   TO BATTLE!   ]          [BOOSTS 3][TAB][28 170 +]
                           [FORTRESS FIGHT ON]                        [kill feed]
 +--------------+ [GIFTS]                                   [FREE!] +----------+
 | plane info:  | [CRATES]                                          | NEXT     |
 | tag, name,   | [DAILY]        your plane on a black disc         | UNLOCK + |
 | description, | [SKY PASS]     with a glowing cyan ring           | checklist|
 | 4 stat bars, |                                                   +----------+
 | 3 weapons,   |                camo squares                       | HANGAR   |
 | status / BUY |                DRAG TO ROTATE                     | 2 / 44   |
 +--------------+                                                   +----------+
 AIRCRAFT 2/44 · legend                                   ARROW KEYS / ENTER hints
 [card][card][card][card][card][card][card][card][card][card][card][card][card][card]
```

- **Each edge has one job.** Left = this plane. Right = your next goal. Top = who you are, play, money. Bottom = every plane. The centre is the plane, and nothing covers it. More than 20 separate pieces show at once [19 s]. Everything sits about 5% in from the side edges; the top bar runs 8–15% down the screen, the plane strip 79–97%.
- **Built for PC first:** printed hints "ARROW KEYS — SELECT", "ENTER / SPACE — TO BATTLE", "HOLD TAB", "LMB Fire". How it shrinks for phones is unknown.
- Text seen: "FREE-FOR-ALL · AIR ARCADE" under TO BATTLE! (one mode only; every other plane is an enemy; no mode vote, no server choice). While the boss is up, "FORTRESS FIGHT ON — JOIN NOW!" blinks under it [0–121 s]; otherwise "NEXT FORTRESS IN 26:14". Under the plane: "CAMO: DEFAULT · 0/25 KILLS TO BRONZE" with locked bronze, silver and gold swatches.
- **The stage is probably a ViewportFrame** (Roblox's small 3D window inside a menu): it says "LOADING MODEL..." on an empty disc, then disc, ring and plane fade in together (about 0.26 s, growing about 14%) with the island showing through; the plane casts no shadow and the neon ring doesn't glow [64.8–65.7 s]. The plane turns at about 16–21° a second (a full turn every 17–22 s). Selecting a plane makes the stat numbers count to the new values in about 0.4 s while the bars jump at once.
- **Weak spots:** crowded, many tiny grey labels; Roblox's chat lines sit on the name card for almost the whole video; the lobby kill feed (3 rows, newest on top) is drawn *behind* the coin counter, so mostly only the oldest row can be read; the selection notch covers the end of "LEGENDARY" on the Glue card; words cut off with "…" ("RANK 8 · WARRANT…").

**The plane strip** (14 cards visible, each about 6% of the screen wide): a tag top left (grey "LV 22", blue RARE, purple EPIC, gold LEGENDARY, gold SPECIAL or GIFT), a padlock, tick or trophy top right, a 3D picture of the plane, the name, a status line (grey LOCKED, gold Robux price, green OWNED, "DAY 7", "PASS 70", "PREMIUM 80", "GIFT"), and a coloured underline or full frame for Epic and Legendary. The selected card gets a thick gold frame and a gold notch. **The key trick:** locked coin planes are dimmed (still in colour, with a padlock) but paid planes are always full colour with their price showing, so as you scroll every fourth card lights up [50–57 s]. Coin planes seem not to show their coin price until they're next in line (only one example: Swallow). The strip scrolls in mouse-wheel steps of about 0.6 of a card.

### Daily Rewards [0–17.6 s, 100–109 s]

- **Probably opens by itself on joining** (the recording starts 0.02 s before it appears). Title "DAILY REWARDS", subtitle "Log in every day for a reward. Day 7: the PIRATE special aircraft!". Six narrow day cards, then a double-width Day 7 card with the Pirate plane on gold rays ("PIRATE · SPECIAL AIRCRAFT · BIG REWARD"). Each card reads top to bottom: day, picture, amount, status chip.
- Status line: "STREAK 0 / 7" (1 / 7 after the claim), and in red under the happy headline: "You missed a day, so the streak starts again from day 1." Buttons: SKIP DAY (Robux; grey until you claim, then gold) and green CLAIM. After the claim: "NEXT REWARD IN 16:44:30 / Come back tomorrow — or skip the wait with SKIP DAY.", footer "+500 COINS · +250 SKY PASS XP", and "SKIP DAY unlocks the next day's reward right away."
- Before the claim the DAILY tile shows green "READY!" with a red "!"; afterwards a grey countdown.

### Free Reward [19.4–24.3 s, 97.7–99.2 s, 396.5–399.5 s]

- "FREE REWARD · Like the game and join the group to get the SQUADRON camo for free!" A big reward card on the left ("SQUADRON CAMO · CAMO FOR EVERY PLANE · LOOK ONLY"), two numbered steps on the right ("1 LIKE THE GAME · Tap the thumbs up on the game page", "2 JOIN THE GROUP" with an orange JOIN GROUP button), "FREE REWARD READY!" and green CLAIM. Small print: "One reward per player. You keep the camo even if you leave the group." Footer: "Liking helps the game grow — thank you!"
- **Weak:** it says "FREE REWARD READY!" before you've done anything; the card shows a whole jet for what is only a paint job; a failed claim only shows a small red "Join the group first!" [398.1 s], with no sound or shake. Only the group join is checked; the game can't check a like.

### Boosts [26.4–37.6 s]

- "ACTIVE NOW: 2× XP NOT ACTIVE, 2× COINS NOT ACTIVE". Four cards, each with an owned count, a green ACTIVATE and a gold BUY; an empty one shows grey "NONE LEFT" so only its BUY is lit. Rules: "Earned every 5 ranks or bought below. An active boost doubles every reward from battle." "Boost time only counts down while you are in the game. Activating another one adds time (up to 3 hours)." Footer: "NEXT BOOSTS — RANK 10: 2× XP 30 MIN · 2× COINS 30 MIN". The lobby tile reads "BOOSTS 3 READY TO USE". Alan activated nothing.

### Scoreboard [38.3–43.7 s, 112.5–113.5 s]

- "SCOREBOARD · 8 PILOTS · 5 PLAYERS" [39 s], later "9 PILOTS · 7 PLAYERS" [113 s]. Gold, silver and bronze squares for places 1–3, military rank badges, a picture of each pilot's plane, grey "BOT" tags, your own row in gold. Alan's row read "IN HANGAR", all zeros. The top row (Player B) read 158 kills, 89 assists, 170 deaths, 80,020 points.
- **SCORE grows with damage, not just kills:** it ticks up between kills, and works out at about 450–500 points per kill for the two top players [39 s, 113 s].
- It refreshes about every 0.5 s and re-sorts with a one-frame jump. Rows slide in one after another when it opens (about 0.33 s). The top-bar TAB button opens and closes it; the board's header says HOLD TAB (the keyboard way). It covers the side tiles and the FORTRESS banner.

### A plane you don't own [46.9–58.7 s, 64.8–69.4 s] and Roblox's buy box

- Try before you buy: the plane spins on the stage, "PERFORMANCE VS. GLUE (YOURS)" compares stats in green and red, the weapons are listed, and the left panel ends in a gold UNLOCK (coins), a gold BUY SPECIAL (Robux) or a padlocked box ("SKY PASS · LEVEL 70 / Reach level 70 on the Sky Pass (free tier)"). The tag changes too ("RARE AIRCRAFT · ROBUX", "SPECIAL AIRCRAFT · REWARD").
- One click on BUY SPECIAL goes straight to Roblox's own buy box, with no "are you sure?" [58.5 s]: "Tesla (Special Aircraft)", 240 with 299 crossed out, "Saving 59 with Plus", balance 4,360. Its Buy button fills slowly from the left before it can be pressed (Roblox's purchase delay). The product picture is Roblox's plain grey cube, so the developer never gave the products an image: the moment you pay looks less finished than the rest of the game. Alan closed it both times [60.3 s, 108.7 s].

### Sky Pass [69.4–86.3 s, 403.6–405.2 s]

- "SKY PASS · SEASON 1 · 100 levels of rewards!" A gold level circle and bar ("LEVEL 11 · 296 / 1 260 XP"), a wide gold banner "GET PREMIUM 320 — Unlocks the premium row on every level — UFO at level 80!", a two-row track that scrolls sideways (FREE "FOR EVERYONE" on top, padlocked gold PREMIUM below), and green CLAIM ALL. Signpost: "NEXT LEVEL 12: 70 COINS · BIG REWARD AT LEVEL 50: 1 000 COINS". Rules: "Every battle gives pass XP (same as rank XP), and each daily reward adds +250." "Premium rewards unlock for every level you have reached — even ones you passed before buying."
- Claimable cards glow with a yellow CLAIM tag. Milestones (starred gold cards): up to level 40, only the premium card at levels ending in 0 is starred; from level 50, both are. Premium chests at levels ending in 5 are starred from level 35.
- **Weak:** the level-2 cards are cut in half at the left edge of the track and level 1 never appears; locked premium cards and claimable free cards are both gold, so they look alike at a glance.

### Free Gifts [88.6–89.9 s, 386.6–388.1 s]

- "FREE GIFTS · Play to unlock free gifts — 7 new gifts every time you join!" Six small cards and a double-width "BIG GIFT" jet. "CLAIMED 0 / 7", the next card shows "IN 3:29" and the bottom line "NEXT GIFT IN 3:29". Small print: "The gift timer only runs while you play." "Gifts reset every time you join — the timer starts from 0."
- **Weak:** after a claim, CLAIM turns into grey "KEEP PLAYING" in exactly the same spot; the claimed card keeps its "READY!" pill [387.6 s].

### Crates [90.9–97.7 s, 388.8–396.4 s, 400.5–401.8 s]

- Pick a crate on the left ("YOU HAVE 1", or "NONE"), watch it turn in 3D in the middle in front of coloured rays, read the odds on the right (each outcome in its rarity colour, plus a line about duplicates), OPEN bottom right (grey "NO CRATES" when you have none). No crate can be bought.
- **The opening, about 6 s** [389.7–395.4 s]: the info disappears and the stage widens; the crate drops in and lands with a thud and 7 golden glow puffs [390.4 s]; its glowing core runs a fixed loop through the tiers (grey → blue → purple → gold, about 0.1 s each), then slows down like a slot machine while the colours brighten, with a tick per step and a rising rumble; it settles on cyan (the Rare tier) for 0.53 s, then bursts with a white flash into its separate studded beams and gold corners, with confetti; a gold winged coin appears with "RARE", blue rays turn, and "+0 COINS" counts up to "+2 040" [395.43 s]; only then "CLICK TO CONTINUE".
- **Weak:** the dimmed coin counter jumped to the prize at 390.75–391.63 s, 3 seconds before the burst, which spoils the reveal. The flying pieces are cut off by an invisible square (the edge of the 3D window) [393.95 s]. The popup's X sits right on top of the FREE! button underneath: twice, closing Crates was followed within a tenth of a second by the Free Reward popup [97.7 s, 396.5 s], and a third close opened nothing [401.8 s]. The 97.7 s case followed no reward at all (Alan had no crate to open then), so the likeliest cause is the click falling through to the FREE! button under the X. Not proven, but the timing is far too fast for a second human click.

### Coin Shop [114.3–118.2 s]

- "COIN SHOP · Coins unlock new aircraft faster. Bigger packs come with a bonus." Seven packs, HANDFUL to TREASURY, with a coin pile that grows card by card, green bonus pills climbing from +15% to +70%, the price on the button, "POPULAR" on the middle pack and "BEST VALUE" on the biggest, "YOU HAVE 29 100" by the X, and "Purchases are handled by Roblox. Coins are added to your account right away." It opens from the green "+" by the coin counter.
- **Weak:** all seven cards are the same size, so nothing is clearly "the pick"; the buy buttons are green although buying is gold everywhere else.

### Sortie Results [203.8–209.2 s, 382.7–384.2 s]

- The view cross-fades to the hangar and the panel slides up. Left: the plane picture and stat tiles (FLIGHT TIME, KILLS, ASSISTS, DAMAGE DEALT, BEST COMBO). Right: a table of where the reward came from (count, XP, coins), then TOTAL, then a rank strip and a red CONTINUE.
- Stats count up; rows appear one at a time about every 0.15 s, each with a tick; the total counts; the XP bar fills and flashes gold for "RANK UP!". Clicking CONTINUE early jumps to the final totals instead of hiding them [384.15 s].
- **Weak:** a leftover flight line ("SKY PASS LEVEL 12 new reward in the hangar") is drawn over the table for a moment [203.8 s]; Roblox's "Join Event" box popped up over the table at the best moment [205.0 s].

### PROMOTED! [210.2–212.1 s]

- The screen dims; a large blue hexagon rank badge pops in with a gold ring and rotating gold rays; then "PROMOTED!" in gold, "RANK 9 · SECOND LIEUTENANT", a "+900 COINS" chip, "NOW AVAILABLE TO UNLOCK" with a card of the next plane (EAGLE), and a gold CONTINUE last. A fanfare plays. The reward and the next goal arrive together.

### The flying screen (HUD)

```
 [GLUE  SPECIAL]            [FLYING FORTRESS  ENGINES 4/4 · GUNS 6/6  50%]   [kill feed]
 [rank · coins · XP]        [PULL UP! / MISSILE! 466 m] [TOP DAMAGE 1-5]    [boss timer]
 [combo  +34 +81  x5]
 [KILL — NAME +43 +106]
                                      ENEMY DOWN
                  white crosshair = your mouse, always at the centre
                  gold ring = where the nose and guns really point
                              SEVERE DAMAGE NAME +5 +11
                                     your plane
 [SPEED | ALTITUDE]                [STUNG x5 6]                       [DAMAGE outline]
                                                                     [weapons + heat]
```

- **Corners** (small, slightly see-through dark boxes in the lobby style): top left the plane name with a mint-green class tag, then your rank, coins and XP; bottom left speed and altitude; bottom right a top-down damage outline (a generic jet, not your plane) with "INTEGRITY %"; under it the weapons with a heat bar, bomb pips and key hints ("LMB Fire", "F").
- **Top centre:** the boss bar (red-outlined box, 10 segments, big red %), with a "TOP DAMAGE" top-5 list under it, your own row "YOU" in yellow; when no boss is up, a small "FORTRESS IN 26:30" chip.
- **Top right:** the kill feed with real pictures of both planes. Your kills get a gold edge and gold name, your deaths a red edge, your assists a blue edge; assisters are listed after a "+" in light blue. Rows fade in at the top, push older rows down, and last about 7.2 s. Up to at least 5 rows.
- **Centre:** a white crosshair fixed at the screen centre (where you point the mouse), a gold ring with "+" (where the plane's nose and guns really point; it lags in turns and catches up), and a red lead ring (the spot to aim at so your shot meets a moving plane) that turns green when the gold gun ring covers it; plus a red box on your target. Hit marks around the crosshair: white X for a hit, orange-gold X for a critical hit, blue X for an assist, red X in a red ring for a kill.
- **By your plane:** a stack of up to 4 reward lines ("SEVERE DAMAGE NAME +16 +40"), newest on top, each lasting about 2.5 s, in pale gold, red for critical hits, orange for SET AFIRE. Repeats update the newest line in place.
- **Big banners:** ENEMY DOWN and TO BATTLE! in cyan; DOWNED and YOU WERE SHOT DOWN in red; MOST WANTED in red and white; BOUNTY CLAIMED in gold and white; boss and power-up lines in their own colours.
- **Warnings** under the boss bar: PULL UP!, "MISSILE! 466 m" (a live distance with an alarm), STALL!, "LOST: LEFT WING", LOSING CONTROL!, MID-AIR COLLISION!. **Bottom centre:** status pills with countdowns (STUNG, RAPID FIRE, DOUBLE DAMAGE, TRIPLE SHOT, OUT OF CONTROL).
- **In the world:** red name, health bar and distance over each enemy plane within about 600 m (only a small red box farther out); gold or orange names over ships; a red skull over the boss and a skull with a distance in km pinned to the screen edge when it's off-screen; pickup words on tall light beams.
- **Weak:** reward text lands on top of your own plane — red "CRITICAL HIT" on an orange wing barely stands out, kept readable only by its outline [165 s, 288 s, 348 s]. Pieces cover each other: TOP DAMAGE hides the warnings and the spawn-shield line, the FORTRESS SHIELD timer covers the top kill-feed row [122–151 s], the "F" key box hides the first digit of the bomb timer, the boss skull marker overlaps the boss bar, and one reward row is too long and cuts off its coin number ("SHIP ASSIST — FLYING FORTRESS BEHEMOTH +240 +") [196.5 s]. Corner labels are tiny and faint. The plane's rarity (LEGENDARY) and its slot type (SPECIAL; every 4th slot is a special) are two different labels: the hangar shows both, flight and results only SPECIAL, so a player could easily mix them up.

### Roblox's own screens seen

- Roblox's Esc menu (People, Settings, Gallery, Report, Help; "In this server" with avatar cards; Leave / Respawn / Resume) [3.9–14.6 s, 381.2–381.9 s, 406 s]. The Gallery tab shows Roblox's built-in recorder made this video. Alan's Roblox volume was at 1 of 10. Its Settings also showed Shift Lock "Set by Developer" (the game controls it) and voice chat connected, so voice chat is on in this game [6–10 s].
- Roblox's "Join Event" box: "Sat, Dec 05 at 11:00 AM · Next Update! · Notify Me" over the results [205.0–206.8 s].

### Rough edges, and our grey and squint tests

- **Facts:** chat over the name card [0–406 s]; lobby kill feed under the coin counter; the MOST WANTED notice drawn over the Daily Rewards popup [0–2 s]; cut-off words ("GLUE BLOBS ×2 STICKY GRENADE ×1 GLUE…", "TESLA…") [19 s, 56 s]; two easily confused labels, LEGENDARY (rarity) and SPECIAL (slot type); the claimed gift still saying READY!; bar vs number on XP; the crate pieces clipped; on Alan's first spawn the boss bar appeared full and drained to its real 50% over about 3 s, so it looked like the boss losing half its health [121.7–125 s] (later respawns showed the real value at once); the GLUE card said "12/25 KILLS" while the camo line said "0/25" [384 s].
- **Our reading:** one strong system, finished in a hurry. The big structure is very consistent; the small slips look like nobody went back to check each screen. That fits AI-assisted building.
- **Grey test** (colour removed) **and squint test** (blurred): in the hangar the eye hits the white plane and bright ring first; TO BATTLE! wins on red, size and place, not brightness (about 1 boy in 12 is red-green colour-blind; size, place and white letters still carry it). On a plane you don't own, the gold BUY SPECIAL bar is the brightest wide shape. In the Coin Shop, seven equal columns with equally loud buttons; POPULAR and BEST VALUE barely stand out. In flight, the dark corner boxes and boss bar stand out and the centre words almost vanish. Rarities lose colour but keep their words; locked planes nearly vanish, on purpose. Overall: fast for a PC player who has learned it; a lot for a new or young player.

### Judged against our design rules

| Our rule | Verdict | What we saw |
|---|---|---|
| 1.1 Light and dark first | Partly | Menus hold up in grey; TO BATTLE! relies on red; flight centre words fade |
| 1.2 Pictures 3:1 on their backing | Mostly yes | Bright planes on dark cards; locked ones dim on purpose |
| 1.3 Muted ground, one saturated focus | Half | Muted ground, but 6–8 bright moving things compete |
| 1.4 Panels in one colour family | Yes | All navy, lighter cards on darker sheets |
| 1.5 Calm screens light, big moments saturated | Half | Every menu dark; crate and promotion saturated |
| 1.6 No muddy browns; no big dark panels for good news | Breaks | Good news on dark sheets; olive-khaki behind the Free Reward prize; dark gold-brown premium cards |
| 1.7 Crayon-bright, not neon | Mixed | Moderate menus; neon ring and premium planes |
| 1.8 Objects keep real colours | Yes | Gold coins; Glue white and orange like a glue bottle |
| 1.9 Never colour alone | Yes | Rarity words, padlocks, ticks, +/− (only the lead ring is colour-only) |
| 2.1 Grouping | Yes | Bigger gaps between cards than inside them |
| 2.2 Read order ends on the button | Yes | Popups end bottom right on the button |
| 2.3 Keep places fixed | Strong yes | X always top right, main button bottom right |
| 2.4 Main action big and close | Yes | Side tiles and camo squares small |
| 2.5 Edge buttons touch the edge | Breaks | Everything floats 5% in |
| 2.6 No new button where the last tap was | Breaks | CLAIM → KEEP PLAYING in place; Crates X over FREE! |
| 2.7 Buttons look like buttons | Yes | Filled bars with verbs; dead buttons flat grey |
| 2.8 One recommended pick, clear "no thanks", purchases labelled | Mixed | Tags but no bigger card; only an X; Robux icon on every buy |
| 2.9 HUD alerts near the aim point | Mostly | Some covered, some on your own plane |
| 3.1 Contrast | Mixed | Key numbers crisp; many labels too faint |
| 3.2 Calm patch under words | Menus yes, flight no | Flight words cross wings, land and clouds |
| 3.3 Letters at least 18 px | Breaks widely | Most labels and the flight text well under 18 px |
| 3.4 Short common words | Yes | Except long rules-text plane descriptions |
| 3.5 Don't cram letters | Breaks | Narrow squeezed capitals everywhere |
| 3.6 Outlines only over the moving game | Yes | Exactly our rule |
| House: words inside their paper | Breaks in places | "…" cuts, an overflowing row, a hidden digit |
| House: familiar layout | Yes | Familiar Roblox / War Thunder layout |
| House: in-game menus match the main menu | Yes | HUD and results reuse the lobby panels |
| House: still hand-made | No | The generic polished look Alan turned down on 2026-11-08 |

## Flying and fighting

### Spawning and controls

- Press TO BATTLE (or Enter or Space): the button squeezes and greys with "PREPARING FOR TAKEOFF..." and you're in the air under half a second later. No runway, loading or countdown. You appear already flying, about 470–590 m up at about 760–800 km/h, near islands and other planes, with "TO BATTLE!" and your plane's name flashing at the centre (about 1.8 s).
- **Spawn shield** (a see-through bubble that protects you for a moment): "SPAWN SHIELD — FIRING REMOVES IT". It pops the moment you fire [125.4 s] or by itself after about 3.9 s [253.0 → 256.9 s; 351.65 → 355.55 s].
- Danger comes fast: first missile warning 3 s after spawning [124.6 s], first hit at 4 s, dead at 6 s [127.9 s].

| Key | Hangar | In the air |
|---|---|---|
| Mouse | Drag to turn the plane | Steer: point, and the plane turns to follow |
| Left mouse | Click buttons | Main gun ("LMB Fire") |
| Right mouse | — | Second weapon, if the plane has one |
| F | — | Special weapon (Glue's sticky bombs) |
| Space / Enter | TO BATTLE | "PRESS SPACE TO FLY AGAIN" after a death |
| Arrow keys | Pick a plane | — |
| TAB (hold) | Scoreboard | — |

- **Its mouse hold slips as ours does** (measured 2026-12-21, [the comparison](../playtests/2026-12-21-the-mouse-leaves-the-game.md)); the hand moves so little that nobody notices.
- Steering is War Thunder's "mouse aim": the camera looks where you point, the plane turns to catch up, and the camera stays level with the horizon while the plane rolls. No throttle is shown; speed comes from diving and climbing (1,044 km/h in a dive [297.7 s], about 457 km/h in a long climb [245.5 s]; Glue's listed top speed is 943 km/h).
- **"PULL UP!"** warns about 2.5 s before you'd hit the sea at your current sink rate, not at a set height: it showed at 420 m in a steep dive [248.4 s], at 123 m in a gentle one [287.2 s], and not at all in level flight at 60 m [232 s].

### Weapons and plane stats

| Plane | How you get it | Left mouse | Right mouse | F | Its card says |
|---|---|---|---|---|---|
| GLUE (Alan's) | Robux, Legendary | Glue blobs ×2, sticky grenade ×1, "GLUE…" (cut off) | — | Sticky bombs ×4 | "Glue makes flying harder and at 5 layers jams the controls; the sticky bomb clings to the target and explodes." |
| SWALLOW | 2,500 coins, rank 2 | Machine guns ×4 | Rockets ×6 | — | "Propeller fighter — agile and easy to fly." |
| TESLA | Robux, Rare | Tesla coils ×2, arc lances ×2, "TESLA…" | — | EMP bomb ×1 | Lightning jumps to nearby planes and "shuts down their systems (EMP)" |
| NINJA | Sky Pass level 70 | Shurikens ×2 | Kunai missiles ×4 | Smoke bomb ×1 | Targets "keep losing integrity"; the smoke bomb "blinds foes while you vanish" |

| Plane | Speed | Agility (turn) | Durability | Firepower |
|---|---|---|---|---|
| Swallow (coin plane) | 558 km/h | 207°/s | 916 | 211 |
| Tesla (299 R$) | 943 | 234 | 2,234 | 496 |
| Glue (Robux) | 943 | 260 | 2,234 | 495 |
| Ninja (free pass level 70) | 990 | 336 | 2,234 | 399 |

Paid and reward planes share about the same top numbers; the gimmick weapon sets them apart. The early coin planes are far weaker [47 s, 56 s, 18 s, 65 s].

- **Glue's gun** has no ammo, only heat: the bar goes white, orange from about two-thirds, then red "OVERHEATED" after 3–4 s of steady fire. The gun then locks for about 2.1–2.2 s and unlocks when the red bar has drained to about a third [268.0 → 270.1 s]. Alan overheated four times in 30 s [275.75, 287.85, 298.85, 304.4 s].
- **Long reach:** hits count from far away: on a warship from over 1.1 km [265.4 s], on planes from about 600 m [371.1 s].
- **Sticky bombs** hang visibly under the wings. All 4 drop within about 0.5 s; each comes back exactly 12 s after its own drop [262.22 → 274.22 s]. Losing a wing loses its bombs: 4/4 became 2/2 [126.0 s].
- **Seen from others:** SWARM (Player A's bee) seems to fire homing stingers (worked out from the STUNG pill and the kill credit; a SWARM pickup also exists). Whatever fires them, they set off the missile warning and stack "STUNG x1…x5" with a 6-second timer that restarts on each sting; four stings took Alan from 98% to 57% and tore off a wing [158.2–158.43 s]. BLACK HOLE (Player B's) made a huge pink black-hole swirl near the boss [46.2–47.9 s, 187.7–189.7 s], probably its special.

### Hits, kills and combos

- **Damage pays in named steps** (HIT, SEVERE DAMAGE, SET AFIRE…), each with +XP and +coins, but repeated hits on one target pay only now and then. All the steps seen: HIT, DAMAGE, SEVERE DAMAGE, SET AFIRE, BURNING, CRITICAL HIT — ENGINE HIT / PILOT WOUNDED / OUT OF CONTROL, TAIL SHOT OFF, ENGINE DESTROYED, WINGTIP SHOT OFF, TURRET DESTROYED, AA GUN DESTROYED, RAM DAMAGE [164–165 s]. Planes really come apart: tails and wings break off as separate pieces [276.3 s, 277.2–277.7 s].
- **How rarely repeated hits pay:** Alan hit the boss non-stop for 2.4 s and only one HIT paid [191.6–194.0 s]; a whole 39-s life counted only 8 "Hits & damage" rewards.
- **A kill:** big cyan "ENEMY DOWN" with the victim's name, a fireball, a gold kill-feed row, a "KILL — NAME" line [164.8 s] and one clean, very high "ding". The ding rose one piano key on the third kill of a life (seen once [196.6 s]); the first two kills sounded the same. Kill credit is generous: the last damager gets it even when the victim dies off-screen or seconds later — Alan got a kill 6.4 s after his last hit, after he himself had died [294.5 s].
- **Labels:** enemy planes show name, health and distance once they are within about 600 m (names popped in at about 605–645 m [286.05 s, 347.8 s]); farther ones get only a small red box. The boss and the warships are labelled from over 1 km away (the boss at 1,062 m [134 s]).
- **Combo** (a chain of rewards): each reward joins a chain shown top left as "+XP +coins ×N", where N is simply how many rewards are in the chain (the box shows the plain sum). A bar under it empties in about 4.0 s; each new reward refills it. When it runs out, the chain pays into your wallet with a bonus and coins fly to your total: "★ COMBO ×N BONUS". **The bonus seems to be 5% for each step above ×2, capped at 25%** (worked out from six payouts: ×3 = 5%, ×4 = 10%, ×5 = 15%, ×6 = 20%, ×7 = 25%, and a ×13 chain of +244 XP / +599 coins paid +61 / +150, also 25% [272.5 s]). The hidden payout when Alan died at 307.9 s does not clearly fit this rule. An unfinished chain still paid out across a death [250.5 → 253.1 s]; whether a chain cut short by death always pays was never tested cleanly.

### Getting hit, and dying

- Health is one number, INTEGRITY, plus a small top-down drawing that colours the part hit; the screen edges glow red on big hits, and pieces fly off your plane even on a 1% hit [151.5 s].
- **Missiles:** "MISSILE! 347 m" counts down live with an alarm and always shows the *nearest* missile [249.0 s]. One gave only 0.6 s warning at about 500 m/s [248.95 → 249.57 s]. After a hit: "LOSING CONTROL!" with "OUT OF CONTROL 3… 2" [249.65–249.77 s]. At 337.8–341.3 s at least three missiles swooped in turn, each hitting.
- **How Alan died:** sea 4 times, the boss once, plane-to-plane collisions 3 times. The last pilot who damaged you gets the kill even if you fly into the sea ("You crashed into the sea" credited to Player A [127.9 s]).
- **The death screen:** "DOWNED / You crashed into the sea" or "YOU WERE SHOT DOWN / Shot down by [Player E]". The HUD hides except the kill feed and boss timer. "PRESS SPACE TO FLY AGAIN" (red, shining) appears 0.5–0.7 s after the crash. When your killer survives the fight, black bars ease in and a **kill cam** runs (the camera swings to the pilot who got you, drawn with a red outline), with a card: "KILLED BY / [Player A] / SWARM · SPECIAL / 187 m / 76%" — distance and the killer's health update live [159.7–161.2 s]. When the killer died too (the ram with Player E at 200.65 s, Player A's wreck at 307.9 s, Player C at 379.5 s), there was no kill cam and no card, only DOWNED / YOU WERE SHOT DOWN. High sounds go muffled. Space puts you straight back in the air with the same plane, full health and bombs.
- **Dying costs nothing you can see.** There is no "leave battle" button while flying.

### How the results screen is reached

Most likely by not pressing Space: both times Alan seems not to have pressed it (the second time he had Roblox's menu open), the game cut to the hangar about 3 s after the crash and showed SORTIE RESULTS [200.65 → 203.8 s; 379.5 → 382.7 s]. All six times he pressed Space within about 2 s, he flew again with no results. Nothing on screen explains this; it is our best reading. **A sortie means one life:** "FLIGHT TIME 0:40" matches the 39 s since his last respawn, and "0:28" the 28 s of life 8. Earlier lives' earnings were paid in flight and never summed up.

### The Flying Fortress (the boss)

- A huge airship on the same map, outlined in red so it shows through haze, with a red skull over it; visible behind the hangar too. Probably every 30 minutes (their page says so). It was already at 50% when Alan joined [121.7 s]. If the clock runs from when it appears, this one lived about 3½ minutes (a guess).
- **On screen:** the boss bar with "ENGINES 4/4 · GUNS 6/6" (parts that can probably be knocked out; nobody did) and a live TOP DAMAGE top 5 [122 s, 174 s]; bars are scaled to the leader.
- **It fights back:** gunfire, flak and bombs into the sea [191.6 s]; it shot players down [28.0 s, 62.2 s, 188.7 s]; flying into it kills you ("You crashed into a ship") [158.8 s].
- **Shield phase:** "THE FORTRESS SHIELDS UP! Shielded for 30 s — its guns hit harder. Dodge!" [121.2 s], a pink bubble blocking all damage, a "FORTRESS SHIELD 0:30" pill, then "THE SHIELD IS DOWN — FINISH IT! The Fortress is open again. Bring it down!" [151.2 s].
- It went from 50% to dead in about 42 s of open fighting with about 6 pilots [154.5 → 196.5 s].
- **Fire keeps counting for you:** after Alan's sticky bombs set the boss alight, his TOP DAMAGE share rose from 5% to 8% while he wasn't firing [178–185 s].
- **The finale** [196.5 s]: "FLYING FORTRESS DOWN! Final hit: ALBATROSS • You did 14% of the damage (#3)", "GOLDEN FORTRESS CRATE EARNED! Open it in the hangar · CRATES" and two "FORTRESS CRATE EARNED!". Alan got FORTRESS DOWN +250 XP / +1,500 coins and SHIP ASSIST +240 XP (+600 coins, worked out) without the final hit. The wreck loses its red outline and tint, turns grey, burns and falls. "FORTRESS IN 26:30" appears the same moment.
- **Crate rules:** "5% damage = 1, 10% = 2!" Fortress Crates; "Top 3 in damage get one!" Golden crate [92 s]. What a helper with under 5% of the damage gets is not shown.

### Most Wanted (bounty)

- "MOST WANTED: [Player A] 400 coin bounty — shoot them down!" goes to the whole server, right after one of their kills, so probably set off by a kill streak [49.2 s]. A red skull tag "MOST WANTED · 400" floats over that pilot, readable from 621 m [347.6 s].
- The bounty grows: 400, 600 [365 s], once 1,100. Whoever shoots them collects, and everyone sees "BOUNTY CLAIMED [Player B] took [Player A]'s 1 100 bounty" [162.1 s]. Bots claim bounties too: "BOUNTY CLAIMED REDKESTREL_2 took [Player A]'s 600 bounty" [367.5 s] (REDKESTREL_2 is tagged BOT on the scoreboard), and PHANTOM_IVAN, probably a bot, took [Player B]'s 400 bounty [3.2 s]. The messages show in the lobby too. Alan never claimed one. How the bounty grows is not shown.

### Pickups

- Glowing orbs under tall light beams with coloured names, readable from far away. Fly through to take one: a flash, a ring, a jingle, a pop-up for about 3.3 s, a countdown pill, and thick glowing ribbons from your wingtips while it lasts.
- Used: TRIPLE SHOT "Every gun fires three shots for 10 s" [256.6 s]; RAPID FIRE "+50% fire rate, less overheating for 9 s" [356.1 s]; x2 DAMAGE "Double damage for 9 s" [363.7 s]. Seen but not taken: NITRO, SHIELD, REPAIR, RELOAD, LIGHTNING, SWARM, GHOST, SHOCKWAVE (effects never shown).
- Twice Alan respawned within 4–5 s of a pickup [253.1 → 256.5 s; 351.7 → 356.1 s]. **Repairs come from REPAIR pickups in the air; nothing suggests landing anywhere** — a real difference from our desks.

### Ships and islands

- Open sea with islands: a big snowy mountain island, sand atolls, palm islets, a striped lighthouse, tall rock pillars. Computer-run warships with orange-gold names and health bars: DESTROYER TEMPEST, CRUISER COLOSSUS, GUNBOAT PIRANHA, GUNBOAT STINGRAY. They shoot back (GUNBOAT PIRANHA shot down Player C [279.9 s]) and have parts to break.
- The last hit on a ship pays four times a plane kill: Alan got "SHIP DESTROYED — CRUISER COLOSSUS +420 XP +1 000 coins" with one small hit on a ship others had worn down [281.2 s].

### Bots and server size

- **Facts:** the scoreboard tags computer pilots "BOT": 8 pilots / 5 players / 3 bots [39 s]; 9 pilots / 7 players / 2 bots [113 s]. Roblox's own list showed 7 real accounts (6 within half a second) [4.2 s] and 6 later [381.7 s]. The kill feed and everything else do **not** mark bots. Bots show ranks and fly real planes (SKYGHOST, tagged BOT: rank 16, flying a TYPHOON [113 s]), shoot players, assist and claim bounties.
- **Clues:** every BOT-tagged pilot has a callsign-style name (WINGMAN_88, SPITFIRE_ANA, BLUEWHIRL, DELTAWING, SKYGHOST, REDKESTREL_2), and so do many untagged pilots who are probably bots (PHANTOM_IVAN, COMETWOLF, FALCON_X, CORSAIR_BEN, ALBATROSS, JETNIK…); real usernames look like random handles. A clue, not a rule: Player E had a callsign-style name too, yet the 113 s scoreboard shows no BOT tag on that row and counts that pilot among the 7 players: a real player, gone from Roblox's list by 381 s.
- **How many fly at once is unclear.** The scoreboard showed 8–9 planes, but in the first 19 s alone the feed named at least six callsign pilots not in the player list, and about 20 over the video. Bots seem to be swapped after dying (DELTAWING joined mid-fight [41.0 s]), and they seem to be added on top of the players rather than just topping the server up to 10. On top of that: at least 4 warships and the boss (we have 12 pilots a round).
- The match never resets: the top player's 158 kills / 170 deaths [39 s] show a very long stay, and a newcomer can never get near the top.

## The money

### Currencies

- **Coins** buy coin planes ("Coins unlock new aircraft faster"). Rewards pay about 2.5 coins per XP for big rewards (small ones vary from 1.5× to 3×), so the coin number always looks big.
- **XP** counts twice: it raises your rank and your Sky Pass level by the same amount. Extra pass XP: +250 per daily claim, +300 from the 30-minute gift.
- **Robux:** every Robux buy is a single item you pay for each time (Roblox calls these developer products); there are no permanent passes. Coin packs, boosts and Skip Day can be bought again and again; a plane, once bought, stays yours. Alan had 4,360 Robux and bought nothing.
- **Alan's coins over the video:** 27,670 → 41,227, +13,557 [0.6 → 405.6 s]. About 9,840 (73%) from the two flights; 3,720 from free claims (crate 2,040, Sky Pass 930 + 150 = 1,080, daily 500, gift 100).
- **Ours** (Paper and XP) pays about half a Paper per XP (0.363 Paper and 0.68 XP per contribution point, where a fold is worth 100 points), so our numbers look smaller. Whether big numbers matter is untested.

### The Robux discount ("Plus")

Every Robux price seen both before and after the discount loaded was 20% lower afterwards, because Alan's account gets Roblox's "Plus" discount: Alan's price = full price × 0.8, rounded up. Five prices were seen at both values. For the first ~4.7 s, before the discount loaded, full prices showed (Skip Day 25, Swarm 369, Black Hole 419, Sonic 449), and Roblox's buy box confirmed it ("Tesla 240 ~~299~~, Saving 59 with Plus"; "Skip Day 20 ~~25~~, Saving 5 with Plus"). The other prices (the other planes, coin packs, boosts, the Sky Pass) were only ever seen at Alan's price; they were probably discounted too. Players without Plus probably pay full price. **The rarity tag seems to follow the price:** at full price Black Hole and Sonic were LEGENDARY (gold frame); when the discount loaded they flipped to EPIC (purple) [4.75–4.78 s]. Either the game works the tag out from the price, or the rarity data simply loaded late.

### Earning in a fight (every value read on frames)

| Event | XP / coins |
|---|---|
| HIT | +1 to +3 / +0 to +9 |
| DAMAGE | +2 to +8 / +4 to +20 |
| SEVERE DAMAGE | +5 to +39 / +11 to +96 |
| SET AFIRE (plane; boss) | +7 to +19 / +19 to +47 |
| SET AFIRE (ship) | +104 / +253 [263.3 s] |
| BURNING | +1 / +1 |
| CRITICAL HIT (engine hit, pilot wounded, out of control) | +6 to +25 / +16 to +62 |
| ENGINE DESTROYED, TAIL SHOT OFF, WINGTIP SHOT OFF | +6 to +30 / +17 to +80 |
| TURRET DESTROYED / AA GUN DESTROYED (cruiser) | +28 / +70; +18 / +45 |
| RAM DAMAGE | +6 to +71 / +14 to +173 |
| ASSIST | +19 to +22 / +48 to +55 |
| KILL | +43 to +50 / +106 to +125; **+100 / +250** for the two top players |
| PILOT KILL (meaning not shown) | +25 / +60 [294.5 s] |
| KILL STREAK | ×2 +30 XP, ×3 +60 XP, no coins |
| SURVIVAL BONUS (probably every 30 s alive) | +12 / +30 |
| SHIP DESTROYED (last hit) | +420 / +1,000 (coins cut off on screen; worked out from the chain total) |
| FORTRESS DOWN (Alan, 14% of the damage) | +250 / +1,500, plus SHIP ASSIST +240 / +600 (worked out), plus crates |
| Bounty | 400 to 1,100 coins |
| New rank | +900 coins ("+899" on the results row; one rank-up seen) |

**Kill pay probably depends on who you shoot down, not on sharing.** Kills on Player A and Player B paid +100/+250 even when shared (the 281 s kill on Player A, shared with JETNIK, paid full); kills on bots and lower players paid +43 to +50.

**Combo bonuses seen:** ×3 +26/+63 (5%) [285.3 s]; ×4 +4/+11 (10%) [244.4 s]; ×5 +13/+31 (15%) [169 s]; ×6 +25/+46 (20%) [304 s]; ×7 +18/+46 (25%) [332.75 s]; ×13 +61/+150 (25%) [272.7 s]. A ×9 chain worth +739/+2,498 (the boss payout) was cut by Alan's death before its bonus showed [198.3 s].

**Earning speed:** the second flight earned +5,166 coins and +2,190 XP in about 2¾ minutes, deaths included [213.2 → 379.5 s]: about 1,800–1,900 coins (call it 1,860) and 760–790 XP a minute. One player, during the boss week, so an average player probably earns less. The 20 R$ Handful pack equals 30–40 s of that.

### The two results screens

| Results 1 [208.6 s] | Count | XP | Coins |
|---|---|---|---|
| Aircraft destroyed | ×4 | +249 | +622 |
| Kill streak | ×3 | +179 | – |
| Hits & damage | ×8 | +119 | +289 |
| Naval targets (ships, boss included) | ×7 | +509 | +2,146 |
| Combo bonus | ×3 | +202 | +665 |
| Survival | ×1 | +12 | +29 |
| Rank-up reward | ×1 | – | +899 |
| **TOTAL** | | **+1,271** | **+4,656** |

FLIGHT TIME 0:40, KILLS 4, ASSISTS 0, DAMAGE DEALT 12,283, BEST COMBO ×10. Then "RANK 9 · SECOND LIEUTENANT · RANK UP!", 12,017 / 14,560 XP.

| Results 2 [384.16 s] | Count | XP | Coins |
|---|---|---|---|
| Aircraft destroyed | ×2 | +93 | +231 |
| Kill streak | ×1 | +30 | – |
| Hits & damage | ×6 | +104 | +256 |
| Parts shot off | ×1 | +6 | +17 |
| Combo bonus | ×2 | +31 | +71 |
| **TOTAL** | | **+264** | **+575** |

FLIGHT TIME 0:28, KILLS 2, DAMAGE 1,134, BEST COMBO ×6, 14,218 / 14,560 XP.

The results pay nothing extra; they add up what the life already earned. **The money is replayed, not paid twice:** in the hangar the counter rewinds to its start-of-life value and the whole sortie flies in again (29,398 in the air [196.5 s] → 29,100 in the hangar → 33,771 [210.8 s]; 38,608 → 38,362 → 38,937 [384.9–385.7 s]). After results 1 the wallet ended 15 coins and 11 XP above the sum; the reason isn't shown. There is no buy offer on this screen; its only button is CONTINUE.

### Earning outside a fight

**Daily Rewards** (7-day streak; a missed day sends you back to day 1; each claim also gives +250 pass XP):

| Day | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|
| Gift | 500 coins | 2× XP, 15 min | 1,000 coins | 2× coins, 15 min | 1,500 coins | 2× XP + 2× coins, 30 min each | PIRATE plane |

SKIP DAY: 20 R$ for Alan (25 full), grey until you claim, then gold. Six skips to reach day 7 would cost 120 R$ (150 full) — arithmetic only; whether skips stack wasn't seen. The reset looks fixed at about midnight UTC for everyone (worked out from the video file's clock; a guess).

**Free Gifts** (one visit; "Gifts reset every time you join"; the timer only runs while you play):

| Minutes played | 5 | 10 | 15 | 20 | 30 | 45 | 60 |
|---|---|---|---|---|---|---|---|
| Gift | 100 coins | 250 coins | 2× XP, 15 min | 2× coins, 15 min | 1,000 coins + 300 pass XP | 1,500 coins | SQUADRON JET, "NEW JET · YOURS TO KEEP" |

**Free Reward:** like the game + join their group → SQUADRON CAMO (looks only, every plane).

### Ranks

- Real US military ranks and badges: Rank 8 "Warrant Officer" (bronze shield, three bars) → Rank 9 "Second Lieutenant" (blue hexagon, one gold bar and a star) [207.3 s]. Next title "LIEUTENANT · RANK 12" [212.5 s], so one title covers several ranks. Scoreboard ranks ran 2 to 23 [38.3 s].
- Rank 9 needs 11,710 XP and rank 10 14,560, so rank 9 is 2,850 XP wide; rank 8 was about 2,500–2,600 (worked out from the bar). At Alan's pace, a new rank every 3–4 minutes.
- A rank-up gave +900 coins (only one was seen) and the PROMOTED! screen, the right to buy the coin plane with that number ("NOW AVAILABLE TO UNLOCK: EAGLE" at rank 9), and a free pair of 30-minute boosts every 5 ranks.
- **Ours:** levels 1–50, no titles yet. Level 8 → 9 needs about 607 XP and an average match (8.5 min) pays about 1,190 XP, so early on both games level you about every 4 minutes. Ours slows a lot later (level 40 → 41 takes about 40 minutes). Our levels pay nothing themselves; they open parts. Their later ranks weren't seen.

### The 44-plane ladder

"AIRCRAFT 2 / 44 · UNLOCK WITH COINS · EVERY 4TH IS A SPECIAL": **30 coin planes + 10 Robux specials + 4 reward planes.** A Robux plane sits after every three coin planes.

- **Coin planes, levels 1–30:** SPARROW 1 (starter, owned; its card never seen), SWALLOW 2 (the only coin price ever shown: 2,500 coins), JACKDAW 3, MAGPIE 4, RAVEN 5, KESTREL 6, HAWK 7, FALCON 8, EAGLE 9, VULTURE 10, ARROW 11, COMET 12, LIGHTNING 13, WHIRLWIND 14, THUNDER 15, STORM 16, TYPHOON 17, HURRICANE 18, COBRA 19, PHOENIX 20, SHADOW 21, PHANTOM 22, DRAGON 23, TITAN 24, PULSAR 25, QUASAR 26, NEBULA 27, SUPERNOVA 28, ECLIPSE 29, SKY KING 30. Each needs a rank equal to its level, its coin price, and the plane before it ("RANK 2 DONE · COINS 2 500 / 2 500 · AFTER SPARROW DONE").
- Robux planes need no rank: at rank 8 Alan could open the buy box for Tesla, which sits after the level-15 plane.

| # | Special plane | Tag | Alan's price (verified) | Full price |
|---|---|---|---|---|
| 1 | VIPER | Rare | 120 R$ | probably 149–150 |
| 2 | SPIDER | Rare | 152 | probably 189–190 |
| 3 | INFERNO | Rare | 176 | probably 219–220 |
| 4 | FROST | Rare | 216 | probably 269–270 |
| 5 | TESLA | Rare | 240 | **299** (seen) |
| 6 | MAGNET | Epic | 272 | probably 339–340 |
| 7 | SWARM | Epic | 296 | **369** (seen) |
| 8 | BLACK HOLE | Epic (Legendary at full price) | 336 | **419** (seen) |
| 9 | SONIC | Epic (Legendary at full price) | 360 | **449** (seen) |
| 10 | GLUE | Legendary | owned; price never shown | — |
| 11 | PIRATE | Special | day 7 of the daily streak | free |
| 12 | NINJA | Special | free Sky Pass level 70 | free |
| 13 | UFO | Special | premium Sky Pass level 80 | needs the pass |
| 14 | SQUADRON | Gift | 60 minutes in one visit | free |

The best players flew paid planes: No. 1 Black Hole, No. 2 Swarm [38.3 s]. **Camos per plane:** 25 kills with a plane unlock its bronze camo; silver and gold conditions aren't shown. Neither rank nor coins stopped Alan from buying Swallow (he ended with 41,227 coins and owned 2 of 44 planes); the ladder's real gate is one plane at a time.

### Sky Pass (Season 1, 100 levels)

GET PREMIUM: **320 R$ for Alan** (probably 399–400 full). Each level costs 30 XP more than the last (1,260 XP at level 11, 1,320 at level 13; two points, so the rule is not proven); the whole pass would need about 240,000 XP, about 5 hours of fighting at Alan's pace (a guess). Every level 2–100 was read on screen; level 1 never shows. ★ = gold milestone card.

| Levels | Free row, in order | Premium row, in order |
|---|---|---|
| 1–10 | (L1 unseen); 50, 60, 60, 2× XP 15 min, 60, 60, 70, 70, 600 chest | (L1 unseen); 110, 110, 120, 700 chest, 120, 130, 130, 140, ★2× XP + coins 30 min each |
| 11–20 | 70, 70, 80, 80, 2× coins 15 min, 80, 80, 90, 90, 700 chest | 140, 150, 150, 160, 800 chest, 160, 170, 170, 180, ★2× XP + coins |
| 21–30 | 90, 90, 100, 100, 2× XP 15 min, 100, 100, 110, 110, 800 chest | 180, 190, 190, 200, 900 chest, 200, 210, 210, 220, ★2× XP + coins |
| 31–40 | 110, 110, 120, 120, 2× coins 15 min, 120, 120, 130, 130, 900 chest | 220, 230, 230, 240, ★1,000 chest, 240, 250, 250, 260, ★2× XP + coins |
| 41–50 | 130, 130, 140, 140, 2× XP 15 min, 140, 140, 150, 150, ★1,000 chest | 260, 270, 270, 280, ★1,100 chest, 280, 290, 290, 300, ★2× XP + coins |
| 51–60 | 150, 150, 160, 160, 2× coins 15 min, 160, 160, 170, 170, ★1,100 chest | 300, 310, 310, 320, ★1,200 chest, 320, 330, 330, 340, ★2× XP + coins |
| 61–70 | 170, 170, 180, 180, 2× XP 15 min, 180, 180, 190, 190, ★NINJA plane | 340, 350, 350, 360, ★1,300 chest, 360, 370, 370, 380, ★2× XP + coins |
| 71–80 | 190, 190, 200, 200, 2× coins 15 min, 200, 200, 210, 210, ★1,300 chest | 380, 390, 390, 400, ★1,400 chest, 400, 410, 410, 420, ★UFO plane |
| 81–90 | 210, 210, 220, 220, 2× XP 15 min, 220, 220, 230, 230, ★1,400 chest | 420, 430, 430, 440, ★1,500 chest, 440, 450, 450, 460, ★2× XP + coins |
| 91–100 | 230, 230, 240, 240, 2× coins 15 min, 240, 240, 250, 250, ★5,000 coins | 460, 470, 470, 480, ★1,600 chest, 480, 490, 490, 500, ★10,000 coins |

- **Totals, levels 2–100:** free row 24,750 coins (7,950 up to level 50), 10 fifteen-minute boosts and NINJA; premium row 45,400 coins (12,400 up to level 50), 8 pairs of 30-minute boosts and UFO.
- **Value:** 45,400 coins for 320 R$ is about 142 coins per Robux, against 85 for their best coin pack. At their own shop prices the premium coins and boosts are worth roughly 1,100–1,250 R$, plus a plane (our sums). Clearly their best deal.
- **Back-pay:** buying at Alan's level 11 would pay 1,700 coins and a boost pair at once; at level 13, 2,000 coins and a boost pair.
- **Alan's claims:** CLAIM ALL (6) gave +930 coins — his free levels 6–11 (60 + 60 + 70 + 70 + 600 + 70), not premium [73.7 s]; CLAIM ALL (2) gave +150 [404.5 s].

### Boosts (Alan's prices, verified [30 s])

| Boost | Price | Alan owned | R$ a minute |
|---|---|---|---|
| 2× XP, 15 min | 20 R$ (probably 25 full) | 1 | 1.33 |
| 2× XP, 30 min | 36 R$ (probably 45 full) | 1 | 1.20 |
| 2× coins, 15 min | 20 R$ | 0 ("NONE LEFT") | 1.33 |
| 2× coins, 30 min | 36 R$ | 1 | 1.20 |

Free boosts come from the daily gift (days 2, 4, 6), the play-time gifts (15 and 20 min), the free pass (every 5th level) and every 5 ranks; the premium pass adds 8 pairs. Boost time pauses when you leave and stacks to 3 hours.

### Crates (earned only, never sold; odds shown)

| Crate | Tag | How you earn it | Drops and odds | Duplicate camo becomes | Alan had |
|---|---|---|---|---|---|
| FORTRESS | Epic | 1 per 5% of boss damage, 2 at 10% | Golden Fortress camo 1%, Fortress camo 5%, 900–1,400 coins 24%, 400–800 coins 70% | 1,500–2,500 coins | 2, not opened |
| GOLDEN FORTRESS | Legendary | top 3 in boss damage | Golden Fortress camo 4%, Fortress camo 14%, 1,800–2,800 coins 37%, 1,000–1,600 coins 45% | 3,000–4,500 coins | 1, opened: "RARE +2 040 COINS" [395.4 s] |
| ADMIN | Admin | "From admin events" | Admin camo 1%, 1,000–1,600 coins 9%, 250–450 XP 40%, 300–600 coins 50% | 2,500–4,000 coins | none |

Average value (our maths): Fortress about 700 coins plus a 6% camo chance; Golden about 1,440 plus 18%; Admin about 340 coins plus 140 XP. A crate holds roughly a minute of fighting coins; the pull is the small camo chance.

### Coin Shop (Alan's prices, verified [116 s])

| Pack | Coins | Price | Label | Real bonus vs Handful | R$ per 1,000 coins | Tag |
|---|---|---|---|---|---|---|
| HANDFUL | 1,000 | 20 R$ | — | 0% | 20.00 | |
| POUCH | 3,500 | 60 | +15% | +16.7% | 17.14 | |
| SACK | 7,500 | 120 | +25% | +25.0% | 16.00 | |
| CHEST | 16,000 | 240 | +35% | +33.3% (label too high) | 15.00 | POPULAR |
| CRATE | 35,000 | 480 | +45% | +45.8% | 13.71 | |
| VAULT | 75,000 | 960 | +55% | +56.3% | 12.80 | |
| TREASURY | 170,000 | 2,000 | +70% | +70.0% | 11.76 | BEST VALUE |

Whether these are also Plus prices isn't shown (likely); full prices would then be about 25 / 75 / 150 / 300 / 600 / 1,200 / 2,500 (each could be 1 R$ lower). POPULAR sits on the middle pack of seven (people drift to the middle choice); BEST VALUE on the biggest (the anchor: a big price that makes the others look small). There is no decoy (a worse deal placed on purpose): every pack beats the one before. In play time the packs are worth about 30–40 seconds (Handful) to almost 2 hours (Treasury). Our guess: coin packs earn them little.

### Every place the game asks for money

| Where | What | Alan's price (probably full) |
|---|---|---|
| Daily gift popup (probably opens on join) | SKIP DAY | 20 (25, seen) |
| Plane strip | a Robux price on every 4th card | 120–360 (149–449) |
| Plane panel | BUY SPECIAL, straight to Roblox's buy box | e.g. 240 (299, seen) |
| Boosts window | BUY on each card | 20 or 36 (25 or 45) |
| Green "+" by the coins | Coin Shop, 7 packs | 20–2,000 (25–2,500) |
| Sky Pass | GET PREMIUM | 320 (399–400) |

The FREE! tile asks for a like and a group join instead of money. **Never asks:** in a fight, on the death screen, on results, on the rank-up screen, on crates, on gifts. No starter pack, no sale timer: every countdown was for something free.

### Their prices next to ours

Ours are planned prices; nothing of ours is on sale. "About X of play" uses Alan's earning there (about 1,500 coins a minute, a cautious round-down of his ~1,860) and our average player's (about 78 Paper a minute).

| Thing | Wings Fight | Fly Fight Paper |
|---|---|---|
| Cheapest buy | 25 (20): skip a day, a 15-min boost or 1,000 coins | 10: a 15-min boost or the cheapest "Double this match" |
| Smallest money pack | 25 (20) → 1,000 coins, about 40 s of play | 99 → 1,500 Paper (3,000 on first buy), about 19 min (38 min) |
| The steered pack | 300 (240) → 16,000, "POPULAR", about 11 min | 799 → 15,000 Paper, "Good Value" beside the decoy, about 3 h 15 min |
| Biggest pack | 2,500 (2,000) → 170,000, "BEST VALUE", almost 2 h | 1,999 → 40,000 Paper, "Most Value", about 8 h 35 min (17 h on first buy) |
| Decoy pack | none | 549 → 7,500 Paper, worse on purpose |
| Smallest → biggest pack | +70% more per Robux | +32% |
| First-buy bonus | none seen | double Paper on each pack's first buy |
| 2× boost 15 / 30 min | 25 (20) / 45 (36), probably | 10 / 15 (a third to a half per minute) |
| Longer boosts | none (stack to 3 h) | 1 h 25, 3 h 69, 5 h 99 |
| Permanent 2× | none | 2× Paper 999, 2× XP 1,499 |
| Season pass | about 400 (320); their best deal | none (a 499–699 "sticker book" is a later idea) |
| Skip a day | 25 (20) | none |
| Starter pack | none seen | 99 for items worth 218, for 3 days |
| A stronger plane | nine planes priced 149–449 (120–360); Glue's price never shown | none, by choice; planned "unlock now" for single parts, 49–1,699 (skips level and Paper) |
| Random prize box | none for sale | chests at 45, 135, 295 and 539, odds shown |
| Looks bought outright | none | emotes 149–599 (or 3,000–12,000 Paper) |
| Piggy bank | none | Paper jar, 199 (holds 3,000–10,000) |
| Double one match | none | 10–299 |
| Gift to a friend | none seen | gift versions of boosts and packs |
| Dearest single buy | 2,500 (2,000) | 1,999 (pack), 1,699 (Pencil unlock) |

| Free reward | Wings Fight | Fly Fight Paper |
|---|---|---|
| 7-day gift | 3,000 coins (about 2 min of play), 4 boosts, 1,750 pass XP, a plane on day 7 | 800 Paper (about 10 min), two 15-min boosts, a day-7 chest that improves weekly up to day 28 |
| Play-time gifts | 7 in the first hour of each visit, restarting at every join: 2,850 coins, 2 boosts, a jet | 16 boxes over 2 h a day, kept across that day's visits: 1,800 Paper, 65 min of boosts, a chest at 2 h (screen built, not finished) |
| Rank / level up | +900 coins (one rank-up seen); a boost pair every 5 ranks | nothing paid; opens parts |
| Big event | boss crates by damage share | none yet |

Our October price research had a "no random paid items" rule; the Robux chests replaced it later.

## The hooks

About 30 hooks in 7 minutes. Most come from three ideas used over and over: **a timer counting down to the next free thing, a bar that is almost full with the best prize at the end, and something you lose if you leave.** Codes in brackets are from our player-psychology research (P1–P20) with how strong the evidence is; almost none of it was tested in games and none on Roblox, so each is a good bet, not a fact. "Opinion" means no study covers it.

### Come back tomorrow

1. **Daily calendar** [0 s, 16.3 s]: probably opens on join; the best prize (a whole named plane) comes last; a streak you can lose. (P2 loss aversion: medium for games; P10 people speed up near a goal: medium; P11 a named prize shows the gap: medium.) Missing a day restarts everything with no rescue — our research says one rescue keeps more players than a hard reset (P2).
2. **SKIP DAY, paid** [16.3 s, 107.4 s]: sells the wait the calendar just created, at the moment of a claim; cheap enough to be a first purchase (opinion). Our shop research lists "making a wait annoying so skip looks good" as a don't.
3. **One claim feeds two bars**: "+500 COINS · +250 SKY PASS XP" — the daily habit and the pass push each other (P10).
4. **Live timers on the lobby buttons** (DAILY, GIFTS, NEXT FORTRESS): real deadlines with the prize in sight (P5: medium). Every timer was real; none reset to fake urgency.
5. **Roblox's "Notify Me" for the next update** [205.0 s]: the player picks a dated reminder and Roblox sends it (P13: a person's own when-and-where plan: medium). Badly timed: it hid the rewards at the best moment. It looks like a second reminder tool, run by Roblox, beside the opt-in phone notes (short messages a game can send to the phones of players who allow them, such as "Your treasure chest is ready").
6. **The event week**: listed in Roblox's Events, "[BOSS]" in the title. A named new week is when people are readiest to start again (P14: medium); the bump is short, so it needs something lasting behind it.

### Stay longer

7. **Free Gifts ladder for each visit**: best prize last, the next always near, and leaving throws your time away (P10; P9 sunk cost: medium; P2; P5). "KEEP PLAYING" after a claim; "GIFT READY claim it in the hangar" mid-fight [300.5 s]. A dropped connection probably wipes the clock too ("Gifts reset every time you join"); ours keeps the day's progress.
8. **Damage pays in named steps, and the combo cashes in**: pay that changes size on an action repeated over and over (P1 variable reward: medium), though repeated hits on one target pay only now and then; the draining bar is a tiny deadline and something to lose (P5, P2).
9. **Survival and streak bonuses**: paid just for staying alive (opinion).
10. **Big targets that pay big**: ships and the boss — easy money at any skill and a reason to fly somewhere new (opinion).
11. **Dying costs nothing**: back in 2 s, chain kept, kills still credited, even paid as you die ("RAM DAMAGE +71 +173" [200.65 s]). No moment ever invites you to quit (opinion).
12. **Results after a life**: the bar visibly moves (about 9% of a rank for a short life), the next rank is named (P10, P11).
13. **One click to the fight**: the shortest path back to the fun (opinion). Our release analysis notes we've never timed ours.
14. **Power-ups in the sky**: small surprises in the moment (P1); that random prizes bring players back is unproven.

### Spend

15. **Paid planes inside the free ladder**: the eye lands on the only bright cards (opinion); neighbouring prices anchor each other (P3 anchoring: medium); rarity tags make them seem rarer (P16 scarcity: medium). A 240 R$ plane matches the Legendary Glue on speed and toughness; for a new player, paying is a huge jump in power.
16. **Sky Pass free and paid rows**: every padlocked gold card you pass feels like a loss (P2); back-pay grows the longer you play free (P9); prizes every 5 and 10 levels keep the next close (P10); a season is a fresh start (P14). 320 R$ is Alan's price; most pay more (probably 400).
17. **Boosts**: the 30-minute boost is cheaper per minute (36 vs 40 for two 15s), so the small one anchors it (P3); once on, a real timer says "play now" (P5). Ours pause on leaving too.
18. **Coin Shop**: middle pick tagged POPULAR (P3 compromise effect: medium), huge top pack as the anchor, and "POPULAR" as weak social proof — "players like you" pulls harder than "everyone" (P18: strong).
19. **Roblox's crossed-out price at checkout**: a believable higher number beside the price (P3). The game's own buttons already show the lower price with no "member price" label.
20. **Other players' paid planes everywhere**: the kill feed, scoreboard and KILLED BY card show paid planes (P18 social proof: strong; P17 being seen predicts buying: medium). No buy button is shown there.

### Show off

21. **Military ranks and titles** on your card, in flight, next to every name on the scoreboard, "NEXT TITLE: SECOND LIEUTENANT · RANK 9", "RANK UP!" and PROMOTED! (P17 the local ladder: medium; P10; P20 titles: weak as a habit builder).
22. **The scoreboard** (P17). Alan's row sat on 0 while bots with one assist climbed past him [39.3–40.4 s]; leaderboards can put off players at the bottom (P17, mixed).
23. **Kill-count camos for each plane**: a goal tied to the plane you already fly and a look others see (P10, P17). Bug: "12/25 KILLS" on the card vs "0/25" on the line [384 s].
24. **Your kills in gold for the whole server**, assists credited by name (P19 pride: medium; P17).
25. **Crates opened like a slot machine**: a random prize makes opening exciting (P1); event-only camos are wanted a bit more (P16). Our research warns a near-miss only makes people want another go when they made the choice themselves; here the game chooses, and the roll shows gold on every lap before landing on blue. Afterwards Alan left his other two crates unopened [400.5–401.8 s] — one person, proves nothing, but fits.

### Shared moments

26. **The Flying Fortress**: a blinking "JOIN NOW!" banner, the boss visible behind your plane, a shared bar, live TOP DAMAGE with "YOU", shield phases with a countdown, and a payout at the end: Alan, with 14% of the damage, got FORTRESS DOWN +1,500 coins, a SHIP ASSIST and three crates; what low-damage helpers get is unknown. Then the clock restarts (P5, P17, P19).
27. **Most Wanted**: everyone gets a target, the leader a thrill, the server a story (opinion; being wanted is local status, P17).
28. **Like and join for a free camo**: "free" is wanted more than "nearly free" (P4 zero price: medium); it's a trade, not a gift. Their page shows 93% thumbs up, and the Clickingg group has 153,832 members. We don't know how many joined because of this game.
29. **Bots that fill the server**: the sky never feels empty (P18).

### How they grab the eye (and steer you)

- **Red dots and "FREE" on almost every button** (GIFTS 1, CRATES 3, SKY PASS 6, DAILY "!", FREE! "!", BOOSTS green 3). No study covers red dots; nearest is P11. Common practice, not a rule.
- **Shines on separate timers** so something shines almost every second. Our shop research says one moving thing at a time; they break it and are still a hit (opinion either way).
- **The same 2.6-s chime opens every reward or shop window**, so any menu sounds like a present (opinion).
- **A goal panel that never goes away:** "NEXT UNLOCK › SWALLOW · LEVEL 2" with ticked requirements, and "AIRCRAFT 2 / 44". It didn't work on Alan: he could afford Swallow all along.
- **To TO BATTLE!:** only red button, biggest, top centre above the plane, shine every 3.4 s, the blinking FORTRESS line under it saying "now", the printed keys, a one-line reason when it's off, instant launch. Crash to flying again took 12.5 s even with results and a promotion in between [200.65 → 213.15 s].
- **To buying:** most buy buttons are gold, and the gold UNLOCK / BUY SPECIAL bar shines every 2.6 s (the Coin Shop's buy buttons are green, and the Boosts window's BUY buttons never shine); paid planes are full colour with prices; any plane you don't own makes a gold button the loudest thing and shows your weaknesses in red; one click to Roblox's buy box; most free screens have a paid option beside them (SKIP DAY by CLAIM, BUY by ACTIVATE, GET PREMIUM over CLAIM ALL, the locked premium row under the free one), though Free Gifts, Free Reward and Crates have none; after a free claim the paid button is the only bright one [16.3 s]; the coin "+" shines every 4.2 s. There is no "No thanks" anywhere, only the X. Purchases are clearly labelled with the Robux icon.

### Side by side with what we have

| We have | Wings Fight's version | Who's ahead |
|---|---|---|
| Daily gift row, 28 days, chests on days 7/14/21/28, missed day restarts | 7 days, a plane on day 7, paid Skip Day, +250 pass XP | Weekly mix almost the same; their day 7 is a plane, ours a chest; neither rescues a missed day |
| Daily and weekly missions | none seen | only us |
| Playtime map, 16 stops over 2 h (not finished) | 7 gifts over 60 min ending in a plane, reset on every join | ours keeps the day's progress; theirs ends on a bigger prize |
| Skin and Trail chests, odds shown | boss crates, earned only, slot-machine opening | same idea; ours can be bought (behind Roblox's per-player switch) |
| Starter pack with its real crossed-out price | none; Roblox's member discount shows at checkout | only us (not on sale yet) |
| Paper packs with value stickers | 7 coin packs, POPULAR, BEST VALUE | same idea; one of their badges overstates |
| Gift a friend | none seen | only us |
| Build your plane; skins and trails by rarity | buy finished planes; camos, some by kills | building is only us (P6, people value what they build, has the strongest evidence here); kill camos only them |
| Winners' stand and emotes | none (match never ends) | only us |
| Report card after a match | results after a life, rank-up, coins flying in | theirs comes more often; ours has grades |
| Levels and unlocks | military ranks and an always-on NEXT UNLOCK | our bar shows the next unlock; visible ranks: Alan picked them |

**What they do that we don't:** a battle pass with back-pay; ranks others can see; pay for damage in named steps with a cash-in combo; kill-count camos; a group reward; a Roblox event listing with Notify Me; the boss, bounty and power-ups; bots labelled on the scoreboard (our bots rule says no public bot badges; Alan's call). **What we do that they don't:** missions; gifting; building your own plane; the winners' stand, emotes and a mode vote; a longer daily row; a playtime map that keeps progress; no selling power. **We already go further than they do in two places, by Alan's choice (2026-11-12):** our death card shows the part that folded you with Buy buttons, and our report card sells "Double this match"; their death and results screens sell nothing. Our older shop research (2026-11-11) listed both as don'ts; Alan's later decision wins.

### Rule check

- **Probably against Roblox's rules:** a reward for a thumbs-up. A community answer on Roblox's developer forum (April 2024, not Roblox staff) quotes Roblox's promo rule that rewards may not be given "in exchange for a thumb up on your game". Roblox's own promo page couldn't be opened, and Roblox's Community Standards don't mention likes, so "probably", not certain. The game can't check a like anyway, and Roblox ranks games by play, return visits and spending, not likes, so the like half may buy little. Group-join rewards are widely treated as fine.
- **Low confidence:** "Notify Me" shown with no click before it (a forum summary says Roblox wants it after a player action; not confirmed; the mouse isn't recorded).
- **Against our own rules (allowed by Roblox):** "FREE REWARD READY!" when it isn't; a picture that oversells (a whole jet for a camo); "+35%" for a real +33.3%; a rarity tag that seemed to change with the discount, and member prices shown without saying so; a paid skip-the-wait sold right after the free claim; selling stronger planes; gifts that reset on every rejoin.
- **Timers all looked real.** Crates are earned only with odds shown (Roblox requires odds only for random items that cost Robux). **Bots are an honesty question for both games:** theirs look like players everywhere except the scoreboard, and a bot's bounty win is announced like a person's; no Roblox rule against it is known. Ours have no bot tag at all.

## How it was made

### Alan's guesses, tested

| Guess | Verdict |
|---|---|
| The models are basic Roblox parts | **Yes, almost certainly.** Nearly everything on the planes, crates and ships is simple Roblox blocks with the Studs surface; a few round pieces may be small meshes; the islands are Terrain. Apart from a few flat pictures stuck on faces (decals), no painted textures were seen |
| They use the basic Roblox texture | **Yes.** Roblox's own built-in "Studs" surface (copied from Alan's Roblox install and compared beside the frames: the same pattern) |
| They were assembled in Roblox | **Yes, probably** — by hand, by a script, or by Studio's own AI block builder (see below) |
| The sounds are AI-generated | **Consistent, but can't be proven** from a recording |
| The game was built with AI help | **Fits** the pattern of one strong system with many unchecked small slips, but can't be proven |

Two terms: a **Part** is Roblox's basic building block (a box, wedge, ball or cylinder placed, sized and coloured in Studio). Each flat face has a **surface setting**; "Studs" draws Roblox's classic raised square bumps and "Inlet" sunken ones. These are built-in textures, not 3D shapes.

**The evidence:**
1. The bumps match Roblox's own stud texture (raised rounded squares lit on top, shadowed below) on planes, crate and debris [57.0 s, 242.0 s, 391.6 s].
2. They're painted on, not built: on a broken wing beam no bump sticks out past the dead-straight edge [126.6 s]. Some top faces show darker sunken rectangles like the "Inlet" texture.
3. The bumps are the same size in the world on everything; on the giant boss they shrink to a fine dot grid [191.5 s]. Roblox studs behave exactly like that.
4. Round shapes are octagons of 8 flat studded panels (Glue's body and engine rims [18.5 s]; Tesla's body, coils and exhaust [57.0 s]); the few true balls and cylinders (glue drips, glass bubbles, capacitors) have no bumps. Probably because Roblox only draws studs on flat faces. The octagonal engine rims and wingtip caps may instead be small custom meshes.
5. Everything breaks into its own pieces (wing beams [126.6 s], whole planes [194.6 s, 372.1 s], the crate's bars [393.95 s]) — a pile of Parts can, one imported model can't.
6. Basic materials: flat colour with no grain; glowing **Neon** (Roblox's glowing material) on engines, coils and trims; see-through canopies and bubbles; a wood-plank look on the Pirate hull; a few **decals** (flat pictures on a face): red stars on Ninja [66.5 s], skull flags on Pirate [1 s]. No Metal, Diamond Plate or Fabric patterns.
7. Roblox no longer adds studs by default, so someone chose this classic look on purpose.

**How they were probably put together (guesses):** not an AI 3D-model maker like Meshy (that makes one sculpted, painted shell with no Roblox studs that can't break into beams). Three routes fit: (a) by hand in Studio; (b) by a script, very likely AI-written, placing parts in loops — clues: perfectly even rows of drips and bumps, most round things built as 8-panel rings, studs on nearly every flat face, 44 planes in exactly one style; (c) Roblox Studio's own AI tool that builds a model from blocks, balls, cylinders and wedges with adjustable settings (our Studio connection offers this as a "procedural model" generator). Our bet is (b) or (c) with hand touch-ups; the video can't prove which. Glue looks like roughly 100–200 Parts.

### Piece by piece

- **GLUE** [18.5 s, 37.8 s]: a "glue bottle" told with colour and props. White 8-sided studded body with separate blue and orange "label" rings; orange wing tops with cream glue splats; white studded undersides; cream drips (thin rods with ball ends, 5–8 under each wing and one at the nose); four clear glass bubbles, two under each wing; white wingtip pods with orange finned tails; glowing yellow discs in octagonal engine rims; tiny red and green wingtip lights.
- **TESLA** [57.0 s]: octagonal blue body, coils as rings of copper studded blocks, glowing cyan bands, lightning-bolt wings with a thick yellow outline, copper "circuit" strips, and white jagged sparks redrawn every frame (probably thin parts moved by a script).
- **NINJA** [66.5 s]: black studded body with thin red glowing edges, red see-through faceted canopy, silver wings with red star stickers, gold discs. **SWALLOW** [51 s]: grey-blue studded propeller fighter with a yellow band and faceted spinner.
- **SWARM, the bee:** in the world a long segmented body in tan, cream and brown blocks, six glowing yellow hexagons on its side, an open cockpit frame, long antenna rods with glowing tips, wooden slatted frames, and two huge pale see-through insect wings (the veins probably a picture on a thin part) [326.8 s]. Its card is yellow and black, so Player A's is probably wearing a camo (a recolour). Premium "neon" planes (Black Hole, Sonic) are the same kit plus glowing lines.
- **Menu icons don't match the world:** kill-feed and card pictures seem to show default colours, not the camo a player wears (the bee icon is yellow-black; Player D's plane is white, its icon khaki).
- **Islands, water, trees:** Roblox **Terrain** (the built-in landscape tool) with its trademarks — crumpled grey rock, brown patches, real 3D grass blades, sand and snow, faceted cliffs and sea pillars [237.3 s, 255.0 s]; Terrain water with sun sparkles [238.2 s]. Trees are stacked green studded cubes on dark-red trunks with real shadows; palms look like a brown pole plus flat green planks.
- **Clouds:** huge flat white boxes stacked like steps [361 s] that cast hard square shadows on the sea [227.2 s] — the clearest cheap tell in the game.
- **Warships:** they look like box hulls, wedge bows, block cabins and cylinder funnels puffing smoke, with the same stud grid on the decks [262 s, 270 s, 298 s].
- **The boss:** huge hull, box turrets with long cylinder barrels, engine pods with glowing orange ends, studs shrunk to dots, flat-faceted outline [191.5 s]. The red tint and outline are almost certainly a **Highlight** (Roblox's effect that tints and outlines an object and shows through haze); it vanishes on death, revealing a blue-grey hull with red bands [196.9 s]. The shield is a big pink see-through bubble, probably Roblox's ForceField material (a built-in shimmering see-through surface) [149.3 s].
- **Effects:** kill blasts (white flash, soft ring, orange fireball with dark-red rim, white spark streaks) look like Roblox's stock explosion [328.7 s]; soft fireballs and smoke balls are **particles** (an emitter spitting many small flat pictures that face the camera) [237.9 s]; missile trails are dotted dark puffs [249.3 s]; sea crashes are long stretched white streaks, not real water [128.3 s]; destruction uses real pieces with physics. Glue shots are small glowing yellow balls; the power-up ribbons are probably Roblox **Trails** (a ribbon drawn behind a moving object); pickups are an orb, a pale column of light and a floating label; the spawn shield is a see-through faceted ball. Labels float in the world and always face the camera.
- **Lighting:** sun shadows on, **Atmosphere** haze fading far islands to blue, **Bloom** glow on neon and the sun, a big bright sun [363.4 s]. Roblox's settings do most of the polishing.

### Menu pictures

- Plane cards, kill-feed icons, scoreboard icons, the Day-7 Pirate, the FREE! box and the results plane are all **renders of the real 3D models**, from the same angle in the same light, so the set matches with zero drawing. Live 3D windows or saved snapshots (the Pirate appeared 0.06 s after its card, hinting at live windows).
- Coin, XP badge, rank badges and chests are glossy painted pictures in one clean, symmetrical style — AI-made or bought from an icon pack; can't tell which. Small flat pictograms come from one flat icon set. The FREE! rainbow is an animated gradient. The crate is a real 3D crate of studded bars.

### Sound

| Moment | What you hear |
|---|---|
| Any reward, shop or pass popup opens | The same ~2.6-s sparkle jingle (a low whoosh, then bright plucked notes), 16 times in the video [0.02, 19.4, 25.4, 26.4, 34.7, 69.4, 88.6, 90.9, 97.7, 100.0, 114.3, 386.6, 388.8, 396.5, 400.5, 403.6 s]; every copy is the same; it ends with a hard cut, and copies overlap when popups open quickly |
| Buttons | One shared very short, sharp click, the same in both ears and the loudest UI sound; hovers and most X closes silent |
| Claiming | A soft pop, coin clinks about 10 a second, a high sparkle as coins land |
| Crate | A landing thud, a low rising rumble with a tick per colour step, a burst pop, a reveal sparkle |
| Rank up / Promoted | A rising whoosh; a bright fanfare [207.3 s, 210.0 s] |
| Flying | A low engine drone plus a whistling whoosh that rises and restarts every 1.3 s; stops while dead |
| Shooting and hits | Gun clicks; hit ticks that climb in pitch as hits chain [186.6–187.9 s]; a short high ring for a critical hit |
| Kill | One clean, very high ding; it rose one piano key on the third kill of a life (seen once); the first two kills sounded the same |
| Missile | A pulsing buzzy alarm while the warning shows |
| Explosions | The loudest sounds; placed in 3D (one was clearly louder in one ear [3.2–5.0 s]) |
| Death | High sounds muffled until respawn |
| Menus between popups | True digital silence — about a third of the first two minutes. **No music anywhere in 407 s** |

Menu sounds are 2D (identical in both ears); world sounds are 3D. The recording loses the very highest sounds; that's the recorder's compression, not a clue. Alan's Roblox volume was at 1 of 10, but comparisons hold. (Pitch and loudness figures are in the appendix.)

**Does it fit "AI-generated"?** Signs that fit: one fixed-length jingle with a hard cut for everything (generated clips come out at set lengths and stop abruptly); an engine "loop" with a whoosh baked in every 1.3 s (like a fly-by clip looped as an engine); the jingle's notes all sit about 45 cents (almost half a piano key) sharp, identically in every copy, with smeared near-duplicate notes (unusual for a library sound, normal for generated or pitch-shifted audio); very clean simple tones. But a cheap library or quick synth work would leave the same marks. **Verdict: consistent with Alan's guess, not provable.** Clever either way: pitch rising as hits chain (and once on a third kill), muffled hearing while dead, the 2D/3D split, slot-machine ticks on the crate.

### Why it looks good while simple

One kit and one surface rule on everything, like one LEGO set. Studs are free detail (each bump catches light) and a free scale ruler (big on a plane, tiny on the boss, so the boss feels huge). Few colours, high contrast: 2–3 colours plus one accent per model against blue sky and sea. One idea per plane, said by 2–3 big props that also show the weapon. Glow only as a signal (engines, power-ups, pickups, premium planes). Roblox's built-ins do the polish. Real-piece destruction looks expensive but costs nothing. Showroom presentation (bright model on a neon disc, renders on every card). The chase camera keeps the plane big so its props show.

**Best case:** Alan's Roblox settings showed Graphics Quality at the maximum (10 of 10) with a cap of 60 frames a second [8 s], so this is how the game looks at its best; lower settings, as on many phones, may lose shadows and glow.

## Why it works

Our reading, putting the sections together:

1. **No dead time.** In the fight in half a second, back 2 s after dying, no rounds to wait for.
2. **Always something to shoot:** every enemy plane gets at least a red box (a name and health bar within about 600 m), the warships and the boss are labelled from over 1 km, and pickups stand on light beams.
3. **Damage pays in named steps (HIT, SEVERE DAMAGE, SET AFIRE…), each with +XP and +coins, but repeated hits on one target pay only now and then; and credit is generous** — kills for planes that died off screen [194.2 s, 196.7 s] or after you died [294.5 s].
4. **Death is cheap and explained:** you see who got you and how, lose nothing, and your chain still pays.
5. **Many small endings instead of one big one, each pointing at the next goal:**

| How often | The ending | Points at |
|---|---|---|
| Every few seconds | A combo closes and pays | the next chain |
| Every kill | ENEMY DOWN, chime, gold row | the streak |
| About every 30 s alive (probably) | Survival bonus | staying alive |
| Every life (~30 s) | The death screen says how you died; the KILLED BY card and kill cam show who got you when your killer survived | revenge, and flight notes such as "SKY PASS LEVEL 12 — new reward in the hangar", shown as Alan died [200.7 s] |
| When you stop | Results, XP bar, promotion | the next plane to unlock [211 s], "CRATES 3 TO OPEN" [212.5 s] |
| A minute or two | A bounty story | the next Most Wanted |
| About 30 min | The Fortress finale with your share and place | "FORTRESS IN 26:30" the same moment [196.5 s] |

6. **The whole server shares the stories,** even players sitting in menus.
7. **You feel other planes' gimmicks:** being stung, probably by the bee, shows what it does and makes you want it.
8. **Screens never leave you asking "what now?",** look trustworthy, and motion makes small rewards feel big.
9. **Generous-feeling money:** cheap entry prices, most paid things also free, and no selling in the fight.

**What works less well:** deaths come fast and often feel sudden (8 in under 4 minutes; one missile gave 0.6 s warning [249.0 → 249.6 s]; half the deaths were into the sea); one strong player on a Robux plane dominated (4 of Alan's 8 deaths); the scoreboard never resets; the results cover only your last life. **What they don't have is a winner** — apart from TOP DAMAGE and bounties, nobody ever wins. Our rounds give exactly that every 8 minutes, so this is no reason to drop rounds; the lesson is the small endings in between.

## What we can take

All ideas for Alan, nothing decided. Each is a new mechanic or number, so each gets a how-it-works note for Alan's OK before any code. Our 8-minute rounds and the winners' stand stay unless Alan says otherwise. Ranked by how much we think it would help, linked to the [release picks](../decisions/2026-11-29-release-picks.md).

1. **Ranks you can see (Alan picked: build).** Worth borrowing: a ladder of titles where one title covers several ranks; the badge next to your name on the scoreboard, kill feed, name card and stand; "NEXT TITLE: … · RANK 9"; "RANK UP!" on the report card; and a PROMOTED! moment that pays coins and names the next unlock together. Ours: a crayon-drawn school badge or sticker with the rank number; titles are Alan's to pick. Show progress inside the current rank but don't repeat their bar-vs-number mismatch.
2. **Small endings inside the round.** Four ideas. **A combo:** points within about 4 s join a "×N" chain that pays a small bonus when it ends, built on our "+100 FOLD" pop-ups (people speed up when an end is in sight, P10). **"Your round" on the report card:** where each Paper came from, your best chain, count-ups (showing what you've put in keeps people going, P9; ending on a visible gap pulls them back, P11). **A KILLED BY card:** use our ~4 s respawn wait for it and for what your last life earned (opinion). **An ending for players who leave early:** results when they stay in the menu instead of respawning (opinion). Size: small to medium each.
3. **Most Wanted (backlog, inside the skill bonuses).** A marker on the round's leader, a bonus for folding them, a "claimed" line for the whole room, beside revenge and FOLD AT A DISTANCE. Standing inside your own room matters more than a world rank (P17). Bots should chase it without piling onto one human. Medium.
4. **Bring friends (Alan picked: build).** Their group-join reward is the half to copy: "One reward per player. You keep it even if you leave the group." Copy only the group half, never a reward for a like. The prize card must show exactly what you get.
5. **Come-back reminders (Alan picked: build).** Their Roblox event listing with "Notify Me" looks like a second Roblox-run reminder tool beside the opt-in phone notes; worth checking in Roblox's docs. Show it after a player action, never over a reward count-up. Pairs with the release analysis's update rhythm (something new every week or two, named in the title).
6. **A season pass — the biggest thing we don't have** (not on Alan's list). Their best deal, and how free players earn top planes. It pays out every level already reached, so the longer someone plays free, the more buying is worth. Big Roblox games charge 639–799 R$; theirs is about 400. If we ever want one, our missions and levels should feed it rather than sit beside it.
7. **One template, one colour language.** Gold = spend, green = free/claim, red = fight, light blue = XP, grey + padlock = locked — written into our design rules and checked on every screen (their green buy buttons show why). One paper sheet, one masking-tape strip, a crayon title with one line of "how it works", our torn red X in the same corner, one big paper-and-tape button bottom right with status words on the left. It also reuses art, which helps load time.
8. **Buttons that explain their state:** CLAIM becomes "CLAIMED TODAY"; LAUNCH turns pencil-grey with a crayon line such as "Unlock this plane first".
9. **A "next goal" sticky note** beside the plane with a hand-drawn checklist and crayon ticks; and **"compare with yours"** crayon bars with green and red crayon pieces on the end.
10. **Reward motion with a rhythm:** the springy pop (94% → 101% → 100% in a quarter second), count-ups, paper coins or gold stars flying to the Paper counter and its tag wiggling as they land, the same quick pop and a short paper-rustle sound on every reward screen (shorter than their 2.6 s). We already have the star slam and confetti.
11. **Badges for "something's waiting":** a round red dot sticker with a crayon number, green "READY!" under it — fewer at once than their five.
12. **Rarity as frame + word + underline;** locked = greyed paper with a drawn padlock; specials always full colour; a double-width card with crayon rays for the big prize at the end of a row; plain live timers in crayon digits on a paper tag.
13. **Plane pictures from renders of our real models** everywhere (cards, kill feed, results, killed-by), showing the skin the player actually wears. Saves drawing and download time.
14. **The flight HUD's good habits:** urgent words near the centre with an ink edge; plane pictures in the kill feed; your own rows marked (gold kill, red death, blue assist). We have a kill feed; the own-row marking is worth borrowing.
15. **Kill-count camos for a part or plane you fly** (new, needs Alan's OK); a goal tied to what you already use.
16. **A boss on a timer (backlog, a maybe).** It doesn't fit rounds and the winners' circle as things stand. If it ever comes: one big target for everyone, a live top-damage list, and a finale telling each player their share and place. What the boss would be in a classroom is Alan's call. Large.
17. **Power-ups (backlog, as their own mode only):** their pickups show the readable pattern — a light beam, a coloured name visible from far away, a one-line pop-up of what it does, a countdown pill, and glowing ribbons while it lasts.
18. **Art and sound lessons:** one surface rule on everything (our paper-and-crayon finish on effects, debris, pickups and menu pictures too); keep that pattern one size in the world so big things read big; 2–3 big props per model that also show its weapon (fits "weapons need no explaining"); skins as recolours by part role (body, trim, accent), with each role painted its own colour on the Blender model; planes built as a few separate pieces so they can burst apart; lean on Roblox's built-ins (Terrain grass, Atmosphere, Bloom, sun shadows, Highlight on key targets, Trails, light columns, particles); a small sound set with pitch tricks, 2D menus, 3D world and muffled hearing on death — but trim generated clips with a short fade, stop the old popup sting before a new one, make engine loops seamless, and keep our music. "Creator Store first" still works with a restyle step, because their look holds only by coming from one kit. Roblox's AI part-builder could make quick rough stand-in models from blocks to test a plane's size and silhouette before Blender work — an idea to try, not a pipeline change.
19. **Before setting prices:** check whether Roblox's "Plus" 20% discount applies to every game; if so, our prices will show 20% lower to those players. Our price research doesn't mention it yet. Also: our Paper packs are very generous next to theirs (our biggest pack is worth about a quarter of everything in the game, about half on its doubled first buy); levels still gate parts, but it's worth a second look before going live.
20. **Streak rescue:** both games restart the daily gift on a missed day; one company's numbers (Duolingo) say rescuing one missed day keeps more players (P2, medium for games).

**Keep selling time, not power.** Their strip puts a stronger paid plane after every three free ones and the best players fly them in front of everyone; our vision locks skill plus trade-offs, and pay-to-win is the most complained-about part of plane games. **Check our own offers on the death card and report card when Alan plays,** since they never sell there (opinion either way).

**How we'd know any of this works:** how many players stay for the next round and how many leave mid-round. If we don't count those today, counting comes first.

## What not to copy

- **Selling stronger planes for Robux,** and a rarity tag that seems to change with the price you happen to see.
- **A reward for a thumbs-up** (probably against Roblox's rules) and "READY!" on something that isn't.
- **A paid skip-the-wait** lit up right after the free claim, with no "No thanks". Our fold card's "Not now" already does better.
- **Free gifts that reset every time you rejoin.**
- **Dark navy sheets for good news** (our rule 1.6); our cream paper is the age-right answer.
- **Small, faint, narrow capitals:** most of their labels miss our minimum letter size and contrast. Grow the paper, never shrink the words.
- **Seven or eight things blinking at once:** keep two or three moving pieces per screen, each meaning money or free stuff.
- **Words drawn over your own plane:** put reward lines beside or above it with a calm patch behind.
- **Layers on layers:** chat over the name card, the feed under the coins, an X over another button, a new button where the last tap was.
- **Cut-off words with "…"** and overflowing rows.
- **A counter that gives away the prize before the reveal.**
- **Rules-text weapon descriptions** ("at 5 layers jams the controls"): weapons should explain themselves.
- **A bonus badge that rounds up** (+35% for +33.3%); **a product with no picture** in Roblox's buy box; **full prices that jump** 4.7 s after joining.
- **Cheap visual tells:** square cloud shadows; octagons standing in for round things beside smooth round parts; neon with no glow; crate pieces clipped by a square; icons that seem to ignore the player's camo.
- **Cheap sound tells:** one long jingle cut off hard and stacking on itself, an engine whoosh that audibly repeats, long silences, no music.
- **Their overall look:** generic classic Roblox — readable but not distinctive. Alan's hand-made paper look is our edge.
- **Repairs in the air:** they would undo our desk landings.

## Second by second

- **0.0 s** Bare hangar for one frame; Daily Rewards pops in [0.018 s] with the chime; "MOST WANTED: [Player B] 400 coin bounty" crosses the screen over the popup; full prices show (Skip Day 25, Swarm 369, Black Hole 419, Sonic 449).
- **3.15 s** "BOUNTY CLAIMED PHANTOM_IVAN took [Player B]'s 400 bounty" (PHANTOM_IVAN is probably a bot).
- **3.65–14.6 s** Alan opens Roblox's own menu: 7 real accounts, one leaves; Settings (volume 1 of 10); Gallery shows Roblox's recorder. Silence from 9.25 s.
- **4.65–4.78 s** Prices drop 20% (Plus); Black Hole and Sonic flip Legendary → Epic.
- **16.3 s** Claims day 1: green flash, "+500", coins fly, counter 27,670 → 28,170; SKIP DAY turns gold. **17.6 s** Closes it.
- **19.4 s** Clicks FREE!: Free Reward popup (like + join for the Squadron camo). Closes at 24.3 s without claiming.
- **25.4–37.6 s** Boosts (a mis-click, then opened twice): 2 × 15 min / 2 × 30 min, 20 / 36 R$; nothing activated.
- **28.0 s** The boss shoots down the top player (kill feed).
- **38.3–43.7 s** Scoreboard: "8 PILOTS · 5 PLAYERS"; Player A gets kills 25 and 26; bots pass Alan's zero row.
- **46.9 s** Selects Swallow: "THIS AIRCRAFT IS LOCKED", gold UNLOCK 2 500, stats in red vs Glue.
- **49.2 s** "MOST WANTED: [Player A] 400 coin bounty — shoot them down!"
- **50.6–57.4 s** Scrolls the strip; paid cards light up among dimmed coin planes.
- **55.7 s** Selects Tesla: "SPECIAL AIRCRAFT — UNLOCK WITH ROBUX", gold BUY SPECIAL 240.
- **58.75–60.3 s** Roblox buy box: Tesla 240 (299 crossed out), "Saving 59 with Plus"; closed.
- **63.4 s** Strip end: Sky King, Glue, Pirate (DAY 7), Ninja (PASS 70), UFO (PREMIUM 80), Squadron (GIFT).
- **64.8 s** Selects Ninja: "LOADING MODEL...", stage fades in; "REWARD AIRCRAFT — SKY PASS · LEVEL 70".
- **69.4 s** Opens Sky Pass (level 11). **73.7 s** CLAIM ALL (6): +930 coins → 29,100. **74.5–84.9 s** Scrolls to level 100 (5,000 free / 10,000 premium). **86.3 s** Closes.
- **88.6 s** Free Gifts: next gift in 3:29; closes.
- **90.9–97.7 s** Crates: Fortress, Golden Fortress and Admin odds; none to open yet.
- **97.7 s** Closing Crates lands the Free Reward popup (click probably fell through to FREE!).
- **100.0 s** Daily Rewards again. **107.4–108.7 s** Skip Day buy box (20, 25 crossed out); closed.
- **112.5 s** Scoreboard: "9 PILOTS · 7 PLAYERS".
- **114.3–118.2 s** Coin Shop, 7 packs, HANDFUL 20 to TREASURY 2,000.
- **119.7 s** Back to Glue. **121.2 s** "THE FORTRESS SHIELDS UP!" **121.37 s** Presses TO BATTLE; "PREPARING FOR TAKEOFF..."
- **121.72 s** Flying, in the spawn bubble, boss at 50% (on this first spawn the bar drains down from full).
- **124.6 s** First missile warning. **125.35 s** Fires; bubble pops. **125.7–126.0 s** Stung ×5, 100 → 62%, left wing gone.
- **127.9 s** "DOWNED / You crashed into the sea", credited to Player A. **128.7 s** KILLED BY card, kill cam on the bee.
- **130.26 s** Flying again (2.33 s after the crash).
- **136.2 s** Overheats; missile warning. **138.2–138.7 s** Drops 4 sticky bombs on the shielded boss.
- **151.2 s** "THE SHIELD IS DOWN — FINISH IT!"
- **158.2–158.4 s** Stung ×5, right wing gone. **158.8 s** Crashes into the boss.
- **161.25 s** Flying again. **162.1 s** "BOUNTY CLAIMED [Player B] took [Player A]'s 1 100 bounty".
- **164.0–164.84 s** CRITICAL HIT, SET AFIRE, then ENEMY DOWN: first kill (Player D, +50 +125); combo ×5.
- **168.9 s** Combo ×5 pays +13 +31. **171.75–172.3 s** Bombs onto the boss. **174 s** "YOU 3%" on TOP DAMAGE.
- **184.07 s** A missile burst hits; 100 → 85%.
- **189.2–189.8 s** Four more bombs; **191.3 s** first SURVIVAL BONUS +12 +30; **191.67 s** "1019" damage on the boss.
- **194.17 s** Credited kill on Player B (+100 +250), kill streak ×2; ALBATROSS crashes into the boss.
- **196.45 s** FLYING FORTRESS DOWN: Alan 14% (#3); Golden + 2 Fortress crates; FORTRESS DOWN +250 +1 500; credited kill on SKYKNIGHT; "FORTRESS IN 26:30".
- **200.65 s** Head-on ram with Player E: both die; "RAM DAMAGE +71 +173"; "SKY PASS LEVEL 12 new reward in the hangar".
- **203.83 s** Probably didn't press Space: SORTIE RESULTS. **205.0–206.8 s** Roblox "Join Event · Notify Me" pops over the table. TOTAL +1 271 XP / +4 656 coins.
- **207.3 s** RANK UP to rank 9. **209.2 s** CONTINUE; coins replay into the wallet → 33,771.
- **210.2 s** PROMOTED! Rank 9 Second Lieutenant, +900, Eagle now available. **212.1 s** Continue.
- **212.75 s** TO BATTLE. **213.15 s** Flying (0.4 s).
- **219.3 s** First missile warning (889 m). **220.65 s** Missile hit, 100 → 66%. **222.2–222.7 s** Stung ×5, down to 34%.
- **234.33 s** ASSIST on Player E (+19 +48). **243.0 s** Survival bonus. **244.2 s** Combo ×4 pays.
- **248.95 s** "MISSILE! 347 m"; **249.57 s** hit, LOSING CONTROL!, OUT OF CONTROL 3.
- **250.0 s** Kills Player A (+100 +250). **250.5 s** Into the sea; credited to ALBATROSS (probably a bot). Card: "TYPHOON · LEVEL 17".
- **253.06 s** Flying again; wallet +509 already banked. **256.55 s** TRIPLE SHOT for 10 s.
- **259.4–263.3 s** Hammers CRUISER COLOSSUS: turret, AA gun, SET AFIRE +104 +253; bombs dropped.
- **266.55 s** Triple Shot ends. **272.48 s** Combo ×13 pays +61 +150 (25%).
- **276.3 s** TAIL SHOT OFF on Player A; the bee sheds pieces. **279.9 s** GUNBOAT PIRANHA shoots down Player C.
- **281.17 s** One frame: SHIP DESTROYED — CRUISER COLOSSUS +420 +1 000, credited kill on Player A, "SKY PASS LEVEL 13".
- **288.85 s** Missile hit, 66%. **289.9 s** Into the sea; credited to JETNIK (probably a bot). **292.25 s** Flying again.
- **294.5 s** Credited kill on Player D from the last life, still inside the spawn bubble; PILOT KILL +25 +60.
- **297.7 s** Fastest moment: 1,044 km/h. **299.2 s** MID-AIR COLLISION! with CONDOR_SR, down to 47%. **300.5 s** "GIFT READY claim it in the hangar".
- **303.95 s** ASSIST on CONDOR_SR. **304.5 s** Crits Player A: TAIL SHOT OFF, ENGINE DESTROYED.
- **307.9 s** Flies into Player A's breaking wreck: kills them and dies. **309.95 s** Flying again.
- **313.0 s** First shot pops the bubble. **315.2–316.75 s** Chain of hits on CORSAIR_BEN; overheats.
- **326.77 s** Missile passes with the bee. **328.55 s** Kills CORSAIR_BEN (+44 +111). **330.0 s** Stung by a missile.
- **332.6 s** Combo ×7 pays +18 +46. **336.0 s** Player E breaks apart; ASSIST +21 +53.
- **337.8–341.3 s** Several homing missiles in turn; 95 → 64%. **340.1 s** Survival bonus.
- **345.2 s** "MOST WANTED: [Player A] 400". **345.6 s** Kills COMETWOLF (+43 +106), streak ×2.
- **348.4 s** PULL UP! in a dive. **349.95 s** Into the sea at ~1,010 km/h; credited to Player A. **351.65 s** Flying again (1.7 s).
- **355.55 s** Spawn bubble times out (never fired). **356.1 s** RAPID FIRE for 9 s. **363.7 s** x2 DAMAGE for 9 s.
- **367.52 s** "BOUNTY CLAIMED REDKESTREL_2 took [Player A]'s 600 bounty" (a bot).
- **371.1–371.84 s** Crit, SET AFIRE, kill on REDKESTREL_2; **376.0 s** combo ×6 pays +16 +41.
- **378.2–378.33 s** Two hits on Glue; missile warning from 739 m.
- **379.2–379.5 s** Crits Player C, their tumbling wreck rams Alan: both die ("You collided with another aircraft").
- **381.2–381.9 s** Opens and closes Roblox's menu (6 real accounts). **382.65 s** SORTIE RESULTS (+264 XP, +575 coins). **384.15 s** CONTINUE early jumps to totals.
- **384.86–385.68 s** Wallet replays 38,362 → 38,937.
- **386.6 s** Free Gifts: claims the 5-minute gift (+100); CLAIM becomes KEEP PLAYING; the card still says READY!
- **388.8 s** Crates: opens the Golden Fortress crate. **390.75 s** The counter already jumps to the prize. **393.86 s** Burst. **395.43 s** "RARE +2 040 COINS".
- **396.47 s** Closing the crate lands the Free Reward popup again. **398.06 s** CLAIM without joining: "Join the group first!"
- **400.5–401.75 s** Looks at the two Fortress crates; leaves them unopened.
- **403.6 s** Sky Pass level 13. **404.5 s** CLAIM ALL (2): +150 → 41,227. **405.2 s** Closes.
- **406.0–406.8 s** Roblox's menu, then chat; recording ends at 407.5 s.

## Appendix: measurements

The numbers behind the plain sentences above. Colours and sizes were measured on compressed video, so treat them as close, not exact.

### Colour codes

A colour code ("hex") is the six-character code design tools use for a colour.

| Colour | Rough hex | Mostly means | Where |
|---|---|---|---|
| Near-black navy | #12151C – #22272F | The "paper" every panel is made of | All popups, cards, flight boxes |
| Gold | text #F6CC50; buttons #D79926 → #B3711A; popup top line (2 px) about #F0CE60 | Money, prices, spending, Legendary, titles; also ranks, the FREE! label and combo-bonus rows | Coin counter, UNLOCK, BUY SPECIAL, SKIP DAY, GET PREMIUM, BUY |
| Green | buttons #2FB34F → #22963B; text #85D85C | Free, claim, done, ready, owned (and, as a slip, the Coin Shop's buy buttons) | CLAIM, CLAIM ALL, ACTIVATE, DONE, READY!, IN YOUR HANGAR |
| Red | button #A8131A → #7F0B12; text #E34540 | Fight and danger | TO BATTLE!, FORTRESS banner, boss bar, warnings, red badges, death |
| Light blue | #70B2E7 | XP | XP bars, XP numbers, the XP star |
| Bright cyan | text #11D8F8; ring #7FFFF8 | Big "go / you did it" flight words, the stage ring | ENEMY DOWN, TO BATTLE! in flight, SPAWN SHIELD |
| Purple / blue / magenta | #A96AE4 / #4DA3FF / #C840B6 | Epic / Rare / Admin | Card tags, frames, crate odds |
| Mid grey / dim grey | #A6AEB7 / #6A717A | Labels / locked or unimportant | SPEED, card names / LOCKED, "COINS" |
| Yellow pill, dark letters | #E6C74D | "Do this now" | READY!, CLAIM tags on pass cards |

### Letter heights

Measured from the top of the tallest letter to the bottom of the lowest, on a 1072-pixel-tall frame (close to 1080p). Our rule is at least 18 pixels.

| Words | Height | Our 18 px rule |
|---|---|---|
| ENEMY DOWN | about 48 px | meets |
| TO BATTLE! | 26 px | meets |
| "1 000" on a coin pack | 24 px | meets |
| Coin counter "28 170" | 23 px | meets |
| FREE REWARD READY! | 20 px | meets |
| "943 km/h" | 18 px | just meets |
| "SPEED" | 14 px | below |
| Card and pack names | 13 px | below |
| "LOCKED", "EPIC", "COINS" | 11 px | below |
| Side-tile timer "4:38" | 10 px | below |
| Flight labels (SPEED KM/H, INTEGRITY, ENGINES 4/4) | 9 px | below |
| Flight XP text | 8 px | below |

### Contrast

Contrast is how much brighter the words are than what's behind them: black on white is 21:1; our minimum is 4.5:1, or 3:1 for big bold words.

- **Pass:** white stat numbers 13.9:1; dark letters on yellow pills 10.7–11.1:1; TO BATTLE! 8.6:1; gold coin number 8.4:1; green "IN YOUR HANGAR" 8.0:1; grey "SPEED" 7.5:1; white on green buttons 3.0:1 (passes only because big and bold).
- **Below our minimum:** small grey sentences 3.9–4.1:1, purple "EPIC" 3.9:1, "LOCKED" 3.8:1, side-tile timer 3.4:1, "DRAG TO ROTATE" 3.0:1, flight SPEED KM/H and XP text 2.9 and 2.8:1, flight corner labels (8–11 px) about 2.8:1, "COINS" under the counter 2.7:1, "FREE-FOR-ALL · AIR ARCADE" on the sky 1.6:1, and red "CRITICAL HIT" over an orange wing about 1.5:1.

### Sound pitch and loudness

- **Pitch** is given in kHz: thousands of vibrations a second. A higher number is a higher note.
- **Kill ding:** about 7.25 kHz on the first two kills of a life (164.8 and 194.2 s; 328.6 and 345.7 s; 371.9 and 379.5 s) and about 7.68 kHz, one piano key higher, on the third (196.6 s).
- **Hit ticks** climb from about 4.0 to 4.7 kHz as hits chain [186.6–187.9 s].
- **Popup jingle:** the copies match 97–100%; it ends with a hard cut, about 37 dB quieter within 0.06 s.
- **Loudness** is in dB (decibels): 0 is the loudest a file can hold, and every −10 sounds about half as loud. Explosions about −12 to −16 dB on average (peaks near 0), the engine about −22, the jingle −22 to −26, other menu sounds about −32. One explosion was 9 dB louder in one ear [3.2–5.0 s].
- **Highest sounds:** nothing above 16 kHz anywhere; that's the recorder's compression, not a clue.
