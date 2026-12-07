# HANDOFF — 2026-12-07 — Boosters: jet, streaks, sounds and names are in; Alan played them; next the effects that last the whole hold and the airstream

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/shared/BoosterSpin.luau, src/client/BoosterMotion.luau, src/client/Audio.luau, src/client/CombatEffects.luau, config/catalog.json, tests/unit/BoosterSpin.spec.luau, .planning/boosters, docs
**Time:** 2026-12-07 02:42 -05:00

★ START HERE: Goal: a public beta that can reach Roblox's charts; now the booster redo. All three boosters have their
effect, a sound and their new name in the game's files (tests 911). Alan played them and ruled: an effect and its sound
must last as long as the boost works, and the old white streak had to go (removed). He said "yes to all three" beats.
Next: **build the bottles' spray for the whole hold, the balloon's jet and hiss to the end of the tank, and the
airstream on the player's own screen; show him a film of each**; done when tests are green and he has seen all three.
Then the frame rate with 12 planes.

> Read on demand: CLAUDE.md → AGENTS.md → this file; then the [booster decision](../../docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)
> (its last four bullets: the sounds, the rule, the white streak, the three sets of beats) and the
> [playtest note](../../docs/playtests/2026-12-07-boosters-in-play-effects-and-sounds.md). Memories:
> effects-last-as-long-as-the-thing-works, effect-beats-before-building, mute-studio-tests, play-runs-to-check-are-authorized.

## STATE (verify before acting)
- HEAD `9aba8c6e9` + this handoff's commit, on main, pushed by the commit hook. The skins lane commits to main too and has uncommitted work in this checkout (`docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`, `docs/workshop/lessons.md`): never stage those. Confirm: `git log --oneline -8`, `git status --short`.
- Tests: 911/911 in a muted Play at `3bc002487`; the white streak's removal after it (`CombatEffects`, no test) was checked in one Play flight. Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper; ids change: `list_roblox_studios`; "Chum-a-Chum" is Alan's other project, never touch): in Edit, DevMute clear, Rojo NOT running. **In Edit by hand, matching HEAD** (byte counts, line ends as LF): BoosterSpin 11599, BoosterMotion 17723, BoosterSpin.spec 11472, SkinPieces 15093, Audio 26881, Generated.Catalog 26483, CombatEffects 30476; plus the 30 `boost_twin-caps` looks. Compare before a Play check; another lane may have put its own scripts in.
- Nothing saved to the place file or to Roblox by me. No uploads.
- Cost this session: no agents, no Codex, no uploads. 7 short muted Play runs (2 with the full tests), 9 sound-library searches (about 3k tokens each), 2 Blender renders of about 10 minutes together, about 45 pictures and 10 films. Primary context at handoff: about half.

## NEXT ACTION + PLAN
1. **The three changes Alan OK'd as beats** (the decision note has them word for word). Checks: bottles: balls and sound for as long as `Boosting` is true with soda in the tank, gone a fifth of a second after; balloon: jet and hiss until the tank is empty, limp balloon included; airstream: lines at the screen's edges only while faster than the build, the plane and booster never covered, gone a third of a second after; tests green; a film of each from a real flight for Alan. The airstream's sizes and counts are new numbers: his OK on the film before it is final.
2. Frame rate with 12 planes (target 60; the held spray is the heavy one: today's burst peaks at 56 balls a plane).
3. Still open with Alan: his word on the propeller's streaks, the three sounds' loudness, the caps under skins (played, nothing said); my reading of "that startup of 1" (the propeller's sound starts at the recording's start-up and runs on).
- HOLDS (Alan's go each): new mechanics or numbers beyond the OK'd beats; uploads (preview first); place saves; switching sales live or renaming a Roblox product; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted; never stop a Play that is not mine).
- Stop rule: no reviewer agents on in-game effects; Alan judges in his own Play. A preview of an effect alone is not proof it reads right: he found the burst wrong only by playing.

## DECISIONS & WHY (this session)
- **A booster's effect and sound last as long as the boost works** (Alan, playing: the bottles' burst "gives the impression that the boost is no longer working"). Reverses the gush's beat 3, which he had OK'd from a 3D preview.
- **The white streak behind a fast plane is removed for every plane** (boost, speed power-ups, dives): it hid the booster and was "just an opaque white line". It was older than the boosters; I had left it in.
- **The jet comes out of the balloon's neck,** not the straw I wrote in the beats (the straw is not joined to the balloon); Alan picked the neck.
- **Jet and streaks reuse the gush's pooled plain balls, made see-through** (nothing uploaded); a streak is ten balls fixed to the turning propeller.
- **Sounds ride on the plane** (`Audio.ride`, heard within 250 studs, fade in a sixth of a second). Loudness 0.4 / 0.45 / 0.4 is my guess from measured loudness; the propeller's pick is a weak match (the library has no toy propeller).
- **Names in the game's files only;** the Roblox products keep the old names until the sale goes live.
- **Held spray at about half the burst's thickness:** my proposal inside the OK'd beats, so the first instant still kicks and 12 planes stay smooth.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; effects-last-as-long-as-the-thing-works; plan-before-building-features; effect-beats-before-building; alan-does-play-checks; mute-studio-tests; no-quality-cuts-for-fps; hand-made-not-generic-roblox; effects-are-3d-shown-in-3d.

## CARRY NOTES / GOTCHAS
- The bottles' sound is 3.9 s and the balloon's hiss has a quiet gap; both need a looped steady part for a full hold (a Sound's loop region; look up the current API first).
- `ChaseCamera` already widens the view and emits a few speed lines 30 studs ahead when a plane is over its build's speed: the airstream replaces those.
- From the pilot's own view the gush, jet and streaks are small; Alan was told. Not raised by him.
- Not checked: shape skins (Hot Rod) with the new boosters in a real flight (the photo rig cannot draw their bodies).
- Throwaway helpers, in `C:\Users\gutie\AppData\Local\Temp\claude\s\903013065398\scratchpad` unless the temp folder was cleared (fourth use: if they must be rebuilt, make `sync.py` and `drive.py` tools with a `tools.md` row): `sync.py` (repo scripts, the bottle model and looks into Edit; extra scripts as `file=Studio path`), `drive.py` (one Studio link for many calls, pictures, films, Play on and off), `rig2.luau` (six preview planes, two per booster; attributes `RigShot`, `RigLevel`, `RigBoost`), `flyA*.luau` + `flyC.luau` (a real flight per booster, reading balls and the riding sound), `sounds.luau` (loudness in silence), `fx.py` + `fxfilm.py` (the Blender previews), `film.py`, `film2.py`.
- Rig planes have no `Root`, so sounds only play on real planes. A rig plane faces backward (lessons.md).
- Studio's films are 15 pictures a second (lessons.md); read timing from a per-frame probe.
- The Creator Store search finds common sounds on the first try and niche ones never: after two misses, tell Alan instead of searching on.
- STATE.md is at 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- a2ad76b71 Bottles' caps and gush checked in Play (tests 907): pictures and film; beats OK'd for the jet and the streaks
- ad61794f6 Balloon's air jet and propeller's wind streaks: 3D previews with numbers; boost sound candidates measured
- ac3138a11 Lesson: Studio films at 15 pictures a second
- 3bc002487 Boosters: the air jet, the wind streaks, a sound each and the three new names, on Alan's OK (tests 911, seen in Play)
- 9aba8c6e9 Alan's Play notes: the white streak removed; effects must last the whole hold; burst-only boosters in ideas
- (this handoff's commit: the three OK'd sets of beats in the decision note, STATE, the planes page, the handoff, LATEST.)
- Queued after the boosters: clearing the old boosters' skin copies (with the skins lane's files), fair progression, going public. Waiting on Alan's go: a place save.

## KNOWLEDGE UPDATED
- Decision note (boosters): caps and gush seen in Play; jet and streak beats, previews and numbers; sound candidates and picks; names; the hold rule; the white streak; the three OK'd sets of beats; status line.
- Playtest note: 2026-12-07 the three boosters in Play (his four notes); listed in the README. Ideas: burst-only boosters.
- planes-and-hangar.md "Where it stands" and Code table rows; sound-and-effects.md (the boosters' sounds, pointer); lessons.md (films at 15 a second); STATE.md booster line.
- Memory: effects-last-as-long-as-the-thing-works (new); scripts-through-the-write-tool (backslashes, tab depth). Checker: OK (350 pages).

## POINTERS
- `.planning/boosters/bottles/in-game/` (`for-alan-4`, `for-alan-5`, `gush-in-play.mp4`), `balloon/jet/`, `propeller/streaks/` (previews, `numbers.json`), `balloon/in-game/for-alan-3-air-jet-in-play.jpg`, `propeller/in-game/for-alan-5-streaks-in-play.jpg`, `jet-and-streaks-in-play.mp4`.
- `src/shared/BoosterSpin.luau` (`JET`, `jet`, `jetPuff`, `STREAKS`, `streaks`, `streakPiece`, `GUSH`, `gush`), `src/client/BoosterMotion.luau` (`sound`, the three effect blocks), `src/client/Audio.luau` (`boostBalloon`, `boostPropeller`, `boostBottles`, `Audio.ride`, `Audio.still`), `src/client/ChaseCamera.luau` (speed lines), `tests/unit/BoosterSpin.spec.luau`.
