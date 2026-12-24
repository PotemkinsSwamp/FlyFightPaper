# HANDOFF: 2026-12-24: Alan's notes on hits are built (sound by plane, smaller X, drift, repair, every skin tears); next, he tries them in Studio

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/shared,config,docs,tests
**Time:** 2026-12-24 02:53 -05:00

★ START HERE: Alan tries four things in the FFP Test window: a fight (sound, X, tearing), a hard turn with the brake held, a Repair at the desk after being hit, and Dev > Marks and bonuses > "Tear every plane" on his skins. Fix what he finds. Done = his yes, then he publishes FFP Test, then First Fold.

> Read on demand: AGENTS.md; [STATE](../../state/STATE.md); [his rulings](../../docs/decisions/2026-12-24-hits-drift-and-the-mended-plane.md); [paper bites](../../docs/systems/damage-and-deaths.md#paper-bites).

## STATE
- main: `eba8ccb56` and the commit of this file. Tests: 1,226 passed; 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Published: the public game 2448, FFP Test 79; neither has anything built since. Both Studio windows' edit copies do: 267 code files compared, none different. No place was saved.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- After his try: one-number changes are `LOUD` in `HitFeel`, `brake_drift_turn_factor` in `config/gameplay.json` (then `tools/generate_config.py`), the X's size in `CombatEffects` `marker`.
- After his publish: `python tools/place_versions.py 132768925825316` above 2448, one match record read, STATE "Live now". On a phone: does a bite make a hitch, does the buzz feel right.
- Then the open list's rest (roadmap), on his pick.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- His: in the decision note above, in his words. "there shouldn't just be a floating wing" came while the skins were being checked, about the UFO.
- Mine, for him to reverse: the drift's strength; loudness 0.55 of the first try; no bite where a gun hangs or on the Ninja's scarf; tape sized to the piece it covers; the X at 20 (16 vanished behind the aim dot, the first was 26).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories no-quality-cuts-for-fps, edit-tests-have-plugin-rights, studio-play-is-shared, alan-does-play-checks.

## CARRY NOTES / GOTCHAS
- Not proven in a real Play or on a phone: the tearing, the repair and the drift. The editor has more rights than a Play. The sounds were not listened to. Drift times are worked out from the rules, not flown.
- A triangle in `PaperCut` carries `steep` beside its three corners: loop over it with `ipairs`, or every cut fails quietly and planes stay whole (it happened; a test covers it).
- The Pixel Invader may show one small loose fleck at its tail with 9 bites.
- The hidden PC version can't cut meshes: planes stay whole there, with a warning for each piece.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `eba8ccb56` all of the above. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest.

## KNOWLEDGE UPDATED
- Damage and deaths, sound and effects, flight, desks and service, the hit plan, roadmap 36 and row 16, a decision note, STATE. Checker OK.

## POINTERS
- `HullBites` (`Hull.load` the spots, `Hull.clear`, `Hull.cut`), `PaperCut` (`Cut.hold`, `Cut.steep`), `PaperBites` (`Bites.mender`), `DeskCare` (`slapsOf`, `patch`), `HitFeel`, `Rules.drift`.
