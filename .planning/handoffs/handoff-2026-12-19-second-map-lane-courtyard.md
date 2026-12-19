# Courtyard continuity | 2026-12-19 03:30 -05:00

**Labels** kind=product | lane=science-lab | branch=codex/science-lab | areas=future/science-lab

START HERE. In the same local ThreeMaps FlightTest, try Snow Day to Science Lab and back. Watch the bench, snow and far windows across the playground.

## STATE
The [courtyard checks](../../docs/playtests/2026-12-19-courtyard.md) cover all three modes and six routes. First Fold is untouched. No new asset or place is needed.

## NEXT ACTION + PLAN
Check the handoff out of Science Lab under real client load. One return to Snow Day stalled for half a second in Studio. Retest with release streaming and phone hardware.

## DECISIONS & WHY
[Courtyard](../../future/science-lab/README.md#three-map-rehearsal) owns the exterior for the whole flight. The server can move the real objects while the shot continues. Preview large pieces of the actual destination through its glass, then let the full room take over.

## CONSTRAINTS / PRINCIPLES
Keep the trial muted before starting Play unless sound is required. Use this same isolated place. The room vote, flight path, direct weather swap and scoring should remain unchanged.

## CARRY NOTES / GOTCHAS
Transparency near zero hid the far room. Use the original pane values. Keep the outdoor snow aligned on the camera model even when the winter folder is parked.

## WHAT SHIPPED / OTHER QUEUED
7418b8921 (remote cee6ee283) keeps the courtyard and window views continuous in ThreeMaps. The ongoing device and separate client checks are still open.

## KNOWLEDGE UPDATED
Three-map guide, scoring guide, state and December 19 playtest.

## POINTERS
[Staged room transfers](handoff-2026-12-19-second-map-lane-staged-transfers.md).
