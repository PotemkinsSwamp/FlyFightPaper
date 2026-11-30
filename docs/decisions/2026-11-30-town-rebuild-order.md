# Town rebuild: order, step 0 and batch 1 approved

**Decided:** 2026-11-30 (Alan)  
**Status:** in force; step 0 done, batch 1 next

## Decision
Alan approved the [town rebuild plan](../plan/TOWN-REBUILD-PLAN.md): its order (biggest file savings first, look-alikes
grouped), step 0 (the three approved pilots go into the town) and batch 1 (monorail station south, clock tower,
notebook tower, milk carton tower, brick water tower), and a place save. He asked whether the work can run in
parallel: only the code plumbing and the picture reviews can; the Studio work (measure, build, match colours, take
pictures) runs one building at a time, as there is one Studio and its captures time out side by side.

## Why
The 46 buildings hold 2,368 of the town's 3,081 files; rebuilt from plain parts with shared materials they need
about 25, which is what a near-instant phone join needs.

## Affects
- [Town rebuild plan](../plan/TOWN-REBUILD-PLAN.md), [performance](../systems/performance.md).
- `tools/save_place.py` now keeps the place's town (`CityToys`) instead of the older repo file.
