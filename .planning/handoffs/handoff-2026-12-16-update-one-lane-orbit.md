# FlightTest orbit | December 16, 2026

**Labels:** kind=product · lane=update-one · branch=codex/update-one · issues=none · areas=future/update-one
**Time:** 2026-12-16 22:00 -05:00

START HERE. [Orbit camera](../../future/update-one/README.md#orbit-camera) is enabled at the desk in the existing local ThreeMaps test. V toggles it in flight. Keep this inspector out of the player release.

## STATE
Check with `python -B tools/studio_cli.py list_roblox_studios`. Only ThreeMaps-FlightTest.rbxlx was updated. Roughly ten minutes of local work. No subagents or measured token totals.

## NEXT ACTION + PLAN
Alan can inspect the [revised paws](../../future/update-one/cursed-plush/README.md#paw-trial) and other cosmetics while flying. The separate PC player camera is still an idea.

## DECISIONS & WHY
[Inspection scope](../../docs/decisions/2026-12-16-dev-orbit.md). No mouse steering from the orbit drag. Release keeps the angle.

## CONSTRAINTS / PRINCIPLES
One local test. Preserve independent changes including HullMotion. No publishing or cloud edits. The main workspace and First Fold are separate.

## CARRY NOTES / GOTCHAS
Register input once at camera start. Studio test scopes can require a second copy of the flight module. Refresh stale staged exports before rebuilding the local place.

## WHAT SHIPPED / OTHER QUEUED
The vault builder adds only client changes. [Play check](../../docs/playtests/2026-12-16-dev-orbit.md) includes the regression procedure.

## KNOWLEDGE UPDATED
Updated flight, decision, playtest, vault and state notes. Recheck with `python -B tools/check_docs.py`.

## POINTERS
[Previous handoff](handoff-2026-12-16-update-one-lane-plush-fingers.md). FlightTest camera review images are stored in the update-one Vault/PlushReview/Paw folder.
