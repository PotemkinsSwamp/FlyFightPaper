# Snap Attack | Free Stage 50

[Concept](../concepts/snap-attack.png) and [Wind-Up Rex](../wind-up-rex/README.md). FlightTest gives both on reaching the free finale and lets players wear either on its own. Older trial receipts for Rex include the trail. The item stays out of random pools and separate sales.

## Effect

The stream starts just inside the tail opening at station 445.8 in Rex's 479-unit plan. The first brighter turn is within five studs of the port. Six curved surfaces rotate through a shared path sampled by distance along the last 39 studs of flight. Gears tumble through the centre at 7.725 studs per second. The five-turn springs move at 5.85 around the outside. Both fade away from the chase camera and can be viewed in the hangar. The effect is decorative and has no collision, touch or query participation.

## Rebuild

Run `python -B particles.py` with the Rex art dependencies. This reuses Rex's mesh writer and the spring rider's five-turn path. Use the [Playmat Node setup](../playmat/README.md) and run `node brass.cjs` for the metallic print and fold card. Run `./cache.ps1` with Studio open after installation or a Studio upgrade. The Update 1 builder runs install.py after the Rex step. It includes SnapAttack.luau in the existing continuous trail renderer. The stage keeps its existing paired reward card.

## Review

Run Checks.luau on a disposable Studio client. See the [playtest](../../../docs/playtests/2026-12-16-snap-attack.md). The bound rehearsal uses the approved Roblox assets. Above 170, 320 and 620 studs the mesh updates at 20, 10 and 6 Hz respectively. Stagger the updates across planes and keep the trail attached between them. See the [crowded test](../../../docs/playtests/2026-12-19-toybox-polish.md). Check a physical phone and the connected-stroke fallback under memory pressure before release.
