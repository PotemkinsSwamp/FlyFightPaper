# The classroom

## What the player sees
A giant classroom, 2800 x 2200 studs and 620 tall, seen from the size of a paper plane. Twelve student desks line the
walls, each with a runway, a paper-chain hoop to launch through and a giant seated avatar (your real Roblox avatar on
your desk). Two neutral desks serve anyone. Sun comes through the windows onto a toy town in the middle of the floor.
Up high: hanging planets, rings, paper chains and tubes to fly through. The chalkboard reads FOLD / FLY / FIGHT.
Outside the windows is a schoolyard.

## Where it stands (2026-12-13)
**The all-in match look, in Studio for Alan to fly (not saved;** [decision](../decisions/2026-12-13-backlog-trim-and-graphics.md)**):**
the place's Lighting style is Realistic. In a match `RoomLook` gives a strong warm sun with cooler, darker shade
(the first version's even fill light read flat), warm haze, glow, sun shafts through the four windows (beams), soft
dark strips at the foot of the 46 town buildings (Roblox has no ambient occlusion), a far-only focus blur, a light
vignette, a faintly glowing ceiling (it faces away from the sun and read dark grey), lamp pools with shadows along
the air ducts, and lamps in the desk hangars. 12-plane match in Studio: 60 FPS over the town, in a duct and in a
chase view. Everywhere else, and with Dev > Room > "Look: today's", the exact look from before: the place's own
numbers, the old rug and cardboard bumps (stored twins: `ReplicatedStorage.RoomLookOld.Rug`, MaterialService
"FFP Cardboard Old" / "FFP Cardboard Smooth Old"), and Soft style through a Studio plugin (a game script may not set
the style). Main menu: a painted board, the room never shows behind it. Undo steps are in the decision.
Earlier: room, desks, avatars, lighting (Stage 4a) and decor are in; the ducts above the ceiling
([escapes](../systems/escapes.md)).

## Rules
- Room bounds live in config, never hard-coded to the walls; the room may grow slightly
  ([decision](../decisions/2026-10-07-keep-big-room.md)).
- Lighting targets (Stage 4a in [milestones](../plan/MILESTONES.md)): shadows on, sun through the windows, warm haze,
  bloom, no blur in gameplay.
- Avatar and desk rules: [Vision](../vision/VISION.md) ("Classroom and service") and
  [Art direction](../vision/ART_DIRECTION.md) ("Classroom layout", "Avatars").

## Where it lives
| What | Where |
|---|---|
| Room, desks, lamps, fans, planets, chalkboard | `assets/models/classroom.rbxmx` |
| Wall pictures, backpacks, globe, plants | `assets/models/classroom-decor.rbxmx` (exported by `tools/studio_export.lua`) |
| Schoolyard | `assets/models/schoolyard.rbxm` (`tools/schoolyard.lua`) |
| Ceiling (with vent holes) and the escape ducts above it | `assets/models/ducts.model.json` (`tools/ducts.py`; see [Escapes](../systems/escapes.md)) |
| Desk runways, rings, runway lights | `tools/desk_pieces.py`; drawn by `src/client/DeskPieces.luau` |
| Seated avatars | `src/server/AvatarService.luau` |
| Clock hands showing real time | `src/client/TowerClock.luau` |
| The match look and the swap back to the old look; Dev menu > Room > Look compares; the haze thickness rule is `Options.haze` | `src/client/RoomLook.luau`, `src/client/Options.luau` |
| Studio plugin that switches the light style for the Look button (install: run `tools/studio/install_look_style.ps1`) | `tools/studio/LookStyle.plugin.lua` |
| The rug's carpet bump and the town's cardboard bump (`assets/materials/room-bumps/`) | `tools/art/room_bumps.py` |

## Tuning numbers
`config/gameplay.json` `world` (room size, 12 desks, 2 neutral desks, desk positions, routes, fans, speed pickups).

## Related
- [Town and rug](town.md) · [Desks and service](../systems/desks-and-service.md) · [Model catalog](../art/models.md)
- [Chalkboard says FOLD / FLY / FIGHT](../decisions/2026-10-01-chalkboard-fold-fly-fight.md)

Back to [HOME](../HOME.md)
