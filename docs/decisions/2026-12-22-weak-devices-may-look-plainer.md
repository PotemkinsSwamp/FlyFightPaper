# Weak devices may look a little plainer to run faster, and flying should feel smoother

**Decided:** 2026-12-22 (Alan, late evening)
**Now (2026-12-24):** the half-and-half test is over, slow phones start in light mode and everybody is on Auto ([decision](2026-12-24-home-sign-auto-graphics-and-the-pipe.md)).
**Now (2026-12-30):** kids go plainer from 300 studs on (body, hair, one hat), the winners' scene keeps the simple town with the winners in full ([plan](../plan/SLOW-PHONES-PLAN.md)). Low mode may also drop far planes' outlines (**never those of planes near enough to fight**: "game breaking"), far hangars' furniture, far kids' small things and the lamps (Alan: "lets just build these changes into low mode"); numbers on the [performance page](../systems/performance.md).
**Status:** his direction; a plan is offered (below), nothing built. It narrows [Never trade looks for frame rate](2026-10-10-no-quality-cuts-for-fps.md) for slow devices only: everybody else's picture stays as it is.

**Alan:** "if you're not getting 60 frames, because the nose lags behind the cursor, it feels so choppy ... on phones, that must be a huge thing. So a lot of people might
just be leaving because the game just feels impossible to play ... I'm wondering if we can increase the frame rate on lower end devices without it looking horrible. And also, make it
more smooth to fly at the same time. So that's what we're going to do next."

## What the live records say (142 people in the public beta, 2026-12-22)
| Device | People | Slowest quarter | Middle | Under 30 a second |
|---|---:|---:|---:|---:|
| Phone | 70 | 24 | 38 | 37% |
| Tablet | 46 | 36 | 51 | 19% |
| PC | 26 | 56 | 60 | none |

| First match ever, frames a second | People | Shots that hit | Left before its end |
|---|---:|---:|---:|
| Under 20 | 14 | 1.0% | 78% |
| 20 to 30 | 18 | 2.6% | 83% |
| 30 to 45 | 23 | 6.7% | 86% |
| 45 to 56 | 27 | 7.4% | 96% |
| 56 and up | 54 | 8.8% | 77% |

- **He is right that it spoils the game:** under 20 frames a second people hit about a ninth as often as at full speed.
- **Not proven: that it makes them leave.** Most first-timers leave early at every frame rate. Few people a row, and somebody who left at once has no frame rate in the record.
- Run it again: `python tools/read_matches.py`, under "first matches at".

## Read again (2026-12-23, 04:40; 252 matches, 185 first matches)
**Alan:** frames have to come down before the next round of ads, and trails are not it, "because if people are in beginners matches, there's not even that many trails". He is right: next is light mode switching itself on, not the ash clouds.
- **Phones got worse with the live version, or the crowd changed:** on 2414 the middle phone ran at 45 and 12 of 49 were under 30; on 2428 27, and 35 of 61. Tablets the same (53 and 57); PCs under 30: 0 of 26, then 5 of 14. 46 of those 61 phones came between 22:00 and midnight. The player-side changes between
  the two were read line by line: nothing heavy found. Not settled.
- **Frames don't show as the reason people leave:** of first-timers on phones, gone within a minute: 31% under 20 frames, 24% at 56 and up (13 and 21 people); PCs at 56 and up 33% (24 people). They do spoil the play: 1 to 2% of shots hit under 30 frames, 10% at 56 and up.
- 75% of first matches had no takedown at all, and 68% of all the times people went down were crashes.
- **The room as it is loaded on every device, all the time:** 19,385 pieces, 4,798 pictures, 304 lights (FFP Test, Edit). No phone has ever been profiled.

## On two real phones, and into the public game (2026-12-23, 04:43 to 05:00)
Alan published the branch to FFP Test (version 49) and flew it. iPhone Duo: 60 frames with it off and on, longest frame 37 ms. iPhone 12 Pro Max (graphics by hand on full, 3% battery): light mode came on by itself; 57 before, 51 after, longest frame after 69 ms, worst second of the match 11.
His words: "it did switch, and I didn't feel it ... it felt smooth the entire time ... I honestly didn't even notice it visually that it had changed." So: the look and the switch pass; no gain in speed shown yet (it switches when a phone has already slowed, so before and after is no fair test). No seconds-long freeze on either.
- **Who is slow:** the last live joins name a screen, not a phone. Three visits with the narrow screens Android phones have (836x411, 899x436, 720x360) last read 39, 32 and 6 while loading; two with iPhone screens 60 and 46. No Android has run light mode.
- **Alan, the same morning:** "bring our live public version up to date with the FFP changes. All of them." Offered with it and part of his yes: **half of the slow players go without light mode for the first days** (`COIN` in `LightMode.luau`, by account number; none in FFP Test), so the match records can say whether it helps (`python tools/read_matches.py`, "light mode"). Then `COIN` goes to false.

## What the code does today
- **Every new player starts on High graphics,** weak phones too (`ProfileSchema`, `quality = "High"`): shadows for the whole town, light rays and glow. Low and Medium exist in Settings;
  nothing picks them for a slow device. **But switching to Low would do little for a weak phone:** Roblox turns shadows off by itself below its level 4 of 21
  ([Improve](https://create.roblox.com/docs/performance-optimization/improve)), and lowers the other effects too.
- **The nose trails the cursor by about 155 ms even at 60 frames a second** (worked out from `FlightRules.autopilot`, `autopilot_settle_per_s` 8 and `orientation_response` 35; not measured in
  Play), and by about 180 ms at 11. So the wait is mostly built in. What a slow picture adds is jumps: in the same steady turn the nose moves 1 degree between pictures at 60, 2 at 30, 5.5 at 11.
- The nose itself is not to be changed (Alan, below, plan step 1): with enough frames the wait doesn't bother.
- **Not known: what slows the phones,** drawing the town or our own scripts. The record keeps only the average and the worst second.

## Found while planning (2026-12-22, night)
- **At Roblox's lowest level most of the town and the walls are not drawn at all** ([three levels, one spot](../../.planning/roblox-graphics-levels.jpg); the public
  game's place in Studio, Edit, five spots): 8 to 75 draw calls there, 173 to 360 at level 3, 540 to 952 at 21. Whether weak phones sit that low is not known; draw calls in the record would tell.
- **Why it vanishes, and the way round it** (measured in Studio, Edit, with test pieces): Roblox draws a thing only if its nearest edge is within 500 studs of the camera at level 1, 800 at
  2, 1,000 at 3, 1,500 at 4 to 10, over 4,000 at 21; planes too. One merged piece counts as one thing: a wall 2,400 studs away was still drawn at level 1, because the near edge of its piece was
  within 500. A `MeshPart` is at most 2,048 studs long; a `SpecialMesh` scaled up was drawn from 4,000 studs away.
- **What is behind the camera already costs no drawing** (0 triangles at every level in the same test), nor does what a building hides. Only our own scripts still work there.
- **A likely cause, not proven: the processor.** Alan's PC spends 5 to 7 ms on an ordinary frame, mostly processor work spread over many small jobs
  ([where a frame goes](../research/WHERE-A-FRAME-GOES-2026-12-21.md)). A phone about 4 times slower would run at about 38, one 6 to 8 times slower at about 24: what the records show.
- **Two versions can't be compared by the hour they were played.** First-match phones: middle 45 on 2414 (48 people), 28 on 2428 (20). But 2414 itself had 25 at 14:00 to 16:00 and 59 at 16:00 to
  18:00, tablets did not change (51 and 51), and nothing heavy was found in the player-side code between the two. So a gain needs a comparison inside one version.

## The plan (offered 2026-12-22, waits for Alan's yes)
1. **The nose stays as it is.** Alan, the same night, dropping the Dev button offered here: "the nose is not really a problem. It's the problem of the nose combined with the frames. The nose is not a
   problem if the frames stay above 50." So the one job is frames, and **50 a second is the bar**: 25 of 72 phones, 28 of 48 tablets and 21 of 26 PCs reach it so far.
2. **Light mode, picked by the game** for a device under 50 frames a second in its first seconds of flying (47 of 72 phones, 20 of 48 tablets, 5 of 26 PCs so far), one step at a time: our own
   graphics setting goes to Low; decoration stands still; other planes' trails and moving skin parts get simple; and the town and walls are swapped for **one light copy**. Alan, the same night: "we
   need the light mode to keep the buildings and walls", "low resolution versions", "preserve frames but also the structure and look of the world". The copy: the same shapes, merged into a few
   pieces, windows and small things painted on; the real pieces stay unseen for crashes. A sample of one block and the walls to Alan first, beside the real one; it needs an upload, his go.
   **The sample is made, and Alan says yes to its look (2026-12-23):** the whole room, not one block
   ([one corner](../../.planning/light-town-sample.jpg), [the middle](../../.planning/light-town-sample-middle.jpg), [close up](../../.planning/light-town-sample-close.jpg)).
   Made from the real pieces by `tools/studio/light_town.lua` (seconds a run, nothing saved, nothing uploaded). Studio Edit, five spots:

   | Roblox's level | Real room, draw calls | Real, million triangles | Light copy, draw calls | Light, million triangles |
   |---|---|---|---|---|
   | 1 | 4 to 52 (most of the room is missing) | 0 to 0.08 | 29 to 30 | 0.21 |
   | 3 | 66 to 236 | 0.06 to 0.61 | 32 to 57 | 0.21 to 0.27 |
   | 5 | 73 to 328 | 0.07 to 1.02 | 48 to 64 | 0.28 to 0.32 |

   So at level 1 the copy buys the look, **not** frames: it draws more than today's half-empty room. From level 3 up it is mostly lighter. No phone has run it, and we don't know which level slow
   phones sit at. Plainer in it: no schoolyard outside the windows, tubes without their stripes, patchy desk runways; about 25 kinds of classroom things (planets, pencils, plants) can't be copied and stay real.
   **His condition (2026-12-23):** "this is good as long as we can make sure that our game can sense waht the device can handle and automatically adjust their settings to give them the best expereince and
   work with robloxs native settings cause we still want to make sure the walls and buildings are still being rendered in." So the light copy has **two** triggers, not one:
   - frames under 50, and
   - Roblox's own graphics level being low, whatever the frames: at levels 1 and 2 today's walls and buildings vanish even on a phone that runs at 60. A game can't read that level while it is on Automatic, so it has
     to be worked out from what is drawn (`Stats.SceneDrawcallCount` and `SceneTriangleCount` jump between levels). **Proven the same day, below.** A level the player picks by hand can be read (`SavedQualityLevel`).

   **The leaderboard must still be there when you fly by (Alan, 2026-12-23).** Tested in Edit with stand-in writing on the real board: at level 1 the writing and photos show over the light copy up close, and vanish from
   about 500 studs away, today and in light mode alike, leaving a blank board. To build: a plain far version of the writing on the copy, which the real writing replaces as you come near.
   Also to fix before it ships: the brown patches on the desks' runways.
   **The goal, sharpened (Alan, 2026-12-23):** "we need a way to get these low-end devices up to 60 and also seeing an illusion of the world", because "there will be planes that are 1,000 studs away that
   aren't being drawn that will kill them". So: 60 frames, the whole room as at least an illusion, and far planes drawn. Shown in Edit the same day
   ([before and after, three planes at 1,000 studs](../../.planning/light-town-far-planes.jpg)):
   - **The plainest copy** (`_G.LIGHT_FAR = true` in `tools/studio/light_town.lua`): 111,000 triangles in 19 meshes instead of 207,000 in 28, and it still reads as the same town.
   - **It costs the processor nothing we can measure.** Render time at level 1 on Alan's PC, middle of nine looks: empty sky 1.93 ms, the light copy 1.97, today's half-empty room 2.17 (each wobbles by 0.2 or more).
     So drawing the town is not what holds a phone at level 1 back; the frames have to come from the rest of the processor's work (our scripts, planes, trails, boards, physics). Not measured at level 1 yet.
   - **Planes past 500 studs are not drawn at level 1 today**, not even with an outline (`Highlight`), while five of the ten guns reach further: staple 800, rubber 1,050, eraser 1,600, pencil 1,797, paperclip 2,419.
     A stand-in mesh held open to 2,040 studs, like the walls, is drawn at 1,000 and 1,480 (tested). A `BillboardGui` on an undrawn part is drawn too. To build: one stand-in a plane, shown only while the real one is too far to be drawn;
     the same question for the shots themselves.
   **What a frame costs at Roblox's lowest level (Studio Play, 12 planes, regular bots' skins, Alan's PC, 2026-12-23; `.planning/engine-research/lowest-level.lua`):** 7 to 8 ms, the same as at top graphics.
   So Roblox turning itself down hardly helps a slow phone: the processor's work stays.

   | At level 1 | Average frame | Slowest 5% over |
   |---|---:|---:|
   | Today | 7.95 ms | 11.8 ms |
   | Without the town's pieces, the other planes' looks and the signs | 5.08 ms | 7.1 ms |

   **What the game's own work goes to there, roughly:** the other planes (pieces, skins, trails, moving guns) a third, the town and room a fifth, the HUD an eighth, signs, shots, kids and fans together an eighth, the rest Roblox's own.
   One at a time (each run wobbles by about half a ms): other planes' looks 1.4 ms, the town's and room's 17,000 pieces 1.2, our HUD 0.6, signs 0.4. Of our scripts' time nearly half is decoration (trails, moving weapon parts and skins, the seated kids, fans).
   About 1.7 ms of every row is the PC's own (handing over the picture, Studio's windows), so on a phone the share saved is bigger. **An estimate, not a promise:** the middle phone (38 frames) reaches 60, the slowest quarter (24) gets to somewhere from 43 to 55.

   **How far Roblox draws can be sensed (proven in Edit, `.planning/engine-research/draw-distance-probe.lua`):** a piece of 6,000 specks 40 studs wide, held at a distance ahead, moves `Stats.SceneTriangleCount` by exactly 6,000 when it is drawn and by 0 when it is not:
   450 studs from level 1, 650 from level 2, 900 from level 3, 1,250 from level 4. `Stats` can be read by an ordinary game script (checked in Play); the level itself can't, and a script may not set it.
   **Uploaded with Alan's yes (2026-12-23), not in the game yet:** 22 meshes and 2 pictures, listed in `config/light-town.json`; built back from the uploads alone in 3 seconds and photographed at Roblox's lowest level
   ([picture](../../.planning/light-town-uploaded.jpg)). The globe, the books and the desks are fixed, a green hedge stands outside the windows, and the board has a far version of its writing with plain marks for names and numbers
   (`tools/light_board.py`), its own piece, to be hidden while the real writing shows. The stand-in plane is among the 22.

   **Steps 1, 3 and 4 below are built (2026-12-23, night), on the git branch `light-mode`, not on `main`: off by default, switched by Dev > Room > "Light mode".** Seen in Edit:
   the switch shows the whole room and hides 23,251 real pieces and pictures (about 0.1 s on Alan's PC at once, so it is spread over frames). Moving eleven far stand-ins costs nothing measurable.
   - **Desks (Claude's choice):** in the first upload the desks are baked into the town, so the launch throw's hangar doors would open inside a closed plain hangar. New: every desk is its own piece, the real one within 400 studs, the plain one beyond
     ([both, from 400 studs](../../.planning/light-desk-near-far.jpg)). Uploaded with Alan's go the same night (15 free shapes: 7 town, 6 room, 2 desks), in the branch's config; pictures, posters, board and stand-in plane as before.
   - **Shots from far away: nothing built.** An ordinary shot's streak is half a stud wide, so about a pixel or less past 500 studs, and Roblox draws it from there on. The big ones (a Mythical's shot, the pencil rocket) not checked.
   - Each skin's far colour is in the config, picked from its own picture; a new skin needs its row (a unit test says so).
   - The winners' scene gets the real room back; far planes have no trail; light mode flies on our Low graphics and leaves the player's setting alone.

   **Measured in Play (2026-12-23, FFP Test in Studio, Alan's PC, Roblox's lowest level, 11 bots, my plane on autopilot; `.planning/engine-research/light-play.lua`):**

   | | Middle frame | Average | Slowest 5% over | Draw calls |
   |---|---:|---:|---:|---:|
   | Light mode off | 6.96 ms | 7.51 | 12.0 | 385 |
   | On | 4.23 | 5.59 (with the switching itself; 4.53 when steady) | 6.3 | 104 |
   | On, the hidden pieces taken out too | 4.43 | 4.81 | 7.4 | 101 |

   So the middle frame is 39% shorter, and hiding saves as much as taking out. **Nearly every plane was far away in that run (0.1 near): a close fight of many planes is not measured.** Every plane near the camera was whole and in one piece.
   **Alan, watching it: "there is HUGE frame drops everytime it has to load something in".** He was right, two causes, both fixed on the branch the same night:
   - *The switch itself* (my test flipped it every few seconds): off froze the picture for 177 ms, on was rough for 0.4 s. Now a small share of every frame: worst frame 7 to 11 ms in Edit.
   - *A plane becoming whole again:* one frame of 11 ms on average, 27 at most, against 4.5. Its big trail was thrown away and built anew: volcano 27 ms, dragon 16, spray paint 13, measured one by one in Edit. Now it waits out of the world and starts afresh:
     all 18 kinds come back with a worst frame of 6 to 8 ms. **The live game (2428) has the same stutter for everybody, at every take-off of a plane with a big trail;** the branch fixes that too.

   **The second Play, the same night, with those fixes in** (the PC was full: another session ran 48 `node` programs, so its times stand for a starved processor, not for this PC):
   - From one spot at the lowest level, today's town is mostly missing and light mode's is whole ([both](../../.planning/light-mode-vs-today.jpg)). Planes 1,092, 1,613 and 1,897 studs away show in their skins' colours, outline on. The launch's hangar and doors are right.
   - Starved like that, a middle frame took 28.6 ms with it off, 14.7 on. Circling over the planes for 12 s, 7 came near and the worst frame was 42 ms (51 with it off): the stutter at each arrival is gone.
   - **Not explained: two freezes, 1.4 and 2.0 s,** in the first 30 s after switching on, with no plane changing at that moment. The full PC may be why; not proven. Done on a quiet PC the same night, next.

   **The third Play, on a quiet PC (2026-12-23, 02:19; his go; FFP Test in Studio, Roblox's lowest level; `light-freeze.lua`, `light-server.lua`, `light-fight.lua`, `light-memory.lua` in `.planning/engine-research/`):**

   Ordinary flight: middle frame 6.41 ms with it off, 4.18 on (35% shorter). Without the freezes below, no frame over 25 ms in 30 s after switching on; switching off gave one of 70 ms, four planes coming back at once.

   | A close fight: 11 planes held within 300 studs, all in view | Middle frame | Slowest 5% over |
   |---|---:|---:|
   | Their own looks, light mode off | 9.00 ms | 15.8 |
   | Their own looks, on | 9.22 | 15.9 |
   | Every plane in a heavy skin and trail, off | 16.66 | 26.1 |
   | The same, on | 15.96 | 25.3 |
   | The same, on, without trails | 6.38 | 11.4 |

   - **Light mode as built does nothing for a close fight, and the trails are why:** with every plane in a heavy one they take about 10 of its 16 ms. That is the worst room there can be, not a usual one. So lighter trails are needed.
   - **What a big trail costs our own scripts** (Edit, `trail-steady-cost.lua`; ms a frame for one trail): Rocket Smoke 1.03, Doodle Line 0.65, Pixel Burst 0.62, Shard Dust 0.53, Spirit Wake 0.42, Volcano 0.36, the others less. Redrawn 15 times a second
     instead, most fall by a fifth to a half: not enough alone, so a lighter trail needs fewer pieces too. (Frame times for one trail at a time wobbled more than what they measured, so they are not used.)
   - **How the trails get lighter (Alan, 2026-12-23).** He asked whether it can be done without losing their look. Agreed ("ok"): a new version nobody can tell from the old goes to **every player**; one that can be told goes to light mode only; the far, faint end of a
     trail may become flat particles, everything near the plane stays 3D. One trail at a time, old and new side by side, moving.
     - **Doodle Line: done, and it goes to everybody.** Alan, watching both fly: "they look the same" ([one moment, old above new](../../.planning/doodle-line-old-new.jpg)). Its two spirals are one bending shape instead of 144 sticks, and its drawings are told only what
       changed: 0.83 ms a trail before, 0.20 now (Edit, twelve of each, turn and turn about). On the branch (`6935cbb3c`), not in a match yet.
     - **Rocket Smoke: done, and it goes to everybody.** Alan, watching both fly (2026-12-23): "it looks the same" ([one moment from four sides, old above new](../../.planning/rocket-smoke-old-new.jpg)). About 330 loose puffs are now about 40 joined clumps of eight, and the fire's 60 balls six joined lengths; all of it stays 3D, no flat
       particles were needed. 2.95 ms a redraw before, 0.29 now (Edit, twelve of each, turn and turn about; earlier pages' 1.03 was our script alone, with four flying). No more triangles than before. The hangar's page keeps the loose balls. On the branch (`37fc1d2e1`), not in a match yet.
     - **Pixel Burst: done, and it goes to everybody.** Alan, watching both fly (2026-12-23): "looks the same" ([one moment from close by, old above new](../../.planning/pixel-burst-old-new.jpg)). A burst always divides the same way, so three bursts are built once at every thirtieth of a second and swapped like a flipbook, still real cubes; the crumbs fly in clumps
       of fourteen. About 680 loose cubes are now about 45 shapes: 2.98 ms a redraw before, 0.25 now. The hangar's picture is the same cube for cube. On the branch (`91d36c530`), not in a match yet.
     - **They were not the three dearest (measured 2026-12-23, `trail-all-cost.lua`).** The list above timed only a part of each trail and left out its loose pieces, and 15 trails altogether. Through the game's own code, eleven planes in the
       same trail (Edit, lowest level, ms a trail in a frame): **Coin Spray 4.5, Pollen Bloom 2.9, Leaf Flutter 2.6, Dragon Embers 1.5, Volcano 1.2, Shard Dust 0.7**; the lightened Rocket Smoke 0.5, Doodle Line and Pixel Burst 0.1; every other trail under 0.55, most under 0.3.
       And the heavy fight in the table held only one of the three lightened ones, Pixel Burst; `light-fight.lua` now also flies those three, old against new.
     - **The six dearest: built in one go (Alan, 2026-12-23: "why cant we just apply the techniques ... on all the trails", then "go ahead"), and they go to everybody.** Alan, watching old and new of all six fly side by side: "they look the same to me" ([old above new](../../.planning/six-trails-old-new.jpg)). Our script for eleven planes in one trail,
       ms a step at 60 a second, before and after (`trail-all-cost.lua`'s fight, Edit): Coin Spray 29.7 to 6.4, Pollen Bloom 24.2 to 5.1, Leaf Flutter 21.4 to 6.9, Dragon Embers 15.3 to 6.5, Volcano 10.6 to 6.0, Shard Dust 6.1 to 4.3. On the branch, in no match yet.
       The other 25 are cheap already and stay as they are.
     - **The close fight measured again (2026-12-23, 04:09 and 04:21; his go for each; FFP Test in Studio, Roblox's lowest level; `trail-test-copy.py`, `light-server.lua`, `light-fight.lua`).** Middle frames in ms, 11 planes near and in view:

       | | The third Play, 02:19 | 04:09, a fault in it | 04:21, the fault fixed |
       |---|---:|---:|---:|
       | Every plane in a heavy skin and trail, light mode off | 16.66 | 15.28 | 13.79 |
       | The same, on | 15.96 | 14.89 | 14.92 |
       | The same, on, without trails | 6.38 | 6.45 | 6.52 |
       | The nine trails in their old version, on | | 22.19 | 23.39 |
       | The nine in their new version, on | | 15.66 | **12.56** |

       So a fight of these nine takes 46% less time a frame, and what the trails themselves add fell from about 17 to 6 ms. The heavy mix gained only about 1 ms: three of its eleven trails are among the nine.
       Their own looks, 04:09 only: 7.74 ms with light mode off, 7.88 on. Light mode itself still does nothing for a close fight.
       **The nine on his own plane, just after take-off, look as they should** ([seven of them](../../.planning/own-plane-trails-play.jpg); Coin Spray and Pollen Bloom seen too, Coin Spray before the fix).
     - **The fault: the new trails filled the room Roblox gives a player for shapes made in code** (`EditableMesh`; moving skins such as Shark Jet need it too). About 260 ready-made shapes stayed in it, so in the first Play some trails fell back to loose pieces and Rocket Smoke's joined fire was not built. The test's old copies made it worse,
       but a long evening with many trails could have done it to a player. **Fixed on the branch (`0e25f8cad`, `FinishedShape.luau`):** a shape that never bends is handed over as ordinary art and its editable copy let go. In the second Play the room for 6 more growable shapes was still free with all the trails built (about 5 in a match before any of this).
     - **What is left in the heavy mix, 8.4 of 14.9 ms:** the ash clouds of Volcano and Dragon Embers first (1.1 to 1.3 ms a redraw each), then Spirit Wake and Spray Paint (0.8 to 0.9). An estimate from the Edit timings, not measured apart in a Play.
   - **Two more freezes, 4.6 and 5.3 s, one in each of those Plays,** the server's half standing still too, outside the timed parts. By the clock each began within about two seconds of a switch to light mode; four more switches in the second Play gave no frame over 38 ms. So a link is likelier than it was, still not proven.
   - **The freezes came back: 1.5, 1.1 and 2.4 s,** all with light mode on; none in about 55 s of it off, too few to prove a link. The whole Studio program stood still, the server half too, inside Roblox's drawing step. Not the cause: the full PC, the graphics card's memory
     (5.4 of 16 GB used), the plain room (60 s of flying through it in Edit: worst frame 16 ms). Studio also froze for 1.6 s on 2026-12-13, long before light mode. Real players on the live game don't have such freezes: of 43 PC seats at 56 frames or more, one had a second under 30 (25), none under 10.
     **So probably Studio's own, not proven.** What would settle it: light mode in the real Roblox app, in FFP Test (his go to publish there).

   **To build (1, 3 and 4 as above; 2 and 5 not begun):**
   1. Load the copy only when it is needed, show it and hide the real pieces (their Decals too; collisions stay). Check in Play that hiding saves what taking out saved.
   2. When: under 50 frames in the first seconds of flying, or Roblox drawing less far than about 1,250 studs (the probe above). Back to the full look only with room to spare, never flipping back and forth. A player's own choice in our Settings wins.
   3. **Other people's skins and trails always show up close, on every device (Alan's ruling, 2026-12-23):** "We can't remove seeing the skins ... that makes you want them", and full detail is for "only the things that you can
      reasonably see, like them up close to you ... within a few hundred studs". So light mode goes by **distance, not by a number of planes**: within about 300 studs (Claude's number, to be tried) a plane has its full skin, trail and
      moving parts, however many are there; further away it is the one-piece stand-in, in its skin's main colour (Claude's choice, so a skin still tells from afar), with an outline that is easy to see and a plain ribbon or no trail. If a close fight of many planes is still too slow,
      something else gives way, not the skins. Menus, the hangar, the fold cam and the winners' scene keep everything. Shots from far away: check that they are drawn too.
      **Loosened the same night (Alan, 2026-12-23), and this wins over the 300 studs above and in the 01:25 handoff:** "it doesn't have to be a rule within 300 studs, but at a certain point ... if they're close to them, they need to be able
      to see their trails and their skin. And then everything else around them can be lower, and maybe they see a lower quality version of the trails." So: how close is close may shrink on a weaker phone, but never to nothing; the skin up close is the real one;
      the trail up close always shows and may be a **lighter version that is still recognisably that trail** (fewer pieces, fewer redraws a second). Trails are close to a quarter of our scripts' time at the lowest level (`LegendaryTrailEffects`, `PlaneTrails`, `EffectThrift`).
      His eyes on the lighter trails, beside the real ones, before they ship.
   4. Decoration rests in light mode: moving weapon parts of far planes, seated kids, fans, signs nobody can read. **His yes to this "gets simpler" plan, 2026-12-23.**
   5. The record: frames before and after, how far Roblox draws, which steps are on, and the coin flip.
3. **The record** keeps the frame rate before and after each step, draw calls and the graphics card's time. For the first days a coin decides which slow devices get light mode.

Pages it touches: [performance](../systems/performance.md), [flight](../systems/flight.md). Back to [decisions](README.md)
