# Phantom lantern review

Open lanterns-for-alan.jpg for the comparison with ../concept/concept.png. The rear pair and full 1600 by 900 chase frame are also separate pictures. The review adds a soft halo. These are Blender views, with no Studio changes or upload.

## Fit

The original round 11 Phantom stays unchanged. Only fitted-preview.blend moves the four markers. The original inner pair sits behind the trailing cloth in the chase view. Both pairs now sit farther out and slightly farther aft, directly beneath spars. This placement awaits review.

In drawing units the inner pair moves from (373, +/-87) to (443, +/-170.7). The outer pair moves from (414, +/-188) to (451, +/-274.5). Each plate meets the underside. Divide by 1040 for Blender coordinates. See fit.json for heights and spar names. All 441 sampled points on each rear pane cleared the cloth from straight behind, the elevated rear angle and the chase camera. The wing can hide the short links from above.

The hanging plate is the origin. The cap peak hangs 14 drawing units below it. The cage measures 38 across and 45 tall including the cap. At a body length of 16.8 studs that gives a gap of 0.23 studs and a cage 0.61 wide by 0.73 tall. The three illustrated scales are 65%, 82% and 100% for comparison. The fitted scene shows four at full size.

## Asset

lantern.blend packs both 256 pixel maps. Keep color.png and glow.png beside lantern.fbx. The flame is painted on opaque panes and stays still. The separate glow mask allows the brightness to be adjusted later. Forward is -X and up is +Z in Blender.

One rigid mesh uses 296 triangles, or 1184 for four. check.py checks the saved model and a fresh import of the export, including closed surfaces, UVs and chain contact. The two links interlock without crossing metal.

## Rebuild

Run python -B paint.py here. Run Blender in background mode with build.py to export and render, then open lantern.blend in background mode with check.py. Run python -B review.py for the comparison pages. The review uses Windows Segoe UI.
