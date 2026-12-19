# Jack Attack

[Open the six frames](storyboard.html) or select an image for full resolution. These are proposed beats for the [first-place podium emote](../../../docs/decisions/2026-12-18-toybox-podium-and-previews.md). The animation is waiting for review.

1. [Wind up](wind.png) at 0.0 s. The winner shows off the box and starts the tune.
2. [Faster](faster.png) at 1.6 s. The crank spins faster. The last note cuts short.
3. [The pause](silence.png) at 3.1 s. The winner leans in to listen. A full beat of silence.
4. [Pop!](pop.png) at 4.2 s. The lid flies back. The spring kicks toward the camera.
5. [Right on the nose](impact.png) at 4.4 s. The red nose hits the lens with a rubber squeak.
6. [Camera down](topple.png) at 4.9 s. The camera lands crooked. The winner peeks down.

## Prop choice

Use Alan's [Clown Head by cube3D](https://create.roblox.com/store/asset/96595884260847/Clown-Head). The Creator Store thumbnail matched his image byte for byte. The model contains one textured MeshPart and no scripts. Mesh ID `128286094984913`, texture ID `123332899318423`, source size 2.467 by 3.864 by 2.500 studs. Keep the green base and connect the top of the coil directly to its underside. The spring is the entire body.

For a future build, use a single head for the winner. Check the 15,288-triangle mesh in a close-up and confirm its texture loads in FlightTest. Keep the existing results timing. Maintain one continuous spring from the box to the head even when the lens is tilted. At the last beat the winner should look down at the fallen camera.

[Built-in image generation prompts](prompts.md)
