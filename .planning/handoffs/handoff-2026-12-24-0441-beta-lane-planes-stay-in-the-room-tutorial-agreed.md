# HANDOFF: 2026-12-24: planes no longer go through walls (built); next, the calm camera trial, then the two-minute tutorial Alan agreed

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,config,docs
**Time:** 2026-12-24 04:41 -05:00

★ START HERE: build the calm camera trial: one Studio dev button that steps the flying camera through (a) today, (b) calm without the level horizon, (c) calm with it, (d) calm with it and further back. Done = both Studio windows hold it, tests pass, and Alan can fly all four and pick one.

> Read on demand: AGENTS.md; [the plan](../../docs/plan/FLIGHT-SCHOOL-AND-COMFORT-PLAN.md); [his rulings](../../docs/decisions/2026-12-24-crash-course-and-calm-camera.md); [STATE](../../state/STATE.md). Skills: design-theory for the notes and the offer, player-psychology for the offer.

## STATE
- main: `8cb80a652` and the commit of this file. Tests: 1,228 passed; 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Published: the public game **2478** (2026-12-24, 04:07, his publish; seen in three live match records): hits, tears, drift, repair and the shorter matches are live. FFP Test 79 at last look.
- Built, not published: the wall and floor fix. Both Studio windows' edit copies hold it (267 code files compared, none different). No place was saved.
- Cost: no helper agents.

## NEXT ACTION + PLAN
1. The camera trial above; Alan flies it (he gets motion sick, he is the test).
2. Dragging on the right half of a phone aims like the stick (`TouchControls`; today only the left half starts a stick).
3. The tutorial's steps 1 to 4, played by Alan; then the hangar walk, the Range, the chest and the offer after the first match.
- Count offered, played, finished, step left at from the first version (the plan names them).
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- Under the map and stuck in buildings: the touch check saw only what a plane lay against at that moment; a frozen screen moves it 20 to 50 studs at once. Of 1,500 such jumps at the real floor the old check missed 660 and pushed 455 further in; of 1,500 in the town 231 and 209. The new one failed none.
- Three nets: `Rules.wallBetween` on the pilot's screen (folds or bounces at the face it went through); `Service:outOfRoom` + `bringBack` on the server; `stuck_seconds` / `stuck_studs` where walls don't fold you.
- `PlacedAt` on a plane = the server moved it; its screen then takes the jump for no wall.
- The tutorial shows the hangar menu working by itself after the player picks a gun; settings come up as single notes where they are felt; no closing card; the old lessons stay (all Alan's).
- My calls, his to change: Sticker chest (135 Robux; he said "like $3", it is under $2, told him), the name "Crash Course", the note's words, one key on PC for a note's switch.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories plan-before-building-features, dev-button-not-workspace-switch, camera-work-on-fable, first-sixty-seconds, click-check-like-a-player.

## CARRY NOTES / GOTCHAS
- Proven: the jumps on the real map in Edit; a floor dive and a building hit with a third-of-a-second freeze, and a plane set 43 studs under the map, in the hidden running copy. Not proven: a Studio Play, a phone, the one-second stuck rescue in a running game, or that this is what the two players met.
- After the next publish watch `PutBack` "outside" and "stuck" (`python tools/read_telemetry.py 10771424231 PutBack 7`) and `bounds` / `unfolded` folds in the match records (25 of people so far).
- 80% of 508 first matches were left before the end, nearly all when matches were 8 to 10 minutes: the offer also waits on the next visit.
- Hidden copy: `bash $TEMP/rehearse4.sh NAME`, steps through `go.sh`; `python tests/play/live.py stop NAME` after.
- A level horizon flips at straight up and down, so it needs the aim's pitch held short of it (no loops while on).
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`.

## WHAT SHIPPED / OTHER QUEUED
- `8cb80a652` the wall fix and the plan's first version. Queued: missions turning over at the player's own midnight (asked, not answered); the open list's rest.

## KNOWLEDGE UPDATED
- Damage and deaths (never through or stuck), the plan, the decision note, HOME, STATE. Checker OK.

## POINTERS
- `ChaseCamera`, `ChaseView` (bots see by its numbers: a trial must not change theirs), `FlightRules` `upright`, `TouchControls`, `TutorialLessons` (`Hangar.tour`), `HangarBench`, `FirstVisit`.
