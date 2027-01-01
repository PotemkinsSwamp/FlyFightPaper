# Small maps

## What the player sees
A small, plain classroom of its own: one piece of the town rug with a few of its buildings, a desk or two at each end, the monorail straight through from
wall to wall, a lower ceiling with planets, cardboard tubes and mobiles hanging from it, the blackboard with the leaderboard on the train's side, a
door across from it and a few of the class's pictures. No windows. For the Crash Course now, duels later
([decisions](../decisions/2026-12-29-no-planes-fighting-while-away.md)).

## Where it stands (2026-12-30)
- **Alan likes all four ([picture](../../.planning/mini-town/four-built.jpg)): "The maps look good."** Only **Fan Circle** is in the game's code, for the
  [Crash Course](../systems/tutorial.md), which has used it since 2026-12-30 (also Dev > Match > "Small map: Fan Circle"). Nothing here is published.
- **Town Square and Fan Circle are the maps for a [duel](../systems/duels.md) of one against one, River Run and The Gates for two against two** (back in
  `SmallMaps` since 2026-12-30, for the 0.5 update; not in the public game yet).
- **No view from hangar to hangar (Alan):** rays between every place two pilots can be at the same moment after launch, on the built maps. The share that sees
  each other, the worst pair of desks:

  | Map | up to 2 s | 2.5 s | 3 s (the launch bubble goes) | 3.5 s |
  |---|---|---|---|---|
  | Fan Circle (right hangar moved 2027-01-01) | 0% | 0% | 0% | not taken again; 23% at 4 s, 16% before |
  | Town Square | 0% | 2% | 2% | 1% |
  | River Run | 3% | 6% | 8% | 6% |
  | The Gates | 3% | 4% | 7% | 20% |

- Anywhere in the room, two pilots low in the town see each other in 21 to 28 of 100 cases, at 200 to 320 studs up 45 to 54, higher than that 46 to 73.
- Checked in the hidden PC version: all four open and close, takeoff, the fans in their new places, a crash and back to its own desk.
- Not checked: real Roblox in Play, landing since the buildings moved, and how long a map takes to reach a phone. The dev button writes that time on the screen.

## Rules
- From a hangar's mouth, straight ahead, nothing tall nearer than about 300 studs (Alan 2027-01-01: the books at 250 on Fan Circle were "a little too close").
- Whoever leaves one hangar must not see the way out of the other. Measure every new layout with `.planning/mini-town/sight.lua` (rays on the built maps, in
  Studio's Edit): a few in a hundred at most when the bubble goes. `search.py` there finds the places for the desks, tall buildings, fans and hanging things
  from the buildings' real shapes (`vox.txt`, measured by `vox.lua`).
- Everything in a map is a copy of something in the classroom, so nothing new is uploaded or downloaded and the place file holds nothing extra.
- The server puts a map up 9,000 studs away when somebody goes in, sends it to them alone, and takes it away when the last one leaves.
- A pilot in one has an `area`: its walls, fans, desks and train are used in place of the classroom's (`FlightService`).
- Maps are turned a quarter, so their desks face north and south like the classroom's rows.
- Code that asks "what is solid" or "where is this desk" goes through `Rooms`, never `workspace.Arena` alone. On a player's screen, rays go through `Rooms.raycast` and `Rooms.spherecast`: on slow phones the town stands in a hidden world ([slow phones](../plan/SLOW-PHONES-PLAN.md)).

## Numbers
- The rooms, in studs (the classroom: 2,800 by 2,200 by 620, about 19,400 things): Fan Circle 1,810 by 1,020 by 520 (4,200 things), Town Square 1,650 by 820 by 540
  (4,200), River Run 2,050 by 820 by 520 (5,900), The Gates 1,750 by 820 by 520 (5,050).
- Put up in small pieces over about half a second, beside a running match (`SmallTown.build`: 120 things in a piece, 3 ms of a frame): in one go it was 60 ms to make and 55 ms to put in.
  Alone, the first picture of it is still one frame of about a quarter of a second, under the "One moment..." cover.

## Not there yet
Bots of a real match (they only know the classroom's routes; the Crash Course's one plane flies by its own simple rules, `BotService:palFly`), landing at the other desk's hangar, soft shadows at the buildings' feet, and low graphics mode's lighter
copy. River Run has one fan, nearer the left side: duels swap sides after every round.

## Code
| File | What it does |
|---|---|
| `src/shared/SmallMaps.luau` | The maps: which piece of the rug, which buildings and where, desks, fans, train, ceiling and what hangs from it |
| `src/server/SmallTown.luau` | Puts one up from copies of the classroom's pieces |
| `src/shared/Rooms.luau` | The classroom and the small maps, for everything that looks for walls, desks or hangars |
| `src/server/FlightService.luau` | `openArea`, `leaveArea`, and each pilot's `area` |
| `src/server/RoundRuntime.luau` | `smallMap`: the Dev menu's way in and out; `courseMap`, `course`: the Crash Course's |

## Related
- [Town and rug](town.md)
- [Monorail](../systems/monorail.md)
