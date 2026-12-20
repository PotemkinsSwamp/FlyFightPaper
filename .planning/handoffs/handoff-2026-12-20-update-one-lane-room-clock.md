# Room clock | December 20, 2026

**Labels** kind=product | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time** 2026-12-20 00:41 -05:00

START HERE. [Room timing and worker results](../../docs/playtests/2026-12-20-room-timing.md). Sibling Vault/Room-timing.html has the flights and captures.

## STATE

Local ThreeMaps saved and rechecked in Play. Returned to Edit with the roster and normal weather restored. First Fold and Unity work left alone. The live measurements were mixed. The 60 FPS target remains open.

## NEXT ACTION + PLAN

[Backlog 05](../../future/update-one/BACKLOG.md). A repeatable shot and flight workload is more useful than comparing two unrelated bot fights. Separate scene preparation cost from waiting. Player tests need a separate private destination and a Player-compatible build. Do not ship the Studio vault.

## DECISIONS & WHY

Keep the shared room clock. It coalesces repeat simulation work. Keep meshes on the serial path. The crossover for the parallel experiment was three detailed Dragon or Phantom effects at once and the two recorded flights never reached it.

## CONSTRAINTS / PRINCIPLES

[Vault instructions](../../future/update-one/AGENTS.md). No change to damage, aim, player camera timing, publishing or other running sessions. All measurements in Studio.

## CARRY NOTES / GOTCHAS

Retain the between-frame joint corrections. Reset the old chest on desk changes. Keep one gerbil cleanup pass when leaving the lab. Warm both effect histories identically before comparing workers.

## WHAT SHIPPED / OTHER QUEUED

[Clock, binder and timing check](../../future/update-one/performance/README.md#room-animation-clock). Temporary workers removed. No new Roblox assets.

## KNOWLEDGE UPDATED

Updated the performance page, test index, playtest, state and backlog.
