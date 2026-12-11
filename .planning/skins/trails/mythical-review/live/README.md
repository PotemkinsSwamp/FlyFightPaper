# Local flight previews

For the eleven moving hulls, join a private solo Studio Play session at the desk. From the project root run `python .planning/skins/trails/mythical-review/live/preview.py tour STUDIO_ID` once. Wait for loading to finish. Choose any loaded skin by name in Dev > Looks. The Skin shortcut cycles the same list. Use [ and ] for just the eleven moving hulls, starting at Race Car. Close the booster loudness panel first because it also uses those keys. Stop Play to discard the review. Only Race Car, Shark Jet and Crane use their installed fits. The eight others use the approved Blender meshes at review scale with the game's trail renderer. The older trail studies below are historical. Change game trail timing in the game source.

Alan approved the Pixel Burst look in Play on 2026-12-09. Use the game renderer for current timing and size. The earlier Blender study predates this decision. Each of 16 groups per second starts with four separated, mixed-colour pixels. Each divides three times on its own schedule while drifting and fading. Keep the fine cloud. The final size multiplier is 1.50.

Alan approved Beam Rings in Play on 2026-12-09. The round 8 UFO leaves separate green rings, mist and specks. The [block cow](cow-chase.png) turns and draws closer over two seconds, then leaves one second of clear beam. The cow can lose contrast against pale scenery. The original concept is ../../mythical-concepts/beam_rings.png.

Alan approved Shard Dust in Play on 2026-12-09 after doubling glitter travel speed. The normal chase view showed about 15 studs behind the outlet. The blue and pink gradients wind around each other once every 7.85 studs. Glitter travels along those same curves. Only the loose glitter flashes. The fragments keep their painted highlights at reduced brightness. Each fragment uses actual painted triangles from the round 9 jet. Its colour stays with the chip as it turns. The body and all six hovering stones use their original artwork.

Alan approved Spirit Wake and the animated Phantom in Play on 2026-12-09. See the [player view](phantom-chase.png), [detail](phantom-detail.png) and [side view](phantom-side.png). Four translucent 3D layers follow the flight path independently of the camera. The bright centre uses the green sampled inside the shroud. The outer smoke has a dark emerald tint. It starts fading at 14 studs and ends by 38. Small moving wisps use the original flame shape. The soft halos are camera-facing. The stills predate the cloth animation. In Play, motion.lua bends the five strips and two wing hems using the actual round 11 joint positions and weights exported by floaters.py. Procedural motion responds to speed and turns. The four hovering flames bob independently, lag behind turns, then settle. Their tips ripple more than their roots. The hood stays fixed.

Alan approved the local Mech Steam Bolts preview on 2026-12-09. See the [player view](mech-chase.png), [detail](mech-detail.png) and [side view](mech-side.png). The [concept](../../concepts/steam_bolts.png) shows two lit vents. The preview adds amber lights over the existing rear panels without changing the saved skin. Steam uses overlapping shaded puffs along the flight path. The tumbling pieces use Claude's original nut and screw_bolt FBX geometry with local steel shading. The trail fades by 52 studs.

Alan approved Bumblebee Pollen Bloom in Play on 2026-12-09. See the [player view](bee-chase.png), [detail](bee-detail.png) and [side view](bee-side.png). Use the approved whole-08 Blender skin with four translucent wings beating in offset pairs. Pollen Bloom uses the game settings from config/trails.json through generated Trails, the game PlaneTrails renderer and the uploaded daisy and blossom. Make changes there. The shared effect now sweeps a continuous translucent gold plume along the flight path. Flowers and loose grains follow its rotating wind. It fades near the player camera. There is no separate preview recipe. Older sessions missing Pollen Bloom load the current project modules temporarily in Play. Restart Play after changing game files.

Alan approved Pirate Coin Spray in Play on 2026-12-09. See the [player view](pirate-chase.png), [detail](pirate-detail.png), [side view](pirate-side.png) and [concept](../../concepts/coin_spray.png). The shared launcher fits the r13 ship with its stern at the game trail origin. The shared game renderer draws the water, raised foam, bubbles and slow gold coins.

Alan also approved the [Pirate cloth motion](pirate-cloth.png). The launcher reads the original cloth grids and runs src/client/PirateCloth.luau. The top edges and flag hoist stay pinned. Speed drives the ripples and a damped spring swings the flag opposite steering. Run check_pirate.lua in the Play client to replay both turns at four frame rates. This is preview wiring until Pirate joins the fitted skin catalog.

Alan approved Cherry Blossom on 2026-12-09. See the [player view](cherry-chase.png) and [side view](cherry-side.png). The game draws the existing moving print. Cherry Petals uses the uploaded petal mesh and the shared trail renderer. Compare the [concept](../../concepts/cherry_petals.png).

Alan approved Graffiti on 2026-12-09 in the [player view](graffiti-chase.png) and [detail](graffiti-detail.png). The game draws the original moving print and the uploaded droplet shape. The five spray colours follow the [concept](../../concepts/spray_paint.png). Each drop takes the colour of its band.

## Repeat in Studio

Alan approved Treasure Path on 2026-12-09 in the [player view](map-chase.png) and [detail](map-detail.png). The [concept](../../concepts/map_path.png) uses a winding ink route over parchment dust. The thin dashes and original red X marks follow one spiral around the dust. The pattern turns once every ten seconds. See the [side view](map-side.png).

Alan approved Volcano on 2026-12-09 in the [player view](lava-chase.png), [detail](lava-detail.png) and [side view](lava-side.png). The [concept](../../concepts/volcano.png) shows fire inside dark ash. The eruption photo revision adds dense charcoal centres, smaller curls at the edges and a short orange fountain at the exhaust. The [cloud close-up](lava-cloud.png) shows the final overlapping banks with smaller rolls attached. The rocks start inside the cloud and arc out through it. Leave autopilot off for manual testing.

Alan approved Tie-Dye on 2026-12-09 in the [player view](dye-chase.png), [detail](dye-detail.png) and [side view](dye-side.png). The [original concept](../../concepts/dye_swirl.png) evolved into two interlocking crystal lattices. They turn in opposite directions, with a more transparent outer layer. The preview uses the starter plane with its current match colours.

Alan approved Notebook Doodles on 2026-12-09 after the pencils slowed down and stopped snapping back. See the [player view](doodles-chase.png), [detail](doodles-detail.png) and [side view](doodles-side.png). Compared with the [concept](../../concepts/doodle_line.png), two mirrored graphite spirals rotate together. Two miniature yellow classroom pencils trace stars, hearts and curls, then lift between drawings. Marks alternate between the pencils with randomized timing and shapes. Devices without editable meshes fade in the original shapes instead.

Alan approved Leaves on 2026-12-09 after pale wind streaks made the gust visible. The earlier stills show the foliage before those streaks in the [player view](leaves-chase.png), [detail](leaves-detail.png) and [side view](leaves-side.png). The existing leaves have a deeper fold. A travelling gust lifts and carries groups sideways, including three bare twigs and three leafy sprigs across the full stream. Compare the [concept](../../concepts/leaf_flutter.png). A few turn yellow as they fall away.

Start private solo Play in FlyFightPaper. The preview launcher removes bots and stops replacements in this Play session only. Stop Play to restore normal matches. From the repo root run
`python .planning/skins/trails/mythical-review/live/preview.py ufo STUDIO_ID`
using the current FlyFightPaper Studio ID. Substitute pixel for Pixel Burst, crystal for Shard Dust, phantom for Spirit Wake, mech for Steam Bolts, bee for Pollen Bloom, pirate for Coin Spray, cherry for Cherry Petals, graffiti for Spray Paint, map for Treasure Path, lava for Volcano, dye for Tie-Dye, doodles for Notebook Doodles or leaves for Leaves. Crystal, Phantom, Mech, Bumblebee and Pirate also need Blender to read their original assets. Requires the project Studio bridge, NumPy and Pillow. Launch normally. J cycles player, close and side views, plus a rigging close-up for Pirate. F7 toggles the existing Studio autopilot.

Only the local Play client changes. Stop clears the preview. These studies use the real skin mesh and colour map with approximate lighting, without the production material maps. They have no inventory integration or multiplayer performance sign-off. cow.json lists each Roblox block by name, colour, centre, size and rotations around Z and X in degrees. One cow width is 32 units. Check visibility, especially through the beam, before production.

## Edit a trail while it flies (2026-12-10)

Alan watches the plane fly and gives notes; the change shows in seconds, with no restart. In a private solo Play at the
desk, from the project root, with the Studio's id:

- `solo.lua` (Server) removes the bots; `endless_lift.lua` (Server) keeps the plane's lift full; `long_match.lua`
  (Server) makes the next match last ten hours (the report card stopped a flight after eight minutes).
- `route.lua` (Client) flies a rectangle that touches nothing (y 260, x +-1150, z +-750, checked with thick rays; the
  game's own "loop" route crossed the town). `views.lua` (Client): J cycles player, follower and side views.
- `python .planning/skins/trails/mythical-review/live/hot.py STUDIO_ID` after each edit of
  `src/client/MythicalTrailEffects.luau`: the game's own copy of the trail code is swapped and the trail is put on
  again. The new code runs as an ordinary game script.

**Why not a tool-run preview:** `phantom.lua` above ran through Studio's tool, which has rights a game script lacks
(setting a SurfaceAppearance's pictures). Its plume was approved, then ported, and the game drew the plain fallback on
every flight until the looks were made ahead (`assets/models/trails/spirit-looks.rbxmx`). The whole-skin previews here
also hold several growable editable meshes; the client has room for about seven, so `preview.py phantom` can fail
with "No editable mesh memory" in a room with bots.

**More tools (2026-12-10, later).** `push_edit.py STUDIO_ID` puts the repo's trail scripts and trail config into the open
place in Edit, as a Rojo sync would (unsaved; it makes `CompactMesh` if the place lacks it; add a file to its list when
a new one is needed). `run_lua.py STUDIO_ID Server|Client FILE ...` runs script files in the Play in order, at no token
cost. `join.lua` (Client) wears the Phantom with Spirit Wake and joins; `launch.lua` (Client) launches from the desk
without the Return key. `room.lua` (Client, full room, no `solo.lua`) puts each trail in `_G.RoomTrails` on every plane
for seven seconds and reports what drew, the warnings, and how many growable editable meshes are still free.

## Edit a hangar trail picture while Play runs (2026-12-11)

Open the Hangar, Customize, Trails page in Play, then from the project root run
`python .planning/skins/trails/mythical-review/live/hot_hangar.py STUDIO_ID TRAIL_ID` after each edit of
`src/client/MythicalTrailEffects.luau` or `src/client/HangarTrailPreview.luau`: both are swapped into the running
game and the page shows that trail again. Nothing is saved; Stop Play clears it.
