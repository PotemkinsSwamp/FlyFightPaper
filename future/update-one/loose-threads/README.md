# Loose Threads | ThreeMaps FlightTest

Premium Stage 50 grants this [trail](../concepts/loose-threads.png) with [Cursed Plush](../cursed-plush/README.md). Stage 49 is a separate pilot card. See the [worksheet](../FlightPass.html) and [checks](../../../docs/playtests/2026-12-16-cursed-plush.md#loose-threads).

## Try it

Use the Studio unlocked account and equip both looks. Launch, brake and bank. Press V and drag with the right mouse button to see both outlets. Use Dev > Match > Awaken Plush during flight for the full ten seconds. The preview timer starts when pressed. The heartbeat moves along the yarn at 26 studs per second as the cords spread and the stuffing drifts outward. Leave the global Dev trail override off so the other pilots keep their trails.

## Build

Run thread.py to build the fixed round yarn and fleece meshes and paint Wool.png and Curse.png. The three enamel finishes use the original button model with new UVs. Run card.py to draw the hangar print. Run cache.ps1 with ThreeMaps open for this local review. Follow the [approved art rule](../assets/README.md) after visual acceptance. The bound trial uses the approved cotton and Plush texture IDs.

- LooseThreads.luau deforms two prebuilt meshes over the previous 36 studs of flight. Three dense bundles and three feathered layers meet at the outlets. Two opaque spun cords and eight fine threads wind around them. The camera affects edge softness and proximity fading. The buttons tumble in the local frame. The owner and hangar get full detail, other planes use fewer sections and two stray fibers. A temporary failure retries using the lighter round mesh.
- Keep the bind pose when promoting the assets. Recheck the strand and ring decoding, orientation, mesh ID order, color indexing and UVs on the actual Roblox readback. Do not use the visible straight rest mesh as the weapon or trail print.
- [Checks.luau](Checks.luau) exercises a cancelled load, both resolutions, turning, camera independence, collision flags and cleanup. PassChecks.luau checks the grants. See [play results](../../../docs/playtests/2026-12-17-loose-threads.md).
