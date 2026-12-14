# Room 14 | Hamster grip and reactions

**Labels:** kind=product+docs · lane=second-map-lane · branch=codex/science-lab · issues= · areas=future/science-lab
**Time:** 2026-12-14 00:01 -05:00

★ START HERE. [Play results](../../docs/playtests/2026-12-13-class-pet.md), [trial settings and rebuild](../../future/science-lab/README.md), [Alan's decision](../../docs/decisions/2026-12-13-class-pet.md).

## STATE
Local ed059d8b0 mirrored by 7a81717ea on the independent lab snapshot. Both local lab copies saved. Combined UpdateOne-FlightTest.rbxlx restarted at the menu. Normal launch verified. No trial spawn script in either build.

## NEXT ACTION + PLAN
Alan checks cruise and turning passes, the crouch and the angry gesture. Check latency, several pilots and oblique contact before integration.

## DECISIONS & WHY
Alan saw hovering feet and a late grab. Preserve a fast escape and keep angry gestures harmless. No video requested.

## CONSTRAINTS / PRINCIPLES
FlightTest only. Leave beta, WORKING and other Studios alone. Preserve the separate remote history and the unrelated first visit files.

## CARRY NOTES / GOTCHAS
The previous session-only shortcut caused table folds. Use normal Launch. See the [starting volume lesson](../../docs/workshop/lessons.md). The pet has a swept grab, no full-body collision. For contact checks in the Studio command context, initialize the pet there first.

## WHAT SHIPPED
See git diff 249485c2b..ed059d8b0. Recheck with python -B future/science-lab/build.py in the isolated checkout, run PetChecks.luau on a local Play server before joining. For the combined copy see the update-one checkout's flight_test.py. No subagents for this change. About 12 minutes after the first studio inventory. Token count unavailable.

## KNOWLEDGE UPDATED
Trial README, decision, playtest, state and workshop lesson. python tools/check_docs.py passed 401 pages.
