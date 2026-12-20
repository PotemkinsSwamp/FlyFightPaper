# Checkmate

## Where it stands

In the existing ThreeMaps FlightTest, equip Checkmate under Hangar > Customize > Looks > Skins > Legendary. [Grandmaster](../Achievements.luau) uses the existing crown_legend record. The earlier trail reward is still reserved. See the [design decision](../../../docs/decisions/2026-12-20-checkmate.md) and [flight checks](../../../docs/playtests/2026-12-20-checkmate.md).

## Art review

Alan flagged the first playable model as too far from the drawing. The [queen redraw](queen-concept.png) replaces the king in both views and restores the curved waist, tapered spine and thin gold seams. The [underside proposal](underside-concept.png) carries the green folds across the belly with a checker stripe at the rear. Its curved nose edges differ from the original straight lines. Keep the original outline and measured height limits as the fit reference. These images await review. They have not changed the playable model.

## Model

[Sheet](measure.pdf), [piece map](map.json), [source picture](concept.png) and [height comparison](sheet.png). Dimensions use the wing as zero and run aft from the nose. The 24 design pieces use 154 native parts, including clipped checker faces and the turned queen. The 1.24 fins and 1.74 resting queen sit below the original tail. Her raised crown reaches 1.90. The tip and hidden keel are simplified. The matching trail stays separate.

## Code

- [build.py](build.py) makes the saved template. The free [queen](https://create.roblox.com/store/asset/11502184692) alone exceeded the plane budget and the [lighter piece](https://create.roblox.com/store/asset/17898487807) lacked the low crown. No store content was imported.
- [integrate.py](integrate.py) runs last in the [binder](../assets/bind.py). It connects the credited life end, local appearance, trail outlet, Looks and non-sale entry. The server owns the credit time. Repeated identical victims can trigger it again. The existing template also supplies the Looks thumbnail until final illustrated art.
- [Flight.luau](Flight.luau) fits, attaches and clears the appearance. The queen rises, turns a half revolution and slams at 0.518 seconds. Green light travels across the checks. Fast consecutive folds queue one more turn. Static previews do not subscribe to scoring. No new external assets, editable meshes or per-frame geometry generation.
