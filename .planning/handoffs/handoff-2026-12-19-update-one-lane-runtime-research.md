# Runtime optimization research | December 19, 2026

**Labels** kind=research | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time** 2026-12-19 21:23 -05:00

START HERE. [Research and measurements](../../future/update-one/performance/RESEARCH.md).

## STATE

Existing ThreeMaps stayed in Edit. Only documentation changed. The [last match](../../docs/playtests/2026-12-19-shredder.md#distant-trail-comparison) still missed the 60 FPS target. First Fold is unchanged.

## NEXT ACTION + PLAN

Get a fresh editor baseline and compare eruption on and off under identical combat. The [plan](../../future/update-one/performance/RESEARCH.md#next-controlled-run) lists tests, controls and profiler views.

## DECISIONS & WHY

Alan requested research on memory at rest and performance during flight. No changes to visuals or storage were approved by this research pass.

## CONSTRAINTS / PRINCIPLES

Keep the existing local ThreeMaps. Do not move the full shelf without dealing with previews, town art, late joins and the through-window handoff. Preserve all visible effects and current gameplay.

## CARRY NOTES / GOTCHAS

Studio was a multi-day process. Heap memory rose and fell with a constant instance count in Edit. A cold comparison and retained-object snapshots remain open.

## WHAT SHIPPED / OTHER QUEUED

Only evidence and a measurement plan. [Backlog](../../future/update-one/BACKLOG.md).

## KNOWLEDGE UPDATED

Linked the research from the project optimization skill, state, performance page and vault.

## POINTERS

[Last performance pass](handoff-2026-12-19-update-one-lane-distance.md).
