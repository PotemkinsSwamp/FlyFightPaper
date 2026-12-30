# Performance

## What the player sees
The game should run at a steady 60 frames per second with 12 planes in the match, with no buildings popping in, and
Play should start in seconds, not minutes.

## Where it stands (2026-12-23)
**Phones are the problem: 37% of phone players run under 30 frames a second, the middle one 38; PCs hold 60** (142 people in the public beta;
[numbers, and Alan's go to make weak devices plainer](../decisions/2026-12-22-weak-devices-may-look-plainer.md)). Measured 2026-12-23: Roblox's lowest graphics level
hardly helps them (a frame takes the same 7 to 8 ms on Alan's PC), because the processor's work stays: the other planes a third of ours, the town's 17,000 pieces a fifth. It also hides everything past 500 studs, planes too.
**Measured on real phones for the first time (2026-12-30): [where their frames go](../playtests/2026-12-30-what-slows-the-slow-phones.md).** The slow third needs about 3 ms less a frame for 45, 5 ms for 50; the slowest tenth cannot get there. Our own scripts are about a quarter of their frame (the record's `ours` counts only some of them), and the graphics chip sets the pace on about half of those under 45. In low mode the town's hidden pieces still cost about 13% of a frame, the seated kids 6% (PC, 2026-12-30).
**Full audit, everything that could be cheaper and look the same (2026-12-26, on the `part-upgrades` branch, in FFP Test 196, not in the public game):** [what was fixed, what is left,
Alan's three choices](../research/FULL-AUDIT-2026-12-26.md). The same 12-plane match before and after on Alan's PC: our scripts took about a quarter less of a frame in
light mode and a tenth less in full. One match each on a busy PC, different trails in each: a direction, not a number to quote. No phone measured.
**Second round, looks the same (built 2026-12-26 on the `part-upgrades` branch, in FFP Test 196, not in the public game; nothing measured on a phone yet):**
- Some 25 menu pictures kept ready were painted, nearly invisible, over a quarter of the screen each, every frame of a match: about six full screens of painting. They are clipped to 2 pixels now
  (`Loading.luau`, `Slit`). Cheap for a PC, maybe a good part of a cheap phone's frame. **Check on a phone that menus still open sharp.**
- The match's view went to every phone 10 times a second and the whole save every 3 s, each unpacked for a dozen listeners. Now only when something on it changed or a shown second passes
  (`RoundRuntime` `step`, `sendProfile`).
- Hangars are furnished a slice a frame, your own first (`HangarWalls` `breathe`).
- Every match record keeps where the device's frame went: whole frame, processor, graphics chip, physics, our scripts; the middle and the slowest 5% of each (`Report.spread`; `row.ms` in `MatchRecord`).
- **Ground toys, far simpler (Alan: [they need not be good](../decisions/2026-12-26-ground-toys-simple-slow-phones-load-less.md)):** lamps, three trees and four cars keep their colours and outline in a sixth to a quarter of their triangles.
  800,000 fewer: the town went from 1.62 million to 826,000 (counted after the swap) ([old left, new right](../../.planning/slim-town/sheet.jpg), `tools/art/slim_toys.py`). Uploaded and in FFP Test's Studio 2026-12-26, in FFP Test 196, not in the public game. The giant schoolyard trees keep the old shape.
- **Light mode's copy:** 125,000 triangles before, about 100,000 now: cars are two blocks, trees a plain crown on a stick, and the lamps, which had been specks floating in the air, a post with a lit head
  ([picture](../../.planning/slim-town/lt-l.png), `tools/studio/light_town.lua`). Uploaded 2026-12-26, in FFP Test 196, not in the public game. The toys were a fifth of it, not most. Pictures on cards cost the same few triangles, plus see-through edges, and vanish from above.
- Light mode loads no skins ahead during a match (`Hangar.luau`, `warmSkins`): they wait for the menu.
- **Memory, read in Play on the PC:** our scripts 33 MB, sounds under 2, hidden pieces small. What is left to save is pictures.
- **Looked at, not worth it:** small pieces' shadows (some 1,900 pieces, about 0.1 ms); thinner skins (all 12 planes in the heaviest is under 6% of the town's triangles; a skin costs by its moving parts and trail).
- **Suspect for slow phones, not proven:** physics runs 240 steps a second whatever the frame rate, so the slower the phone, the bigger its share. The new timings show it.
**Slow phones start in light mode, and everybody is on Auto (built 2026-12-24, not published; [decision](../decisions/2026-12-24-home-sign-auto-graphics-and-the-pipe.md)).** The cut-off is worked out, not measured on real phones: after the next publish read the frame rates by the sum's time and move `WEAK`.

**What the half-and-half test says (read 2026-12-24, 405 slow devices in their first match, versions 2433 to 2478):** with light mode the middle device went from 28 to 39 frames a second, without it from 27 to 30 (things settle a little by themselves), so light mode gives about 6 more. It did not keep people longer: 77% against 79% were still there after 2 minutes. **The average over everybody did not rise:** phones 38 (average) before 2433, 42 on 2433, 39 on 2448, 35 on 2478. Part of the drop is the paid testers' slower phones (26 on 2478); without probable testers phones went 39, 42, 41, 38, so 2478 itself being a little slower isn't ruled out.

**Whose devices are slow (Creator Hub's performance page, 23 Dec 16:00 to 24 Dec 16:00; the middle of the hourly middles, small numbers):** Android 29 frames a second, iPhone and iPad 56. By memory: 2 to 4 GB 34, 4 to 8 GB 43, over 8 GB 100, under 2 GB 7. About 41% of players were on Android, and about 42% had under 4 GB. Phone models aren't shown anywhere. **That is the usual Roblox crowd, not a bad batch:** in a typical game about 65% are on Android and 60% of those have 2 to 4 GB ([Roblox](https://create.roblox.com/docs/performance-optimization/test-on-hardware), which names the Motorola Moto G05, Oppo A18 and Infinix Smart 9 as phones to test on). **Does it make them leave?** First matches on phones and tablets since 2433 (554): under 20 frames (13% of them) 65% were still there at 2 minutes, all faster groups 76 to 81%; at 3 minutes every group was at 59 to 70%. Under 20 frames only 28% took a plane down, from 45 frames up 67%.

**Which devices, second look (2026-12-25, 12:45): it is Android, with little or plenty of memory.** Creator Hub now lists single sessions (Observability > Sessions: system, phone/tablet/computer, memory; still no model names; its "Min FPS" reads about 60 for nearly everybody, so don't use it). Of the latest 500 sessions (24 Dec 18:30 to 25 Dec 12:44; sessions, not people, a move to another server starts a new one): Android phones 237, iPads 78, Windows 70, Android tablets 59, iPhones 56, so **Android 59%**; 175 of the 296 Android ones have about 4 GB or less. Middle frame rate on 24 Dec: Android 26, iPhone and iPad 41, Windows 73. **With the same 4 to 8 GB: Android 27, Apple 41, Windows 54**, and Android with 2 to 4 GB is 25, so memory is not what separates them. Our own last 18 people who joined, while loading (Apple told from Android by screen size, a guess): 10 of 11 Androids under 45, 8 of them under 23; all 6 Apple devices 43 to 60. **Paid testers:** of the 10 sessions of 18 minutes or more, 8 were Android, 2 Windows, none Apple; the other testers' visits are split by server moves and can't be picked out.

**Alan's iPhone, FFP Test 196 against the public game 2509 (2026-12-26, evening): no difference to see.** Both 60 frames a second, the worst second 58 against 59: the phone stops at 60. In 196 it needs 4.4 ms a frame for the
processor and 4 to 4.5 ms for the pictures, of the 16.7 it has; 2509 doesn't record those. His phone does our small sum in 0.3 ms; the middle public phone takes 2.2 (1,200 rows, versions 2500 to 2509), and the 905 slow ones (1.4 and up) hold 28 frames a
second in the middle, their worst second 4. So those players are the old-phone test: compare the same group before and after the next public version.
**Alan's iPhone 12, the same evening: not a fair test yet.** Public 2509 first: 59 frames a second, worst second 49 (87 s of flying and waiting). FFP Test 201 right after, on a phone that had got hot (Alan): 53, worst second 41, the light mode on and no faster (114 s). Heat slows a phone, so the two can't be compared; 83 public phone matches with about the same speed (0.7 to 0.9 ms) run from 44 to 60.
**What it does show:** in 201 a normal frame took 15.3 ms for the pictures and 13 ms to prepare them, of the 16.7 there are; our own scripts 0.7. On this phone the drawing is the limit, not our code. The towns saved in the two places are the same but for the simpler cars, trees and lamps.
**The iPhone 12 again, not hot, FFP Test 211 with the cheaper drawing (2026-12-27, 00:15):** 60 frames a second, worst second 53, against 59 and 49 on the public game the evening before. Low mode never came on. The pictures took 14.1 ms a frame (15.3 in 201). One match each.
**Planes that freeze and teleport (Alan, 2026-12-27: "that kind of lag is horrible"): built the same night, not published.** It isn't the drawing: other planes stood still 47 times a minute of flying in 211 and 48 on the public game (0.6 s and 1.1 s at the longest), at 60 and 59 frames. Of 2,869 players since version 2478 a phone sees about 39 a minute in the middle, a PC under 1; it grows with ping and on slow devices, and few of the stops where every plane stands come with a server hitch (1,323 of 43,096). In 211 the server had 5 slow seconds too, up to 0.42 s, near 3 of the 11 long stops.
Now a plane flies on by its last speed and turn while no word of it comes, and is eased over to its real place after (`PlaneGlide.luau`; a plane hangs on a second body on each screen, since Roblox's own can't be moved without losing its updates). Bots, how far off after 0.3 s: 31 studs frozen, 4 flown on; after 1 s, 95 and 27; it waits after 1.2 s, or at a wall. Connection stalled ten times in a match in Studio, two matches, both ways counted in the same frames: planes standing over 0.1 s 116 and 20 times before, none now; jumps of over 6 studs 571 and 41 before, 0 and 10 now (the 10 in one single frame). With no gap a plane is exactly where Roblox has it, with its speed, so the aim ring is as it was. Costs about 0.2 ms a frame on the PC for 11 planes. The match record still counts the stops themselves, so its number won't fall; no phone has flown it yet.
**On his iPhone 12 (FFP Test 219, 2026-12-27, 01:11, 185 s of flying):** "I did see a little bit of jumps, but it's better than it was before." 60 frames, worst second 56 (211: 60 and 53); pictures 14.0 ms, the same. The stops underneath: 23 a minute (47 in 211), a calmer connection and server, not the fix. **Its price: our own scripts went from 0.4 to 1.0 ms a frame on that phone** (0.2 was the PC's); a slow phone may pay three to five times that, so it was made cheaper the same night (next). Hits 65% of his shots against 46%; one match each.
**A seventh of that price (built 2026-12-27, not published).** 219 moved every plane by script in every frame. Now the drawn plane is jointed to Roblox's own body, which carries it for nothing, and only over a gap the joint is bent; the 31 hidden hit shapes stay on Roblox's body. In Studio on the PC with 11 other planes: 0.56 ms a frame before, 0.08 now; all our drawing scripts 0.82 and 0.39. The stall test again: 102 stops and 563 jumps as Roblox has it, none as drawn. Whoever needs another plane's speed asks `Glide.velocity` (over a gap Roblox says 0). The phone's own number waits for the next publish.
**Can the PC play a slow phone? (2026-12-27.)** Studio's Performance Simulator (Test > Device Simulator; pick a phone first, "Current device" has no memory setting) does graphics level and memory only, [not processor or graphics speed](https://devforum.roblox.com/t/test-graphics-and-memory-on-lower-end-devices-with-the-performance-simulator/4979313), and memory only limits what streams in during a Play. An Android emulator is [allowed for a game's own makers](https://devforum.roblox.com/t/an-update-on-using-third-party-emulators/3867040), but runs at the PC's speed. Not tried, needs Alan's go: hold this PC's processor down until our small sum takes a slow phone's 2.3 ms, and run Studio on its weaker built-in graphics.
**A phone to test slow phones on (2026-12-27).** Our 804 phones since 2478 by the small sum: middle 1.9 ms, slowest quarter from 2.6, slowest tenth from 5.6; the biggest group (2.0 to 2.6, 24%) holds 28 frames, 2.6 to 3.2 holds 24, over 5 (12%) about 10. Worked out from Geekbench 6 against his iPhone 12 (1,939 and 0.8 ms), not measured: Galaxy A14 5G, US model (Dimensity 700, about 685) 2.3 ms, right in the biggest group, $65 to $90 used; Moto G Play 2024 (Snapdragon 680, 411) 3.8 ms, the class of the Moto G05 Roblox names (405), about $63. Pick: the A14 5G first, the Moto as the hard case.
**Low mode draws far less (built 2026-12-26 after Alan's "lets just build these changes into low mode"; not published).** Same five spots in Studio on the PC, low mode before and after; not measured on a phone yet:

| Spot | Triangles before | now | Draw calls now |
|---|---|---|---|
| Street | 613,626 | 313,233 | 296 |
| Middle of town | 531,839 | 308,619 | 261 |
| High corner | 858,445 | 322,241 | 325 |
| Towards the desks | about 626,000 | 332,051 and 310,089 | 345 and 305 |

Draw calls were 307 to 443 before. What went, in low mode only: other pilots' hangar furniture beyond 450 studs (back at 400; yours never), the leafy plants, planets and globe wear Roblox's own simplest shape of the same model (no upload), kids beyond 600 studs keep body, hair, hat and back only, no outline on far planes (over 300 studs: the plain shape takes 65% of its side's colour instead), the lamps in ceiling and decoration off, no dark edges round the screen. The winners' scene gets everything back.
**Found on the way, for everybody:** a `Highlight` that is switched off but still inside a model makes Roblox draw that model piece by piece, even when its pieces are hidden. The hangars' 61 waiting glows cost 917 draw calls and 130,000 triangles in one low-mode view; they are now only in the model while they shine, and so are the planes' outlines. The look is the same.
**Not done:** the colour wash (WarmTint) stays: low mode without it would change the room's colour, and the PC cannot time it.
**Near planes keep their outline in low mode (Alan, 2026-12-26: without it, "that one downside is game breaking").** Checked on seven still planes, 120 to 520 studs off, full look beside low mode: the same up close, and the far painted ones stand out more. The price: four near planes with outlines are 60,000 to 105,000 triangles and 170 to 340 draw calls (version 201 paid this too). The table above was counted at the desk, where no outlines are drawn, so a close fight draws more than it says.
**The same outline for a tenth of the drawing, for everybody (built 2026-12-26, not published).** Roblox's outline draws all it goes round a second time, and nine tenths of a plane is guns and booster. It now goes round the paper and its skin only, in a group of their own (`FlightHUD.luau`; readers use `Aircraft.pieces`). Full look, in flight, measured with the game held still:

| Spot | Planes | Old outlines | New outlines |
|---|---|---|---|
| High corner | 10 | 144,949 triangles, 486 draw calls | 11,999 and 191 |
| Middle of town | 11 | 153,270 and 522 | 10,663 and 199 |

The line and the skins look the same, from above and from below. Guns and boosters that stick out past the paper have no line of their own, and far planes' light tint covers the paper only. The skins that replace the whole plane keep the old outline for now. Tried and dropped: a bigger orange shape behind the plane (Alan: it would make the skins look bad), an invisible stand-in (Roblox draws no line round it); a game cannot add its own screen effect.
**Next time:** FFP Test first on a cool phone, the same manual graphics level in both (Roblox's automatic one can change the picture to hold the frame rate). Counting triangles through the two Studio windows at the same spot gave nonsense (different window shapes, one hardly drawing).
**Old phones, or our game? Both (2026-12-25, 13:20).** Roblox names no models, not in a session's details or its log either. Our match records keep `light.cpu`, how long the device takes over a small sum (1.75 ms is about an iPhone XR of 2018, worked out, not measured). Everyone's first record since 2503, 255 phones:

| The phone's time for the sum | Phones | Middle frame rate | Under 20 |
|---|---:|---:|---:|
| under 1 ms (fast) | 34 | 58 | 0 |
| 1 to 1.4 ms | 38 | 45 | 0 |
| 1.4 to 1.75 ms (about an iPhone XR) | 35 | 42 | 1 |
| 1.75 to 2.5 ms | 63 | 31 | 9 |
| 2.5 to 3.5 ms | 39 | 25 | 9 |
| over 3.5 ms (very slow) | 46 | 10 | 38 |

- **The phones are slow:** 148 of 255 (58%) are slower than the iPhone XR mark, and all 148 already have the light look. That can be an old phone or a new cheap one; the sum can't tell which.
- **Our game is heavy too:** phones at or a little better than that mark get 42 to 45, not 60, most of them (62 of 73) with the light look on.
- **Most likely the processor, not proven:** the time for one frame grows in step with the time for the sum (about 15 times it from 1.4 to 3.5 ms), and the light look, which mostly spares the drawing, gave only about 6 frames. But cheap phones pair a slow processor with a slow graphics chip, so the records alone can't separate the two.
- **Nothing here points to a fault only Android has,** but the records don't say Android or Apple, so it isn't ruled out.
- **Found in a phone's log:** `Loading.luau`'s texture-memory reading is switched off there, so it reads 0 and writes a warning every 2.5 seconds while loading. Harmless; ask `Stats.MemoryTrackingEnabled` first.

**What could still be saved for slow phones (listed 2026-12-25 for Alan, nothing agreed).** Everything so far was found on Alan's PC; **no phone has ever been recorded.** Planes far apart, a frame in light mode takes about 4.2 ms there, so a phone at the iPhone XR mark (2.3 times slower) should need about 10; real ones take about 24. Close fights (9 ms on the PC, about 21 there) explain part; the rest nobody has seen.
1. **Record one slow Android first.** Roblox's MicroProfiler runs on the phone (Settings, MicroProfiler on) and is read from a PC on the same network ([Roblox](https://create.roblox.com/docs/performance-optimization/microprofiler)). The Moto G05, one Roblox names for testing, was about $70 to $80 used on eBay that day. Without a phone: rest one thing at a time on a share of slow phones and compare in the match records, as the light mode test did.
2. ~~The flight screen (HUD) redraws every frame~~: wrong, corrected 2026-12-26. Only the aim marks, diamonds and arrows move every frame; the bars and numbers already changed 10 times a second, but were all rewritten each time. The full audit of 2026-12-26 (branch `part-upgrades`, its page `FULL-AUDIT-2026-12-26`) made both cheaper; in FFP Test 196, not in the public game.
3. **Close fights:** light mode saves nothing there, as every plane within 300 studs is whole. Only the nearest two or three whole on slow phones. Changes the look; Alan has allowed "close" to shrink, never to nothing.
4. **Physics, 240 steps a second whatever the frame rate:** at 10 frames a phone does 24 steps a picture. 0.5 ms a frame on the PC, unknown on a phone. It cured the camera wobble ([flight](flight.md)), so only if a recording names it.
5. **Fewer planes in a slow phone's room:** the other planes are about a third of our work. Changes the game; last.

**Agreed: light mode**, which the game switches on by itself: a plain copy of the room (made and uploaded, `config/light-town.json`), simple far planes, resting decoration; skins and trails always show up close. Live since version 2433 (2026-12-23): the middle frame at the lowest level went from 6.96 to 4.23 ms with nearly every plane far away. **It does nothing for a close fight:** 11 planes in heavy skins and trails take 15 ms with or without it, and about 8 of those are the trails. Lighter trails that look the same go to every player: nine are done, the nine dearest of [all 34](../decisions/2026-12-22-weak-devices-may-look-plainer.md); a fight of those nine fell from 23.4 to 12.6 ms. Next: what the records say of the two halves (`COIN`)
([numbers and what is left](../decisions/2026-12-22-weak-devices-may-look-plainer.md)).
**Graphics set by hand to about the middle or lower (1 to 6 of 10) get the plain copy of the room too, and nothing else of light mode (built 2026-12-23, not published):** Roblox then draws 1,500 studs
(its inner level 12 and below; 13 draws over 2,100, 14 and up everything), so the far walls and buildings were missing. On Automatic the level can't be read.
**A fresh server stalled in the first 14 seconds of a match (found 2026-12-23 in the match records of FFP Test, version 72):** 1 to 35 steps a second, one step of 3 s, so every other plane froze. First suspect: the server built the exact hit shapes of all 203 plane
pieces at once as it started. In Studio that stopped everything 13 to 15 times, up to 0.44 s; one after another it stopped nothing. Now the shapes are saved in the place (`tools/hit_shapes.lua`), and one that isn't is built two at a time, worn ones first. **Version 75's first record (13:09): longest step 94 ms (3,230 before), two slow seconds in the first two,
none after.** One match on one server, so watch the next ones. Alan still saw planes stutter on his phone: at 33 to 36 s and 78 to 79 s nothing reached it for 0.2 to 0.35 s at a time while the server ran whole, so that part is the phone's connection.
**A stutter in version 2428, found the same night, fixed with it:** a big trail is built from nothing at each take-off of its plane, one long frame: volcano 27 ms, dragon 16, spray paint 13 on Alan's PC (`.planning/engine-research/trail-build-cost.lua`).

**The dips: the biggest cause found and fixed (2026-12-21, night; live since version 2370).** Alan: "look at what causes frame drops ... so we get a steady frame rate". Logged in half seconds, ace bots, Alan's PC:
- **The skins loaded ahead** ([decision](../decisions/2026-11-30-skins-load-ahead.md)) were each drawn out of sight for 3 s in every 8, moving parts and all, so anew every frame: **4 to 6 ms a frame for five of the eight timed**, for the first six minutes after joining. They now stand still while drawn (the `Still` mark, `PlaneLooks`): nothing measurable for any of the eight (-0.9 to +0.5 ms). Each looks the same and as sharp as before when brought to the front; nothing on screen changes.
- **The kill feed redrew all four lines at every fold** (about 100 pieces thrown away and 100 made). Now only the new line; the others move up: 32.
- After both, the worst second of a match averaged 10.2 ms against a usual 6.7 (one quiet run).
- **Tried, not kept:** parking spent shots far away instead of taking them out of the world: nothing sure in a real match.
- **Not explained yet:** the tester's old Mac dipped in later matches too, long after its skins had loaded ([note](../playtests/2026-12-21-a-tester-on-an-old-mac.md)). Its next two matches, on 2388: 60, slowest second 52 (was 28 to 46).

**Speed fixes 2 to 4 are live (2026-12-21, version 2360; 1,101 tests pass).** The same match flown twice on Alan's quiet PC, today's code against yesterday's (which already had the faster trails), Studio in front, top graphics, 2177x871:

| 12 planes | Yesterday | Now | Slowest 5% yesterday | now |
|---|---:|---:|---:|---:|
| Beginners' and middling bots' looks | 116 a second | **146** | 11.5 ms | 9.7 ms |
| The best players' room (ace bots wear Mythical skins) | 93 | **106** | 15.4 ms | 13.9 ms |
| All 12 in the Dragon and Pixel Burst (289 frames yesterday, 1,304 now) | 44 | **80** | 31.6 ms | 21.9 ms |

The worst room's slowest moments are still over the 16.7 ms that 60 a second allows, and it held for 69 ms once, as all 12 planes were dressed at the same moment. What changed:
- **Boards sharpen as you come closer** ([decision](../decisions/2026-12-21-boards-sharpen-as-you-come-closer.md), [before and now](../../.planning/boards-before-now.jpg)): the Top Pilots board and the desks' tally marks, about 0.55 ms a frame.
- **Unseen things rest** (`InView`): the seated kids, fans, landing rings, pick-ups, moving weapon parts, the mechanic. Shots move in one call. Who can be seen is looked up 20 times a second a plane, not every frame. About 0.45 ms of our scripts.
- **Pixel Burst far away stops splitting cubes that are a pixel wide:** 12 of them 12.5 to 8.2 ms in the editor. Near it is the same; from 300 studs one more faint speck shows at the tail's end.
- **Turning joints the cheaper way: measured, not built.** It would save under 0.01 ms.

Every job in a frame is timed: [where the time goes, and the ranked fixes](../research/WHERE-A-FRAME-GOES-2026-12-21.md).

**The big trails are cheap now (2026-12-20, late; in First Fold's code, not published).** Same plan, same PC, Studio in front, two minutes of worst case and half a minute each of the rooms:

| 12 planes | Before | After | Slowest 5% before | after |
|---|---:|---:|---:|---:|
| Normal looks | 116 a second | 139 | 11.3 ms | 10.4 ms |
| Three planes in Pixel Burst, Spirit Wake and Dragon Embers with their skins | 55 | **119** | 25.2 ms | 13.2 ms |
| All 12 in the Dragon and Pixel Burst | 11 | **46** | 102 ms | 32 ms |

All 12 in one trail, no skins: Rocket Smoke 127, Doodle Line 118, Dragon Embers 91, Shard Dust 89, Spirit Wake 88, Pixel Burst 70, Coin Spray 70, Volcano 69 (short looks). Pixel Burst got cheaper once more after the 46 was measured; that row was not run again. What was slow, how the engine works and the rules that came out of it: [engine costs](../research/ENGINE-COSTS-2026-12-20.md). The look: old and new photographed flying together, no difference seen; **how a trail moves from 60 studs away on is still for Alan's eyes. No phone was measured.**

The first two runs of the same evening, before the fix:

**12 planes, a normal room against the worst case (2026-12-20, version 2343 with the phone bars, Alan's PC just restarted, Studio in front, top graphics, 2177x871 view, my plane on the test autopilot among 11 bots, frames counted only while it flew).** Studio now draws up to 240 frames a second; every run before this one was held at 60, so compare the slowest 5%, not the average.

| Run | Average | Slowest 5% over | Longest | Over 20 ms | Over 33 ms |
|---|---:|---:|---:|---:|---:|
| Baseline: the looks bots really wear (3 x 45 s) | 129.6 a second | 11.4 ms | 24.3 ms | 2 of 9,296 | 0 |
| Worst case: all 12 in the Dragon and Pixel Burst (3 x 47 s) | 11.3 a second | 102.1 ms | 121.2 ms | 833 of 833 | 833 |
| Same flight as the worst case, normal looks (3 x 16 s) | 115.5 a second | 11.3 ms | 17.5 ms | 0 of 1,708 | 0 |
| Same flight, three planes in their Mythical or Legendary with its own trail (Pixel Invader, Phantom, Dragon; 3 x 16 s) | 54.7 a second | 25.2 ms | 33.8 ms | 224 of 773 | 1 |

- **A normal room passes** (bar: 60 a second, slowest 5% under 20 ms). **Three heavy trails in one room fail it, on a fast PC.** No phone was measured.
- **It is the trails, not the skins.** The Dragon is the skin with the most drawn triangles (7,964; the Phantom draws 6,608, the rule was 4,000); on all 12 with no trail it held 114 a second, the Phantom 82.
- **Trails on all 12, frames a second** (one short look each, 26 to 936 frames, so an order and not exact numbers): Pixel Burst 13, Spirit Wake 29, Rocket Smoke 30, Shard Dust 32, Dragon Embers 32, Volcano 33, Doodle Line 33, Coin Spray 40, Spray Paint 54, Leaf Flutter 57, Cherry Petals 67, Tie-Dye 76, Beam Rings 90; the rest 107 or more. Not measured: Circuit Trace, Silver Chaff, Pollen Bloom (my plane was down).
- **Why (read in the code, not profiled):** these trails rebuild every piece by script on every frame, for every plane, also when the trail is behind the camera or too far away to make out. Pixel Burst alone moved several hundred cubes a plane, one at a time (`MythicalTrailEffects.luau`, `pixels`). Fixed the same evening, above.
- Run again: `tools/looks_check` with `ClaudePart` = `baseline`, then a fresh Play with `worst` ([tools](../workshop/tools.md)).

First Fold now finds the fans, desk lights and rings, and clock hands in one room scan. Bootstrap routes later
arrivals by name and remembers which tracker should forget each departing part. Fan offsets are fixed at arrival.
Loading makes childless shape copies directly. The order of downloads, required shapes and menu timing are unchanged.

Shots use their stored rotation. Ordinary streaks update only when their length changes, including a missile turning
back. Themed shots keep their ordinary streak switched off. Every 15 seconds each trail or themed shot pool checks
its lowest free count during that window. Eight spare parts per shape stay ready beyond observed demand. Each
system discards at most four surplus parts per frame and stops if demand returns. This never caps live effects.

**Fixed physics (240 steps a second, 2026-12-13; [flight](flight.md)), Alan's own match with 11-12 planes flying, Studio in front, measured read-only for 45 s:** 58.8 frames a second, slowest 5% under 18.4 ms (bar: 20), 37 frames over 20 ms and 9 over 33 of 2,647, one 1.6 s freeze of unknown cause (not physics; Alan saw it too and cannot tell whether it was his busy PC or the game: "I've never noticed a freeze playing on my phone"; open, not chased). Physics itself costs 0.5 ms a frame on the client (worst 1.2) and 0.8 ms on the server (worst 1.25); server frames 16.9 ms median, 19.0 slowest 5%. The setting costs almost nothing.

**Beta check, 12 planes (2026-12-05, Studio in front, top graphics, 2177x824 view, my plane on the test autopilot among 11 bots):** 60.0 frames a second on average, slowest 5% of frames under 18.5 ms (bar: 20), worst single frame 23-28 ms, a handful a minute over 20 ms, none over 33. Each plane's own trail: 18.3 ms; all 12 in Circuit Trace (heaviest), counted only while my plane flew: 18.4 ms; Gold Stars 18.3; Glitch Pixels 18.5. No script errors in the run. Phone join: 3-4 s on Alan's phone (2026-12-01, not a cold load); a cold join of the beta's own build is still to time (his phone, after his publish). The live load log can't be read from outside the game: the Open Cloud key lacks data-store read.
**Boosters, all 12 boosting (2026-12-07): not measured.** Alan: "its good, i think we can move on". One background try gave counts only (draw calls about 480 at rest, 810 held, 1,100 in the opening bursts): [booster decision](../decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md).
**Phone loading, first-impression order (2026-11-30;** [load plan](../plan/LOAD-PLAN.md)**):** what a player sees first loads first: the main menu's pictures (+ the plane's pin, the gift note) -> town shapes (asked before the town is sent: server `TownShapeIds`) -> Play's desk and flying pictures, all at once and kept drawn -> Training's and the plane pieces -> hangar, settings, unlock, training range; shop, emote shop and playtime map when opened. Phone v1232 9.8 s -> v1234 4.9 s, v1235 7.0 s (not cold; Play's pictures 11.4 s then, fixed after). The bar fills only for what the screen waits for. Alan: "it loads really fast now". **Skins load ahead (2026-11-30,** [decision](../decisions/2026-11-30-skins-load-ahead.md)**):** all 1,771 skin looks already carry their texture packs in the place (Studio made them; checked with `SerializationService`), so none were made. Once the join's loading and the sounds' preload are done (last in line, Alan 2026-12-14; a click still builds its skin at once), `Hangar.warmSkins` builds each skin's hangar photo out of sight on the build you fly, exactly as a click does, one skin at a time (dragon and crane first, then the other shape skins, then the hangar's order), drawn faintly 3 s, then a 5 s pause; it keeps going in matches. Its times go to the load log as a `skins ahead` note. Alan: "I think it's fine" (2026-11-30).
**Town look pass (2026-11-30;** [decision](../decisions/2026-11-30-town-look-pass.md)**):** all 46 rebuilt buildings wear a material for each real material (pages, cloth, carton, wax, toy plastic: 8,361 pieces) and soft wall shading (4,498 Decals), in Studio, not saved; soft pencil edges (~2,900) draw in Play. 8 new shared files (444 -> ~452 for the town). **Alan's live frame rate (v1232, top graphics, Studio in front): 60 in the hangar, over the town and in a 12-plane match**; one 0.35 s freeze in two minutes of flying, cause not measured; draw calls and triangles go over the 4g bars at moments without costing frames ([numbers](../playtests/2026-11-30-live-frame-rate-hangar-town-match.md)).
**Town rebuild, step 0 done (2026-11-30;** [plan](../plan/TOWN-REBUILD-PLAN.md)**):** the bell tower, abacus hall and stacking-cup tower now stand in the town as plain parts (851 parts in; 56 old pieces moved to `ServerStorage.TownOld`, not sent to players). The town is now made in the place itself: `tools/save_place.py` keeps the place's `CityToys` instead of the older repo file. Saved to Roblox (v1194, after moving the bell tower's old clock faces and hands out). Batch 1: clock tower and notebook tower built and colour-matched in town (Studio only, `Workspace.PilotCompare`); milk carton, brick water and monorail south next.
**Pilots 2 and 3: go (Alan, 2026-11-30;** [decision](../decisions/2026-11-30-cup-and-abacus-pilots-go.md)**):** abacus hall 24 files -> 0 of its own (126 parts, shared cardboard/edge/wood); stacking-cup tower 16 -> 1 (one sloped cup shape x5, 316 parts). Colours matched on screen in town. In Studio only (`Workspace.PilotCompare`, not saved); nothing in town replaced yet. Next: the town plan.
**Parts-rebuild pilot (2026-11-30, waiting on Alan's go / no-go):** the bell tower rebuilt from 409 plain parts with
shared materials: 166 files -> 4 of its own (arch shape used x4, bell, roof tip, clock sticker) + 5 shared by the
whole town (`assets/materials/`, all Approved). Old and new side by side: `.planning/bell-tower-pilot/old-vs-new.jpg`;
in Studio under `Workspace.PilotCompare` (not saved). Lost: the ribbed cardboard inside the arches.
**Now (Alan, 2026-12-01): his phone loads in 3-4 seconds** (after the town rebuild cut the town's files; he said "it loads
really fast now" on 2026-11-30). The numbers below are the history.
**Phone fresh join v1170 (Alan, 2026-11-29): 2 min 10 s, the main menu at 97 s.** Since October every screen's
pictures (~275, was ~46) had to arrive before the menu, and after 30 s the server's fallback sent the town's ~2,900
files, which jumped the line. Fixed in code (not yet on a phone; Alan republishes and joins):
- Phone v1174 (Alan, files partly kept from earlier joins): menu 2.4 s, town arrived 6.6, but its ~3,800 files took
  ~45 s and 3 of 747 shapes never reported back (Play held the full 45 s). Alan: no menu before the load is finished,
  so the loading screen now stays until Play is ready (menu pictures and town shapes in; shapes done at 98% once none
  has come back for 5 s), with no Skip. Real fix: fewer town files (clock-tower pilot proposed, parts + our own materials). Then what playing needs (HUD, in-match menus, phone buttons), then the town; every other screen loads behind.
- The ~1,800 skin looks (`Assets/SkinLooks`) are not asked for at join; after it, `Hangar.warmSkins` loads them in the background, one skin at a time.
- Play, Fly and Training wait for every town shape (45 s at most; logged as "town shapes"), so no building is ever
  invisible; pictures sharpen while you play. The shapes are asked for by the loading code itself, one childless copy
  per shape (Roblox's fetch status said "None" for 613 of 747 shapes Studio was drawing; groups of 40 stalled).
  Studio Play 2026-11-29: menu 3.1 s, shapes 5.0, other screens 8.4, done 10.4; Play reaches the desk. The other
  screens stay faintly drawn (KeepDrawn) until the whole load is done, or their loading stopped.
- **Every screen's pictures load behind the menu, and are drawn once (Alan 2026-12-12: screens opened with buttons
  before their paper).** "later screens" (Missions, Gift Calendar, Treasure Map, profile, ranks, fold cards, weapon
  pictures, shop, emote shop) follow "other screens" in the same line; they used to fetch on first open. Fetching is
  not enough ([lessons](../workshop/lessons.md)): each picture not kept drawn is drawn small and 99% see-through for
  2 s (`PaperUI.warm`). Studio Play 2026-12-12: later screens 11.2 s, done 11.2 (was 9.5); first open of Missions
  and the Hangar ready in 1 frame (Missions was 274 ms). The net for an early tap is on
  [menus and HUD](menus-and-hud.md) ("Never half-built"). Not measured on a phone.
- **The Gift Calendar loads with the main menu (2026-12-14):** it pops up over the menu on a returning player's first
  join of the day, but its 4 files were last in line, so on Alan's phone its words floated with no paper. Now in the
  menu group (`MENU` in `Loading`).
- **Sounds preload properly, after the join (2026-12-14):** `Audio` asked for every sound (~100) by id text, which
  Roblox fetches as a picture: each failed three times at every join, alongside the menu, and none was preloaded.
  Now as Sounds once the join's load is done; Studio Play: those ~60 "asset type does not match" lines are gone.
  Left: 17 files Roblox still reports as "being generated" (not found in the place's own properties; probably packs).
- **A full join is about 2,000 files** (2026-12-14, counted in the place: 322 menu pictures, ~760 in the workspace,
  ~755 in ReplicatedStorage, 219 for skin looks); the menu needs ~32 of them plus the loading screen's.
- Before its pictures arrive, each town piece shows its own average colour instead of grey
  (`config/town-colours.json`, measured from the colour maps without their black padding; the server paints it at
  start). Checked in Studio: the finished look is unchanged (0.17/255 mean difference); without pictures the rug
  shows plain coloured patches.

**Earlier (2026-11-07), phone joins v495:** town arrived 3.8 s and 4.3 s, after v493 took 38-41 s because 510 rug toys carried
exact collision shapes (now plain boxes or fitted blocks; [lesson](../workshop/lessons.md)). The second join waited
~25 s more for Roblox's own line of town pictures (371 files), the first had them cached; Skip works during that wait.

Loading (details: [load plan](../plan/LOAD-PLAN.md)): streaming is on again (Rojo serve had turned it off, so phones
got the whole town at join and the loading screen stayed blurry 35 s). Phone fresh join v368: loading screen sharp at
0.8 s, menus 4.4 s, all 59.3 s. After the town arrives Roblox fetches its ~3,000 files itself (~25 s on the phone);
the bar now follows that line (`RequestQueueSize`) instead of asking again, and plane pieces are asked for before the
town is sent. The repacked town (fewer, bigger files) was no faster and used ~8x the picture memory: reverted.
`LoadLog.recent()` shows each join's times, frame rate / picture MB / files waiting, and flags streaming off.
The minutes-long Play start was fixed (2026-10-11) by computing exact building collision once in Studio and saving
it in the place. Alan saw the frame rate drop inside the chalk cloud; the cloud was made cheaper. A full 12-plane
frame-rate check on Alan's PC is still due before release (Stage 11).

**Skins and trails (2026-11-16, scripted check on Alan's PC in Studio, [numbers](../playtests/2026-11-16-scripted-looks-check.md)):** 60 with no
looks; 60 with any one skin or any one Rare on all 12; 56.7-60 with one trail on all 12; 58.5 with a mixed set on every
plane, Rares moving; 54.5 in the worst case (12 Galaxy + 12 Circuit Trace). Galaxy alone and Circuit Trace alone each
hold 60: only the two together go under. Next: find the work they share (Roblox's frame profiler), then fewer parts a
second before any change of look.
30-minute 12-plane run in Studio (2026-10-17): server steady at 60 steps/s, 3 rounds cycled cleanly, the piece
count returns to the same level every round (no build-up); memory crept about 1.7 MB a minute (3,156 -> 3,203 MB,
Studio counts plugins and the client too). Check the live server's memory in the F9 console on a long session.

**Phones (Alan's real phone, 2026-10-25): far too slow to load.** Menus showed their words but no paper art, and
the town took minutes. Cause: the place holds about 4,500 separate assets (~900 meshes, ~3,500 texture maps:
colour, normal, roughness, metalness, texture packs; counted in the place file) and StreamingEnabled is off, so a
phone asks for all of it at once and the menu pictures wait behind it. Almost nothing is reused: 924 of 983 colour
maps and 814 of 921 meshes are used by one piece only (fast mobile games reuse a small kit of pieces and shared
textures many times); 2,015 of 2,441 SurfaceAppearances carry a texture pack and separate maps. First fix: the loading screen now loads the
menus' ~176 pictures before anything else, then waits for the whole town, and prints its timings (phone: type
/console in chat). Alan's phone (republished): it waits, but the loading screen showed only plain words: its art and
font queued behind the town. So a ReplicatedFirst script now asks for those before the town arrives. Then every town bump/shine map went up at half size and flat ones were shared (46% fewer town picture pixels, every piece packed). Then menus first (2026-10-25): StreamingEnabled is on and the room and rug (`Arena`, `CityRug`) are
`PersistentPerPlayer`: the server sends them to a player only when their menu pictures are in (`sendTown`, or after
30 s), and they never stream out. Planes, speed pick-ups and the Range stage are `Persistent` (everyone gets them,
as before). The menus work while the town arrives; Play, Fly and Training wait for it. Loading order (Alan 2026-10-25):
the loading screen's own art (it shows only once that is in), then every menu's pictures in the order a player meets
them, then the town's parts. Under the bar from the start: "the first load is the longest, next time is much faster"
(Alan 2026-10-28); Skip appears only then, and that note takes turns (5 s each) with one that grey buildings fill
in. After Skip: the training
range, the plane pieces, then the town's pictures. Each file is its own request, many side by side (a list is fetched
one file after another, slow on a phone); see lessons. The rest is the [load plan](../plan/LOAD-PLAN.md).

**Triangles that can go (2026-12-26, measured in Studio's Edit and Blender; nothing changed in the game yet).**
- **A plane hidden under a skin is not drawn.** 20 copies of the Dragon added exactly 159,280 triangles; hidden the way `SkinShapes` hides the plane's own parts they added 0, and no draw calls. They still exist as pieces the game carries along; that cost was not measured.
- **Whole-shape skins.** "No change" drops only triangles buried inside the model and joins flat ones; "within a pixel" also joins corners while the shape stays within 0.2% of its length. Both are estimates from the source models: painted seams, folding wings and opening parts will hold some back, and each needs its own before-and-after picture.

| Skin | Today | No change | Within a pixel |
|---|---:|---:|---:|
| Dragon | 7,964 | 5,890 | 1,870 |
| Phantom (body) | 6,000 | 5,000 | 2,070 |
| UFO | 3,998 | 2,630 | 1,370 |
| Crystal Jet | 3,980 | 2,170 | 1,330 |
| Mech | 3,724 | 2,230 | 1,880 |
| Pixel Invader | 3,588 | 690 | 610 |
| Rocket | 3,442 | 2,670 | 930 |
| Hot Rod | 3,330 | 2,180 | 930 |
| Pirate | 3,126 | 2,290 | 1,720 |
| Shark Jet | 2,186 | 1,460 | 400 |
| Bumblebee (body) | 1,738 | 1,210 | 330 |
| Stealth | 1,782 | 1,020 | 330 |
| Race Car | 1,658 | 1,030 | 460 |

- **The town is the bigger pile:** about 1.76 million triangles in all, of which 286 street lamps 295,000, 159 bushy trees 237,000, 165 lollipop trees 129,000 and 117 cars 371,000. Slow devices already see a plain copy of about 207,000 instead. The Edit camera's view drew 564,000 without any planes; 12 Dragons would add 96,000.
- **Limit:** on the slowest phones the processor's work is what holds the frame up (above), so fewer triangles help the graphics half only. No frame-rate gain has been measured yet.

## Rules
- Target: steady 60 FPS on Alan's PC in a 12-plane match, no pop-in (set in [AGENTS.md](../../AGENTS.md)).
- Never trade looks for frame rate: see the decision below.
- **60 is the floor, in the worst room too, with room to spare for slower machines; speed work is on now**
  ([decision](../decisions/2026-12-20-sixty-frames-is-the-floor.md)).
- Stage 4g numbers: 60 FPS, slowest 5% of frames under 20 ms, under 1M triangles, under 1,000 draw calls.
- Measure first, in front-window Studio Play at the highest graphics level. A Studio window behind other windows
  reads about 15 FPS and does not count.
- Things that keep Play fast, and how they break, are in [Lessons learned](../workshop/lessons.md#studio-and-the-place-file).

## Code
| File | What it does |
|---|---|
| `src/client/EffectSpares.luau` | Trims idle parts shared by repeated shots or trail pieces of the same shape |
| `src/client/DevTools.luau` | Alan's dev menu (bottom-right Dev button, [menus and HUD](menus-and-hud.md); Studio and the owner live); Studio only: Shift+F8 photo viewpoints, F6 live camera, F9 performance overlay, F7 test autopilot (`DevAutopilot` routes: `loop`, `hug`; through the ceiling ducts `duct`, `fan`, `branch`) |
| `src/shared/NativeAssets.luau` | Counts map assets so loading knows when it is done |
| `src/client/Loading.luau` | Loading screen: the main menu's pictures, then closes by itself; then playing's pictures, the plane pieces (not skin looks) and the town; other screens and the range behind; `Loading.town` holds Play until the town's parts and shapes are in |
| `src/server/LoadLog.luau` | Load recorder: each join's load times, device and room kind, plus room moves (Matchmaking), newest 50 kept in a DataStore; read in Studio with `require(game.ServerScriptService.FlyFightPaper.LoadLog).recent()` (Server VM, during Play) |
| `src/first/LoadingFirst.client.luau` | Runs before the game arrives (ReplicatedFirst): asks for the loading screen's pictures and font, all at once; the screen shows when they are in |
| `src/client/Options.luau` | Graphics quality setting: Auto (High, or light mode on a slow device), Low, Medium, High |
| `src/client/PlaneGlide.luau` | Other planes fly on while no word of them comes, and are eased over to where they are (tests: `tests/unit/PlaneGlide.spec.luau`) |
| `src/client/LightMode.luau` | Light mode ([why](../decisions/2026-12-22-weak-devices-may-look-plainer.md), [who gets it](../decisions/2026-12-24-home-sign-auto-graphics-and-the-pipe.md)). On Auto it switches itself on: at the start, on a phone or tablet slow at a short sum (`WEAK`, milliseconds; this PC takes about 0.75); on any device after two looks of 3 seconds in a row at the player's own flying with a middle frame slower than 50 a second, remembered for the next room of the visit. Low picked by hand is light mode at once; Medium and High keep it off. The match record keeps the sum's time (`light.cpu`; `read_matches.py` prints the frame rates by it). Dev > Room > Light mode decides instead once pressed, and the row under it shows the frames with it off and on. What it does: the plain room in place of the real one (hidden, still solid), plain desks past 400 studs, one simple shape in the skin's colour for a plane past 300, far decoration at rest (`InView.reach`), signs written only up close. **The vents above the ceiling stay real** (`Light.aloft`; Alan 2026-12-24: they were see-through, because the copy ends at the ceiling), only their rivets and creases go. Numbers at the top of the file |
| `src/server/Bootstrap.server.luau` | Server frame-time readout in Studio |
| `tools/art/make_materials.py` | Parts-rebuild pilot: cuts the shared town materials (cardboard grain and crinkle, cut edge, clock sticker, metal) from today's bell-tower pictures, and wood from today's abacus frame, into `assets/materials/` |
| `tools/art/kraft_pictures.py` | The town's shared cardboard (2026-11-30): a tiling kraft picture cut from today's monorail-station kraft (speckle + soft blotches, average kept at 203), its bump picture, and the soft darker-edge shading Decal `K.shade` puts on big cardboard walls (`python tools/art/kraft_pictures.py <repo> <outdir>`) |
| `tools/art/bell_tower_parts.luau` | Parts-rebuild pilot: builds the bell tower from plain parts + the shared materials beside a copy of today's (paste into Studio's command bar, Edit) |
| `tools/art/abacus_hall_parts.luau` | Parts-rebuild pilot 2: the abacus hall from plain parts (beads are squashed built-in balls) + shared cardboard, edge and wood, colours matched in town |
| `tools/art/cup_tower_parts.luau` | Parts-rebuild pilot 3: the stacking-cup tower from one sloped cup shape used 5 times (in-memory preview until uploaded) + plain-part windows, door and steps that follow the cup's slope |
| `tools/art/town_swap.luau` | Puts a rebuilt building into the town in place of today's pieces (loose parts named `<building>/...`, old pieces to `ServerStorage.TownOld`), or puts today's back; prints old and new bounds to check the fit |
| `tools/art/town_kit.luau` | Shared pieces for rebuilt town buildings (shared materials, windows, ledges with the cut edge, toy bricks, corner tape, clocks, pyramid roofs); put in front of a building's script |
| `tools/art/town_materials.luau` | The town's look pass (2026-11-30): gives every plain piece of a rebuilt building the material it is made of, by its name (book pages, book cloth, printed carton, crayon wax, toy plastic), then the soft wall shading; in small steps so Team Create keeps up. Run after `town_kit.luau` |
| `tools/art/material_pictures.py` | The look pass's four shared pictures and their bumps: page edges, book cloth, printed carton, crayon wax (`python tools/art/material_pictures.py <outdir>`; uploads in `assets/materials/`) |
| `src/client/TownLines.luau` | Soft pencil edges on the rebuilt town: a thin line in a darker shade of the piece's own colour round every big block, drawn on the player's device; off on Low graphics, and off for a building a scene has hidden |
| `tools/art/clock_tower_parts.luau` | Town rebuild batch 1: the clock tower from parts (426), measured from today's, colours matched in town |
| `tools/art/notebook_tower_parts.luau` | Town rebuild batch 1: the notebook tower from parts (521): ruled paper, spiral of metal rods with ball bends |
| `tools/art/milk_carton_tower_parts.luau` | Town rebuild batch 1: the milk carton tower from parts (170); its door faces -Z in the build frame |
| `tools/art/brick_water_tower_parts.luau` | Town rebuild batch 1: the brick water tower from parts (317); tank roof of stacked discs (no cone shape yet) |
| `tools/art/monorail_station_south_parts.luau` | Town rebuild batch 1: monorail station south from parts (227); solid tin with the track tunnel open (ray-checked), replaces its invisible walls |
| `tools/art/book_stack_garden_parts.luau` | Town rebuild: the book-stack garden (eight flat books, spines out, rounded spine edges) from parts (236) |
| `tools/art/open_book_hall_parts.luau` | Town rebuild: the open-book hall (a hardback lying open like a tent, page fans at both ends) from parts (118) |
| `tools/art/book_apartments_parts.luau` | Town rebuild: the book apartments (four flat books on a plinth, ribbon bookmark, roof garden) from parts (270) |
| `tools/art/book_stack_spire_parts.luau` | Town rebuild: the book-stack spire (eight books, turret, six-sided wedge roof) from parts (264) |
| `tools/art/porthole_book_tower_parts.luau` | Town rebuild: the porthole book tower (ten books, round windows, the fly-through porthole kept open, ray-checked) from parts (344) |
| `tools/art/book_stack_lookout_parts.luau` | Town rebuild: the book-stack lookout (six books, ruler board, red brick lookout house) from parts (297) |
| `tools/art/pencil_cup_tower_parts.luau` | Town rebuild: the pencil-cup tower (open kraft box, five hexagon pencils with disc-stack tips) from parts (249) |
| `tools/art/crayon_box_tower_parts.luau` | Town rebuild: the crayon-box tower (yellow box, green bands and zigzag, four crayons with disc-stack tips) from parts (219) |
| `tools/art/paint_jar_tower_parts.luau` | Town rebuild: the paint-jar tower (three stacked jars with ribbed screw lids, drips, curved windows) from parts (307) |
| `tools/art/tube_tower_parts.luau` | Town rebuild: the tube tower (eight-sided body, round toy-brick corner columns, studded rim) from parts (391) |
| `tools/art/tape_roll_tower_parts.luau` | Town rebuild: the tape-roll tower (kraft box, tape roll as a ring of boxes with its fly-through hole kept open, ray-checked) from parts (221) |
| `tools/art/pencil_pillar_tower_parts.luau` | Town rebuild: the pencil-pillar tower (seven kraft storeys, hexagon pencils at the corners, wedge tips) from parts (389) |
| `tools/art/tissue_box_tower_parts.luau` | Town rebuild: the tissue-box tower (three colour blocks, rounded windows; the tissue puff keeps today's 4 shapes, plain white) from parts (160) |
| `tools/art/sharpener_tower_parts.luau` | Town rebuild: the sharpener tower (kraft box, metal sharpener with wedge top, pencil, shavings as tilted discs) from parts (215) |
| `tools/art/cereal_box_tower_parts.luau` | Town rebuild: the cereal-box tower (kraft box at its odd angle, four open flaps, framed windows) from parts (340) |
| `tools/art/monorail_station_north_parts.luau` | Town rebuild: monorail station north (cardboard legs and top box, toy-brick trims; tunnel and road kept open, ray-checked) from parts (524) |
| `tools/art/banner_tower_parts.luau` | Town rebuild: the banner tower (three stepped kraft boxes, toy-brick corner posts, ruler bands, green banner) from parts (511) |
| `tools/art/juice_carton_tower_parts.luau` | Town rebuild: the juice-carton tower (two cartons, a juice box with its straw on top) from parts (79) |
| `tools/art/pencil_case_bridge_parts.luau` | Town rebuild: the pencil-case bridge (book-stack legs, rounded blue case; the opening under it kept open, ray-checked) from parts (266) |
| `tools/art/gateway_towers_parts.luau` | Town rebuild: the gateway towers (two card towers, a bridge with ruler parapets; the arch kept open, ray-checked) from parts (573) |
| `tools/art/jenga_tower_parts.luau` | Town rebuild: the jenga tower (15 layers of wood blocks with darker cut ends, slid blocks, windows) from parts (167) |
| `tools/art/ring_binder_tower_parts.luau` | Town rebuild: the ring-binder tower (binder on end, page block, spine windows; the rings kept open, ray-checked) from parts (248) |
| `tools/art/scissors_gate_house_parts.luau` | Town rebuild: the scissors gate house (kraft house, blades as an A over the door; the handles keep today's shape, plain red) from parts (178) |
| `tools/art/pencil_case_hall_parts.luau` | Town rebuild: the pencil-case hall (rounded blue case, zipper, open trough with an eraser and pencils on top) from parts (274) |
| `tools/art/glue_tower_parts.luau` | Town rebuild: the glue tower (rounded white bottle, blue label, framed windows, orange cap from discs) from parts (384) |
| `tools/art/paint_palette_school_parts.luau` | Town rebuild: the paint-palette school (two-floor school, teal columns; the palette keeps today's shape in plain wood, paint blobs as discs) from parts (235) |
| `tools/art/tape_dispenser_depot_parts.luau` | Town rebuild: the tape dispenser depot (red dispenser body with garage doors, cutter teeth, closed tape roll from cylinders) from parts (150) |
| `tools/art/eraser_hall_parts.luau` | Town rebuild: the eraser hall (two-colour eraser box, pencil-column porch, dome as a sunk ball with shavings lines) from parts (379) |
| `tools/art/stapler_offices_parts.luau` | Town rebuild: the stapler offices (kraft offices with yellow ledges, stapler on top from plain parts) from parts (202) |
| `tools/art/pencil_tin_tower_parts.luau` | Town rebuild: the pencil-tin tower (rounded blue tin, silver rim, tilted lid canopy) from parts (143) |
| `tools/art/ruler_stilt_tower_parts.luau` | Town rebuild: the ruler-stilt tower (three kraft rooms on four ruler stilts; the opening between them kept open, ray-checked) from parts (343) |
| `tools/art/sweet_shop_parts.luau` | Town rebuild: the sweet shop (shop front with display window; the lollipop keeps today's shape, plain cream, red swirl from thin boxes) from parts (438) |
| `tools/art/sticky_note_tower_parts.luau` | Town rebuild: the sticky-note tower (six turned sticky-note pads with sheet lines, framed windows) from parts (368) |
| `tools/art/egg_carton_market_parts.luau` | Town rebuild: the egg-carton market (pale card box, four shop fronts with striped awnings; the cups keep today's one shape, plain pulp colour) from parts (299) |
| `tools/art/chalk_box_depot_parts.luau` | Town rebuild: the chalk-box depot (kraft box, chalk-stick columns, roof tray of chalk) from parts (88) |
| `tools/art/block_arch_parts.luau` | Town rebuild: the block arch (two toy-block piers, flattened arch from wedge slabs; opening kept open, ray-checked) from parts (87) |
| `tools/art/log_cabin_tower_parts.luau` | Town rebuild: the log-cabin tower (crossed wood-cylinder logs with cut ends, cardboard roof) from parts (232) |
| `tools/art/shoebox_hall_parts.luau` | Town rebuild: the shoebox hall (kraft box, folded lid with awning, toy-brick props) from parts (93) |
| `tools/art/town_measure.luau` | Copies today's building to a compare spot and ray-scans one wall a ray per stud |
| `tools/art/town_depth.py` | Draws the wall scans as depth pictures (windows, ledges, rings show as shades) |
| `tools/art/town_features.py` | Reads one wall scan as numbers: wall depth, outline bands, every window and ledge |
| `tools/art/town_preview.luau` | Shows a rebuilt building at its town spot with today's hidden (nothing saved), or puts today's back |
| `tools/art/cup_shape.py` | Blender script: that one sloped cup shape as `assets/models/stacking-cup-tower/cup-shape.fbx` for upload |

## Tuning numbers
None in config; graphics options are in Settings.

## Related
- [Never trade looks for frame rate](../decisions/2026-10-10-no-quality-cuts-for-fps.md)
- [Performance research 2026-10-11](../research/PERFORMANCE-RESEARCH-2026-10-11.md)
- [Optimization research 2026-11-13](../research/OPTIMIZATION-RESEARCH-2026-11-13.md); before any speed work load the
  `roblox-optimization` skill (`.claude/skills/roblox-optimization/`) and run its before/after checklist.
- [Testing](../workshop/testing.md)
- [Milestones, Stage 4g and 11](../plan/MILESTONES.md)

Back to [HOME](../HOME.md)
