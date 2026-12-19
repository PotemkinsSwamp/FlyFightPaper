# Wind-Up Rex | Free Stage 50

[Original drawing](../concepts/wind-up-rex.png) and [approved measurements](measure.html). That page is the pre-build record. Its embedded JSON supplies the plan, cameras, dimensions and piece numbers. The [December 16 decisions](../../../docs/decisions/2026-12-16-wind-up-rex.md) cover the art refinements after the first trial.

## What changed from the sheet

The length remains 16.83 studs on the starter and the span is 14.79. The cap and snout taper more toward the tip. The angular returns on the shell now roll into the sides. The front clip folds around the wing edge with a raised inner tab. The aft clip moves forward to show the brass pivot. Two feet sit on the wing under its upright face. IDs 33 to 36 add the screw heads, front returns, raised tabs and feet. Those pieces replace the flat screw artwork on the sheet. The three diagonal swipes per wing narrow and break at the edges.

The plan's 110-unit corridor is empty for the turning key. The bearing in the hull stays still. The two loops turn together. Lower teeth travel with the bottom rail. Real combos use the match's score event. A solo preview sets only the local model's timestamp. The key makes three accelerating turns and seats against its stop at 2.25 seconds. After a quarter-second pause, the lower jaw gives five bursts of five bites. It opens 18 degrees and closes through 24 degrees in 40 ms. A follow-up extends the ten-second run without rewinding the key during a bite. Swapping or losing the plane clears the moving pieces.

## Panel joins

The final shell has 6,808 triangles. The earlier painted seams broke up on diagonals because some narrowed to a fraction of a colour texel. In model.py, press_joints cuts matching boundaries into adjacent faces and sinks their centre. The five body joins follow the shoulder all the way around the hull. The snout, cap, wing roots and fins have their own cuts. Two solid colour samples below the packed artwork give the grooves a dark return and a thin bright lip. Keep the print off those faces. The fine grain, rivets and yellow swipes remain in the paint.

## Rebuild

Keep this in the Update 1 worktree. Set NODE_PATH to the [Playmat](../playmat/README.md) tools. Use Python with NumPy, OpenCV, SciPy, Shapely 2.1, xatlas and embreex. Start in this folder.

1. Run `python -B review.py` for the six groups. The model.py builder calls finish.py to give each solid its own texture area and trace 64 rays per sample. It calls tin.cjs to paint the enamel and brass, darken recesses, pick out folded metal and give seams and rivets their own relief. The art includes painted reflections as well as live material highlights.
2. Review each group beside the concept. Run `python -B review.py --whole` to draw the assembled views and check winding, closed edges, section dimensions, contact, overhead coverage and crank clearance. Review files go to the sibling Vault/RexCheck.
3. `node tin.cjs --cards` draws both reward images with the assembled hero view. `blender --background --factory-startup --python blender.py` writes the editable master in Vault/RexCheck with pivot origins and numbered groups.
4. Run `./cache.ps1` while Studio is open. Run again after a Studio update. flight_rex.py adds the offline shape, Motion.luau and reward hooks during the existing combined build. Studio shares one surface across the meshes. If editable image memory is unavailable, the ordinary colour print stays on the model.

## Before release

This is a local cosmetic trial. The server still uses the regular plane's collision shape. The saved rehearsal uses the approved Roblox assets. See the [chase measurements, animation tests and 12-plane run](../../../docs/playtests/2026-12-19-toybox-polish.md). Check weapon and booster clearance across legal builds, then measure foreground and physical phone performance before release. [Snap Attack](../snap-attack/README.md) now shares the Stage 50 grant.
