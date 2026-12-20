# Checkmate

## Where it stands

In the existing ThreeMaps FlightTest, equip Checkmate under Hangar > Customize > Looks > Skins > Legendary. [Grandmaster](../Achievements.luau) uses the existing crown_legend record. The earlier trail reward is still reserved. See the [design decision](../../../docs/decisions/2026-12-20-checkmate.md) and [flight checks](../../../docs/playtests/2026-12-20-checkmate.md).

## Art review

Alan flagged the first playable model as too far from the drawing. The [queen redraw](queen-concept.png) replaces the king in both views and restores the curved waist, tapered spine and thin gold seams. The [underside proposal](underside-concept.png) carries the green folds across the belly with a checker stripe at the rear. Its curved nose edges differ from the original straight lines. Keep the original outline and measured height limits as the fit reference. Both views now guide the playable preview. The fourth sheet page compares it with the approved art.

## Style concepts

The [flight-scale comparison](style/compare.pdf) uses the width of the dart in [the current chase view](style/FlightTest.png). Three paintovers explore [gold laurels](style/Queens-Guard.png), [illuminated diagonals](style/Final-Move.png) and [opposing knights](style/Rival-Knights.png). The drawn rear angles are approximate. Alan chose the first two together. Two branches of seven folded gold leaves sit over the board. The knight is printed onto both sides of each fin. Each of three diagonal square pairs has a separate luminous rim. See the [combined Play check](../../../docs/playtests/2026-12-20-checkmate.md#gold-laurels-and-emerald-squares). The measurements show the shape before decoration.

## Model

[Sheet](measure.pdf), [piece map](map.json), [source picture](concept.png) and [height comparison](sheet.png). Dimensions use the wing as zero and run aft from the nose. The new model uses 17 prebuilt MeshParts and 5,868 triangles. The swept fins rise 2.04 studs. The queen stands 2.53 tall above the wing and reaches 3.07 on a fold. The newest tail loft carries the fin roots directly. It supersedes the separate fairings and 0.16 lift in the earlier measurement sheet. Captured Pieces stays separate.

## Desk inspection

Open Test > Orbit camera or press V. Hold right-click over the plane and drag. Release at the angle to inspect. Zoom with the wheel. Choose Test > Replay Checkmate slam at the desk. Replay is local and neither awards credit nor changes the server timestamp. The [input check](../OrbitChecks.luau) covers this path. The queen carries a soft green halo on the lift. On landing the emerald shines with the board and the nozzle emits a burst of square sparks. These effects are children of the equipped appearance and retire with it.

## Local preview

Run `python -B future/update-one/checkmate/build.py --studio <path-to-RobloxStudioBeta.exe>` before reopening in a different Studio installation. The draft lives in the sibling Vault/Checkmate/Art folder and the identified Studio content folder. The [finish generator](finish.py) draws the gold crest, green print, checker trim and material ramps. Use [check.py](check.py) to verify the exported shapes. Python needs NumPy, OpenCV and Shapely.

Play uses Board.png directly. The Satin and Metal maps are pending the [approved asset step](../assets/README.md). Keep this local build out of release until the mesh and material IDs are registered, the preview path is retired and the approved binding is verified on the saved file.

## Code

- [build.py](build.py) makes the saved template. The free [queen](https://create.roblox.com/store/asset/11502184692) alone exceeded the plane budget and the [lighter piece](https://create.roblox.com/store/asset/17898487807) lacked the low crown. No store content was imported.
- [integrate.py](integrate.py) runs before the [Orbit controls](../flight_orbit.py) in the [binder](../assets/bind.py). It connects the credited life end, local appearance, trail outlet, Looks and non-sale entry. The server owns the credit time. Repeated identical victims can trigger it again. The existing template also supplies the Looks thumbnail until final illustrated art.
- [Flight.luau](Flight.luau) fits, attaches and clears the appearance. The queen rises, turns a half revolution and slams at 0.518 seconds. The inner squares light on landing. The next pair lights after 95 ms and the third after 190 ms. Each holds for 205 ms and fades back to charcoal by 460 ms. Fast consecutive folds queue one more turn. Static previews do not subscribe to scoring. The game does not generate geometry while flying.
