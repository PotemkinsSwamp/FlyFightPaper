# Full audit, 2026-12-26: is there a cheaper way to do this?

Alan, 2026-12-26: "look through all the code ... every asset ... is there a less CPU intensive way? Is there something that's less heavy on RAM?"
The goal: 60 frames a second on a device with an old processor and 4 GB of memory. His rule for this pass: nothing may look different, and no
extra "light" copies of skins (more to load). Where the time goes: [performance](../systems/performance.md),
[where a frame goes](WHERE-A-FRAME-GOES-2026-12-21.md).

**How it was done.** Every script in `src/` was read by five helpers, the place was counted in Studio, and our scripts were timed while flying
in a full match (12 planes, FFP Test, 26 December). **How sure:** the timings are from Alan's PC while other programs kept it busy, so shares
are good and milliseconds are not. No phone was measured. **Did it help?** The same match flown with the old scripts and the new, each frame's
script time counted in runs of one fixed sum (so a busy PC cancels out): light mode 14.6 and 12.1 before, 9.7 and 9.9 after; full looks 16.6 and
17.5 before, 16.3 and 13.7 after. One match each, and the bots wore different trails.

## Found and fixed, looks the same (on the `part-upgrades` branch; not published)

| What | Before | Now |
|---|---|---|
| Which hangar a plane stands in | searched thousands of town pieces ten times a second: about a fifth of our script time at the desk, 7% flying | a kept list of the 12 hangars |
| A plane changing back to its plain paper | the game stopped about 120 ms (344 at worst) for a piece whose shape wasn't in memory | shape loaded first, in the background: 0.04 ms |
| The flight screen's aim marks, diamonds and arrows | walked all planes four times a frame, asked for each one's place on screen up to four times | once |
| Its bars and gauges | some 350 settings rewritten ten times a second | only what changed; phone buttons only on phones |
| The clip glint, match tips, frame record | full work every frame, seen or not | only while there is something to show; tips ten looks a second |
| Notes that dodge the aim marks | made the engine lay the whole screen out again every frame | the marks' own numbers |
| Crayon words | one new number rewrote about 50 settings on 3 copies, then the phone's word swap ran on all 4 | the words only |
| Moving skins, own-gun parts, boosters, themed shots | animated behind the camera too | rest while out of view |
| Shark Jet and Race Car | rebuilt their shape each time they crossed 200 studs | asleep only beyond 300 |
| Airspace ghosts and confetti, boost lines, trail pieces | rewritten every frame, unchanged or unseen | only when changed or seen |
| Town outlines | about 3,000 built at join even on Low, where they are hidden | built only when shown |
| Leaderboard, Missions page | rebuilt whole every refresh | only when something on them changed |
| Going into a match | 18,000 town pieces looked at in one frame | a slice a frame |
| Results screen, tutorial, fold camera, winners' scene | hidden work, or whole-town searches in one frame | skipped, remembered, or done in the pass already running |
| Your own hangar's boards | cost the same from anywhere in town | off past 900 studs (a dozen pixels tall) |
| Server: guns' heat, eraser warning, hangar safety, voice check | written up to 60 times a second to every phone, some for bots nobody reads; whole save copied 10 times a second a player | only changes, players only, 15 a second |
| Paper parts | 730 to 2,719 triangles a plane | slim Crisp pieces **replace** today's (393 to 1,017), so nothing extra loads: uploaded and in FFP Test's Studio. Crumpled is heavier than today on four of the six planes (888 against 730 on the starter) |

## Found, looks the same
Rows 3, 5 and 6 are done and row 2 is ready to upload; row 1 turned out not worth it ([second round](../systems/performance.md)).
Biggest first. Each needs its own build and check.
1. **Skins' hidden and flat triangles**, replacing the skin's own file: Dragon 7,964 to about 5,900, Pixel Invader 3,588 to 690, Crystal Jet
   3,980 to 2,170, Phantom 6,000 to 5,000. Needs new uploads: Alan's go, with a before and after picture for each.
2. **Town shapes the same way:** cars 371,000 triangles, lamps 295,000, bushy trees 237,000, lollipop trees 129,000 (the town is 1.76 million).
3. **About 30 nearly see-through pictures, half the screen wide each, are drawn the whole visit** (`Loading.luau`, KeepDrawnPlay) so menus are
   sharp at once. On a phone that may be the graphics chip's biggest waste. Needs a look on a real phone: done wrong, menus go blurry.
4. **The launch click builds the whole throw at once** (`LaunchThrow.luau`): a hitch at the best moment.
5. **The whole save goes to each player every 3 seconds** (`RoundRuntime.luau`), and the whole match view 10 times a second.
6. **Hangar furnishing:** a whole hangar in one tenth of a second at the start of a match (`HangarWalls.luau`).

## Memory, still to do
In Studio a match used about 2.9 GB, of which about 0.8 GB was pictures; Studio itself is in there, so a phone's number is lower and not known.
- **All skins keep loading during matches** (`Hangar.warmSkins`), so the hangar opens at once: 2,814 skin pictures' worth. Pausing it on 4 GB
  devices would save the most, but skins then appear a moment later. *Alan's choice.*
- The hangar room is kept for the whole visit; about 18 avatar copies are kept for emotes; torn-paper shapes are never thrown away; screens
  such as Daily Gift (about 750 objects) and Results (about 1,770) are built at join and kept; all 150 or so sounds are loaded at join.
- 12 hangars are fully furnished (3,000 to 4,000 pieces). Alan chose real ones for everybody.

## Looked at and left alone
- **Skins hide the plane under them completely:** 0 triangles, measured.
- **Bots' steering is sent to every phone.** Moving it out of the plane was tried: the bot stops flying.
- **The classroom kids** already rest out of view; skipping frames would make them flicker between two poses.
- **Legendary trails** already redraw only as often as the distance needs.

## Alan's choices
1. Pause skin loading during matches on 4 GB devices? (Saves memory; a skin may show a moment late in the hangar.)
2. Slim skins, before and after pictures first, then upload over the old files?
3. Merge the far hangars on slow phones only? (Looks slightly plainer far away.)
