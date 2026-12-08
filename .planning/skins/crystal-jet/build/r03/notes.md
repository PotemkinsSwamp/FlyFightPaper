# Crystal Jet round 3

Alan requested the round 1 shapes and four independently adjustable objects. This replaces the single mesh rule for this skin. The original survey stays unchanged. The round-specific card for piece 8 now covers the entire continuous luminous crystal, including the original exposed end. The old 34 by 28 by 6 card described only that end.

## Model

Reopened model.blend and verified four mesh objects with separate materials, consistent winding and closed edges on every island. The paired wings share one object. The three crest stones, two side tips and collar share another. Each object has its own Transparency property and material opacity. The preview uses 35 percent transparency on BodyShell and zero on the others. The 1024 colour picture is RGB with no alpha. All five maps are packed. CoreGlow has the Glow flag, a fully white glow mask on its faces and emission in Blender. Roblox still needs its own transparency and glow settings at integration. Nothing uploaded or tested in Studio.

| Object | Triangles | Drawing bounds along length, width, height |
|---|---:|---|
| CoreGlow | 160 | 481 x 46 x 35.26 |
| BodyShell | 126 | 482 x 100 x 51 |
| Wings | 48 | 237 x 483.48 x 27 |
| CrestSpikesCollar | 232 | 371 x 149 x 71 |

Total 566 of 4000 triangles, 10 closed islands. Overall 556 x 483.48 x 71, or 16.8 x 14.61 x 2.15 studs. The core starts two units inside the nose and ends at 483. Empty reference points in drawing coordinates are (290, +/-80, -9.91667) and (342, +/-135, -5.64987), negative side first in each pair.

## Visual review and checks

Compared the painting, rear inset, isolated core and full views. The initial sparkle was too broad, the crest edges too uniformly white and the core washed out. Narrowed the sparkle, reduced the fine seams, deepened the blue core facets and strengthened the thin leading highlight. The painting still has a darker purple nose edge, more intricate reflections inside the outlet and brighter wing edges in the rear view. The wider tail spacing follows the approved rear. No accessories or flight effects.

Checked exact round 1 geometry on the shell, both wings, side spikes and collar. Changed the three crest tilts and first stone width. The shared size and attachment check passes against the revised card. Full outline overlap after correcting sheet width is top .8666, bottom .8589, side .8249, front .7139 and rear .7438. Outside the approved exceptions top .9339, bottom .9415 and side .9379. Original camera and overall dimensions retained.

Run paint.py, then Blender in background with blender.py and the absolute r03 directory after --. Run check.py and review.py. Run sheet_tools.py numbers with this round's piece-map.json and mesh.npz, and views on mesh.npz. The GitHub mirror omits the local Blender file.
