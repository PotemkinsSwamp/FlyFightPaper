# Loose Threads | ThreeMaps FlightTest

Premium Stage 50 grants this [trail](../concepts/loose-threads.png) with [Cursed Plush](../cursed-plush/README.md). Stage 49 is a separate pilot card. See the [worksheet](../FlightPass.html) and [checks](../../../docs/playtests/2026-12-16-cursed-plush.md#loose-threads).

## Try it

Use the Studio unlocked account and equip both looks. Launch, brake and bank. Press V and drag with the right mouse button to see both outlets. Dev > Match > Awaken Plush previews the ten-second combo. Leave the global Dev trail override off so the other pilots keep their trails.

## Build

Install the Cursed Plush cache first. Run cache.ps1 with ThreeMaps open after a Studio upgrade. The local builder uses install.py after the skin so the trail can share the cotton and its exact fabric cache. Ship only after replacing these local URLs with authorized asset IDs.

- thread.py paints Skein.png, the yarn and fleece texture. It copies the existing button mesh with different UVs for three colors of polish. Run it again if the button changes. card.py draws the editable hangar print.
- LooseThreads.luau shares the trail renderer's recent positions, samples the last 36 studs and feeds a single deforming mesh. Its two ends start 16.6 plan units left and right of center at the cuffs. Cotton and buttons use the same path. All pieces are cosmetic. The backup strokes are for clients that run out of editable mesh memory.
- The builder inserts the two Secret entries outside ordinary drops and sales. PassChecks.luau covers old trial records, the normal climb, late Premium, the separate album card and carryover.
