# HANDOFF | 2026-12-12 | Room 14 and two eruptions

**Labels:** kind=product+docs | lane=second-map-lane | branch=codex/science-lab | issues= | areas=future/science-lab, docs/plan/SECOND-MAP-PLAN.md
**Time:** 2026-12-12 13:37 -05:00

START HERE. Room 14 is saved only in the standalone ScienceLab FlightTest. Get Alan's flight feedback before any further tuning.

> Read on demand. AGENTS.md, [previous pass](handoff-2026-12-12-1314-second-map-lane-four-exhibits.md), [lab notes](../../future/science-lab/README.md), [Play checks](../../docs/playtests/2026-12-12-room-14.md).

## STATE
- Saved the local Studio place through its project connection. Check git status -sb and git log -4 --oneline. The first-visit illustration is an unrelated local dependency. No workers for this pass. Usage totals unavailable.

## NEXT ACTION + PLAN
- Get pilot feedback on the two gushes and the new low meteor paths. Keep the [animated announcement](../../docs/plan/SECOND-MAP-PLAN.md) for the later integration pass.

## DECISIONS & WHY
- See [the room decision](../../docs/decisions/2026-12-12-room-14.md). Room 14 is an editable sign over the donor door. Keep the different number if replacing the mesh.

## CONSTRAINTS / PRINCIPLES
- No desktop control. Verify the local filename ScienceLab-FlightTest.rbxlx, cloud flag false and place ID zero. Leave other places, main, WORKING and the original FlightTest alone. Never push worktree history directly.

## CARRY NOTES / GOTCHAS
- The lab builder adds start and finish hooks to the disposable RoundRuntime. Keep these when eventually adding a map loader. LabStart is unset before the first join. Timing does not reset when a plane launches or refolds. The shared modules depend on named glass parts and the original liquid surfaces.
- The 128 meteor stop slots wrap. Check the stored index before reading the lifetime. The classroom print surfaces use native SurfaceGui text. No art uploads were needed.

## WHAT SHIPPED / OTHER QUEUED
- Branch fa98cd59b backed up through 6eba35f42 on origin/codex/science-lab using the isolated snapshot. Nothing published.

## KNOWLEDGE UPDATED
- Room and hazard notes, announcement plan, decision, Play checks and branch state.

## POINTERS
- FlightTest/Review.html in the sibling output folder has the new views and earlier model studies.
