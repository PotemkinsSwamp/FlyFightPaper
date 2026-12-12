# Island exhibits and the room

Each group in islands.py can be built separately. Measurements are studs. Each island occupies 300 by 300 centered at (720, 0) or (-720, 0) in X and Z. Exhibit bases are on Y 108. All eight bounding boxes fit on the tops, with no intersection between exhibits. Measuring the distance to each part's horizontal bounds leaves the radius 78 fan column clear on both sides.

| ID | Model | Source | X, Z | Width x height x depth | Parts | Front / side silhouette |
|---|---|---|---|---|---:|---|
| E1 | Thermometer spire | Tripo | 613, -83 | 81.16 x 292 x 81.11 | 269 | 93% / 88% |
| E2 | Magnifier | Store pick 10 | 828, -84 | 52 x 254.8 x 125.61 | 96 | |
| E3 | Dropper tower | Tripo | 620, 101 | 84 x 192 x 81.12 | 117 | 95% / 90% |
| E4 | Book stack spire | Measured town model | 810, 103 | 77.33 x 243 x 82.64 | 313 | |
| W1 | Globe | Store pick 6 | -620, -98 | 87.82 x 149.07 x 91.48 | 149 | |
| W2 | Tape roll tower | Measured town model | -808, -111 | 104.91 x 270 x 85.85 | 214 | |
| W3 | Crystal tower | Tripo | -797, 114 | 134.38 x 192.34 x 68.18 | 381 | 95% / 90% |
| W4 | Pipette rack | Tripo | -640, 108 | 127.2 x 132 x 35.8 | 233 | 89% / 83% |

## Dimensions that drive the shapes

1. Thermometer. The GLB scaled to 292 high spans 79.68 by 79.96. A clay foot and toy door carry a 35-wide base for the red bulbs. The red columns stop at 161. The first saucer begins at 189, the larger lookout spans 212 to 236, with a 27-high folded star at the crown. The side projection of the upper stem is thicker than Tripo's.
2. Magnifier. The open center runs along X through (828, 300, -84). Radius 52 inside, 62.8 outside, 10 deep, with a separate brass insert and walnut handle. The 26-radius support foot was added for the vertical display.
3. Dropper. The GLB at 192 high spans 84.75 by 80.82. Four paper fins, including front and back folds 40 deep, follow the mesh. The loose masking tape, toy blocks on the reverse and four crossed windows occupy different faces. The rubber cap starts at 137 above the base.
4. Books. The measured book_stack_spire_parts.luau design is at 90% scale. Eight covers, rounded spine joints, 64 framed windows, four turret portholes and a pitched eight-panel roof. The paper blocks have regular page edges in place of the original's two local bulges.
5. Globe. A 43-radius sphere sits inside the tilted copper meridian with an angled cradle joining the stand. The continents use overlapping colored patches located by latitude and longitude. Coastlines are simplified.
6. Tape. The tape_roll_tower_parts.luau dimensions are preserved with the wall center at local zero. A 24.8-deep paper roll extends from radius 26.6 to 43 around a brown core. The 23-radius hole runs along Z at (-808, 335, -111).
7. Crystal. The GLB at 192 high spans 134.84 by 69.19. The main stone terminates at 157, with smaller cyan tips at 129 and 135. An arched double door, three windows, a foil lip, striped flagpole and four rear starbursts sit around it. Angular Roblox blocks approximate the rough rock.
8. Pipettes. The GLB at 132 high spans 127.28 by 35.73. Six separate stems on 20.6 centers lead to white squeeze bulbs, string, five pennants and fluted caps. The stepped blue case has masking tape, a planet and a hinged panel. Its frontmost step ends at Z 125.8, clear of the bridge at Z 130.

The four Tripo comparisons project the actual v1 GLB vertices and generated Roblox shapes from the front and side at the same scale in 608-pixel square views. The percentages are approximate silhouette intersections divided by unions after closing small gaps in the vertex projection. Small shifts of thin parts affect this score, particularly the side of the pipette rack. The comparison colors mark reference-only area in orange and part-only area in cyan. The other four models were reviewed individually without inventing a GLB score. These are geometry checks. Lighting and gameplay need the integrated FlightTest copy.

## Classroom

I measured lab-room-b.png at 1774 x 887 alongside both lab photos. Its chalkboard extends approximately from x 550 to 957, y 185 to 323. The atom sits at (649, 244), the chart spans x 744 to 880 and the clock above is about 42 pixels wide. In the room the 926 x 324 board carries a chalk atom at Z 217, an 18-column chart, a tray and a 91-wide clock. The six 360 x 332 north openings have glass collision, divided panes, raised sills, and courtyard trees behind them. The game's sky remains visible between branches. Ceiling strips are suspended 90 below the ceiling.

The tables retain Y 108, the original launch centers and two side stations. Recessed bowls sit in cutouts with a gooseneck terminating over each drain. Chair backs reach Z 1049.65 on the south wall. The south glass cupboards now start at Z 1056. The plinths and casework below the launch tables are recessed 22 along the chair side. Stools have 22-radius seats at Y 86 with metal rails at Y 28.
