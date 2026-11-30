# Town rebuild: shading pass after all buildings are in

**Decided:** 2026-11-30 (Alan)  
**Status:** in force; the pass waits for batch 6

## Decision
The rebuilt buildings look pretty good to Alan but flat: they lack the shadows and textures today's painted pictures
carry. They make it less flat with shadows and textures in one shading pass for the whole town, after every building is
built and in town, not building by building.

## Why
One shared way done once is cheaper and keeps every building matching. Roblox has no custom shaders, so the pass uses
shared pieces (a few shared pictures, darker edge trims, lighting), never per-building pictures, which are what made
phone joins slow.

## Affects
- [Town rebuild plan](../plan/TOWN-REBUILD-PLAN.md) ("Shading pass"): a how-it-works note goes to Alan first.
