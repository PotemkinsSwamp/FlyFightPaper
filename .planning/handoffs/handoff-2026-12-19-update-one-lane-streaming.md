# Fresh Studio and streamed matches | December 19, 2026

**Labels** kind=product | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time** 2026-12-19 21:47 -05:00

START HERE. [Cold baseline, paired eruptions and room checks](../../docs/playtests/2026-12-19-shredder.md#fresh-studio-and-matched-eruptions). The interactive comparison is in sibling Vault/Fresh-Studio.html.

## STATE

Streaming restored in the final ThreeMaps export, checkpoint passed. The normal roster is back. No test camera, forced skins or timing scripts in the saved file. First Fold was only read for streaming settings and remains unchanged.

## NEXT ACTION + PLAN

Investigate the remaining [performance work](../../future/update-one/BACKLOG.md). Profile projectile activity and map transfer stalls separately. Check a standalone client before drawing conclusions about player memory.

## DECISIONS & WHY

Alan confirmed streaming is required as in pre-beta. [Final export settings](../../future/update-one/assets/README.md#streaming-in-the-final-export). Keep the existing streamed roots, preserve scenery models on room changes and verify the final bound place.

## CONSTRAINTS / PRINCIPLES

[Vault rules](../../future/update-one/AGENTS.md). Do not leave temporary roster or game mode overrides in the file. The intermediate science lab composer intentionally produces a non-streamed input. Always run the final binder.

## CARRY NOTES / GOTCHAS

An old Studio process retained substantial memory after closing the map. Fresh Edit was about the same with streaming either way. Repeated Play logged texture errors which did not recur in the final fresh run. The 60 FPS gate remains open.

## WHAT SHIPPED / OTHER QUEUED

[Binding](../../future/update-one/assets/bind.py) and [map transfer](../../future/update-one/performance/tune.py) are local only. The inactive map still resides in replicated storage.

## KNOWLEDGE UPDATED

Updated state, asset instructions, research, backlog and playtest results.

## POINTERS

[Earlier research](handoff-2026-12-19-update-one-lane-runtime-research.md).
