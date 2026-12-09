# Phantom round 8 | Marked fold study

Stop for Alan. The latest marked picture supersedes the earlier continuous groove section. The full plane, its join and its paint were left alone. This is an isolated shape study. See nose-comparison.jpg and front-view.jpg. The camera repeats the previous close-up. The reference is the left panel of eyes-edges-marked.png.

## Reading the red lines

The upper cloth runs from the tip across both openings with a sharp centre ridge. Its edge rises over each light. The second layer dips below the light and closes under the first at both ends. Its long lower hem steps over the underlying shroud. A short crease rises into the forward pinch. Two more gather the fabric at the rear corner. Those creases are changes in the actual surface, replacing the separate protruding tabs from the first test. The opposite side has the same layers. The far edges are less distinct at the reference angle. From directly ahead the openings appear shorter and more angular.

## Measurements and departures

Measured round 4 by intersecting the keel and shroud triangles at stations along the 226-unit nose. See outline.json. The root envelope is 73.60 half-width, 42.92 above and 47.29 below. The study closes there temporarily. The actual join will need fitting during assembly.

The marked picture places the visible opening slightly farther back. The layers part around 115 to 165, roughly 51% to 73%. At 58% the measured half-width is 35.42. The upper edge moves inward to about half that width and the lower edge reaches about 84%. This exposes the far light and lets the near edges curve apart. The backing retreats to about 14% of half-width, leaving about 36% depth behind the upper edge. The glowing piece sits partway inside that space. The only materials are plain grey and emitting green. No texture maps, painted lines or image overlays on the render.

## Checks

Reopened the Blender study. All six solids are closed and consistently wound with no degenerate triangles or self intersections within each solid. Separate cloth layers overlap deliberately. The front check caught sky gaps at the temporary rear closure. Raised the underlying cloth there and rerendered both views. The dense study uses 2,644 triangles including closures. It will need simplification for the assembled plane's 6,000 limit. No Studio change or upload.

Run Python measure.py, Blender in background with the absolute study.py path, then reopen nose-study.blend with check.py. Run Python review.py for the sheets. Projection.py maps drawing units to the marked reference for checking the fold positions.
