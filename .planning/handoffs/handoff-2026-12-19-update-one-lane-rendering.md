# FlightTest rendering | December 19, 2026

**Labels** kind=product | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time** 2026-12-19 20:11 -05:00

START HERE. [Object isolation](../../docs/playtests/2026-12-19-shredder.md#object-isolation). Compare the rock and flight views in Vault/FlightTest-optimization.html.

## STATE

ThreeMaps saved, verified, reopened muted and flown with 11 bots. Frame probes removed. Only the new approved shell was uploaded. No change to First Fold.

## NEXT ACTION + PLAN

Repeat Alan's longer flight and measure crowded views in a standalone client when available. [Backlog 05](../../future/update-one/BACKLOG.md). The target remains steady 60 FPS.

## DECISIONS & WHY

Keep the visible effects, scenery, density and server interactions intact. Movement was expensive even without rendering. Combine only the rigid shell panels, and keep the core and fallback.

## CONSTRAINTS / PRINCIPLES

[Vault rules](../../future/update-one/AGENTS.md). Never ship a timing wrapper. Use normal focus and the same room and camera for comparisons.

## CARRY NOTES / GOTCHAS

A background Studio window, a plane still marked flying during the winner camera or a local transparency change can all mislead. The remaining slowdown faces the busy volcano. Short storm samples cannot replace a full flight.

## WHAT SHIPPED / OTHER QUEUED

[Rendering and repeat checks](../../future/update-one/performance/README.md) apply through the local asset binder. The release gate remains open.

## KNOWLEDGE UPDATED

Updated state, playtest, systems, lessons and backlog.

## POINTERS

[Previous trial](handoff-2026-12-19-update-one-lane-shredder-fold.md) and [checkpoint](../../future/update-one/assets/README.md).
