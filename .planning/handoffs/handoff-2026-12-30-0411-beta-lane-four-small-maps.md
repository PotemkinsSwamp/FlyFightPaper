# HANDOFF — 2026-12-30 — All four small maps are built and hide the hangars from each other; Alan looks next

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/server, src/shared, src/client, docs/world, .planning/mini-town
**Time:** 2026-12-30 04:11 -05:00

★ START HERE: Alan's word on the four maps (FFP Test 265, Dev > Match > "Small map: ...") and on the glow's numbers. Done = he says the maps are right and their time on his phone is known.

> Read on demand: CLAUDE.md, this file, then [Small maps](../../docs/world/small-maps.md). The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD: this record's commit on main, pushed. Tests: `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`: 1,274 passed, 2 failed (Shapecast, known; film bots, fails now and then: seen both ways tonight without a change to bots).
- FFP Test: 257 published, 265 saved (262 to 264 were not saved by this session's hand: Studio's own saves, most likely). Public game: 2516, untouched.
- Hidden PC version stopped. Cost: no agents; about two hours, most of it the layout search on the PC.

## NEXT ACTION + PLAN
1. His look and the phone time. 2. The quick lesson in Fan Circle, the map built over several frames. 3. Beginner rooms of at most 6. 4. Duels 1v1 and 2v2, with the glow.
- HOLDS, his go each: publishing (say which game), the glow (his idea, my numbers: 12 s without a hit, both seen through walls 3 s, again after 8 s), a Play while he is at the PC, uploads, page or account changes, spending, bot matches.

## DECISIONS & WHY (this session)
- No windows, chalkboard on that wall, door kept, plain room; the sightline rule for all four: [the duel page](../../docs/decisions/2026-12-29-no-planes-fighting-while-away.md).
- Shelves, plants, flags and the clock went too (my reading of "I just wanted a door"); the class's pictures stayed.
- River Run and The Gates lost the outer road (a straight street from side to side); in The Gates the train station moved into the middle gap; in River Run a tower or two stand in the river, and one fan went (it stood under the track).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, global CLAUDE.md, MEMORY.md. Commit by exact path; other sessions work in this folder.

## CARRY NOTES / GOTCHAS
- `python .planning/mini-town/search.py MAP SECONDS SEED [earlier answer.json]` searches; `sight.lua` (through `tools/studio_cli.py execute_luau`, "code" may be a file) is the truth. np.rot90 turns the other way from Roblox: quarter turns go in as 4-q.
- `ExtentsSize` of a turned part is its own size, not its reach along the world: `reach` in SmallTown.
- The hidden PC version doesn't carry tags: the blackboard is blank there until "ChalkLeaderboard" is put on by hand.
- Everything told to the match engine uses `roundNow()`. `STATE.md` is far over its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- This record's commit. Queued: his phone checks of 257, step 5 of the [plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), the page video, creators' reports.

## KNOWLEDGE UPDATED
- [Small maps](../../docs/world/small-maps.md) and the duel page. Checker: run by the commit hook.

## POINTERS
- `src/server/SmallTown.luau`, `src/shared/SmallMaps.luau`, `.planning/mini-town/four-built.jpg`.
