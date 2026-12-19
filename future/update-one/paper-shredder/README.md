# Paper Shredder wing

## Where it stands

A [measured](measure.html) one-wing prototype for offensive mastery, [tested in ThreeMaps](../../../docs/playtests/2026-12-19-shredder.md). Only the local viewer builds it. It is absent from the permanent place, catalog and saved profiles. See the [closed return decision](../../../docs/decisions/2026-12-19-shredder.md).

## Running the study

Open the existing local ThreeMaps FlightTest in Edit. From this directory run `python -B build.py`, then `python -B preview.py --install`. Requires Python, NumPy, OpenCV, Shapely 2.1 and the Studio bridge. The installer restarts a running local test, checks the files, caches local assets and starts muted Play. For viewer-only changes use `python -B preview.py` over the existing Play menu. Close removes the viewer and releases the two editable meshes.

Use Rollers and Slow motion to inspect the bite. Feed restarts the cycle. One feed and Two feeds switch the second scrap. Right-drag to orbit and use the wheel to zoom. Below shows the closed pan. The current animation retires paper inside the return bend. A full build will time the separate trail at the tail.

## Code

- [build.py](build.py) projects the [reference](concept.png) into roller coordinates. It generates a shared atlas and five local meshes in the sibling Vault/Shredder folder.
- [check.py](check.py) reads the mesh files and tests cutter, support and cover clearance.
- [preview.py](preview.py) targets the local Studio client only. [show.luau](show.luau) handles the viewer, shafts and deforming stock. The same clock advances both drums and the paper.
- Follow the [cosmetic checklist](../COSMETIC-CHECKLIST.md) and [asset approval rule](../assets/README.md) before integration.
