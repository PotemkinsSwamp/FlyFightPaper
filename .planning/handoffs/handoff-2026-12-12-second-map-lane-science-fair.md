# HANDOFF | 2026-12-12 | Science fair, planets and eruption

**Labels:** kind=product+docs · lane=second-map-lane · branch=codex/science-lab · issues= · areas=future/science-lab, .planning/second-map/layout, docs/plan/SECOND-MAP-PLAN.md
**Time:** 2026-12-12 02:16 -05:00

★ START HERE. Review the solo test with Alan. Keep the entire lab in the local copy.

> Read on demand. AGENTS.md, this record, [build and tuning notes](../../future/science-lab/README.md), [Play measurements](../../docs/playtests/2026-12-12-lab-science-fair.md).

## STATE
- Saved ScienceLab-FlightTest.rbxlx through the Studio project connection at 02:13. Play started again. Verify the local filename and place ID zero. Rebuild instructions and base location are in the lab notes and [previous record](handoff-2026-12-12-second-map-lane-lab-fog.md).
- Check git status -sb and git log -4 --oneline. The isolated remote snapshot has separate ancestry. No delegated workers for this pass. Usage totals unavailable.

## NEXT ACTION + PLAN
- Get pilot feedback on the eruption, cradle speed, fog and room density. No promotion to the working game.

## DECISIONS & WHY
- [Alan's direction](../../docs/decisions/2026-12-12-lab-science-fair.md). Steel legs preserve the tube route. A first warning after one second of free flight keeps the crater ahead on the approach.

## CONSTRAINTS / PRINCIPLES
- No desktop controls. Target only the local test through Studio's project connection. Leave main, WORKING, the base FlightTest, First Fold and its visibility alone. No direct push of the worktree history.

## CARRY NOTES / GOTCHAS
- The generated science posters share one free uploaded texture. The room uses Texture offsets. Do not upload again.
- LabFog calls LabEvents. Keep both modules with the asset and settings for a future integration. The kit hidden beneath the molten pool supplies the client rock model. Changing either the cradle labels or the pool name affects runtime behavior.

## WHAT SHIPPED / OTHER QUEUED
- Local commits 34d5de781, 42cbf8c26 and 20396eb29 for the room, planets and event. Backed up on origin/codex/science-lab through 555d0e892 before this record. No live release.

## KNOWLEDGE UPDATED
- Lab build notes, measured layout, second map plan, decisions, Play checks and branch state. Documentation check passed.

## POINTERS
- FlightTest/Review.html is the local illustrated review. Earlier construction views are marked separately.
