# Flight Pass boost carryover and Update 1 integration | December 19, 2026

**Labels:** kind=product+data · lane=update-one · branch=codex/update-one · issues=none · areas=future/update-one
**Time:** 2026-12-19 02:24 -05:00

START HERE. Continue [backlog 05](../../future/update-one/BACKLOG.md). Measure the two transitions with foreground clients. Compare frame times on approach and arrival with steady play before calling the transitions ready.

## STATE

Local 88428b049 and remote 85c2b5223 had matching trees before this record. Check with `git diff --exit-code HEAD origin/codex/update-one`. Same existing ThreeMaps open in Studio at Stage 0. Fresh Play passed ContinuityChecks, PassChecks, PerkChecks and AlbumChecks. Rerun `python -B future/update-one/assets/bind.py --checkpoint`. [Test results and remaining checks](../../docs/playtests/2026-12-19-update-one-integration.md).
No agents. One free approved Roblox image. About 17 minutes for the upload and integration pass. Token totals unavailable.

## NEXT ACTION + PLAN

Check foreground transfer performance with release streaming, then phone and controller input and a second player. Keep real server handoff and calendar work behind the [integration gates](../../future/update-one/INTEGRATION.md). Next design item is the desk ballot review, 06.

## DECISIONS & WHY

Alan approved the [emote prints](../../docs/playtests/2026-12-19-pass-preview.md). [Unused boosts](../../docs/decisions/2026-12-19-pass-boosts.md) must carry over. Replacing the seasonal record used to lose both balances.

## CONSTRAINTS / PRINCIPLES

[Vault rules](../../future/update-one/AGENTS.md). Reuse ThreeMaps. No First Fold changes, live sales or publish. No desktop control.

## CARRY NOTES / GOTCHAS

- Forced endings omit pass XP, career and album progress. The timed team round qualified. The restart cleared the temporary autopilot and observers.
- Record replacement in the [test](../../future/update-one/ContinuityChecks.luau) is a simulation. The test server has no production calendar. Migrate the previous bank before removing the previous season.
- Background Studio was throttled. The largest arrival stall measured 512 ms. Retest before attributing it to a particular system.

## WHAT SHIPPED / OTHER QUEUED

- c4015a185 Load the approved Flight Lab photo from Roblox in FlightTest
- e5fb57d18 Frame spinning skins against Flight Lab and snap Soul Snare shut before the yank
- 30a75ec8b Give each Toybox emote its own crayon illustration in the Flight Pass
- bbd1cfd94 Seat the Robot Mode antenna in the top of the cardboard helmet
- e16224d5b Load all five approved podium prints from Roblox
- 88428b049 Keep earned boost minutes on the pilot across seasons and test reward continuity

## KNOWLEDGE UPDATED

Added the boost decision, test report, backlog and integration gate updates. Updated the system page, vault readme and current state. Docs check passed with 506 pages.

## POINTERS

[Previous handoff](handoff-2026-12-19-update-one-lane-pass-preview.md) and [asset registry](../../future/update-one/assets/README.md).
