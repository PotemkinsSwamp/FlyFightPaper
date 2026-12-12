# South science benches and volcano table

The six bench projects and the four corner projects sit on Y 108. I used the raw positions of Tripo v1 vertices to measure the seven projects that have meshes. The front and back drawings supplied the details hidden in those meshes. The magnet uses store-picks.jpg, item 8. The two classroom buildings use their original town kits and concept views.

| Landmark | GLB width / depth per 100 high | X, Z | Built width x height x depth in studs | Parts | Front / side overlap |
|---|---:|---:|---:|---:|---:|
| Magnet (now on north bench) | Store picture | -580, -470 | 136 x 176 x 40.45 | 54 | |
| Battery | 19.57 / 25.22 | -420, 470 | 35.53 x 180 x 43.37 | 81 | 97% / 91% |
| Notebook | Town kit | -340, 470 | 106.83 x 179.12 x 101 | 265 | |
| Elements | 66.00 / 30.32 | 320, 470 | 134.42 x 200 x 59.55 | 311 | 99% / 90% |
| Funnel | 56.43 / 52.53 | 460, 470 | 123.96 x 220 x 123.96 | 343 | 95% / 91% |
| Pencil cup | Town kit | 580, 470 | 114.68 x 192.15 x 108.19 | 298 | |
| Beaker hut | 89.42 / 89.26 | -255, -150 | 80.10 x 90 x 80.10 | 299 | 97% / 91% |
| Petri dishes | 36.55 / 41.07 | 255, -150 | 35.16 x 98 x 39.54 | 388 | 96% / 82% |
| Tube trio | 68.88 / 47.51 | -255, 150 | 95.20 x 140 x 65.67 | 268 | 94% / 86% |
| Cork garden | 87.15 / 86.56 | 255, 150 | 85.69 x 98 x 84.33 | 510 | 97% / 89% |

## Piece map and differences

Numbers for Tripo projects are relative to 100 units from the table to the highest part.

1. Magnet. The two silver feet are 32 studs wide and 24 high. The 72-stud gap continues to 116 above the bench before the arch begins. Wedges meet along shared edges. No handle crosses the flight route.
2. Battery. Four cells end at 27, 44, 61 and 78. The middle seam has a crumpled foil band. Four round windows, three rear panels, jumpers, a terminal and a bent lightning aerial complete it.
3. Notebook. The 270-unit kit uses a 141 x 125 paper footprint. Four floors, ten wire loops, a red margin, ruling around the book, a corrugated cover, tape and studded steps reproduce the classroom kit.
4. Elements. Six boxes in rows ending at 29, 53 and 77. Each gets a symbol and atomic number formed from parts, plus tape, vents and tabs. The bottle cap and orbital aerial take the final 23 units.
5. Funnel. The pipe runs from the clay at 18 to the bowl at 44. The bowl opens from radius 3 to 25.6 at 76. The round lip is slightly deeper than the mesh. Sloping stripes, two windows and a rear grille follow the cone. The ribbed screw supports a blue cap.
6. Pencil cup. The original 185-unit kit has a 100 x 91 box, an open rim at 111, 36 windows, four rows of five toy bricks and five hexagonal pencils ending at 185, 178, 156, 156 and 152. Studs account for the extra width.
7. Beaker hut. Four feet hold the round coaster at 17. The glass section is an oval with depth about 70% of its width. The rear planet sits against the wall. The mesh has it floating away from the glass.
8. Petri dishes. Planted floors begin at 12, 27, 42 and 57. A fifth garden sits under the dome above 65. The drawing's single pennant and complete transparent glass explain much of the side difference from Tripo.
9. Tube trio. The red, blue and yellow rims sit at 75, 92.7 and 64. Each tube has clear headroom, liquid and a cork. Both ports project out from the bundle, with the striped folded paper fin beneath the front one.
10. Cork garden. A rounded body narrows from radius 43.5 at 23 to 16 at 65. Depth is about 80% of width. One tied paper tag replaces the two in Tripo. The plant grows from a pot sitting directly on the entry.

## Checks

I rendered each native part group separately from the front, side and back in Blender. The percentages compare projected outlines at a common height of 225 pixels, using intersection divided by union. I projected the Tripo vertices, closed small gaps and compared them with the native part shapes including glass. The numbers measure outlines only. The closest pair of outer bounds, funnel and pencil cup, still has 0.68 studs of horizontal clearance and the widest trim is at different heights.

The ten groups use 2,817 parts, of which 724 are solid. The isolated check against these groups passed 270 corridors and 21,424 plane positions. The combined map and Studio checks are separate.
