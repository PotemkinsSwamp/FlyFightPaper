# Local flight previews

Alan approved the Pixel Burst look in Play on 2026-12-09. Use pixel.lua for its timing and size. The earlier Blender study predates this decision. Each of 16 groups per second starts with four separated, mixed-colour pixels. Each divides three times on its own schedule while drifting and fading. Keep the fine cloud. The final size multiplier is 1.50.

Alan approved Beam Rings in Play on 2026-12-09. The round 8 UFO leaves separate green rings, mist and specks. The [block cow](cow-chase.png) turns and draws closer over two seconds, then leaves one second of clear beam. The cow can lose contrast against pale scenery. The original concept is ../../mythical-concepts/beam_rings.png.

Shard Dust is under review on its own. The normal chase view showed about 15 studs behind the outlet. The blue and pink gradients wind around each other once every 7.85 studs. Glitter travels along those same curves. Only the loose glitter flashes. The fragments keep their painted highlights at reduced brightness. Each fragment uses actual painted triangles from the round 9 jet. Its colour stays with the chip as it turns. The body and all six hovering stones use their original artwork. Phantom waits for Crystal Jet approval.

## Repeat in Studio

Start Play in FlyFightPaper. From the repo root run
`python .planning/skins/trails/mythical-review/live/preview.py ufo STUDIO_ID`
using the current FlyFightPaper Studio ID. Substitute pixel for Pixel Burst or crystal for Shard Dust. Crystal also needs Blender to read the six original stone placements and the rough chip mesh. Requires the project Studio bridge, NumPy and Pillow. Launch normally. J cycles player, close and side views. F7 toggles the existing Studio autopilot.

Only the local Play client changes. Stop clears the preview. These studies use the real skin mesh and colour map with approximate lighting, without the production material maps. They have no inventory integration or multiplayer performance sign-off. cow.json lists each Roblox block by name, colour, centre, size and rotations around Z and X in degrees. One cow width is 32 units. Check visibility, especially through the beam, before production.
