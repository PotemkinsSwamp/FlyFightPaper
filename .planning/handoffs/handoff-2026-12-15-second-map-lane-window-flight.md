# Three maps | Window flight and Maps button

**Labels:** kind=product+docs · lane=second-map-lane · branch=codex/science-lab · issues= · areas=future/science-lab
**Time:** 2026-12-15 01:47 -05:00

START HERE. [How to switch](../../future/science-lab/README.md#three-map-rehearsal), [Studio checks](../../docs/playtests/2026-12-15-window-flight.md) and [decision](../../docs/decisions/2026-12-15-flight-shortcuts.md).

## STATE
ThreeMaps-FlightTest contains the actual classroom flight and a Studio-only Maps button beside Dev. The local pictures are FlightTest/SnowStudy/WindowFlight.html.

## NEXT ACTION + PLAN
Alan can test the bank and pacing directly. Check real network timing, other aspect ratios and phones before integrating.

## DECISIONS & WHY
The previous miniature broke immersion. The transition uses the real camera and existing meshes in game scale. Direct travel preserves the current mode and skips the match reward, results and vote.

## CONSTRAINTS / PRINCIPLES
Local test only. Do not ship the developer switch. The beta and cloud places remain unchanged.

## CARRY NOTES / GOTCHAS
The two rooms face different directions. Restore the sky, window glass and normal camera on exit. Keep the path clear of the moving planets and trees. The HUD countdown variable must live outside the snapshot callback. The updated ice check distinguishes broken pieces from intact groups.

## WHAT SHIPPED / OTHER QUEUED
Local 07b2c0a68 mirrored as a8bb78f87. No agents. Token count unavailable.

## KNOWLEDGE UPDATED
Decision, test, state, two trial guides and indexes updated. Documentation check passed 435 pages.

## POINTERS
[Original rotation trial](handoff-2026-12-15-second-map-lane-three-maps.md).
