# Local flight previews

Alan approved the Pixel Burst look in Play on 2026-12-09. Use pixel.lua for its timing and size. The earlier Blender study predates this decision. Each of 16 groups per second starts with four separated, mixed-colour pixels. Each divides three times on its own schedule while drifting and fading. Keep the fine cloud. The final size multiplier is 1.50.

Alan approved Beam Rings in Play on 2026-12-09. The round 8 UFO leaves separate green rings, mist and specks. The [block cow](cow-chase.png) turns and draws closer over two seconds, then leaves one second of clear beam. The cow can lose contrast against pale scenery. The original concept is ../../mythical-concepts/beam_rings.png.

Alan approved Shard Dust in Play on 2026-12-09 after doubling glitter travel speed. The normal chase view showed about 15 studs behind the outlet. The blue and pink gradients wind around each other once every 7.85 studs. Glitter travels along those same curves. Only the loose glitter flashes. The fragments keep their painted highlights at reduced brightness. Each fragment uses actual painted triangles from the round 9 jet. Its colour stays with the chip as it turns. The body and all six hovering stones use their original artwork.

Alan approved Spirit Wake and the animated Phantom in Play on 2026-12-09. See the [player view](phantom-chase.png), [detail](phantom-detail.png) and [side view](phantom-side.png). Four translucent 3D layers follow the flight path independently of the camera. The bright centre uses the green sampled inside the shroud. The outer smoke has a dark emerald tint. It starts fading at 14 studs and ends by 38. Small moving wisps use the original flame shape. The soft halos are camera-facing. The stills predate the cloth animation. In Play, motion.lua bends the five strips and two wing hems using the actual round 11 joint positions and weights exported by floaters.py. Procedural motion responds to speed and turns. The four hovering flames bob independently, lag behind turns, then settle. Their tips ripple more than their roots. The hood stays fixed.

Mech Steam Bolts is ready for review in the [player view](mech-chase.png), [detail](mech-detail.png) and [side view](mech-side.png). The [concept](../../concepts/steam_bolts.png) shows two lit vents. The preview adds amber lights over the existing rear panels without changing the saved skin. Steam uses overlapping shaded puffs along the flight path. The tumbling pieces use Claude's original nut and screw_bolt FBX geometry with local steel shading. The trail fades by 52 studs.

## Repeat in Studio

Start private solo Play in FlyFightPaper. The preview launcher removes bots and stops replacements in this Play session only. Stop Play to restore normal matches. From the repo root run
`python .planning/skins/trails/mythical-review/live/preview.py ufo STUDIO_ID`
using the current FlyFightPaper Studio ID. Substitute pixel for Pixel Burst, crystal for Shard Dust phantom for Spirit Wake or mech for Steam Bolts. Crystal, Phantom and Mech also need Blender to read their original assets. Requires the project Studio bridge, NumPy and Pillow. Launch normally. J cycles player, close and side views. F7 toggles the existing Studio autopilot.

Only the local Play client changes. Stop clears the preview. These studies use the real skin mesh and colour map with approximate lighting, without the production material maps. They have no inventory integration or multiplayer performance sign-off. cow.json lists each Roblox block by name, colour, centre, size and rotations around Z and X in degrees. One cow width is 32 units. Check visibility, especially through the beam, before production.
