# HANDOFF — 2026-12-31 — 0.5: all day modes run and have their screens; pictures come from the real models

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src/server,src/client,src/shared,config,tests,.planning/beta-05
**Time:** 2026-12-31 02:44 -05:00

★ START HERE: finish 0.5 for Thursday January 7, 4 pm New York. Next: when Alan is away from the PC or says yes, one muted Play through every mode and screen in FFP Test's Studio (PC and phone view); done when each mode plays a whole match without errors and every screen passes the design checklist.

> Read on demand: AGENTS.md → docs/systems/day-modes.md → docs/plan/BETA-05-SCREENS.md → .planning/beta-05/build/CONTRACT.md and CLIENT.md.

## STATE
- Tests: 1427 passed, 1 failed (Shapecast, known). Re-run: `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- Public game 2520 and FFP Test 322 do not have any of this. FFP Test's Studio window (unsaved) has the code; push newest files with `tools/studio_push.py` first.
- Running: Codex in `D:/Codex-jobs/beta05-blimp` (blimp, nearly done, looks close to the approved picture) and `D:/Codex-jobs/beta05-small` (paper ball, homework, ink splashes, desk, and their 2D pictures).

## NEXT ACTION + PLAN
1. Put the finished models in the game (ball, homework, ink; blimp) and their pictures on the icons and start cards; redo `pack.py`; show Alan models and pictures together; upload only on his go.
2. The blimp in the game: server rules (`BlimpRules`), drawing, bots attacking it; its screens only after the model (Alan).
3. Duel bot from the last ten matches; highest rank ever on the profile; a homework bot test.
4. The one big Play test, then Alan's own test in FFP Test by Wednesday 6.
- HOLDS: uploads; the 49 Robux product on Roblox; the free try of a 2x pass; publishing; a Play while Alan is at the PC; the two-player duel test.

## DECISIONS & WHY (this session)
- Alan 2026-12-31: pictures of the balls, the homework, the ink and the blimp are the real models turned into 2D, not drawings; no blimp screens before its model exists.
- The start cards go up whole with their words (the approved pictures), so ModeCard draws no words of its own.
- Ink splashes are placed by the plane's invisible hit shapes: the visible paper can't be hit by a ray, so they hung under the wing.
- Score strip words are white with a black edge: black with a black edge smudged.

## CARRY NOTES / GOTCHAS
- Seen in Play so far: Paper Grab (whole match), Ink Spill (start, bots inked), Last Plane Flying (start, the glass box with Alan's avatar, Watch button), the vote opening on the server. Not seen: the vote's screen, Homework, Gold Rush, the dark, results, What's new, choose-the-mode, phone view, low mode.
- Glass box: 2 s after arriving the avatar was still "Freefall" with a hip height of -0.13; check it stands on the floor.
- A click aimed from a screenshot misses: the Studio view is larger than the picture; click by instance path.
- Clear `DevDay`, `DevMode` on the Root and `DevMute` on workspace before any save or publish (cleared now).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, the memory index, day-modes page.

## WHAT SHIPPED / OTHER QUEUED
- Shipped: fedee6671 the rules of all six modes; the commit that carries this handoff: vote, picks, all day screens, glass box.
- Queued: see `handoff-2026-12-31-0155-beta-lane-rank-points.md` for older items (public-publish chores, creators, page video).

## KNOWLEDGE UPDATED
- docs/systems/day-modes.md, docs/systems/ranks.md. Checker OK.

## POINTERS
- `.planning/beta-05/` (pictures), `src/server/DayModes.luau`, `src/server/Ballot.luau`.
