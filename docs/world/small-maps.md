# Small maps

## What the player sees
A small classroom of its own: one piece of the town rug with a few of its buildings, a desk at each end, the monorail straight through from wall
to wall, a lower ceiling and the classroom's own things: windows, the blackboard with
the leaderboard, a door and a clock, shelves, flags, and planets, tubes, rings and paper chains under the ceiling. For the quick lesson first, duels later
([decisions](../decisions/2026-12-29-no-planes-fighting-while-away.md)).

## Where it stands (2026-12-30)
- **Fan Circle (1v1) is built and saved in FFP Test**, not published and in no part of the game yet: only the Dev menu's Match > "Fan Circle (in or
  out)" opens it, with nobody else flying in the room. You are alone in it, with your own plane; the match waits meanwhile.
- **No view from hangar to hangar (Alan, the same night):** tall buildings stand in front of both desks. At the moment the launch bubble goes (3 s) a pair of
  pilots sees each other in 3 of 100 cases, both climbing steeply; it was 72. Half a second later it is 18, by then they are among the buildings.
- Checked in the hidden PC version (before the buildings moved): takeoff, the fan, a crash and back to its own desk, landing at your own desk, the train, in and out twice.
- Not checked: real Roblox in Play, and how long it takes to reach a phone. The dev button writes that time on the screen.
- Town Square, River Run and The Gates: not built, and "not ready" (Alan) until the same check passes ([build
  list](../../.planning/mini-town/four.py)). By plain boxes, with new desk places: 0%, at most 17%, at most 8% in the first four seconds.

## Rules
- Whoever leaves one hangar must not see the way out of the other. Measure every new layout with `.planning/mini-town/sight.lua` (rays on the built map, in
  Studio's Edit; `sight.py` for a quick guess before building): a few in a hundred at most when the bubble goes.
- Everything in a map is a copy of something in the classroom, so nothing new is uploaded or downloaded and the place file holds nothing extra.
- The server puts a map up 9,000 studs away when somebody goes in, sends it to them alone, and takes it away when the last one leaves.
- A pilot in one has an `area`: its walls, fans, desks and train are used in place of the classroom's (`FlightService`).
- Maps are turned a quarter, so their two desks face north and south like the classroom's rows.
- Code that asks "what is solid" or "where is this desk" goes through `Rooms`, never `workspace.Arena` alone.

## Numbers
- Fan Circle: 1,810 by 1,020 studs and 520 high (the classroom: 2,800 by 2,200 by 620); about 4,380 things against the classroom's 19,400.
- On Alan's PC, real Studio: (at 3,270 things) 60 ms to make, 55 ms to put in, 45 ms to take away (the first time about three times that). It happens in one go: before
  lessons or duels open maps beside a running match, spread it over several frames.

## Not there yet
Bots (they only know the classroom's routes), landing at the other desk's hangar, soft shadows at the buildings' feet, and low graphics mode's lighter
copy.

## Code
| File | What it does |
|---|---|
| `src/shared/SmallMaps.luau` | The maps: which piece of the rug, which buildings, desks, train, ceiling |
| `src/server/SmallTown.luau` | Puts one up from copies of the classroom's pieces |
| `src/shared/Rooms.luau` | The classroom and the small maps, for everything that looks for walls, desks or hangars |
| `src/server/FlightService.luau` | `openArea`, `leaveArea`, and each pilot's `area` |
| `src/server/RoundRuntime.luau` | `smallMap`: the Dev menu's way in and out |

## Related
- [Town and rug](town.md)
- [Monorail](../systems/monorail.md)
