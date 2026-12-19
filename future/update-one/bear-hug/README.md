# Bear Hug

In ThreeMaps FlightTest, join a round with bots and choose Dev > Match > End with Bear Hug. Both runners sit on the books, hug the teddy and look over at first place. The longer hug closes its eyes, pushes the feet out and releases two little hearts. First place keeps the normal choice.

## Prop

[Concept](../concepts/bear-hug.png) and [fit sheet](measure.html). The three drawings show different moments. Use the right-hand toy for size and the middle pose for the embrace. The [runner-up direction](../../../docs/decisions/2026-12-18-toybox-podium-and-previews.md) supersedes standing.

[Creator Store model 13308084894](https://create.roblox.com/store/asset/13308084894) by unit34ww supplied the teddy. The [clean part data](store-parts.json) contains only the effective size, position and orientation of the 19 original primitive shapes in a forward-facing frame. No scripts, sounds, external textures or decals are imported. [Build](build.py) adapts the proportions with Roblox parts and sphere meshes. It adds the red bow, the muzzle details, ear inserts, closed eyes, toe pads and pop-up hearts. The template is a child of the emote module. No store lookup runs in a match.

## Motion

[BearHug](BearHug.luau) uses the podium's seat and arm solver. Both 14-second R15 tracks use the existing cross-legged So Close stance. Their glances mirror across the stage. One pressure curve drives the pose, grip and stuffing. The belly compresses in depth, widens and shortens. The head, ears and feet follow with different delays. Both hands release as the stuffing returns. The podium owns each copy and disconnects the arm adjustment on exit.

## Before release

Review [Play results](../../../docs/playtests/2026-12-18-bear-hug.md). Run the [upload checkpoint](../assets/README.md) on both motion clips when approved. Check phone framing, large headwear and the reward picker. The proposed Premium Stage 5 placement is separate from this developer preview.
