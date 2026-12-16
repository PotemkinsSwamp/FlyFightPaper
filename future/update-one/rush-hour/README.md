# Rush Hour | Premium Stage 25

[Approved trail concept](../concepts/rush-hour.png) and [the matching Playmat print](../playmat/README.md).

The road follows the plane's recent flight by distance. The two raised curbs, dashed asphalt, wheel sparks and all three toys use that same path. The cars drive toward the plane. The binder uses the same renderer with a straight sample flight. FlightTest reuses the classroom's taxi, sedan and hatchback. The lab finds them in the stored town. Decorations are client-side, anchored and excluded from collisions, touches and queries.

## Rebuild

Use the [Playmat art setup](../playmat/README.md) for Node. Run `node future/update-one/rush-hour/art.cjs` to draw the road tile, card and icon. With Studio open run `./future/update-one/rush-hour/cache.ps1` after installation or a Studio upgrade. The offline builder runs flight_rush.py after flight_playmat.py. It includes RushHour.luau in LegendaryTrailEffects and connects the item to the trial catalog. The pass grants it separately from the free print. Neither reward belongs to the regular store, chest or bot pools.

## Before release

Provide the three car meshes from common assets if a map ships without the stored town. Replace local texture references with approved assets. Test multiple simultaneous trails and low-memory devices. The fallback uses short textured road segments when editable mesh allocation fails. Check the cards, fold view and flight at phone size.
