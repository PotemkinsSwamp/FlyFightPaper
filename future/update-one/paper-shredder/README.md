# Paper Shredder

## Where it stands

The [measured](measure.html) wing and [complete plane](full.html) use the [approved assets](../assets/registry.json) in the existing ThreeMaps FlightTest. [Checks](../../../docs/playtests/2026-12-19-shredder.md#equipped-shredder) and [decisions](../../../docs/decisions/2026-12-19-shredder.md).

## Full flight

In Hangar > Customize > Looks, equip Paper Shredder under Skins and Paper Scraps under Trails on the same loadout. Both are Legendary. The [achievement rules](../ACHIEVEMENTS.md#career-goals) restore both rewards for Master Shredder. The all-unlocked Studio account can try the pair immediately. No developer overlay or forced trail. Ownership unlocks Cut to Pieces under Fold Effects. Equip it on any skin or take it off to return to Classic. Only the skin gets the scoring sound on credited opponent folds outside practice. The [December 22 mix](../../../docs/playtests/2026-12-19-shredder.md#december-22-fold-sound) uses a continuous drive under load and a short burst of flying scraps. The trail is silent.

For a sound check, start Play with the [full game mix](../../docs/decisions/2026-12-19-shredder.md#sound-reviews) and use **Dev > Sound > Replay Shredder**. The slider below it controls the whole Shredder mix from 0% to 200% for this Play session, starting at 100%. It also works mid-replay and on actual scoring folds. The drive and blades slow down and fade from half a second in. The ejected scraps keep their speed. This Studio-only button works at the menu or desk without a target. It plays one complete fold and ignores taps until the scraps clear. A replay can bypass Studio mute, so confirm that music and normal match effects are audible as well. It changes no score or loadout.

## Looks images

The three [card prints](ShredderPrints.png) use a single approved Roblox image. The [editable layers](prints.cjs) reuse the stock texture, menu plane, torn edge and crease masks. With the [Looks dependencies](../looks/README.md#card-art) and the approved stock in the sibling Vault/Shredder directory, run `node future/update-one/paper-shredder/prints.cjs` from the repo root. The binder checks the source fingerprint and draws the registered rectangles in the normal Looks book. [Selection and replay tests](../../../docs/playtests/2026-12-19-shredder.md#selectable-cut-to-pieces).

The [binder](integrate.py) connects the [skin](Flight.luau) to SkinFit and SkinShapes. The normal appearance owns the hull, both wing assemblies and both pairs of cutters. Only the rollers and moving paper need animated joints. Keep the original loadout's weapon, booster and hit shapes. The [paper module](Intake.luau) samples appearances in the match until the pilot earns a fold. The server then snapshots the victim's skin and team into LastFoldPrint. Both intakes and new scraps use it until the next credited fold. The value survives a new plane and clears at the next round. Right and left intakes run half a cycle apart. The outlet changes prints one tooth later and retiring shreds keep their own print. For authoring see [hull](hull.py), [dimensions](Hull.json), [wing measurements](index.json) and [assembly](assemble.py).

After equipping and joining, run `python -B future/update-one/paper-shredder/preview.py --fly` to verify the real hull weld. The `--hear` shortcut only passes the Shredder through mute. It is insufficient for a mix review. Return to the main menu before using `--check` for a separate close-up study.

## Paper Slicer trail

Paper Scraps works on any skin. On its own it has short, uneven cuts, creases and torn wing tips in plain paper. Only the paired skin can color them. Each active sheet uses the same 180 triangles as the original print sample. The narrow gaps between chips have zero drawing area. Each chip gets its own launch direction, drag, roll and fading size. The wake follows the exhaust through turns. The [checks](FeedChecks.luau) examine the faces between adjacent chips during a bank.

## Finish and trail review

The [finish generator](finish.py) uses the original charcoal grain and seams in [build.py](build.py). It draws a 2048 color map, a 1024 roughness map and a 512 metalness map. They share the current UVs across the seven hard parts. The printed stock on the moving paper keeps its own color. No added triangles.

The [approved finish](../assets/registry.json) is bound to Trial.Shredder as a single SurfaceAppearance template. Run `python -B future/update-one/paper-shredder/preview.py --check` in the muted Play client. The local color source is 2048 square. Studio read the uploaded copy back at 1024 square. Check the loaded material before judging sharpness.

Without Paper Shredder the pieces stay unprinted. Equipping only the skin leaves the outlet clear. Removing either item leaves the other equipped.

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
