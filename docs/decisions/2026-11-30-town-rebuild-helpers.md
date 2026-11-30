# Town rebuild: one helper agent per building

**Decided:** 2026-11-30 (Alan)  
**Status:** in force from batch 1's last three buildings; five at a time, queued overnight (Alan, 2026-11-30 night)

## Decision
To finish the town rebuild faster, each building goes to its own helper agent, up to three at once, about 150k tokens
each (about 7-8M tokens for the 41 buildings left), plus one independent picture review per batch. The helpers take
turns for Studio screenshots (two captures side by side time out) and each builds at its own compare spot. Colours
already matched in town (kraft card, cream, glass, toy bricks) live in `tools/art/town_kit.luau` (`K.C`), so most
buildings need a single check shot. Each helper hands back a short note and its old-beside-new picture; the main
session keeps its own context for checking pictures and talking to Alan, so a whole batch fits in one session. The
real cost is reported to Alan after the first batch.

## Why
Building by hand in the main session took the whole session for two buildings (about eight captures each), which put
the town at six or seven sessions. Helpers run side by side and keep the main session free.

## Affects
- [Town rebuild plan](../plan/TOWN-REBUILD-PLAN.md) ("Cost").
- `tools/art/town_kit.luau` (`K.C`), `tools/art/town_preview.luau` (one preview model per building).
- Alan's holds are unchanged: each batch's look before it goes into town, uploads, place saves, publish.
