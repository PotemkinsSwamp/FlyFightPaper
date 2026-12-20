# Eruption CPU | December 19, 2026

**Labels** kind=product | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time** 2026-12-19 22:42 -05:00

START HERE. [Eruption CPU check](../../docs/playtests/2026-12-19-shredder.md#eruption-cpu-check). Sibling Vault/Eruption-CPU.html contains the comparison and Studio captures.

## STATE

ThreeMaps saved and checked after restart. The steady 60 FPS gate remains open. First Fold untouched.

## NEXT ACTION + PLAN

[Backlog 05](../../future/update-one/BACKLOG.md). Separate engine scene preparation, particle simulation and projectile motion in the slowest frames. Use a repeatable flight path and shot stream, then a full round. Check a standalone client before drawing conclusions about live performance.

## DECISIONS & WHY

Move the rocky shell with its glowing center, batch the UFO trail parts and cache constant trail colors. Preserve every pose, emission rate, hazard and collision rule.

## CONSTRAINTS / PRINCIPLES

Use the existing [local vault](../../future/update-one/AGENTS.md) only. Keep the core full sized and the shell unanchored with its own joint. Restore test conditions before saving.

## CARRY NOTES / GOTCHAS

A short quiet interval with rocks frozen exaggerated the apparent gain. Alternate conditions quickly to isolate cost. Match captures include varying pilot, projectile and environmental loads. Reject texture failures.

## WHAT SHIPPED / OTHER QUEUED

[Meteor and trail changes](../../future/update-one/performance/README.md#meteor-movement-and-trail-poses) in the local file and binder. No new asset required.

## KNOWLEDGE UPDATED

Updated the playtest, performance notes, backlog and state.
