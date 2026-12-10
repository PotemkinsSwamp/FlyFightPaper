# HANDOFF — 2026-12-10 — Skins: the UFO's shot is built and its zap picked; shot sounds fixed; waiting on Alan's word on the look and one loudness number

**Labels:** kind=product · lane=skins-lane · branch=main · issues=H10 · areas=src/client/FireShot.luau, src/client/MythicalMotion.luau, src/client/SkinShapes.luau, src/client/CombatEffects.luau, src/client/Audio.luau, src/client/DevTools.luau, src/client/MenuController.luau, config/skin-shapes.json
**Time:** 2026-12-10 00:20 -05:00

★ START HERE: Goal: every Mythical carries its own themed gun and themed shot, working as Alan intends. The UFO's
shot is rebuilt to his six beats and he has flown it, but he has not yet said yes or no to its look (the orb on the
gun tips above all), and his heavy-gun loudness number was unclear. Ask him those two, write the answers in, delete
the four Dev loudness rows. Done = his yes on the UFO's shot and sound, rows gone.

> Read on demand: AGENTS.md → this file → `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md` (the UFO entry's
> last paragraph) and `docs/systems/sound-and-effects.md` ("Where it stands"). Memories: work-from-first-fold-place,
> themed-shots-stay-on-theme, effect-beats-before-building, audio-picks-links-and-studio, mute-studio-tests,
> studio-play-is-shared.

## STATE (verify before acting)
- HEAD `b0b5a44bb` + this handoff (main, pushed by the commit hook). Confirm `git rev-parse --short HEAD`. Other
  lanes commit to main in the same folder: commit by exact path.
- Tests: **932 pass, 0 fail** in the First Fold place, run before the sound and menu edits; not re-run after them
  (no unit test covers `Audio.play`). Re-run in Play on the Server:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": in Edit, `DevMute` cleared, **nothing saved by me**. It has all the work by
  its Rojo link.
- The PC was saturated all evening by twelve `luau.exe` jobs from another project (`D:\CreatureTycoon`, started
  23:03): the game took 55 s to begin loading (1 s earlier) and a match ran at 15 frames a second, firing or not.
  Not this lane's; left alone. Check `Get-Process luau` before reading any speed number.
- Cost: this session only; no Codex, no agents, no uploads. About eight Play runs. Primary past 50% of its context.

## NEXT ACTION + PLAN
1. **Ask Alan two things** (he was mid-flight when this was written):
   - Is the UFO shot's look a yes, and can he see the green orb on the gun tips? Claude never saw the orb itself.
     If too small: `orb.width` in the UFO's `gun.screen` entry, `config/skin-shapes.json` (0.28 = about twice the
     tip ball, a fifth of a stud on light guns), then `python tools/generate_config.py`.
   - The heavy-gun number: he said "light 0.4, medium 0.8, large 0.1". The heavy row has no 0.1, so it is written
     as 1. He set all three while sounds were still being cut to a click, so ask him to listen once more.
2. Write the final numbers into `Audio.loud` (`src/client/Audio.luau`), delete the four `loudRow` rows and the
   helper in `DevTools.luau`. Check: his yes by ear.
3. Crystal Jet, then Phantom: beats to Alan first, each.
4. Fly the Crane once in the First Fold place and ask him for the save; check Rocket Smoke in Play.
- **HOLDS (Alan's go, each):** any upload; any new Robux product; a place save; publishing; each design.

## DECISIONS & WHY (all in the decision note and the sound page)
- **The game's orange muzzle flash is off for every skin with its own shot** (Dragon, Crane, Pixel Invader, UFO):
  each has its own flash at its own gun, and the plane's guns are hidden under the skin.
- **Rings left on the shot's path replace the slivers** (told to him earlier): the ball alone is too fast to see.
  The ring is the Beam Rings trail's own model, so nothing was uploaded.
- **The orb is a config entry, not UFO code**: `screen.orb` on any Mythical gun gives it a tip orb.
- **Alan picked sound 3** ("Electronic Zing", Pro Sound Effects) of three; the other two are deleted.
- **Shot loudness goes by weapon weight** (his rule): one number per class on top of each recording's own level.
  The UFO's zap follows the weapon's class with its own extra (`zap`, Claude's 1.5, not yet judged by him).
- **"Every weapon is quiet" was two things**: Claude's first setting (half for light) sat under the music, and a
  real fault: a sound player handed a different recording loaded it again and its stop, timed from the call, cut it
  to a click. Now a player keeps its recording and a sound's seconds count from when it starts.
- **The six tests that failed in the First Fold place did not come back** (932 pass, 0 fail there).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories named above. Fair play: nothing may hide a plane from its chaser.

## CARRY NOTES / GOTCHAS
- **Not seen by Claude: the orb on the gun tip.** The wing hides the guns from behind and five close cameras ended
  inside the hull. Balls, rings and the zoomed seat view were seen.
- The unlock-everything Dev button replayed every trail's unlock screen (from the trail lane's 1fb7d0503): now the
  account switch is skipped in `MenuController.luau`. Checked in Play: 33 trails owned, no unlock screen.
- Flying a test plane without Alan: the Studio tools press keys and click buttons in Play; how is in
  `docs/workshop/lessons.md` (search "user_keyboard_input"). The daily gift and chest pop-ups come up late when the
  PC is slow: check a button is showing before clicking it.
- A full match of UFOs could have hundreds of ring pieces in the air (116 seen for one plane with two pellet guns).
  No frame drop was measurable tonight because of the other project's jobs; look again on a quiet PC.
- The Pencil's launch (heavy) and the Paperclip's ting (medium, set loud by him earlier) are close in loudness.
- `state/STATE.md` is still far over its 60-line rule. This lane added no line to it.

## WHAT SHIPPED / OTHER QUEUED
- dac7cd8bc UFO shot rebuilt (ball, ring, orb, hit pulse; no orange puff) · c58add10c three laser sounds on the Dev
  menu · 8859d29a9 lesson: test flights by Studio's own tools · 15dbc2a8d sound 3, loudness by weight, unlock-all
  fix · fb48cd3e6 light guns and zap raised, four Dev rows · b0b5a44bb sounds no longer cut to a click, his numbers
  (+ this handoff). Other lanes' commits in between: 2a61553ae, cd5b64b20.
- Queued: the plan above.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-06-skin-ladder-and-next-skins.md`: the build, what Claude saw and did not, the three
  sounds and his pick. `docs/systems/planes-and-hangar.md`: where the UFO's shot stands.
  `docs/systems/sound-and-effects.md`: loudness by weight, the cut-off fault and fix.
  `docs/workshop/lessons.md`: test flights by Studio's tools; a Sound given a new SoundId loads again.
  Checker: docs OK (380 pages).

## POINTERS
- `src/client/FireShot.luau` (look `laser`), `src/client/MythicalMotion.luau` (`orb`), `src/client/Audio.luau`
  (`Audio.shot`, `Audio.loud`, `Audio.play`), `src/client/DevTools.luau` (`loudRow`).
- Previous handoff: `handoff-2026-12-09-2209-skins-lane-ufo-ray-gun-on-shot-to-rebuild.md`.
