# Crystal Jet round 7

Alan kept the overall layout but wanted broken geological layers, deep shaded overlaps, textured faces, a crystal underside and shorter blades. This is a review build. No Studio, upload, animation or place change.

## Shape and review

The left wing was built and checked beside the rear crop before assembly. Each wing has 12 overlapping top slabs and four underneath. Short split pieces cross larger beds. Their exposed heights differ, with a high point of 29.42 versus 54 on the crest. Pulled back the lower beds after the first isolated check so they no longer fill the gaps in the trailing silhouette. Added more snapped corners and restrained bands in the darkest cliff faces. There are three faceted belly plates per side.

The blade tips used to define the full length. Moved them from x=556 to 502 and extended the taper of the nose from x=0 to -54. The existing coordinate frame and scale stay fixed, including the four attachment and six hover transforms. Use the round 6 positions without rebasing to the new nose. The nominal size remains 556 x 483.48 x 71, or 16.8 x 14.61 x 2.15 studs. The front is visibly longer. The rear comparison refits the angle to register the new nose and both wing tips on the drawing. Camera elevation is about 30 degrees, down from 33.5. The chase camera is unchanged.

The drawing still has finer divisions, brighter reflected light and less heavy shadows than the model. The rear view reads more broken than round 6. The straight rear shows the extra thickness without any wing rising above the crest. Only the outlet end of the core survives. The separate loose stone and its preview copies are unchanged.

## Paint and checks

fractures.py projects the actual upper and lower surfaces of every layer. Distance from the covering stone and depth of cover set the shadow falloff. Cleavage lines, branches and small pits affect the tangent normal picture and faintly tint the colour picture. No extra faces are used for this texture. The colour picture stays RGB. The shell stays opaque. Glow in the review is an emission preview.

Reopened both saved Blender files. All ten marker transforms match exactly. Four meshes, five packed maps, connected normal input, flat faces, closed edges, positive volume and 52 connected solid islands. No crossings within an island between nonadjacent triangles. Intentional overlaps join the stack. Mirrored triangle positions, attachment heights and outlet glow passed check.py. The separate 32-triangle stone is outside the plane budget.

| Object | Triangles |
|---|---:|
| Outlet crystal | 48 |
| Body and flank plates | 788 |
| Wings | 1792 |
| Crest, blades and collar | 1160 |
| Total | 3788 |

Rear blade tips project to (692,1024) and (1188,1024) against the requested y near 1025. The wing tips project to y=891. Rear silhouette overlap is .7578 including drawn accessories. The older survey now predates both the nose extension and blade cut. Full overlap in its original frame is top .8685, bottom .8646, side .8118, front .7404 and back .7399. Outside the historical exceptions top .9293, bottom .9366 and side .8870. The old sheet crops off the nose extension. Use the current rear comparison for review.

From build run python -B paint.py. In background Blender run blender.py with the absolute r07 directory after -- and the argument wing. Run python -B review.py wing, inspect the pair, then repeat Blender without wing. Run python -B check.py and python -B review.py. The existing loose crystal file is needed for preview copies. The filtered GitHub mirror omits the local Blender files.
