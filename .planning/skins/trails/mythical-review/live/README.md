# Local flight previews

Alan approved the Pixel Burst look in Play on 2026-12-09. Use pixel.lua for its timing and size. The earlier Blender study predates this decision. Each of 16 groups per second starts with four separated, mixed-colour pixels. Each divides three times on its own schedule while drifting and fading. Keep the fine cloud. The final size multiplier is 1.50.

Beam Rings awaits Alan's review. The round 8 UFO leaves separate green rings, mist and specks. The [block cow](cow-chase.png) turns and draws closer over two seconds, then leaves one second of clear beam. The cow can lose contrast against pale scenery. The original concept is ../../mythical-concepts/beam_rings.png.

## Repeat in Studio

Start Play in FlyFightPaper. From the repo root run
`python .planning/skins/trails/mythical-review/live/preview.py ufo STUDIO_ID`
using the current FlyFightPaper Studio ID. Substitute pixel for ufo to review Pixel Burst. Requires the project Studio bridge, NumPy and Pillow. Launch normally. J cycles player, close and side views. F7 toggles the existing Studio autopilot.

Only the local Play client changes. Stop clears the preview. These studies use the real skin mesh and colour map with approximate lighting, without the production material maps. They have no inventory integration or multiplayer performance sign-off. cow.json lists each Roblox block by name, colour, centre, size and rotations around Z and X in degrees. One cow width is 32 units. Check visibility, especially through the beam, before production.
