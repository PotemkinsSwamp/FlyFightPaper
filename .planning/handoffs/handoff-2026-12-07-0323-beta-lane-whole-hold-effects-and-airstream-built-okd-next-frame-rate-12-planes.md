# HANDOFF — 2026-12-07 — Boosters: effects and sounds last the whole hold, the airstream is on the player's screen, Alan said yes to all three films; next the frame rate with 12 planes

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/shared/BoosterSpin.luau, src/shared/Airstream.luau, src/client/BoosterMotion.luau, src/client/ChaseCamera.luau, src/client/Audio.luau, tests/unit, .planning/boosters/whole-hold, docs
**Time:** 2026-12-07 03:23 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the booster redo's last check. The bottles spray
and sound for the whole hold, the balloon's jet and hiss run to the empty tank, and wind lines stream past the edges of
the player's own screen while boosting (tests 915). Alan watched three films from real flights: "yes to all three".
Next: **measure the frame rate with 12 planes, the heavy case being every plane holding a Twin Bottle Rockets boost**;
done when it holds 60 frames a second on Alan's PC, or he has the number and what it would take. Nothing started.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)
> (its last three bullets before "Order": the beats, what was built with numbers, his yes). Memories:
> studio-not-drawing, no-quality-cuts-for-fps, mute-studio-tests, play-runs-to-check-are-authorized, effects-last-as-long-as-the-thing-works.

## STATE (verify before acting)
- HEAD = this handoff's commit on top of `ca352e538`, on main, pushed by the commit hook. The skins lane commits to main too (its `ca352e538` carried this lane's STATE.md line, since both lanes edit that page). Confirm: `git log --oneline -6`, `git status --short`.
- Tests: 915/915 in a muted Play on `b4cd1d35f`'s code (after it only a comment in `Airstream.luau` changed). Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper; ids change: `list_roblox_studios`; "Chum-a-Chum" is Alan's other project, never touch): in Edit, DevMute clear, Rojo NOT running. **In Edit by hand, matching HEAD** (byte counts, line ends as LF): BoosterSpin 12564, BoosterMotion 17919, BoosterSpin.spec 12437, Audio 28014, ChaseCamera 7189, Airstream 4345, Airstream.spec 4192 (the last two are new ModuleScripts made by hand: `Shared.Airstream`, `FlyFightPaperTests.unit["Airstream.spec"]`), SkinPieces 15093, Generated.Catalog 26483, CombatEffects 30476; plus the 30 `boost_twin-caps` looks. Compare before a Play check; another lane may have put its own scripts in.
- Nothing saved to the place file or to Roblox by me. No uploads.
- Cost this session: no agents, no Codex, no uploads. 5 muted Play runs (2 with the full tests), about 60 pictures, 6 raw films, 4 doc look-ups. Primary context at handoff: about half. About 60% of the session went on the airstream's look (see AAR in the carry notes).

## NEXT ACTION + PLAN
1. **Frame rate with 12 planes** (target: steady 60 on Alan's PC). The heavy case: all 12 with the Twin Bottle Rockets holding boost (about 26 balls a plane held, 56 at the burst, each moved and resized every frame), plus the airstream's 22 lines on the player's own screen. Check: a frames-a-second number from a Play where Studio is really drawing (the studio-not-drawing memory's window and idle queries first), read with and without the boosts. If it is short of 60, any speed-up keeps the look identical (no-quality-cuts-for-fps) and goes to Alan as a plain proposal first if it changes a number.
2. Still open with Alan (ask once, with the frame-rate result): his ear on the two looping sounds in his own Play (the balloon's loop is 0.4 s and may flutter) and the three sounds' loudness; his word on the propeller's streaks and the caps under skins (played, nothing said); my reading of "that startup of 1".
3. Then, queued: clearing the old boosters' skin copies (with the skins lane's files), fair progression, going public.
- HOLDS (Alan's go each): any new mechanic or number; uploads (preview first); place saves; switching sales live or renaming a Roblox product; publish (Alan does it); going public; taking the screen while he is at the PC. Play runs to check own changes need no go (muted; never stop a Play that is not mine).
- Stop rule: no reviewer agents on in-game effects; Alan judges in his own Play.

## DECISIONS & WHY (this session)
- **Alan on the three films: "yes to all three"**: the spray, the jet to the empty tank and the airstream's sizes and counts stand. My third question (how the looped sounds sound to him) was not yes-or-no and got no notes: the sounds are still unjudged by ear.
- **The airstream is plain parts, not Roblox particles.** A particle cannot be stretched long and thin (the old speed lines, Squash 4, were squeezed too thin to see at all). Same pooled stretched-ball trick as the booster effects.
- **Lines start 16 studs from the lens, nearer than the plane (24).** At 40 studs the town's buildings hid them. They can never cover the plane: each comes straight at the lens, so on screen it only moves outward, and none starts in a box round the plane (measured in Play, with room).
- **Plain white, 65% solid, 0.16 thick, no glow.** Thinner or fainter could not be seen against the cream walls; a glowing white and pencil-grey were tried and dropped (my calls).
- **Letting go of the boost ends the lines at once** (his beat: gone in about a third of a second; measured 0.2 s), although the plane coasts faster than its build for about three seconds (the game's momentum). Known limit, marked in the code: a dive begun during that coast shows no lines.
- **Held spray = the same 44 balls a cap going round at half the burst's rate;** the limp balloon keeps the jet's size at 15% of the tank. Neither is a new number.
- **Sounds loop their recording's steady part** (bottles 1 to 3 s; balloon 0.8 to 1.2 s, the only steady stretch his pick has). `Audio.still` now stops a looping sound even when the weak table has forgotten it (that bug left the spray sound running after the boost; found by reading the sound each frame).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; effects-last-as-long-as-the-thing-works; plan-before-building-features; effect-beats-before-building; alan-does-play-checks; mute-studio-tests; no-quality-cuts-for-fps; hand-made-not-generic-roblox.

## CARRY NOTES / GOTCHAS
- AAR: the three changes were built as planned; the frame-rate step was not reached. The airstream cost most of the session: about a dozen Studio rounds on Roblox particles before switching to parts, live tweaks that never reached the game's own copy of the module, and three films lost to crashes. All four lessons are in `docs/workshop/lessons.md` (2026-12-07 entries). Next time a look needs tuning: build the tool-side drawing rig first.
- Sounds were checked muted, by the recording's position each frame, never by ear.
- A plane first seen mid-boost gets the held spray but no sound for that hold (the sound starts only on a start it saw).
- The airstream was only looked at on Alan's wide screen (2177 x 824); not at 16:9 or phone size. Not filmed on the Propeller (75 lines a second) or in a dive.
- Not checked: shape skins (Hot Rod) with the new boosters in a real flight.
- From the pilot's own view the balloon's jet is small; Alan was told again with the film.
- Scripted flights: one Play per booster (the build named before `join` flies); one hold from full to empty survives, two boosts back to back hit a wall. `video_capture` gave 30 pictures a second.
- Throwaway helpers, in `C:\Users\gutie\AppData\Local\Temp\claude\s\127067913582\scratchpad` unless the temp folder was cleared: `sync.py` and `drive.py` (copied from the last session, fifth use: if they must be rebuilt, make them tools with a `tools.md` row), `flyA.luau` / `flyA-band.luau` (a real flight per booster), `hold.luau` (hold to empty, reading balls, sound and lines each frame), `tune2.luau` (the airstream drawn from the tool's own copy, for live tuning), `profile.luau` (a recording's loudness in tenths of a second), `box.luau` (where the plane sits in the view), `film3.py`, `win.ps1` (which window is in front, idle seconds, Studio minimised?).
- STATE.md is at 61 lines (one over its cap); trim at its next rewrite. Both lanes edit it.

## WHAT SHIPPED / OTHER QUEUED
- b4cd1d35f Boosters: the bottles' spray and sound last the whole hold, the balloon's jet and hiss run to the empty tank, wind lines stream past the screen's edges while you boost (tests 915, filmed in real flights)
- (this handoff's commit: Alan's yes in the decision note, the pages that said "waiting", the comment in `Airstream.luau`, the handoff, LATEST.)
- Queued after the frame rate: the old boosters' skin copies, fair progression, going public. Waiting on Alan's go: a place save.

## KNOWLEDGE UPDATED
- Decision note (boosters): the three changes as built with every number and what was tried and dropped; Alan's "yes to all three" and what it does not cover; status line.
- `planes-and-hangar.md`: "Where it stands" and the Code rows for `BoosterSpin`, its spec and `BoosterMotion`. `flight.md`: `ChaseCamera` row, new rows for `Airstream.luau` and its spec. `sound-and-effects.md`: looping booster sounds.
- `lessons.md`: particle lines and what makes a line show; a tool call's own copy of a module; a weak table forgetting a Sound; one Play per booster and 30 pictures a second.
- STATE.md booster line (went in with the skins lane's `ca352e538`). Memory: none new. Checker: OK (350 pages).

## POINTERS
- `.planning/boosters/whole-hold/` (`bottles-spray-whole-hold.mp4`, `balloon-jet-to-empty.mp4`, `airstream.mp4`).
- `src/shared/Airstream.luau` (`LINES`, `patterns`, `scale`, `step`, `line`), `src/client/ChaseCamera.luau` (`airLine`, `airstream`), `src/shared/BoosterSpin.luau` (`GUSH`, `gush`, `gushBall`), `src/client/BoosterMotion.luau` (the spray and jet blocks, `sound`), `src/client/Audio.luau` (`boostBalloon`, `boostBottles`, `Audio.ride`'s `loop`, `Audio.still`), `tests/unit/Airstream.spec.luau`, `tests/unit/BoosterSpin.spec.luau`.
