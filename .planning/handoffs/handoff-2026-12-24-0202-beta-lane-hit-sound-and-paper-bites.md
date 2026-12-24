# HANDOFF: 2026-12-24: a hit now sounds like paper being torn and planes lose real bites; vents solid in light mode; the two-gun hint; next, Alan tries them and picks the hit sound

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/shared,docs,tests
**Time:** 2026-12-24 02:02 -05:00

★ START HERE: Alan picks a hit sound (Dev > Sound > "Hit sound") and judges the bites in a real fight; write his pick into `HitFeel` as the only set, fix what he finds. Done = his yes on both, then FFP Test and First Fold published by him.

> Read on demand: AGENTS.md; [STATE](../../state/STATE.md); [the hit's rules](../../docs/plan/HITS-AND-UPRIGHT-PLAN.md); [paper bites](../../docs/systems/damage-and-deaths.md#paper-bites).

## STATE
- main: `b8712d8d0`, `9aedec208`, `44b4a9c53` and the commit of this file. Tests: 1,223 passed; 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Published: the public game 2448, FFP Test 79; neither has anything built since. Both Studio windows' edit copies do: 266 code files compared, none different. No place was saved.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- After his pick: the other sets' recordings and the Dev row go; a landing for each gun if he wants it. Then the 16 big skins' tearing (large), if he wants it.
- After his publish: `python tools/place_versions.py 132768925825316` above 2448, one match record read, STATE "Live now". On a phone: does a bite make a hitch, does the buzz feel right.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- His: "we need to build. The sound change and the tearing change to make it more like those destroying games that people like."
- Mine, for him to reverse: planes are cut while the game runs (no uploads, painted skins included) instead of pre-cut pieces; the landing goes by the gun's weight, not one for each gun; a takedown's X has a white edge; Vibration sits on the Sound page of touch screens; the two-gun line comes after 5 s with an unused second gun, every 20 s until fired once.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories audio-picks-links-and-studio, no-quality-cuts-for-fps, edit-tests-have-plugin-rights, studio-play-is-shared.

## CARRY NOTES / GOTCHAS
- The bites ran only in Studio's editor on a standing plane (health down, repaired, new life, scraps); the editor has more rights than a Play, so a real Play is the proof still missing. The hidden PC version can't cut meshes: planes stay whole there, with a warning for each piece.
- The sounds loaded and play; nobody has listened to them. Two have a guessed loudness ("Cloth Rip Zippy 1", "Plastic Sheet ... 1"). The Vibration row was not looked at on a screen.
- Seen in Studio: a bite shows 0.25 to 0.5 s after the hit. The light-mode vents put back about 780 pieces; frames not measured.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `b8712d8d0` vents in light mode; `9aedec208` the mouse pictures and the second gun's hint; `44b4a9c53` the hit and the bites. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest (roadmap).

## KNOWLEDGE UPDATED
- Damage and deaths (Paper bites), sound and effects, modes and scoring, menus, performance, tutorial, the hit plan, roadmap 36 b and d, STATE. Checker OK.

## POINTERS
- `PaperCut`, `PaperBites` (`bookOf` the spots, `dress`, `cut`), `HitFeel` (`SETS`), `CombatEffects` `marker`, `LightMode` `aloft`, `MatchTips` `tipSecond`.
