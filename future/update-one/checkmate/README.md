# Checkmate

## Where it stands

[Captured Pieces in the journal](../../../docs/playtests/2026-12-22-pilot-journal.md#captured-pieces) and the hangar use the same built-in smoke texture as flight. In a ViewportFrame the trail projects it toward the preview camera using the hangar decal technique. The live emitter and Checkmate-only slam stay in flight.

In the existing ThreeMaps FlightTest, equip Checkmate under Hangar > Customize > Looks > Skins > Legendary. [Grandmaster](../Achievements.luau) uses the existing crown_legend record. Crown Chaser now unlocks Captured Pieces in Looks > Trails > Legendary. See the [design decision](../../../docs/decisions/2026-12-20-checkmate.md) and [flight checks](../../../docs/playtests/2026-12-20-checkmate.md).

## Art review

Alan flagged the first playable model as too far from the drawing. The [queen redraw](queen-concept.png) replaces the king in both views and restores the curved waist, tapered spine and thin gold seams. The [underside proposal](underside-concept.png) carries the green folds across the belly with a checker stripe at the rear. Its curved nose edges differ from the original straight lines. Keep the original outline and measured height limits as the fit reference. Both views now guide the playable preview. The fourth sheet page compares it with the approved art.

## Style concepts

The [flight-scale comparison](style/compare.pdf) uses the width of the dart in [the current chase view](style/FlightTest.png). Three paintovers explore [gold laurels](style/Queens-Guard.png), [illuminated diagonals](style/Final-Move.png) and [opposing knights](style/Rival-Knights.png). The drawn rear angles are approximate. Alan chose the first two together. Two branches of seven folded gold leaves sit over the board. The knight is printed onto both sides of each fin. Each of three diagonal square pairs has a separate luminous rim. See the [combined Play check](../../../docs/playtests/2026-12-20-checkmate.md#gold-laurels-and-emerald-squares). The measurements show the shape before decoration.

## Model

[Sheet](measure.pdf), [piece map](map.json), [source picture](concept.png) and [height comparison](sheet.png). Dimensions use the wing as zero and run aft from the nose. The new model uses 17 prebuilt MeshParts and 5,868 triangles. The swept fins rise 2.04 studs. The queen stands 2.53 tall above the wing and reaches 3.97 at the top of the windup on a fold. The newest tail loft carries the fin roots directly. It supersedes the separate fairings and 0.16 lift in the earlier measurement sheet. The short exhaust flash stays on the skin with any trail.

## Desk inspection

Open Test > Orbit camera or press V. Hold right-click over the plane and drag. Release at the angle to inspect. Zoom with the wheel. Choose Test > Replay Checkmate slam at the desk. Replay is local and neither awards credit nor changes the server timestamp. The [input check](../OrbitChecks.luau) covers this path. The queen carries a soft green halo on the lift. On landing the emerald shines with the board and the nozzle emits a burst of square sparks. These effects are children of the equipped appearance and retire with it.

## Captured Pieces

The [queen artwork](queen-concept.png) sets the relative sizes. The chase view exaggerates pieces near the camera. Use the 14.97 stud wingspan and the upper view for the shape, then judge clearance and fade behind the actual plane. Before growth and fade, each ivory knight is 2.48 studs high, each rook 2.22 and each pawn 1.83. Gold-edged tiles are 0.78 to 1.30 studs wide. The 40 stud wake uses the existing flight samples. It curls with the plane's bank. The stationary Looks model uses the shorter binder distance and solid streaks in place of beams.

[CapturedPieces.luau](CapturedPieces.luau) reuses only the untextured child meshes of shieldofian's [knight](https://create.roblox.com/store/asset/11502202635), [pawn](https://create.roblox.com/store/asset/11502245529) and [rook](https://create.roblox.com/store/asset/11502210048). All three were single script-free meshes. The saved module provides the flight and preview templates. No catalog calls in play. Six moving pieces, 19 tiles and 13 glints share the trail anchor. Twenty moving mist sources follow the banked path. The chase camera thins nearby mist and the binder uses translucent ellipsoids. The pieces travel at 11.77 studs per second along the 40 stud path. The loose tiles also move 45 percent slower than the initial trial.

The queen's landing triggers a gold sweep. Each of eight rows lifts with the gold crest and settles. The wave travels the full wake in 1.62 seconds. Each row stays for 0.84 seconds after its crest and dissolves over 0.54 seconds. The wake briefly thins around the pattern. Three extra pieces, the board and the sweep are allocated once at the first queen slam and reused. Detaching the trail removes the entire anchor.

[PairingChecks.luau](PairingChecks.luau) runs on the Studio client with an isolated model. It checks the normal wake without Checkmate, the paired slam, a mid-wave skin change and a fresh slam after re-equipping. Only a currently worn Checkmate can sustain the board. See [standalone trail checks](../../../docs/playtests/2026-12-20-checkmate.md#standalone-trail).

[RewardChecks.luau](RewardChecks.luau) runs against independent Studio records on the server. It checks both win thresholds, old owners and separate unlocks. See [flight results](../../../docs/playtests/2026-12-20-checkmate.md#captured-pieces).

## Looks prints

The [uploaded sheet](CheckmatePrints.png) has three 336 by 168 cells. Checkmate shows the wing print with laurels and the gold knight. Captured Pieces is the original trail drawing. [Royal Stamp](../fold-effects/README.md#royal-stamp) shows the queen at impact. [Source illustrations](ChessArt.png) supply the first and last cells. Run [prints.cjs](prints.cjs) with pngjs and @resvg/resvg-js available to Node. It renders the original trail layers and runs all three through the shared [paper masks](../looks/pack.cjs). It rejects a changed trail cell. The registered image is in the [asset list](../assets/registry.json).

## Approved assets

The saved ThreeMaps template uses the approved model and three material maps in the [registry](../assets/registry.json). [build.py](build.py) verifies the regenerated model and maps against their approved fingerprints before binding the 17 meshes. [finish.py](finish.py) draws the colour, roughness and metalness maps. Run `python -B future/update-one/checkmate/check.py` to [check geometry](check.py) with NumPy, OpenCV and Shapely installed. Studio needs no local preview files.

Each piece carries its own Lacquer finish. The slam temporarily lifts the finish from the lit squares and restores it as they dim. Removing the skin mid-flash cleans up the detached finishes too.

## Code

- [build.py](build.py) makes the saved template. The free [queen](https://create.roblox.com/store/asset/11502184692) alone exceeded the plane budget and the [lighter piece](https://create.roblox.com/store/asset/17898487807) lacked the low crown. No store content was imported.
- [integrate.py](integrate.py) runs before the [Orbit controls](../flight_orbit.py) in the [binder](../assets/bind.py). It connects the credited life end, local appearance, trail outlet, Looks and non-sale entry. The server owns the credit time. Repeated identical victims can trigger it again. The [Looks prints](#looks-prints) are separate from the 3D templates.
- [Flight.luau](Flight.luau) fits, attaches and clears the appearance. The queen rises over 0.36 seconds, floats through a half turn, pulls up and drops in 0.12 seconds. Impact is 1.18 seconds after credit. The inner squares light on landing. Each following pair starts 115 ms later. Each holds for 430 ms and fades back to charcoal by 760 ms. A quick second fold queues one more turn after the wing lights reset. Static previews do not subscribe to scoring. The game does not generate geometry while flying.
