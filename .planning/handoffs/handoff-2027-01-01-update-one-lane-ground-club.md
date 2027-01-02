# Flight Club | January 1, 2027 | Ground sites and FFP Test 353

**Labels:** kind=product+infra · lane=update-one · branch=codex/update-one · issues=none · areas=future/flight-club,docs/playtests
**Time:** 2027-01-01 22:29 -05:00

**START HERE.** Alan wants the [same design record](../../future/flight-club/DESIGN.md) kept up to date. The Bell Tower and volcano are preferred, with the desk for comparison. Next verify two actual humans on a court through cancellation and duel entry before extending the social backend.

## STATE

- Worktree C:/Users/gutie/.codex/worktrees/update-one/FlyFightPaper. Before this note local 857d9716b matched snapshot 8455c0f6e by tree. Check `git diff --exit-code HEAD origin/codex/update-one`.
- Single FlightClub.rbxlx local Studio Play at the Bell Tower. Confirm with `python -B tools/studio_cli.py list_roblox_studios`. The other editors are separate.
- From future/flight-club, `python -B check_test.py` checks the open Test editor. `python -B town.py`, `python -B build.py --check` and `luau checks.luau` passed. See [runtime test results](../../docs/playtests/2027-01-01-flight-club-test-sync.md) for remaining failures.
- No agents. About 50 minutes including Studio, script merge and tests. Token usage unavailable.

## NEXT ACTION + PLAN

Exercise real players on the four courts. Confirm the three-second countdown cancels on leaving, starts one duel with the right teams and releases the circles. Address crowded routes and station visibility. Review daily map handoff and mobile cost before broader social routing. The optional club copy during intermission and real seat substitution remain design work.

## DECISIONS & WHY

Alan wants the plaza to feel like part of the existing map. [Ground placement decision](../../docs/decisions/2027-01-01-flight-club-ground.md). FFP Test is the immediate source for release features. The Test editor and source revision matched all 327 runtime inputs. The merged local study deliberately preserves Update 1 differences. Keep a separate record of later drift.

## CONSTRAINTS / PRINCIPLES

No cloud writes. Never publish this local build. Preserve the old and new room geometry, mock storage, Test editor and in-progress main edits. Use [the source guide](../../future/flight-club/README.md). No new uploaded art.

## CARRY NOTES / GOTCHAS

- Run the original suites with Town applied in the test context. An active duel suppresses normal broadcasts. A snapshot assertion passed on a separate run outside the duel. The test suite can also trigger the first lesson. Restart the same local Play after running it.
- The mock purchase path and trials intentionally differ. The imported daily vote and room deal have separate state. All six special modes currently use Town. The three standard modes can use all three maps. These choices still need whole-round testing.
- Lobby spectators do not queue. A real pilot stepped on the red doubles pad and cleared it. Bot duel tested from the menu through flight. Multiplayer and cross-server behavior remain unverified.
- Runtime 353 and offline source tests were compared separately. Inspect the next Test revision before trying to repin. The earlier Autopilot demo does not yet control live planes.

## WHAT SHIPPED / OTHER QUEUED

857d9716b Fit the Flight Club stands, merge FFP Test 353 and connect the duel courts. Updated the local portable pack with the newest design history and pictures. No Roblox deployment.

## KNOWLEDGE UPDATED

Updated design, guide, decisions, playtest and state. Documentation checks passed, 555 reachable pages. No handoff helper in this worktree.

## POINTERS

[Previous art pass](handoff-2027-01-01-update-one-lane-volcano-stands.md). Newest images under flight-club/locations.html in the art root in DESIGN.md. The portable archive remains Flight-Club-Claude.zip.
