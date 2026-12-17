# Cursed Plush | Pattern and material study

Open [the sheet](measure.pdf) for the numbered layout, part sizes, motion limits, drawing conflicts and material comparison. The [first trial and revised body](../../../docs/playtests/2026-12-16-cursed-plush.md) are in the isolated FlightTest. Use Dev > Match > Awaken Plush to inspect the ten-second expression without scoring. Plush look back previews the separate chase response. The preview is local. The real trigger uses a server combo of two or more. The 16.83-stud length is a working scale based on Rex. Final coverage must be measured with the actual builds. The elevation drawing is supplementary and includes an impossible side view. Use its height information only.

## Matching set

[The paw and ghostly school supplies](sewing-box/underwing/README.md) are the current concept. The [paw pattern](paw/pattern.pdf) gives all three sizes and the four points on the wing. Run paw/pattern.py to resample body.mesh and write dimensions.json and the sheet. The [earlier object studies](sewing-box/README.md) were set aside. The [curled and spread paw](paw/review/poses.pdf) replaces the rejected rigid hand. It uses the [measured overlay](paw/study/comparison.pdf) for the hanging shape.

## Sources and checks

The [original concept](../concepts/cursed-plush.png) supplies all three main projections. [Awakening](../concepts/cursed-plush-awakening.png), [the lick](../concepts/cursed-plush-lick.png) and [the peak of the heartbeat](../concepts/cursed-plush-heartbeat.png) are poses. The supporting elevation and fabric artwork were generated from the original. Map coordinates use the original sheet pixels. The hero camera is an approximation from the two tips, nose and tail. Do not use it to resize individual parts. Fin, tongue, lining and underside allowances are proposals. The pattern count checks reference marks. The assembled asset has a separate geometric check.

## Reproduce

On Windows with Python, Pillow, numpy, OpenCV, reportlab and PyMuPDF, run these in this folder, using the same outside output folder for both.

1. Run `python -B swatch.py OUTPUT` for the three 1024-square maps, small-scale tests, moving light and ZIP. The renderer reads only the saved colour, roughness and tangent normal images. The light rotates around a flat patch. The purple nap is the raw fabric input. The stitch dents, cords, patch relief and tuft shapes come from the material generator.
2. Run `python -B measure.py OUTPUT` to rebuild map.json and measure.pdf. This runs the project's piece count check and writes review pages to OUTPUT. Page 8 embeds the actual renders. The small test assumes a whole square sample, so it cannot prove final atlas resolution, geometry or Roblox shading.

The map numbers describe assemblies. ID 2 shares the main surface. ID 23 is a run of laces, not a count of individual thread segments. The body now carries two full padded panels. The section under the laces rolls down into the fold. The curved heart uses rays against the actual crown triangles. The zipper after the pull stays fixed. The brass upper arc and teeth swing on a hinge through the ends.

## Local build

Use the Rex Python environment including Embreex, xatlas, SciPy and Shapely 2.1. Run from this directory.

1. plush.py holds the closed surfaces and their motion groups. look.py draws the isolated pieces and the original wing crop. Run `python -B check.py` for overall span, count, solid connectivity, seam construction, hinge stability and an overhead comparison. The join test checks mesh-edge contacts at rest. It cannot detect all pose clipping.
2. Run `python -B bake.py` to pack the surfaces, sample the nap and ambient occlusion, then write all local mesh files and the shared colour, normals, roughness and metalness. Run `python -B cards.py` for the two reward images. The output folder for reviews is Vault/PlushReview beside this worktree.
3. Run Blender in background mode with `--python-exit-code 1 -P blender.py` for an editable, packed master with each movable part at its pivot. Use `python -B compare.py` for the comparison PDF. Without earlier local review renders this compares the drawing and latest model only.
4. Run cache.ps1 after a new bake or Studio upgrade. The offline builder calls install.py after Snap Attack. Its cache key covers all meshes and material bytes. Motion.luau runs the breathing, pulse, ear and pull movement, idle tongue and combo. The existing plane collision remains in use.
5. Keep the trial isolated. The local place also had an independent HullMotion change for shadows when Studio saved. The integration retained that module. Reconcile it before any later full rebuild.

## Chase response

Each tail fin now has a pair of padded leaves and two rows of curved thread wrapping around their rear folds. Pulse.png is a light mask for the heart and lime thread. With limited image memory the light and physical heartbeat still run. A separate jaw carries the lower zipper, slider and mouth lining, so the entire face turns while the wings and nose stay forward.

In FlightTest only, install.py connects Motion.luau to the existing NoobRider.passing proximity check. It also checks for a pilot following the same line inside 44 studs for at least 0.65 seconds, sampled five times a second. The glance takes 3.52 seconds and gets a 4.6-second cooldown. An uninterrupted tail gets one glance. These timings are trial choices. The reaction and both solo previews are cosmetic.

For Checks.luau, set the test wrapper's script variable to the client SkinShapes module so it resolves PlaneDeaths from that same folder. Equip Plush at the desk in a solo local test. Load Motion.luau in the Studio test scope with a clock variable substituted for the literal workspace:GetServerTimeNow() calls. Supply that table and a setter for the variable to the function returned by Checks.luau. The test uses an unparented clone and restores the callback after the checks. Do not run it during a live match.
## Stuffing and opponents

Use Dev > Bots > Spawn bots or Clear bots in an active local round. These controls are confined to the Studio trial. Clearing keeps human and dedicated practice pilots. Spawn uses the ordinary match roster. The existing higher-level bot actions also lift the solo block. Avoid forcing DevNoBots on in a setup script unless a solo review was requested.

The bake reuses three tufts from a wing tear in tuft.mesh with the same UVs. Stuffing.luau draws a bounded client pool shared by PlaneDeaths, CombatEffects and Motion. Hits scatter a few tufts. Continuous shedding starts below full health at two tufts per second and increases to six, eleven and nineteen at 75%, 50% and 25% health. Low quality halves the rates. New tufts stop at the desk or on repair. Local trial wear is cosmetic and does not modify damage rules.

## Paw trial

The [shape and glow comparison before hand sizing](paw/review/poses.png) uses matching camera positions for [curled](paw/review/Hanging.jpg) and [spread](paw/review/LitHeart.jpg) in Play. The [side](paw/review/Turn.jpg) shows the tips curling under. Run `python -B review.py` to recompute the [18 widths](paw/review/widths.csv) and render the review. This assumes the same 1920 by 716 screenshots with the center cuff edge at row 205.

Only the existing local ThreeMaps FlightTest gets this art. Seven poses share the palm's topology and color map. Paws.luau selects the visible shape on the same moving hand. It updates the palm center, restores the class size and disables collision, queries and touch on each change. The spread and return do not create extra visible parts. On the heavy reference the hand opens from 0.809 to 0.951 studs across. The original sizing used the plain R15 hand width as its reference. The [open pair](paw/review/WidthOpen.jpg) and [resting pair](paw/review/WidthRest.jpg) show light on the left and heavy on the right. The [plane view](paw/review/HandScale.jpg) shows all three classes. These are historical views. The current [curled](paw/review/DoubleRest.jpg) and [open](paw/review/DoubleFront.jpg) paws are twice as large, with open widths of 1.80, 2.00 and 2.20 studs on a starter. The [front quarter](paw/review/DoubleOpen.jpg) shows the outer pair farther along the wing. Other builds retain proportional fitting. The Blender file includes shape keys for editing the motion. From the paw folder run `python -B make.py` for the three pieces, `python -B check.py` for the sweep and `python -B trace.py` for the comparison. Along with the body tools, make.py uses scikit-image 0.24.0 and fast-simplification 0.1.12 in Vault/plush-tools. Run Blender 5.3 in background mode with `--python-exit-code 1 -P animate.py` for the editable motion and with `--python-exit-code 1 -P spectral.py` for the local violet copies of the ten school supplies. The latter checks the original dimensions and retains the local rotation basis. Run ../cache.ps1 before opening or refreshing the local trial. The packed Blender file is under Vault/PlushReview/Paw.

The [palm flash](paw/review/glow.png) uses a white core and curling violet falloff anchored at the heart. Run `python -B aura.py` from the paw folder to generate Core.png and Aura.png before running the local cache script. [Whole plane](paw/review/FullAura.jpg).

The vault builder invokes paw/connect.py after the main body. Paws.luau draws the cuff, cloth and heart on the client with default skin attachment flags, and uses the existing class assignments. Ghost.luau keeps the tinted meshes in their own pool. The normal mesh is the fallback if loading is incomplete. Do not include these paths in a published game.

[Hanging](paw/study/Hanging.jpg), [side](paw/study/Turn.jpg) and [raised](paw/study/PalmUp.jpg) were captured in Studio using a disposable copy of the starter model. The [sections](paw/study/sections.csv) cover the hand below the cuff. The [outlines](paw/study/outline.json) are full-image coordinates for the two resting poses. These and the [overview](paw/study/overlay.png) document the rejected state.
