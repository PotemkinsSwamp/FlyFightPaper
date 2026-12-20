# Paper Shredder

## Where it stands

A [measured](measure.html) prototype for offensive mastery, [tested in ThreeMaps](../../../docs/playtests/2026-12-19-shredder.md). The approved intake is in ThreeMaps as [Trial.Shredder](Intake.luau), with its [dimensions](index.json) and [Roblox assets](../assets/registry.json). The full plane remains a rehearsal. See the [full measurements](full.html). Its matching trail is an earned [career reward](../ACHIEVEMENTS.md#career-goals) in the local trial. See the [closed return decision](../../../docs/decisions/2026-12-19-shredder.md).

## Full flight

The existing ThreeMaps place includes the approved [hull dimensions](Hull.json), animated intakes and [flight trial](Flight.luau). Start muted, press Play and choose Dev > Match > Paper Shredder on / off. Fold a bot is directly underneath. The server sets the trial only for a local Studio developer. No profile grant or weapon swap. The [binder extension](integrate.py) connects the effect, scoring cue and trial switch to the full build.

For an automated muted start after rebuilding, run `python -B preview.py --install --fly`. To hear only the scoring cue for an audio review, run `python -B preview.py --fly --hear` in the active ThreeMaps session. The listening flag expires when Play ends. See the [fold test](../../../docs/playtests/2026-12-19-shredder.md#cut-to-pieces).

The [flight script](Flight.luau) fits to the local appearance, follows the launch copy, offsets the right intake by half a cycle and retains each print through transport. The tail uses distance samples of the outlet, including turns. Each side switches prints from the opening outward while the old strips travel away. Previous strips are pooled. The two intake halves share the [same deformation code](Intake.luau). The new [hull](hull.py) uses the approved atlas. Run Blender on [assemble.py](assemble.py) for the individual inspection renders and the Blender assembly. See the [flight check](../../../docs/playtests/2026-12-19-shredder.md#complete-plane).

## Inkstorm trail

In Hangar > Customize > Looks > Trails, Paper Scraps sits in Legendary. The locked page shows the actual goal. Equip or remove it on the current loadout after earning it. The same paper renderer runs in the book and on flying planes. Each plain trail uses two reusable meshes. Six strips per mesh form creased wing sections. The outer pieces peel away, then the center seam separates while the other strips flutter past. The [flight checks](FeedChecks.luau) cover both halves in a bank. The local skin switch takes over the outlet while paired, then hands it back when disabled.

## Finish and trail review

The [finish generator](finish.py) uses the original charcoal grain and seams in [build.py](build.py). It draws a 2048 color map, a 1024 roughness map and a 512 metalness map. They share the current UVs across the seven hard parts. The printed stock on the moving paper keeps its own color. No added triangles.

The [approved finish](../assets/registry.json) is bound to Trial.Shredder as a single SurfaceAppearance template. Run `python -B future/update-one/paper-shredder/preview.py --check` in the muted Play client. The local color source is 2048 square. Studio read the uploaded copy back at 1024 square. Check the loaded material before judging sharpness.

The Paper Shredder switch pairs the trail by default. Dev > Match > Paper scraps on / off lets you choose the trail independently for this session. With only the trail enabled a standard plane emits plain scraps. With both, the trail carries the prints in the cutters. With the scraps off, the original loadout trail remains available. Paper stays inside the outlet until the pilot is flying. The dev switches leave the equipped trail alone.

## Roller cycle

The miniature first appears caught between the cutters. Each wing cycles once per shaft revolution, about 2.5 seconds. The wings alternate. Adjacent strips bend in opposite directions below the teeth. The tail starts showing the new print one tooth later, about 0.31 seconds. The [December 20 check](../../../docs/playtests/2026-12-19-shredder.md#roller-cycle) covers both wings, the close-up and a live launch.

## Running the study

Open the existing local ThreeMaps FlightTest in Edit. From this directory first run `blender -b --factory-startup --python-exit-code 1 -P classic.py` with Blender 5.3. Run `python -B build.py`, then `python -B preview.py --install`. Requires Python, NumPy, OpenCV, Shapely 2.1 and the Studio bridge. The installer restarts a running local test, checks the files and starts muted Play. The viewer uses approved assets through the [place binder](../assets/bind.py). For viewer-only changes use `python -B preview.py` over the existing Play menu. Close removes the viewer and releases the editable meshes.

Use Rollers and Slow motion to inspect the bite. Next feed advances to another print. One feed and Two feeds switch the second scrap. Right-drag to orbit and use the wheel to zoom. Below shows the closed pan. The current animation retires paper inside the return bend. The right panel shows a timed print sample. Attaching it to a complete plane still needs the tail outlet.

The viewer uses distinct skins on other flying planes in the local match. One print stays with the folded dart, scrap and returning strips until the next cycle. A pilot at a desk or still in hand is excluded. Team planes use the red square, blue circle or split paint. Shaped skins lend their material to the Classic Dart. With no eligible flights it cycles through labeled samples. This covers the local viewer only. A shared multiplayer clock and targeting the most recent fold are outside this pass.

## Code

- [classic.py](classic.py) derives the miniature from the existing twelve Classic Dart FBX pieces, simplifies shallow seams and adds bends to the wings.
- [build.py](build.py) projects the [reference](concept.png) into roller coordinates. It generates a shared atlas and five wing meshes plus a separate strip sample in the sibling Vault/Shredder folder.
- [check.py](check.py) reads the mesh files and tests cutter, support and cover clearance.
- [preview.py](preview.py) targets the local Studio client only. [show.luau](show.luau) handles the viewer, shafts and deforming stock. The same clock advances both drums and the paper.
- Run `python -B preview.py --check` to exercise [FeedChecks.luau](FeedChecks.luau) in the viewer. It tests filtering, distinct prints, team fallback, a mid-cycle skin swap, material resolution, both mirrored cutter paths and the outlet through eleven cycles.
- Follow the [cosmetic checklist](../COSMETIC-CHECKLIST.md) and [asset approval rule](../assets/README.md) before integration.
