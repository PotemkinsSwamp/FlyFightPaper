# ThreeMaps pre-beta refresh | December 21, 2026

**Labels** kind=performance · lane=update-one · branch=codex/update-one · areas=future/update-one/assets,future/update-one/performance

**Time** 2026-12-21 03:19 -05:00

## STATE

The existing ThreeMaps file is saved and reopened muted with the normal roster. The [comparison](../../future/update-one/assets/PARITY.md) includes the pre-beta changes through the tutorial playlist and three Hangar Range songs. The [Flight Lab board](../../docs/playtests/2026-12-21-beta-rendering.md#flight-lab-leaderboard-and-music-follow-up) now shares Top Pilots with Classroom City. First Fold was read only.

## NEXT ACTION + PLAN

Use the [flight measurements](../../docs/playtests/2026-12-21-beta-rendering.md#match-comparison) to repeat matched runs when CPU load is stable. Keep real phone and multiplayer checks open.

## DECISIONS & WHY

[Alan's direction](../../docs/decisions/2026-12-21-beta-rendering.md) includes all three pre-beta performance passes. Preserve seasonal content and the vault boundary.

## CONSTRAINTS / PRINCIPLES

Local file only. No live commerce, saved accounts, setting changes or publishing. No second place. Do not save with CheckRoster installed.

## CARRY NOTES / GOTCHAS

The binder now finishes with the [combined game](../../future/update-one/assets/sync_beta.py). On an upgraded export it verifies and preserves the new sources. Keep shared trails on one scheduler. Individual visibility and batching checks passed. The full match still misses 60 FPS.

## WHAT SHIPPED / OTHER QUEUED

[Rendering changes](../../future/update-one/performance/README.md#current-renderer), pre-beta backend, classroom and input changes. All six transfers ran. The latest music changes were checked muted. The [test record](../../docs/playtests/2026-12-21-beta-rendering.md#final-reopen) covers the one startup chat error and clean retry.

## KNOWLEDGE UPDATED

[Performance](../../docs/systems/performance.md), [current state](../../state/STATE.md), playtests, decisions and rebuild checks.

## POINTERS

[Rendering comparison](../../future/update-one/assets/test_rendering.py), [prior checkpoint](handoff-2026-12-21-update-one-lane-horizon-prints.md).
