# Jack Attack

[Open the six frames](storyboard.html) or select an image for full resolution. Alan approved these concept frames for the [first-place podium emote](../../../docs/decisions/2026-12-18-toybox-podium-and-previews.md). In ThreeMaps with bots, use **Dev > Match > End with Jack Attack**. The next podium uses the uploaded motion once.

1. [Wind up](wind.png) at 0.0 s. The winner shows off the box and starts the tune.
2. [Faster](faster.png) at 1.6 s. The crank spins faster. The last note cuts short.
3. [The pause](silence.png) at 3.1 s. The winner leans in to listen. A full beat of silence.
4. [Pop!](pop.png) at 4.2 s. The lid flies back. The spring kicks toward the camera.
5. [Right on the nose](impact.png) at 4.4 s. The red nose hits the lens with a rubber squeak.
6. [Camera down](topple.png) at 4.9 s. The camera lands crooked. The winner peeks down.

## Prop choice

Use Alan's [Clown Head by cube3D](https://create.roblox.com/store/asset/96595884260847/Clown-Head). The Creator Store thumbnail matched his image byte for byte. The model contains one textured MeshPart and no scripts. Mesh ID `128286094984913`, texture ID `123332899318423`, source size 2.467 by 3.864 by 2.500 studs. Keep the green base and connect the top of the coil directly to its underside. The spring is the entire body.

## FlightTest animation

The [builder](build.py) makes the R15 track, reuses the head mesh and texture IDs, and builds the miniature box from native parts. Shot one shows a 48 pixel box on a roughly 161 pixel winner. Use 1.48 studs across for a five-stud pilot and limit the width for short arms. The case is 0.81 widths high and 0.87 deep. The top pivots at the rear rail. The opposite hand meets the red handle 0.234 widths from its axle. The green base takes the last turn of the coil.

[JackAttack](JackAttack.luau) supersedes the close-up and side launch in the drawings. Five accelerating turns finish at 3 seconds. The winner listens, points the lid at the audience and holds. The lid releases at 4.15. The head travels down the box axis to the lens at 4.56. The view rolls, bounces and settles with a smaller tilt on Reduced Shake. The results glide starts at 7.3. The uploaded animation is in the [asset registry](../assets/registry.json).

## Sound

The five crank turns use [Music Box Wind Up 2](https://create.roblox.com/store/asset/9117044544) with three progressively shorter passes of [Music Box Winding Up 4](https://create.roblox.com/store/asset/9117044099). Both are Pro Sound Effects recordings. The first plays Frere Jacques. Lift the quiet comb notes and cut the take before its own loud closing clack. The room's score fades under the toy. The melody fades from 1.62 through 3 seconds and the lid stays quiet until the spring releases.

The lid hits with [a hollow wooden bang](https://create.roblox.com/store/asset/9120795716) and [a metal coil](https://create.roblox.com/store/asset/9119531221). The air rush leads into [Glass Boom 6](https://create.roblox.com/store/asset/9114589178) and the camera smack. Bring the score back after the camera lands. The toy uses Sound Volume. The score keeps Music Volume. Other first-place emotes keep the regular mix.

[Play checks](../../../docs/playtests/2026-12-18-jack-attack.md). Alan approved the motion. The [upload checkpoint](../assets/README.md#rule) passed. Sound balance is in review. The head uses existing Creator Store content. The pass reward, ordinary winners pool and shop remain unchanged.

[Built-in image generation prompts](prompts.md)
