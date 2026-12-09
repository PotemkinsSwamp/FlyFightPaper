# Dragon hatchling | 9 December 2026

Built for Alan's review. Open hatchling-for-alan.jpg. The formation is a Blender preview only. Nothing was uploaded or changed in Studio.

## Model

Used the requested dragon/roblox/dragon.fbx and its up colour pictures and head glow. That file imports as ten pieces totalling 7,964 triangles. The separate game export also has 7,964 triangles. The comparison uses the requested file throughout.

The hatchling is one rigid, connected, closed mesh with 300 vertices and 600 triangles, no bones and no animation. Four copies cost 2,400 triangles instead of 31,856. The Blender file contains only the hatchling. The FBX uses the parent's axes and scale convention, with the origin at the centre of the bounds. At a parent length of 16.8 studs, the copy measures 3.360 long, 2.760 wide and 0.698 high.

Use color.png (256 by 256 RGB) and glow.png (256 by 256 greyscale, eyes only). The Blender file has both packed. Supply the separate mask for the eyes on import. There are no other surface maps.

## What changed

Alan asked for a wider opening and a more distinct jaw. The lower jaw now ends behind the snout, with a blunt chin and a bend where it joins the throat. At the same point just behind the nose tip (drawing x = 0.022), the vertical opening increased from 0.047 to 0.086 studs at the review size. The amber light in mouth-for-alan.jpg is temporary. The saved asset has no light or fire effect. To keep 600 triangles, jaw.py removes redundant vertices on flatter surfaces behind the head.

The wing scallops and fan follow the original outlines. The two main horns, back fins and folded leg masses remain in the silhouette. The separate toes and little projections merge into those masses. The ribs, scales and belly plates get their detail from the original colour pictures, with soft shadow sampled from the reduced shape.

At equal size the ribs look flatter, the fan has fewer distinct tips, the horns are more angular and the scales are softer. At one fifth the eye still reads as a cyan point. Individual toes and scale edges disappear. From behind the wing edge is thicker in places. The first bake mixed belly and upper wing colours on the rim. The final bake samples the original along the flight direction there.

## Checks

The Blender mesh and reimported FBX passed the connected surface, closed edge, consistent winding, positive volume, nonzero area and self-intersection checks. No separate internal shells. The imported vertex positions match. Both pictures were checked at 256 by 256.

Silhouette intersection divided by union, centred on the bounds at equal length, with 2,000 pixels per parent length and no separate stretching by view. All clear 0.90.

| View | Overlap |
|---|---:|
| Above | 0.96599 |
| Side | 0.90688 |
| Behind | 0.92784 |

In outlines.png pale areas agree, red belongs only to the original and blue only to the copy.

## Proposed formation

Two per wing, facing forward, level and abreast. In the drawing frame the centres are 0.745 lengths aft of the nose, 0.104 below the zero plane, and 0.12242 or 0.29381 to either side. These are 30% and 72% of the half-span. At 35% and 65% the 2.76-stud wings would overlap by about 0.70 studs. The proposed pair has about 0.12 studs clear between tips. The game sets the final positions and sizes.

In exact profile all four project onto one another. The angled, underside and front views show the spread. The chase frame uses player_view.py's 50 mm camera at (2.2, 0, 0.7), aimed at (0.5, 0, 0.04), uncropped at 16 by 9.

## Rebuild

Keep the parent files in place. Run Blender in background with reduce.py and trailing arguments -- .0025. Run Python on bake.py, then jaw.py, then score.py. Run Blender in background with model.py, then Python on page.py. The intermediate arrays and renders are local review files.
