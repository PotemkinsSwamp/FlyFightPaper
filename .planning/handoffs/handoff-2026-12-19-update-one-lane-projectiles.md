# Projectile effects | December 19, 2026

**Labels** kind=product | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time** 2026-12-19 22:16 -05:00

START HERE. [Projectile retest](../../docs/playtests/2026-12-19-shredder.md#projectile-retest). Sibling Vault/Projectile-results.html has the controlled artwork pair, match and chase captures.

## STATE

ThreeMaps saved, checkpoint passed and match-tested in a fresh Studio process. Ended in Edit after restoring the regular roster. First Fold unchanged. The frame rate still misses the steady 60 target.

## NEXT ACTION + PLAN

[Backlog 05](../../future/update-one/BACKLOG.md). Profile the remaining CPU cost in the crowded lab, especially the slower eruption frames. Verify the standalone client separately.

## DECISIONS & WHY

Alan requested projectile optimization with the same visible effects. Kept the same art, speed, size curves, tint, emission budget, sounds, gameplay, damage and collision rules. Visual parts move in batches. Avoid hidden transforms and redundant resizing.

## CONSTRAINTS / PRINCIPLES

Use the [vault](../../future/update-one/AGENTS.md) only. Avoid using an emitter twice in a single frame or changing the color under live flecks.

## CARRY NOTES / GOTCHAS

Do not accept a camera sample during a pilot launch or an incomplete roster check. Bot movement and weapon activity vary. Total Studio RAM was higher in this run despite lower particle memory.

## WHAT SHIPPED / OTHER QUEUED

[Projectile drawing and repeat checks](../../future/update-one/performance/README.md#projectile-drawing). No new asset or commerce records.

## KNOWLEDGE UPDATED

Performance notes, playtest, state and backlog include the new measurements and remaining limits.

## POINTERS

[Streaming baseline](handoff-2026-12-19-update-one-lane-streaming.md).
