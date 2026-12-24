# HANDOFF: 2026-12-24: Alan's first match with the tears: vanishing holes and the second plane are fixed; next, he flies it again

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,config,docs
**Time:** 2026-12-24 03:54 -05:00

★ START HERE: Alan plays one more fight in the FFP Test window with a Mythical on (Origami Crane or UFO), gets folded, does a hard brake turn and a Repair. Done = the holes stay, one plane folds, and he says yes to the drift and the X; then he publishes FFP Test, then First Fold.

> Read on demand: AGENTS.md; [STATE](../../state/STATE.md); [his rulings](../../docs/decisions/2026-12-24-hits-drift-and-the-mended-plane.md); [paper bites](../../docs/systems/damage-and-deaths.md#paper-bites). The handoff before this one has the rest of the feature.

## STATE
- main: `b76f5159c` and the commit of this file. Tests: 1,226 passed; 1 known failure (Shapecast): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Published: the public game 2448, FFP Test 79; neither has any of this. Both Studio windows' edit copies do (267 code files compared, none different). No place was saved.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- One-number changes after his try: `brake_drift_turn_factor` (1.5) and `brake_drift_response` (6) in `config/gameplay.json`, then `tools/generate_config.py`; the X in `CombatEffects` `marker` (24, bar 3).
- After his publish: `python tools/place_versions.py 132768925825316` above 2448, one match record read, STATE "Live now".
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- The cause of both faults: the torn white edge was a new part without `SkinPiece`, so `PlaneLooks` put the whole skin on again after each tear; in a fold the fresh skin came after the old one was hidden and flew on. Reproduced in Edit, then gone with the mark.
- The Pirate and the Phantom never tore in a match (their cloth had taken the mesh): `Motion.swap` in `FittedMotion`.
- Drift 2 to 1.5 and X 20 to 24 with a hair of white edge: his words "a little too strong", "hard to see". The sounds: "feel good", left alone.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories edit-tests-have-plugin-rights, studio-play-is-shared, alan-does-play-checks.

## CARRY NOTES / GOTCHAS
- Proven in Edit with the live skin code running, not in a real Play since the fix, and not on a phone. Frame times could not be measured (the PC was so busy that an empty Edit stuttered 200 ms); the work itself was timed: no step over about 2 ms on the Dragon.
- The Pirate's and the Phantom's holes come some frames after the hit, not on it; the others' on it once the next bite is made.
- The next bite is made about 3 s after a plane appears; three hits at once show a moment later.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `b76f5159c` all of the above. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest.

## KNOWLEDGE UPDATED
- Damage and deaths, sound and effects, flight, the decision note, lessons (test with the live crew), STATE. Checker OK.

## POINTERS
- `PaperBites` (`put`, `wearRim`, `ready`), `FittedMotion` (`bind`, `Motion.swap`), `HullMotion` (`moving`), `PlaneLooks` (`watch`).
