# Beta roadmap

**Status:** approved by Alan 2026-12-05 (the bars and the Update 1 list: "yes to all"). Nothing built from it yet; every new
mechanic or number still gets its own go. Built on the
[earning direction and beta idea](../decisions/2026-12-05-earning-direction-and-beta-idea.md), the
[release backlog](RELEASE-BACKLOG.md) (codes like F9 are its rows) and STATE's open items. Back to [HOME](../HOME.md).

## The rule (Alan, 2026-12-05)
**What the game has today is the beta. Anything we've talked about adding that isn't built yet is Update 1.** The beta
"musts" are not new features; they are the bars the existing game has to meet before strangers see it: the first three
minutes right, everything working, prices that work and are fair, fair progression, enough content and enough
replayability, plus the telemetry to measure all of it.

## The beta is its own game (Alan, 2026-12-05)
The beta goes out as its own Roblox game with "Beta" in its name; if it gains traction it becomes the full game, if not it goes private and the full game is a new one ([two paths](../decisions/2026-12-07-beta-two-paths.md), Alan 2026-12-07; was: always a new game with fresh numbers)
(Roblox keeps numbers and saves per game). Beta players get a **beta tester reward** that carries into the full game,
with or without their saves copied across; a secret "old Roblox" skin is the idea for it
([backlog](RELEASE-BACKLOG.md) J1-J3). **Everything bought with Robux in the beta carries into the full game,** with equivalent value if an item changed
([decision](../decisions/2026-12-05-beta-own-game-robux-carry-over.md)); a purchase record readable from outside the
game is a beta must. Roblox's rules on a second copy checked 2026-12-07 ([findings](../research/BETA-SECOND-GAME-AND-ERASURE-2026-12-07.md)): allowed, but not two public copies side by side.

## 1. What the beta must have (bars, not features)
| Bar | What it means in practice | State |
|---|---|---|
| **First three minutes right** | The first visit, first take-off, first fold, first match, "What next?" | Built and approved; your phone check passed |
| **Everything working** | Your open Play checks in STATE (chests, map, emotes, trails, phone sizes); the full test suite; place saved; 60 FPS with 12 planes; the phone join fast enough (A7) | Suite 855/855 (2026-12-05). **60 FPS with 12 planes: passed** (slowest 5% under 18.5 ms, heaviest trails on all 12; [numbers](../systems/performance.md)); no script errors in a full match; fold cam and the map at the desk seen working in Play. Phone join 3-4 s (your phone, 2026-12-01; a cold join of the beta build is yours after publishing). Chest and mission screens seen working (a long goal under Claim! fixed); phone sizes checked; place saved v1482 (2026-12-05); the stats sheet steps away during the vote, every screen ([decision](../decisions/2026-12-05-phone-vote-hides-stats.md)). Place saved v1488 with it (2026-12-06). Boosters rebuilt since; place saved v1553 (2026-12-07) with their effects, sounds and the airstream; frame rate with all 12 boosting not measured (Alan: move on; [booster decision](../decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)). **Done** |
| **Prices that work** | The shop switched on; every product made on Roblox with a picture (F8, F9); Plus-member prices checked (F3); the skip-level products; a safety check of buying (Roblox's receipt-misuse check plus a Codex second opinion) | Built: all 388 products and 2 passes on Roblox (off sale; checked 2026-12-09, the 27 booster products renamed the same day on your go), the buying safety check, one switch for the whole shop (2026-12-09). **Live 2026-12-09 (your word)**: settings live, every product on sale. Left: your publish, then your publish and one real test buy ([shop live plan](SHOP-LIVE-PLAN.md)) |
| **Fair prices** | Paper earning cut to about 330 a match, treasure 2,000, refold, jar and refunds shrunk to match; an exact look is Robux only, chests or achievements for earning it ([decision](../decisions/2026-12-05-looks-robux-or-chests-emotes-earned.md)); emote earning waits for the beta's numbers | Done 2026-12-05: earning halved; look prices set (skins 49/199/599/999, trails 49/149/449) |
| **Fair progression** | Every player level reachable at a fair pace; the Eraser 22 → Pencil 40 gap looked at (D9) | Pacing test run on today's numbers 2026-12-07 (`python tools/pacing.py`) and put to Alan: at an hour a day level 22 on day 2, 40 on day 8, 50 on day 13, every part bought by day 44; levels 29-39 and 41-50 open nothing, but Paper spreads the buying (a new part at least every 3 days in the first four weeks). **Done (Alan 2026-12-07): leave today's numbers and measure in the beta** ([decision](../decisions/2026-12-07-fair-progression-measure-in-beta.md)) |
| **Enough content** | One map, the weapons and parts, 16 Common / 12 Rare / 5 Legendary / 2 Mythical skins with trails, the emotes | Your judgement: is it enough for a beta? |
| **Enough replayability** | Modes, daily Gift Calendar, Treasure Map, missions, tally marks, ranks, chests, friends' bonus | Built |
| **Telemetry** | The list below | Built: all four steps (2026-12-05 to 2026-12-06; [plan](TELEMETRY-PLAN.md)) |
| **Goes well, not just measures** (Alan 2026-12-07) | The combo chain with rising hit pitch; room liveliness; the starting Paper chest; come-back reminders; bots at the players' skill ([decision](../decisions/2026-12-07-before-the-beta-engagement.md)) | Built: the combo chain (2026-12-08), the welcome chest (OK'd 2026-12-07), come-back reminders (2026-12-07; the next-day note's id is in `config/economy.json` since then: on), bots at the players' skill (2026-12-08), room life (2026-12-09, both passes "looks good") |
| **Going public** | Store page (icon, pictures, title with "Beta", description: your rule, last), videos and pictures in the same pass; Roblox's maturity questionnaire (you, Creator Hub); ~~the aim-cheat recording (I2)~~, dropped 2026-12-13 ([decision](../decisions/2026-12-13-backlog-trim-and-graphics.md)) | [Store page note](STORE-PAGE-PLAN.md) written 2026-12-09, parked, and **taken up again by Alan 2026-12-15** ([decision](../decisions/2026-12-15-experience-page-starts-now.md)); uploading stays last. It found Roblox's rule that a new game opens to age-checked 16+ players only |

## 1b. The "what's next" list (Alan, 2026-12-09)
When Alan asks what's next or what else we can do, the answer comes from this list (store page, publishing and
balance aside). Strike items here as they are done.
**Agreed before the beta** (Alan 2026-12-12: all four are finished; checked against the code and history the same day)
1. ~~The Mythicals' own guns (H9)~~: done. All six Mythicals carry their own guns, shots and shot sounds
   (`config/skin-shapes.json` `gun`).
2. ~~The four new Legendaries (Rocket, Bumblebee, Mech, Pirate)~~: done, in the game.
3. ~~The beta tester reward (J2, J3)~~: [plan](BETA-TESTER-REWARD-PLAN.md). The time capsule is built (goals, welcome,
   the box at the desk, the Secret page and its card's count, the badge made on Roblox). **Next: a phone check of
   everything that came with it** (the welcome, the goal note, the Secret page, the box at the desk; Alan 2026-12-12),
   then a place save and publish on his go.
4. ~~The Missions screen redo~~: done (the Mission Planner, 2026-12-04 and 05).

**The small things, one by one, after the phone check (Alan 2026-12-12)**
5. ~~The daily gift opens by itself on a returning visit when one is waiting (A4)~~: built (the gift page opens once a
   day at the main menu; seen in Play 2026-12-12).
6. ~~The report card that counts up (C1-C5)~~: dropped by Alan 2026-12-09 ("we don't need to show what the points added up to be").
7. ~~Sound muffled while folded (H2)~~: done 2026-12-12 ([sound](../systems/sound-and-effects.md); Alan: "the muffle's good now").
8. ~~One short opening sound on every reward screen (H4)~~: done 2026-12-12, grown by Alan into an opening sound for everything that opens, by what it is made of ([sound](../systems/sound-and-effects.md); "it's good").
9. ~~Buttons say why they're greyed out (G3)~~: done 2026-12-12. Six OK'd by Alan ("looks good to me"); the phone's FIRE and BOOST words and the rare refusals built the same day, shown to him in pictures, his answer "ok lets move on" (he tried Refuse next himself: "it works") ([menus](../systems/menus-and-hud.md), Rules).
10. ~~Pop-ups pop in (G4)~~: done 2026-12-12 (Alan: "it looks good", "it does what it's supposed to"; applied to every dimmed pop-up: [menus](../systems/menus-and-hud.md), Rules).
11. ~~The plane shown changing after a Hangar change mid-match, so you can see when LAUNCH will work (B12; Alan 2026-12-11)~~: done 2026-12-13, "looks good, lets move on". Built 2026-12-12 (his pick: it presses flat into a sheet and springs up; LAUNCH greyed with "Folding..."); rebuilt twice on his notes (every change folds, from the plane you left, once you are at the desk; off-white card). His quick-folds version (beats agreed 2026-12-13) and then his printed paper (the sheet wears the new skin's colours and folds into the plane) built the same day, seen in Play on film, then watched by him ([decision](../decisions/2026-12-13-refold-you-can-watch.md), [desks](../systems/desks-and-service.md)).
12. ~~The kill feed marks your own rows: your fold, your death, your assist (B5)~~: done 2026-12-13 ("looks good to me move on"). Told to him in plain words 2026-12-13 as the three colours only (gold fold, red death, blue assist), no plane pictures; he did not answer the scope either time and said "lets move on" after item 11: Claude reads that as a go for the three colours, his to reverse. Built 2026-12-13 ([menus](../systems/menus-and-hud.md)).
13. ~~A check that a crash right after a hit always credits the hitter (B4)~~: done 2026-12-13. The game already did it (the last pilot to hit you in the 15 s before you go down gets the fold, crash or out of bounds); a test in `tests/unit/RoundRuntime.spec.luau` now guards it. Nothing changed on screen.
14. ~~**Before beta, show the Prestige warning on Robux part purchases** (Alan, 2026-12-12).~~ Done: Alan, "the Prestige Note is good" ([decision](../decisions/2026-12-13-backlog-trim-and-graphics.md)). Claude, put it beside
    the purchase action before the Roblox prompt, including Hangar, Shop and any fold offer. Use the actual part
    level. Suggested copy for a skip is "You own this part forever. After Prestige, reach Level 20 to use it again
    for free. Only the level skip expires." Omit the skip sentence when no skip is being sold. Keep the part price
    and optional skip price separate. Check the longest wording on phone and PC, plus an at-level purchase.
    Record which purchases received the warning. Keep the [part ownership rule](../decisions/2026-12-05-hangar-buy-row-and-skip-level-price.md)
    separate from the skip. Do not enable Prestige, change prices or change existing players' access in this task.
    **Built 2026-12-13** as a note that pops up before the buy box (his call: too wordy for a line), on every Robux
    part button; waiting on his look ([decision](../decisions/2026-12-05-hangar-buy-row-and-skip-level-price.md)).
15. ~~A better-looking game (Alan 2026-12-13)~~: done 2026-12-14, the one match look ("it looks good", "Good now"); saved and published by him. Was: the approved classroom-city picture pushed further, menus unchanged;
    first a light-only test (Realistic in place of Soft), then materials on the Dragon, the plain plane, the rug and a
    cardboard building ([decision](../decisions/2026-12-13-backlog-trim-and-graphics.md)).

**First Fold checked and loaded (2026-12-15, late):** every script matches the repo, tests 977, muted Play. **Safe for Alan to publish.**
Then: his phone and playtest notes, then the page pictures from the real game. Not looked at: the chest prize list at phone size.

**Open now (checked against the code and history 2026-12-15)**
16. ~~Phones: the one-time standings tip and the small "Tap for standings" paper~~: built 2026-12-15, pictures to Alan
    the same day, his look next ([decision](../decisions/2026-12-14-phone-gaps-order-standings-paper.md)).
17. ~~The Paper count in the top right of Customize (same decision, spot A)~~: built 2026-12-15, his look next.
18. ~~The phone aim guide~~ (Alan, 2026-12-15: "the aim guide is good now"; commit 325d4774e): stay on one plane when several overlap (Alan's idea), and a thumb tip that shows until it is
    learned: built 2026-12-15 ([decision](../decisions/2026-12-15-aim-guide-hooks-one-plane.md)). The tip is on. **The hook is off: it
    would not let go of a plane in Play;** the likely fix is in the decision note.
22. ~~Players meeting each other~~: all built by 2026-12-17 (bonuses, Most Wanted, rivals, voice and mutes, bounties, challenges,
    reactions, clap and paper balls; [plan](PLAYER-INTERACTION-PLAN.md)). **Left:** Alan's save and publish, then a live test with
    two real players.
19. ~~The boxes around the abacus hall's beads (H11)~~: fixed 2026-12-17 (the town's edge lines drew the block under each round bead: `TownLines`).
20. **Speed fixes 2 to 4 of the seven ranked ones: live since 2026-12-21 (version 2360)** ([results](../systems/performance.md), [the list](../research/WHERE-A-FRAME-GOES-2026-12-21.md)); left: the worst room's slowest moments, 6 (tiny shadows), 7 (SLIM on a copy). **The two 12-plane runs: done 2026-12-20** ([numbers](../systems/performance.md)). A normal room passes easily (130 a second, slowest 5% over 11.4 ms). All 12 in the Dragon and Pixel Burst: 11 a second. Three planes in heavy trails: 55.
    **The heavy trails are fixed the same evening:** three of them in a room 119 (was 55), all 12 in the worst 46 (was 11), same look. **Next (Alan, 23:30):** deep research into how the engine works and what holds our frames back, the whole game, then more fixes ([60 is the floor](../decisions/2026-12-20-sixty-frames-is-the-floor.md)). **Yours:** a look at the trails in flight; a publish; one run on your phone.
23. ~~Animations for the repair and the refuel~~ (B14; Alan 2026-12-17: wanted before the beta): **done, "they're good" (Alan, the same day, on the video).** **His yes to these beats the same day ("build both with those beats").** **Working in First Fold since 2026-12-17** (`DeskCare.luau`; PC, phone, all 16 whole-shape skins):
    - Repair (3 s): the plane stays on the desk; a strip of tape slaps onto the left wing, one onto the right, one across the body, the plane dipping at each; a
      little shake at the end. The tape stays on until LAUNCH.
    - Refuel (2 s): crayon wind lines curl up under the wings; the plane floats up off the desk, wobbles, and settles as the lines fade. Nothing stays.
24. ~~The backpack's Later closes the whole thing~~ (Alan 2026-12-17: "I have to click later for all of them. It's really annoying"): done the same day;
    one Later closed 13 cards in Play. The arrows still go through them.
- ~~The five page pictures~~: done (Alan 2026-12-17, "we already done those"): the approved ones are the ones.
21. ~~Tiny chest chances with more digits~~ ([why](CONTENT-RATING-ANSWERS.md#small-fixes-before-going-public)): loaded 2026-12-15 and seen on the
    prize list on a PC (0.0016667% takes 91 of its 151 pixels).
- ~~The day-7 chest drawn bigger on the Gift Calendar (E7)~~: dropped by Alan 2026-12-12 ("we don't need to do 9").
- ~~A better FIRST FOLD! stamp (A9)~~: dropped by Alan 2026-12-12 ("I said it was fine").

**Before going public (list put to Alan 2026-12-19, checked against the code that day; he picked the lessons first, then 26, 27, 28 in that order)**
25. ~~Every Training lesson played and its stale steps fixed~~: done 2026-12-19, five faults ([note](../playtests/2026-12-19-training-lessons-check.md)); Combat School's later steps and phone sizes not replayed.
30. **Next, before 27 and 28 (Alan 2026-12-19): the shop redone along the lines of the Steam version's new look**, not a copy ([decision](../decisions/2026-12-19-roblox-shop-follows-the-steam-look.md)). He said yes to the list the same day; **built and checked in Studio**, his look 2026-12-19: "Looks good"; pictures uploaded and published the same evening; the seven weekly deals on sale and switched on, live after his next publish ([where it stands](../systems/economy-and-shop.md#the-shop-screen-and-its-weekly-deals-2026-12-19)).
31. ~~Boosts you get are kept, and you choose when each one starts~~: **built 2026-12-19 on his yes** ([decision](../decisions/2026-12-19-boosts-wait-until-you-use-them.md), [how](../systems/economy-and-shop.md#boosts-you-keep-2026-12-19)); checked in Studio on a PC and a phone; his look owed.
26. Mine, open: ~~the desk and match screens at 1366 x 768~~ (done 2026-12-19, [note](../playtests/2026-12-19-laptop-size-screens.md)); ~~the checks the showroom session left~~ (done 2026-12-19, [note](../playtests/2026-12-19-showroom-leftover-checks.md)); the frame rate (20), put off by Alan 2026-12-19 to the first thing on another day.
27. Alan's looks owed: the first-buy Paper pack cards, the first visit's new order, the four tips, the backpack on a new level.
28. To open: ~~save, publish and restart the servers~~ (2312, 2026-12-20, 03:54); his own real save, two real players and two mics; ~~the rating questionnaire~~ (sent by him 2026-12-20: [Mild](CONTENT-RATING-ANSWERS.md)); ~~the page~~ (done 2026-12-20, all but the video, [store page plan](STORE-PAGE-PLAN.md)). The game is now called "Fly, Fight, Paper Plane Dogfights [BETA]" on Roblox and in Studio's list: it is the same First Fold, place 132768925825316; public, then the Street Race video.
29. **Alan's next four (2026-12-19, 21:00; he isn't publishing yet):**
    - ~~**A group or not**~~: settled 2026-12-19, it stays on his account ([decision](../decisions/2026-12-19-game-stays-on-alans-account.md)).
    - ~~**A bug report button**~~: **Feedback**, built 2026-12-19 and checked in Play ([how it works](BUG-REPORT-PLAN.md)); published and the first live report read 2026-12-20; the key's delete for `BugReports` and the daily job wait until the game is launched (Alan 2026-12-20).
    - **Telemetry:** "make sure all our custom telemetry is set up so we can read the players data to improve the game": every record in the [plan](TELEMETRY-PLAN.md) seen arriving from the live game, then read with `tools/read_telemetry.py`. **2026-12-19: 52 of 64 have arrived** and can be read ([which, and how to set off the rest](TELEMETRY-PLAN.md#seen-arriving-from-the-live-game-read-2026-12-19-the-last-30-days)); asked again two days after his publish.
    - **"The survey or review, whatever it is":** taken to be Roblox's content rating form; [the answers are written](CONTENT-RATING-ANSWERS.md), he fills it in.
    - Also open: the marketing plan's answers.
32. **Phones (Alan, 2026-12-19, evening):** (a) the Hangar's loadout and preset button moves: on some phones it sits behind Roblox's own chat and mic icons and is hard to tap; (b) a look at how the writing sits on several phone sizes, with words wrapping onto a second line where they run off their paper. **2026-12-19, night, found with a sweep of every menu at a Samsung A06's size:** (1) the Loadouts and Presets papers sat in Roblox's own button row on every phone: they now slide right, clear of its last button (`HangarStage`), and **every tap area in that room sat a notch's width left of what it's for, so on an iPhone the left half of Presets pressed Loadouts** (fixed 2026-12-20, seen drawn over the room); (2) **the new shop's Back was behind Roblox's buttons, so a phone player couldn't leave the shop**, and its pages' top row was too: both start under them now; (3) **a tap on Shop opened Missions, and Emotes opened Rewards**: tap areas no longer reach over a neighbour (`PaperUI.tapArea`; seen fixed for Shop). **2026-12-20: every menu, the Hangar, the desk and the pause page seen at a Samsung A06's and an iPhone 16's size, and the Hangar by mouse on a PC**; also fixed: the Chests page's "0 earned" lay on its card's torn edge and its odds were 11 points (14 now), a tap on the middle loadouts' names grabbed the floating plane, and the red X in Settings and Missions had a tap area no bigger than itself. **His own phone, 2026-12-20: "it plays well"**; the mechanic's sign now counts as him and the Hangar's Back sits in the right corner, and every button on every screen was pressed like a player would, on PC and phone size ([what was found and fixed](../playtests/2026-12-20-alan-on-his-phone.md)). Left: the emote shop's card names and prices are 10 to 11 points on a small phone, which is as big as the painted boards allow (zooming the room in pushes the left board's heading under Roblox's icons); bigger means repainting the boards wider, one upload, Alan's call.
33. **A playtester's four notes (2026-12-19, [note](../playtests/2026-12-19-a-testers-four-notes.md)):** parts you don't own without stats, Move buttons behind the main menu, ceiling tiles (Alan: "That's a good idea"), and a freeze that ends in "Your plane wobbled and got straightened out" (the server putting the plane back; cause not found). The first three are **done and checked in Play 2026-12-19**; the freeze waits for his answers and for the new `PutBack` record from the live game.
35. **After the launch (Alan, 2026-12-22):**
    - **First: new players crash and leave.** 23 of the first 29 strangers crashed in their first match and 25 left before it ended ([the numbers](../playtests/2026-12-22-the-first-strangers.md)). Cause found the same evening (one touch steeper than 25 degrees ends a full-health plane, and something solid is about 9 s away in every direction); the fix, [beginner rooms that forgive walls](../decisions/2026-12-22-beginner-rooms-forgive-walls.md), is built, "feels right" to him, and waits for the publish.
    - **Plane into plane, another look:** "we have a very unreliable collision system right now". The last try was [rolled back](../decisions/2026-12-04-plane-collisions-rolled-back.md) on 2026-12-04: read why first. **The [plan](PLANE-COLLISION-PLAN.md) is written (2026-12-22, second version: ramming must work on players, and a ram weapon may come later) and has his go; step 1 is measured, step 2 (you against bots) is built, off in the public game, and waits for him to fly it.**
    - **Bots with the Stubby Crayon "seem a little too powerful".** Start from the live and bot match records (wins and hits for that gun, bots against people), before any number moves.
    - ~~The voice question~~: removed the same day at his yes, before the launch publish; the switch stays in Settings > Sound, on ([voice](../systems/modes-and-scoring.md#voice)).
    - ~~**Leaving a match early must still update your profile**~~ (Alan, 2026-12-22, evening: "someone got two kills then left early and the profile didn't update it"): **built and checked in Play 2026-12-22, waits for his publish** ([saving](../systems/saving.md#leaving-a-match-early)).
    - ~~**A second, private copy of the game to test updates on real Roblox**~~ (Alan, 2026-12-22): **made the same day, FFP Test** ([decision](../decisions/2026-12-22-private-test-game.md)); he plays it next.
    - **Built 2026-12-23, not published ([the rule](../systems/modes-and-scoring.md); since the same day the streak and the desk are kept too): Going to the menu must not count as leaving the match (Alan, 2026-12-22, evening; talked through, put here by him, after the collisions):** "they're technically still in the match". Today one trip to the menu, even if you come straight back, costs the finish bonus (45 Paper, 120 XP), any chance to win, missions and the pilot rating for that match (`forfeited` in `src/server/MatchService.luau`), and the pop-up names only the life and streak. The new rule he read: the plane leaves the sky and that streak ends; come back before the end and you carry on with full bonuses and a chance to win; still in the menu at the end, the match counts if you flew enough (today's 2 minutes and 3 real actions) but you can't win it; quit Roblox and you keep kills and earned Paper, not the finish bonus. The button says "Go to menu" and the pop-up goes. Change with it: the withdrawal lines on [economy and shop](../systems/economy-and-shop.md) and [modes and scoring](../systems/modes-and-scoring.md).
    - **Built 2026-12-23, not published (a Shop strip on the escape menu, a market stall in the hangar that shows the Featured looks; Alan let the picture go: "you can do H without me"): more ways into the shop (Alan, 2026-12-22, evening):** a Shop button on the escape menu, and one in the hangar as a thing you can press: "shouldn't we add buy moments in as many places as we can?" Today the shop has a button on the main menu only; in a match you reach it just by a side door ("Get Paper" and "Get" in the Hangar and Boosts). A short plan with a picture for his OK first. Look at: the plane keeps flying while the escape menu is open, so at the desk is the safer moment; the shop steps are already counted, so note which door each visit came through.
    - **The Dragon skin made again,** "since Opus 5.6 came out". Not said yet: what about today's Dragon he wants changed. He had more ideas that slipped his mind; ask.
36. **Hits you can feel, a quick launch, planes that right themselves (Alan, 2026-12-22; a and c mostly built 2026-12-23, not published).** Every rule and his words: [the plan](HITS-AND-UPRIGHT-PLAN.md). After the easier beginner bots are live;
    the order is Claude's proposal, one or two to a publish so the new players' numbers show which one helped:
    - **a. Quick launch after going down (the two buttons, the three new gun sets and the how-to-fly lines built 2026-12-23, live since version 2441; the pop-up and the paint built the same day, not published):** two buttons, Launch (Space) or hangar, in every room. With it, one presets pop-up for new players, shown once, and all six presets painted in Common skins that suit them, each with a line on how to fly it, and new guns for three of them: Striker a Popper and a Pellet, Scout 3 Rubber Bands, Marksman 2 Paperclips and a Pellet (the bots keep today's). On the same screen, once, the [one-tap question](BUG-REPORT-PLAN.md) ("What's bugging you?"), the second time a new player goes down.
    - **b. The hit (built 2026-12-24, not published; the sound goes by the plane that is hit, his ruling):** that weapon's shot landing, then paper tearing; a red X; phones buzz, with a switch. The Pellet first; he picks the sounds by ear.
    - **c. Staying upright (built 2026-12-23, not published):** half a second upside down rolls the plane level, loops left alone, a switch in Settings; he sets the feel in FFP Test.
    - **d. Paper bites (built 2026-12-24, not published; every plane and painted skin, no uploads):** one for every tenth of health, at random spots; the 16 big skins too, and the desk repair puts the pieces back.
37. **Easier aim (Alan, 2026-12-23; built the same day, not published).** Point at the plane and the game works out the lead; a strong guide for new players on phones and tablets that eases off with their takedowns; a light one on PC, with a switch. Leaving one plane for another has to work first. [The plan](EASY-AIM-PLAN.md).
38. **The welcome chest at a new player's first takedown (Alan, 2026-12-23; built the same day, not published),** not at the end of the first match; opened the next time they are down. [How and why](BEGINNER-WINS-PLAN.md#a-first-reward-that-comes-sooner-agreed-2026-12-23-on-the-backlog-not-built).
39. **The first loop (Alan, 2026-12-23: "we need to work on that next"):** win, get a weapon, put it on, in the first two minutes. Built 2026-12-23, not published: the arrows, the bar, the drop-down and Put it on. [Numbers and plan](FIRST-LOOP-PLAN.md).
34. ~~**A good ceiling texture, with Astra**~~: **picked and uploaded 2026-12-19** (Alan: "go with the real 2 x 4 size and upload it"): lay-in panels of 2 x 4 feet by the desks' size, thin white strips, pinholes that show up close ([how it was made](../../.planning/ceiling/NOTES.md), [classroom](../world/classroom.md)). Both pictures approved by Roblox. Left: seen in Play with the uploaded pictures, then his publish.
- **Moving the game to a group: before Update 1, after the 0.5 event** (Alan, 2026-12-31; [decision](../decisions/2026-12-19-game-stays-on-alans-account.md); read 2026-12-19, Roblox's page again 2026-12-31). The group CatNap Games, LLC and the game belong to the same account of his, so the move gives nothing away and the account conditions stay the same.
    - **[Roblox's page](https://create.roblox.com/docs/projects/game-ownership-transfer):** ids and address stay; the game goes private and its servers close until it is released again; up to 24 hours of weaker discovery; 30 days before another move. [It can't go back to a person](https://devforum.roblox.com/t/feedback-on-experience-ownership-transfer/4316500).
    - **Saves, products, badges:** they come along, by Roblox staff in [the announcement's thread](https://devforum.roblox.com/t/transfer-experiences-to-groups-track-group-activity/3299360) (posts 36 and 68); the docs page doesn't say. Old sales stay with the old owner, new ones go to the group's funds, which he pays out to himself.
    - **The 100-player count:** no Roblox page says. It starts only once the game is public, so a move before that has nothing to lose.
    - **What would break until fixed:** the emotes' animations (Roblox wants them [made under the group](https://create.roblox.com/docs/animation/editor)); the moving skins, whose meshes we reshape while the game runs (they must be [owned by or shared with the game's owner](https://create.roblox.com/docs/reference/engine/classes/EditableMesh)); his own Dev menu live (`ServiceRules.devAllowed` knows only a person as owner); `tools/upload_texture.py` uploads to a person. The testers' Play access may need setting again. Try a private copy under the group first.
- Dropped: "the four small shared hangars" (a line in a handoff of 2026-12-18 that nothing explains; Alan 2026-12-19: "I don't even know what the 4 small shared hangers are").

Known bugs alongside: ~~the Shark's fin through walls~~ (left as it is: Alan 2026-12-13, "it's fine if it goes through walls"); ~~**the shake**~~ (found and fixed 2026-12-13: Roblox stepped slow planes' physics at 60 a second; Workspace physics stepping set to Fixed, 240; [flight](../systems/flight.md); Fixed confirmed in the place's Properties by Alan 2026-12-13) (not only the Toilet Roll: Alan 2026-12-12, it
"happens sometimes with anything", usually the Cardboard body or the Toilet Roll, the slow planes, and sometimes when
his PC is under load; tried several times, source never found; his guess: the camera moving too fast for a slow
plane, or a slow frame rate or high ping). Settled: no BOT tag, voice chat on
([decision](../decisions/2026-12-09-no-bot-tag-voice-chat-on.md)); the respawn wait stays 4 s (until the quick launch, 36a), balance waits for the
beta's numbers, the content is enough for the beta ([decision](../decisions/2026-12-12-before-the-beta-rulings.md)).

### The open list, least effort first (agreed 2026-12-23)
**The order now (Alan, 2026-12-30): slow phones (row 45), then the Crash Course in Fan Circle and beginner rooms of at most 6 (rows 15 and 43), then the slow heal (row 44).** The small maps other than Fan Circle wait for the 0.5 update.

**What gets built first now (Alan, 2026-12-26: "Yes, that order"), before the other open rows below.** It starts where new players quit most ([numbers](../playtests/2026-12-24-paid-testers-second-campaign.md#when-do-new-players-leave-alans-question-2026-12-26)):
1. **Going down:** the payout (row 39) and the moving Launch button (row 36), one screen, built together.
2. **Help near walls** (row 25).
3. **The hand that shows steering and shooting** (row 36).
4. **Closing the report card** (row 38).
5. **The break in your Hangar,** in every room (row 37).

Then the rest of row 36: pictures on the buttons and bars, the little ladder, the first desk, the Crash Course.

Alan: "order the backlog in a way that we do things that make sense from least effort to greatest ... get this all done tonight and publish it". **His yes to the list and tonight's cut: "Yes, that list".** **Who builds it:** the main session, once its frame-rate work is done (Alan, same night). If time runs short, row 5 goes before row 7. Sizes are Claude's own building and checking, judged by how long
the last ones took (the beginner bots 40 minutes, his three notes of 2026-12-22 about 25, the first phone aim guide an hour and then five rounds with him). His looks come on top.

**The order changed the same morning (Alan, 2026-12-23, about 05:10):** first [the new first minute](../decisions/2026-12-23-the-first-sixty-seconds.md) (about 45 min), then rows 6, 7, 5, 4, and 2 with 3. Row 1 is live (2433), row 14 too (light mode, on test with half of the slow players).

**Where it stands (2026-12-23, 08:45):** rows 1 to 7 are built and in FFP Test (version 79) and in First Fold's window; the public game is still 2433 and has only row 1. Rows 8 to 13 and 15 to 18 are not built; row 14 is on test (light mode).

| # | What | Size | Tonight? |
|---|---|---|---|
| 1 | Easier beginner bots and his three notes (ring, aim mark, flat Pellet) | built; he tries FFP Test, then publishes | yes |
| 2 | New guns for the Striker, Scout and Marksman presets (36a) | about 15 min | yes |
| 3 | How-to-fly lines on the presets (36a) | about 20 min | yes |
| 4 | Staying upright (36c) | about 30 min, then his feel | yes |
| 5 | Welcome chest at the first takedown (38) | about 40 min | yes |
| 6 | Quick launch, two buttons (36a) | about 50 min | yes |
| 7 | Easier aim (37) | an hour or more, then his feel on a phone; the one that can overrun | yes |
| 8 | The Stubby Crayon bots: read the records first (35) | about 20 min | after |
| 9 | The one-tap question (36a) | about 40 min | after |
| 10 | **Built 2026-12-23, not published:** Shop buttons on the escape menu and in the hangar (35) | about an hour; a picture for his OK first | after |
| 11 | **Built 2026-12-23, not published:** Going to the menu doesn't count as leaving (35) | about an hour | after |
| 12 | **Built 2026-12-23, not published:** Presets pop-up and the painted presets (36a) | 1 to 2 hours; new photos | after |
| 13 | The new hit (36b): built 2026-12-24; left: his pick by ear, then a landing for each gun if he wants it | an hour after his pick | after |
| 14 | More frames on weak devices ([numbers](../decisions/2026-12-22-weak-devices-may-look-plainer.md)) | not sized | after |
| 15 | **Beginner rooms open to other beginners, who fight each other** (Alan, 2026-12-29: "allow people who are in beginner matches to face other beginners"; before: one team against the bots) ([decision and how it was built](../decisions/2026-12-29-beginners-face-each-other.md)) | large; needs a live test with people | built 2026-12-30, not published; two real people in a room not tried yet |
| 16 | Paper bites (36d): built 2026-12-24, big skins and desk repair too | done | after |
| 17 | Two real players ramming (35) | large; needs two people | after |
| 18 | The Dragon again (35) | large | after |
| 19 | Earnaldo's tracker, paid testers only ([how](../decisions/2026-12-24-earnaldo-tracker-testers-only.md)) | live since 2026-12-24, 18:06 (2503). The second paid campaign (200 sessions) is paused from midnight to 10 AM, by a scheduled job on Alan's PC | done |
| 20 | Smoother stick on phones and tablets: only the small thumb pushes change, the flying doesn't ([the trial](../decisions/2026-12-24-smoother-stick-same-flying.md)) | about 20 min for the button, then his feel on a phone | after |
| 21 | **Done, live since version 2509 (2026-12-25): bots ram like people.** The weaker bot turns away early, the stronger one mostly holds its line, about even its character decides ([his words and the rule](../decisions/2026-12-25-bots-ram-by-their-health.md), [measured](../systems/bots.md)) | done | live |
| 22 | **Done, live since version 2506 (2026-12-25).** The level-up backpack got stuck for a paid tester at level 5: the last bit of the zip curves down, so a drag straight across or along our own arrow stopped just short and the bag never opened; and the beta welcome opened on top of it ([cause and fix](../playtests/2026-12-24-paid-testers-second-campaign.md#the-stuck-backpack-found-and-mended-2026-12-25)) | done | live |
| 23 | **Arrows only for who is shooting you (Alan's idea, 2026-12-26; he said yes to the rule below the same day).** His words: "the arrows are confusing ... the arrow should only pop up if you're being shot at and it's pointing to the person that's shooting at you, not just all the enemies". Today (`FlightHUD`): up to 4 orange arrows at the nearest enemies off screen within 800 studs, shooting or not, and a red one at who is locking on; a hit on you flashes a small red bar for 0.9 s that doesn't follow the shooter (`CombatEffects`, `incoming`). The rule: no orange arrows; one big red arrow follows whoever hit you until 3 s after their last hit; the lock-on arrow stays; one quiet arrow to the nearest enemy only when none is on screen, so a new player still finds a fight Both testers asked about the arrows said they don't help ([answers](../playtests/2026-12-24-paid-testers-second-campaign.md)) | not sized | built 2026-12-26 (`6d5e5bb87`), live since 2515 |
| 24 | **Enemy planes easier to see (Alan, 2026-12-26: "maybe we could make the enemies more visible").** 6 of 193 and 2 of 130 paid testers named it. Today: a thin orange outline and a small mark. To look at: a light tint over far planes, gone up close so skins still show. Pictures side by side first | not sized | after 23 |
| 25 | **Help near walls for new players (Alan, 2026-12-26: "we could do the help near the walls thing, but it would definitely need to fade").** Just before a wall, the ceiling, the floor or a building, the plane turns itself gently away. Fades to nothing as they get better, like the aim help; crashing stays real. Why: 69% of the times people went down since 2026-12-25 were crashes. It can use the lessons' nudge (`FlightRules.herd`). He doubts it answers the "controls" complaints **Live since 2515 (2026-12-27); not enough yet:** new players crash 0.58 times a minute of flying, before 0.72 (0.87 without paid testers), and 80% of the times they go down are still crashes ([numbers](REAL-OPPONENTS-PLAN.md)) | not sized | live; look again |
| 26 | **Auto-fire always on for phones and tablets, and say how to turn it off; with two weapons each shoots when its own shots land, both when the marks cross; the lock moves when you steer it to the other mark ([Alan, 2026-12-26](../decisions/2026-12-26-auto-fire-always-on-shoots-what-lands.md)).** The phone Crash Course teaches switching targets and weapons. [What exists and what changes](EASY-AIM-PLAN.md#auto-fire-on-for-everybody-2026-12-26) | not sized | built 2026-12-26 (`6d5e5bb87`), live since 2515 |
| 27 | **The Boost bar shows its key (Alan, 2026-12-26: "It needs to say shift").** On a PC the weapon rows show the mouse button, the Boost bar shows nothing (`FlightHUD`, `bar`). It must show the player's own key if they changed it (`Options.keyName`). Doesn't explain the complaints from first matches: the first plane has no Boost, and 0 of 50 new PC players could use it | small | built 2026-12-26 (`6d5e5bb87`), live since 2515 |
| 28 | **The game in the player's language (from Alan's guess, 2026-12-26: "a lot of our UI assets are not in English").** 40% of players don't have Roblox set to English (Spanish 15%, Arabic 6%, Portuguese 6%, Indonesian and Thai 2.5% each). Roblox has translated the page and the shop's products, but its list of in-game words is empty, and pictures with painted words are left out. The Steam game has 4,538 lines each in Spanish, Portuguese, Russian and Chinese (made by AI, not checked by a native speaker) that could be loaded into Roblox. First: see which lines match, and whether longer words fit their paper. Loading them needs his go. **Pictures (Alan, 2026-12-26):** one copy with the words taken out, and real text on it that Roblox can translate; English players keep today's pictures. Of the 41 with painted words about 19 are menus, the rest classroom posters and town signs. Load time stays about the same: a player gets either the English picture or the blank one, never both, if the loading list picks by language. New pictures need uploads, so his go. Roblox's own picture translator (free, beta, 7 languages, no Arabic or Thai) is the other way: no refusing or replacing a bad one. To check: letters our crayon font doesn't have (Arabic, Thai, Russian) ([Agreed, 2026-12-26](../decisions/2026-12-26-crash-course-offer-and-languages.md): words first, then pictures) | not sized | agreed; uploads need his go |
| 29 | **A Crash Course button after going down a second time without a takedown; whoever says no is still asked after the match ([Alan, 2026-12-26](../decisions/2026-12-26-crash-course-offer-and-languages.md)).** Not on joining | small | built 2026-12-26 (`6d5e5bb87`), live since 2515 |
| 30 | **Two small bugs a code check found (2026-12-26, read in the code, not seen in Play).** 1: Airspace Control's yellow arrow to the zone should hide while the zone is on screen and never does (`FlightHUD.luau:687`: `a and f()` keeps only the first answer, so `goalSeen` is always empty; since 2026-10-14). It adds to "the arrows are confusing" (row 23). 2: a plane refused for its two weapon types gets the general message instead of the one that says why (`HangarService.luau:285`, the same slip). When mended, take their lines out of `KNOWN` in `tools/check_code.py` | small | built 2026-12-26 (`6d5e5bb87`), live since 2515 |
| 31 | **Done (2026-12-26): a code check runs before every commit** ([tools](../workshop/tools.md), `tools/check_code.py`; Alan: "add it to our rotation"). The check that found the bugs of row 30 is `luau-analyze`, which we already had, not selene from the video | done | in use |
| 32 | **Health, Lift and Boost bars change the instant their number does** (Alan, 2026-12-26: these "have to be instant", redrawn only "whenever something changes"). Today the flight screen looks 10 times a second, so a hit can show up to 0.1 s late. Each bar listens for its own number instead (`GetAttributeChangedSignal` on `Health`, `MaxHealth`, `Lift`, `Boost`) and redraws only itself, on PC and phone. Build it on top of the `part-upgrades` branch, whose `FlightHUD.luau` already rewrites only what changed. Mostly for the feel; the frame gain is tiny. Check: get hit, and the bar moves on the same frame the health does | small | built 2026-12-26 (`6d5e5bb87`), live since 2515 |
| 33 | **Find out where a phone's time goes, before more speed fixes** (Alan, 2026-12-26). The match record also keeps, for each device, the middle and the slowest 5% of: Roblox's own timings (`Stats.FrameTime`, `RenderCPUFrameTime`, `RenderGPUFrameTime`, `PhysicsStepTime`; [open to ordinary scripts](https://create.roblox.com/docs/reference/engine/classes/Stats), whether they read right on a phone isn't written anywhere) and the time our own scripts take. Nothing shows on screen. First FFP Test and **one normal match on Alan's iPhone 12 Pro Max**, set beside the same on his PC; then it goes out with the next normal publish and waits for the next testers or ad (about 10 slow phones are enough; on 2026-12-26 only 2 came in 8 hours). Why: by the PC's numbers a phone like a 2018 iPhone should need about 10 ms a frame, real ones take about 24 ([performance](../systems/performance.md)). The speed fixes already built don't wait for it | small | built 2026-12-26 (`6d5e5bb87`), live since 2515 |
| 34 | **"Presets" becomes "Ready-made planes" (Alan, 2026-12-26: "not call them presets").** Testers look for new planes in the Hangar and don't find our six, which stand behind a tab called Presets. Change the words everywhere a player reads them: the Hangar's tab and page title (`HangarShowroom.luau`), the desk's tab (`DeskHangar.luau`), the level-up note "Hangar, then Presets" (`MatchNotices.luau`), and any lesson that names it. Check that the longer words fit their paper on PC and phone. Only the words; how they work stays | small | built 2026-12-26 (`6d5e5bb87`), live since 2515 |
| 35 | **A way out of the vents (Alan, 2026-12-26: "I don't know really what to do about that"; the idea below is Claude's, he said yes to it the same day).** Counted since 2026-12-25: 274 of 4,068 times players went down were in the ducts (7%), 199 of 1,414 visits at least once, 112 of 894 new players; nearly all by hitting a wall, the floor, the roof or a fan, only 8 by another plane. So they don't fly round for ever: they crash. Agreed: after about 6 seconds inside, one green arrow with "Way out" points to the next turn on the way to the nearest of the four vents (along the rooms and links of `world.ducts`, never through a wall), gone once you are out; nobody else sees it. The ducts stay as they are. A tester's plane also shook at one spot up there; perhaps the beginner rooms' bounce from wall to wall, not reproduced: look at it in the same job. Row 25's help near walls should work in the ducts too | not sized | built 2026-12-26 (`6d5e5bb87`), live since 2515 |
| 36 | **Learnable with every word covered up (Alan, 2026-12-26: "They don't actually read anything").** A hand shows tap, hold and drag on the real thing; the phone's buttons and the three bars get pictures; a tiny ladder at the top shows your place; the words stay beside them. Order: the screen after going down, then steering and shooting, then the desk, the bars and the Crash Course. First the test: the first two minutes with the words hidden, shown to a fresh judge. [The rule, the list and the test](../decisions/2026-12-26-learnable-with-the-words-covered.md) | not sized | built 2026-12-26 on `part-upgrades`, live in FFP Test 196, not in the public game |
| 37 | **The break in your Hangar comes early, in every room (Alan, 2026-12-26).** After the winners you are in your Hangar: no vote, a big Launch button. The only real player starts the next match by pressing it; with more, when all have pressed or after 30 s. Whoever uses the Hangar stays there. No balloons (Alan, the same day). [The whole plan and what's open](../decisions/2026-12-26-the-break-in-your-hangar.md). Studio's "end match" buttons already cut the break short (`RoundRuntime`, `devEnd`) | not sized | built 2026-12-26 on `part-upgrades`, live in FFP Test 196, not in the public game |
| 38 | **The report card can be closed (Alan, 2026-12-26: "I wish I could just tap off").** An X on it, and a tap beside it, in every room; today it stays its full 10 seconds. Can go out by itself, before row 37. [Details](../decisions/2026-12-26-the-break-in-your-hangar.md#the-report-card-in-every-room) | small | built 2026-12-26 on `part-upgrades`, live in FFP Test 196, not in the public game |
| 39 | **Every time you go down, you see, hear and feel what you earned (Alan, 2026-12-26: "Hey, you're progressing. Hey, you're earning something"; "I agree with the whole moment").** Your plane crumples; Paper slips slam down one after another, boom, boom, boom, each with a picture and its number, a takedown last and deepest; the pile bursts into XP scraps; they rush into the level bar, the next thing you unlock pictured at its end; a full bar gets a stamp and the prize. One and a half to two and a half seconds, at most six slips. **Agreed to watch:** the Paper stays in sight (it must not look spent), Launch is never blocked, the show stays small. In the first matches simple things pay a little too (flying, hits, Lift, landing, bolts), each with a small "+2" in the air; that fades out by the tenth match. Build it together with row 36's Launch button: same screen. [Every beat, the amounts, the balance and how to build and check it](GOING-DOWN-PAYOUT-PLAN.md) | not sized | built 2026-12-26 on `part-upgrades`, live in FFP Test 196, not in the public game |
| 40 | **Creators who make our videos get everything unlocked on their own account (Alan, 2026-12-27).** No test button. Every skin, trail and part except the Noob Blade and its trail, 72 upgrade tokens, 100,000 Paper, 2x XP and Paper; given once, from a list in the live settings. **Live 2026-12-27, version 2516, three creators on the list;** the first video preview is due around 2026-12-30. [The details](../decisions/2026-12-27-creators-get-everything-unlocked.md) | not sized | agreed; publishing and the live list: his go |
| 41 | **After the first match: the gift opens by itself, the Crash Course is offered, then new players build their own plane; Lift and the enemy arrow early in the first flight (two outside game makers' notes, 2026-12-29; Alan on building: "we need to really lean on that").** Only 10% of those who finish a first match open the gift today. [The numbers, the steps and what Alan has to decide](AFTER-THE-FIRST-MATCH-PLAN.md) | two versions | both built 2026-12-29, not published; the calmer first flight (step 5) still to look at |
| 42 | **Menu pages turn by mouse wheel and by swipe, on every screen with pages (Alan, 2026-12-29).** Customize has both in its code and he still has to press the arrow: find out why first. [Where](AFTER-THE-FIRST-MATCH-PLAN.md) (step 6) | not sized | built 2026-12-29, not published |
| 43 | **The Crash Course ends straight in a beginner match with other people (Alan, 2026-12-29: "bring them back to the beginner match immediately with the other people").** Finished or skipped; no card in between. Needs row 15, or the match has only bots ([ruling, and what happens today](../decisions/2026-12-29-no-planes-fighting-while-away.md)) | not sized | built 2026-12-30 in the test Studio, not published ([how](../decisions/2026-12-30-the-crash-course-in-fan-circle.md)); the other people come with row 15 |
| 44 | **Health comes back by itself after a while without a hit, in every match, "way slower" outside beginner matches (Alan, 2026-12-29).** Each heal in the air goes a little less far than the one before; the desk heals completely and starts that over (Alan, 2026-12-30). The record keeps the time of each wall hit from the same version ([the rule and starting numbers](../decisions/2026-12-29-health-comes-back-slowly.md)) | built | built 2026-12-30, not published; the speeds are starting numbers, to feel in play |
| 45 | **Slow phones hold 45 frames a second (Alan, 2026-12-30: "We really need to optimize"; "first before everything else").** Five steps, only low mode looks any different ([the plan](SLOW-PHONES-PLAN.md)) | not sized | steps 1 and 5 built 2026-12-30, not published; **first in line** |

**Beside the list, not game work: the page video** (agreed 2026-12-23, [plan](../research/ROBLOX-ADS-2026-12-22.md#a-gameplay-video-yes-one-plain-one-and-it-shouldnt-hold-up-the-launch)). Right after tonight's publish: his two or three matches in Studio, a rough draft for his look, then the upload on his go.

Rows 2 to 7 add up to about 4 hours. All in one publish shows whether the lot helped, not which part. Left out until ruled on: the [three Roblox-feel ideas](ROBLOX-FEEL-PLAN.md).

## 2. Update 1 (talked about, not built)
Prestige and the "My profile" page; the season pass (F1); weapon mastery (its own plan); level-up rewards;
Mythicals worth $15-20 (H9); more skins (H10);
weekly live and surprise events; the fold card selling
skins and trails (F6) and the winners' "check it out" link (F6b); moving the game to a group (E2, "at the end"); **our first Roblox event, the
release / Update 1 event** (E4), when the beta numbers are in. **the break spent in your hangar, no more
flying** ([decision](../decisions/2026-12-15-players-interact-and-the-break.md)). **Moved before the
beta (Alan 2026-12-07, [decision](../decisions/2026-12-07-before-the-beta-engagement.md)):** the combo chain with rising
hit pitch, room liveliness, the starting Paper chest, come-back reminders, bots at the players' skill.
**What is in Updates 1, 2 and 3 was settled anew on [2026-12-31](../decisions/2026-12-31-what-each-update-holds.md); the line below is older.**
**Update 2:** weather events and the second map, new game modes (Tag, a power-up mode) and new weapons (sticky hand, support) ([backlog](RELEASE-BACKLOG.md) J4 to J4c); the second map's Tripo
reference models are being made now, before the subscription ends ([plan](SECOND-MAP-PLAN.md)).
**Rhythm after the beta opens:** something new every week or two (E5); Update 1 aimed at whatever the numbers say is
weakest.

## 3. Telemetry: record as much behaviour as we can
How it's built: [telemetry plan](TELEMETRY-PLAN.md) (approved 2026-12-05, being built). Alan: "telemetry for as much of everything as we can", not just buying: how people spend their time, how often they
launch, sit idle, open the shop, and how often they consider buying and don't.
Alan, 2026-12-05: every basic per-match number a profile could use (folds, assists, damage, zone points, targets,
place) is a given, not an extra. Beyond the basics, the list is drawn up by first predicting what each record will be
used for (a price, a task's size, a balance change) and then recording what that use needs.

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
- Per player per match: folds, assists, damage, zone points, targets, place; the spread (average, good, top) sets the
  emote earning tasks ([on hold](EMOTE-SHOP-PLAN.md#earning-emotes-draft-2026-12-05)) and the missions' average match.
- Per weapon: shots, hits, folds, so we see which weapons are used and which are too strong.
- The build flown (body, wings, tail, nose), and how often people change it.
- Per match: finished or left early (minutes in), mode, win or lose, top or bottom half, real players versus bots.

**Thinking about buying (as close as we can get to "considered it")**
- Looked at an item: opened its card, and for how long.
- Tried it: previewed a skin or trail, tested a part in the Range.
- Pressed Buy; Roblox's buy box shown; **bought or cancelled** (Roblox tells the game which).
- Pressed a Paper buy without enough Paper.
- Saw the fold cam's buy buttons / tapped them; saw the starter pack / tapped it; opened Paper packs.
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
- ~~An optional thumbs up or down on the report card~~ (out: [Alan 2026-12-05](../decisions/2026-12-05-telemetry-plan.md)).

**Within Roblox's rules:** nothing personal: no names, no chat, nothing typed; Roblox's analytics only shows totals and
groups, never one person. The per-player save keeps only game counts under the Roblox user ID, already linked so it can
be deleted, and we follow Roblox's data-deletion requests ([steps](../research/BETA-SECOND-GAME-AND-ERASURE-2026-12-07.md), read 2026-12-07). Chest sales
already follow Roblox's rule for countries where paid random items are restricted.

**How we read it:** Roblox's Open Cloud has an analytics API (`analytics-query-api`, key scope
`universe.analytics:read`) that returns the dashboard's numbers: returns, funnels, custom events, Paper, sales and the
comparison with similar games. With a key from Alan, a small tool pulls them daily in the first week, then weekly, and
Claude writes a short "what players did" note in `docs/playtests/` with one thing to fix next. Roblox can also change
numbers live without republishing (its "configs and experiments"), handy for earning tweaks; each change still needs
Alan's go.

## 4. What "going well" means
Roblox's dashboard compares our numbers with similar games: **going well = the top half on day 1 returns and minutes a
visit.** Until we see that view, my rough bars (guesses, not Roblox figures): about 1 in 5 new players back the next
day, about 1 in 14 a week later, 20+ minutes a visit, most new players reaching the first fold. Enough players to trust
it: a few hundred new ones. Ads cost Robux and are your decision.
**Speed to the full launch:** if the bars hold for two weeks, the full launch is Update 1 plus a bigger ad push and a
Roblox Events listing (E4). If not, the step lists show where to fix first, before more ad spend.

## Open for Alan
1. OK the bars and the Update 1 list.
2. Anything to add to the telemetry list.
3. When the beta is ready: an Open Cloud key with `universe.analytics:read` for the beta game (yours to make).
4. Already open: Robux parts bought before Update 1 and prestige's re-locking; what earns
   the beta tester reward.
