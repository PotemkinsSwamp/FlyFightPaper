# The classroom

## What the player sees
A giant classroom, 2800 x 2200 studs and 620 tall, seen from the size of a paper plane. Twelve student desks line the
walls, each with a runway, a paper-chain hoop to launch through and a giant seated avatar (your real Roblox avatar on
your desk). Two neutral desks serve anyone. Sun comes through the windows onto a toy town in the middle of the floor.
Up high: hanging planets, rings, paper chains and tubes to fly through. The chalkboard, 1.5 times its old size since 2026-12-20, holds the leaderboard: "TOP PILOTS" written in chalk in the game's own lettering (each letter a little crooked, with a chalk edge and dust), the top 5 for wins, folds, rank (the badge; [a number is coming](../decisions/2026-12-31-board-rank-and-duels.md)) and duels won with pinned avatar photos (an empty place: a grey silhouette and 0), and your own place under each; Studio shows the live numbers, read only ([decision](../decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md)).
Outside the windows is a schoolyard.

## Where it stands (2026-12-14)
**The one match look, saved to Roblox as version 1896, not published (Alan: "it looks good";** [decision](../decisions/2026-12-13-backlog-trim-and-graphics.md)**):**
since the later the same day its light is as bright, warm and colourful as the old look's, with light surfaces kept
from glaring (Alan: "rainy day ... dreary", then "the whites are too bright", then "Good now"; measured against the
old look from the same spots; Alan saved and published it).
The place's Lighting style is Realistic. In a match `RoomLook` lights the room from above, as its ceiling lights
would (the sun stands almost overhead, soft-edged, with a bright fill: Alan's second flight found a low window sun
"so dark everywhere", [playtest](../playtests/2026-12-13-match-look-first-flight.md)), the ceiling lamps' panels
shine, the ceiling is real 2 x 4 foot panels in white strips (`CeilingLook`, Alan's pick 2026-12-19, his yes from the real game 2026-12-20), warm haze, glow (no window sun shafts: Alan, 2026-12-13), soft dark strips at
the foot of the 46 town buildings (Roblox has no ambient occlusion), a far-only focus blur that steps aside for the
fold cam's and cutscenes' own, a light vignette, lamp pools with shadows along the air ducts, and the desk hangars
lit inside like the desk outside: they cast no shadow (Alan, 2026-12-14: a hard line at the mouth, then a lamp glow
spilling out of it, both read wrong; no hangar lamps). **Shine (2026-12-14):** Roblox reflects only the sky, so in a match the sky is six pictures of the
classroom from its middle (sky painted where they look out the windows); toy plastic turns smooth and a little shiny,
glossy-object buildings use "FFP Carton Gloss", window panes, the floor and the desks reflect the room. The six
pictures are uploaded (ids in `RoomLook`; Alan flew it: "it looks good"). 12-plane match in Studio: about 60 FPS over the town, in a duct and in a chase view (before the shine). Everywhere else, and with Dev > Room > "Look: today's", the exact look from before: the place's own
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
| The chalkboard made 1.5 times bigger, the pictures round it moved clear (and the door), its writing face tagged `ChalkLeaderboard` (run once in Studio; the pictures' places are in `tools/classroom_pictures.lua` too) | `tools/chalkboard_bigger.lua` |
| The leaderboard drawn on every part tagged `ChalkLeaderboard` (its Back face; a later map's chalkboard gets the tag): chalk words and drawings as a SurfaceGui, photos and pins as parts, your own row on your screen only | `src/client/ChalkLeaderboard.luau` |
| Wall pictures, backpacks, globe, plants | `assets/models/classroom-decor.rbxmx` (exported by `tools/studio_export.lua`) |
| Schoolyard | `assets/models/schoolyard.rbxm` (`tools/schoolyard.lua`) |
| Ceiling (with vent holes) and the escape ducts above it | `assets/models/ducts.model.json` (`tools/ducts.py`; see [Escapes](../systems/escapes.md)) |
| Desk runways, rings, runway lights | `tools/desk_pieces.py`; drawn by `src/client/DeskPieces.luau` |
| Seated avatars | `src/server/AvatarService.luau` |
| Clock hands showing real time | `src/client/TowerClock.luau` |
| The ceiling's panels seen from below (2 x 4 feet: one foot is 43 studs by the desks), their white strips and pinholes, by Astra 2026-12-19; the editor preview is `.planning/ceiling/look.py` | `src/client/CeilingLook.luau` |
| The match look and the swap back to the old look; Dev menu > Room > Look compares; the haze thickness rule is `Options.haze` | `src/client/RoomLook.luau`, `src/client/Options.luau` |
| Studio plugin that switches the light style for the Look button (install: run `tools/studio/install_look_style.ps1`) | `tools/studio/LookStyle.plugin.lua` |
| The rug's carpet bump and the town's cardboard bump (`assets/materials/room-bumps/`) | `tools/art/room_bumps.py` |
| The room reflection's six sky pictures, cropped from Studio captures, sky painted out the windows (`assets/room-reflection/`) | `tools/art/room_reflection.py` |

## Tuning numbers
`config/gameplay.json` `world` (room size, 12 desks, 2 neutral desks, desk positions, routes, fans, speed pickups).

## Related
- [Town and rug](town.md) · [Desks and service](../systems/desks-and-service.md) · [Model catalog](../art/models.md)
- [Chalkboard says FOLD / FLY / FIGHT](../decisions/2026-10-01-chalkboard-fold-fly-fight.md)

Back to [HOME](../HOME.md)
