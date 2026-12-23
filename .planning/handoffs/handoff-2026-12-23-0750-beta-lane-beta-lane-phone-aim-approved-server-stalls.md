# HANDOFF: 2026-12-23: phone aim approved; fresh servers stall at the start of a match; one more test, then Alan publishes

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/server,src/shared,config,docs
**Time:** 2026-12-23 07:50 -05:00

★ START HERE: read Alan's next FFP Test match record (`steps.slow`, `still`) and name what stalls a fresh server in the first 14 seconds; fix it. Done = a fresh server's record shows no second under 45 steps while people fly.

> Read on demand: AGENTS.md; [the playtest note of the day](../../docs/playtests/2026-12-23-the-six-builds-in-studio-and-on-a-phone.md); [the aim decision](../../docs/decisions/2026-12-23-easier-aim-that-eases-off.md).

## STATE
- main, on GitHub: `464afc96d`. Tests: 1,194 passed, 1 known failure (Shapecast, the test engine's): `FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- Both Studio windows, FFP Test (209a9a18...) and First Fold (35312c13...), hold today's code, in Edit. Published: FFP Test 72 (without the PC 4 degrees and the newest record fields); the real game is still 2433.
- Not played by Claude since Alan's notes: the first hangar's boards, the Hangar button in a first match, the BRAKE mend, the room copy for hand-set graphics. Alan flew the aim and approved it.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- Alan publishes FFP Test and plays a match on the PC (the 4 degrees; a fresh server's record). Read it from universe 10793011117, data store MatchRecords.
- Then he publishes First Fold. He can't work on 2026-12-24.
- Then the presets pop-up (agreed, [plan](../../docs/plan/HITS-AND-UPRIGHT-PLAN.md) section 3), the hit sounds (he picks by ear), paper bites (sample, then upload go).
- Beside it: light mode (about 20 slow players on 2433, then `COIN` to false); the ad's count 2026-12-25.
- Alan's go: a Play while he is at the PC, publishing, uploads, place saves, money, ads, account or page changes.

## DECISIONS & WHY
- New players on phones: the game keeps up with a caught plane and brings the aim to 3.5 degrees; the last bit takes the thumb; a thumb that rests a second loses it. Auto-fire off for everybody (`autoShoot`, a new save key; the old `autoFire` is ignored).
- PC: 4 degrees within 300 studs, 3 from 400. Far shots stay as they are, because he finds them easy.
- The two newest settings are saved only when not the usual, so a server of the older version can still read the save.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories first-sixty-seconds, bots-are-the-balance-test, commit-by-exact-path.

## CARRY NOTES / GOTCHAS
- Two lags, not one: the server's stalls at the start (phone and PC), and short gaps in the middle of a match on Alan's phone only, while the server ran whole (phone or Wi-Fi).
- Suspects for the stalls, unproved: `HitShapes.preload` (203 exact shapes at once), the bots' town map (`AirRoutes.buildTown`). Both are older than today.
- A match record arrives only when the player leaves or the match ends.
- Other sessions' files, not to touch: docs/plan/MARKETING-PLAN.md, tools/art/hero.py.old, tools/face_rig.py.

## WHAT SHIPPED / OTHER QUEUED
- `4a7ee8caa` his notes and the halfway aim, `6b3ee23b7` the hold, `b96ea3305` + `53c780af4` + `464afc96d` the record's new fields and the PC's 4 degrees, `0028781a1` the edge.

## KNOWLEDGE UPDATED
- menus-and-hud.md, tutorial.md, performance.md, the aim decision, the playtest note. Checker: OK.

## POINTERS
- src/shared/AimHelp.luau `hold`, `bend`; src/client/Report.luau `stills`; src/server/MatchRecord.luau `steps`; Bootstrap `work`.
