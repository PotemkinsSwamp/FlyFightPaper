# Paper Shredder

## Where it stands

A [measured](measure.html) prototype for offensive mastery, [tested in ThreeMaps](../../../docs/playtests/2026-12-19-shredder.md). The approved intake is in ThreeMaps as [Trial.Shredder](Intake.luau), with its [dimensions](index.json) and [Roblox assets](../assets/registry.json). The full plane remains a rehearsal. See the [full measurements](full.html). No catalog or saved profile changes. See the [closed return decision](../../../docs/decisions/2026-12-19-shredder.md).

## Full flight

Use the existing ThreeMaps client at the menu. After the source build below, run `python -B preview.py --install --fly` from this folder. It stops ThreeMaps Play, caches only the unapproved hull, starts muted and loads the local pilot trial. Click Play, then launch from the desk. Repeat `python -B preview.py --fly` after restarting Play. The full preview lasts for that session. It does not unlock a reward. On approval, promote the hull and integrate the skin and trail with the permanent Looks and achievement flow.

The [flight script](Flight.luau) fits to the local appearance, follows the launch copy, offsets the right intake by half a cycle and retains each print through transport. The tail uses distance samples of the outlet, including turns. Each side switches prints from the opening outward while the old strips travel away. Previous strips are pooled. The two intake halves share the [same deformation code](Intake.luau). The new [hull](hull.py) uses the approved atlas. Run Blender on [assemble.py](assemble.py) for the individual inspection renders and the Blender assembly. See the [flight check](../../../docs/playtests/2026-12-19-shredder.md#complete-plane).

## Running the study

Open the existing local ThreeMaps FlightTest in Edit. From this directory first run `blender -b --factory-startup --python-exit-code 1 -P classic.py` with Blender 5.3. Run `python -B build.py`, then `python -B preview.py --install`. Requires Python, NumPy, OpenCV, Shapely 2.1 and the Studio bridge. The installer restarts a running local test, checks the files and starts muted Play. The viewer uses approved assets through the [place binder](../assets/bind.py). For viewer-only changes use `python -B preview.py` over the existing Play menu. Close removes the viewer and releases the two editable meshes.

Use Rollers and Slow motion to inspect the bite. Next feed advances to another print. One feed and Two feeds switch the second scrap. Right-drag to orbit and use the wheel to zoom. Below shows the closed pan. The current animation retires paper inside the return bend. The right panel shows a timed print sample. Attaching it to a complete plane still needs the tail outlet.

The viewer uses distinct skins on other flying planes in the local match. One print stays with the folded dart, scrap and returning strips until the next cycle. A pilot at a desk or still in hand is excluded. Team planes use the red square, blue circle or split paint. Shaped skins lend their material to the Classic Dart. With no eligible flights it cycles through labeled samples. This covers the local viewer only. A shared multiplayer clock and targeting the most recent fold are outside this pass.

## Code

- [classic.py](classic.py) derives the miniature from the existing twelve Classic Dart FBX pieces, simplifies shallow seams and adds bends to the wings.
- [build.py](build.py) projects the [reference](concept.png) into roller coordinates. It generates a shared atlas and five wing meshes plus a separate strip sample in the sibling Vault/Shredder folder.
- [check.py](check.py) reads the mesh files and tests cutter, support and cover clearance.
- [preview.py](preview.py) targets the local Studio client only. [show.luau](show.luau) handles the viewer, shafts and deforming stock. The same clock advances both drums and the paper.
- Run `python -B preview.py --check` to exercise [FeedChecks.luau](FeedChecks.luau) in the viewer. It tests filtering, distinct prints, team fallback, a mid-cycle skin swap, material resolution and the inlet and outlet through eleven cycles.
- Follow the [cosmetic checklist](../COSMETIC-CHECKLIST.md) and [asset approval rule](../assets/README.md) before integration.
