# Hangar mechanic

70 anchored parts. The peg and waist use 22, the shirt and overalls above them use 12, the head and cap use 20, the arms use 6 and the wrench uses 10. All use SmoothPlastic. The only meshes are built-in spheres for flattened shapes.

## Look

I chose buttercream (255, 228, 165) for the shirt. It keeps the blue straps distinct even in greyscale and lets the yellow buttons and pink cheeks stand out. The same cream edges the pocket.

In the goal, the head is about 165 pixels across and the foot about 200, on a figure about 420 pixels high. Here the head is 0.434 times the bare height and the foot is 0.508. The cap brings the total to about 1.07 times that height. The wider foot, small arms and slight head tilt keep the peg silhouette.

Each strap is a single blue disc just larger than the round shirt underneath. The exposed rim runs up from the bib, over the shoulder and down into the waist at the back. The face pieces follow the radius of the head.

## Movement and checks

The wrench is in his own left hand, on the viewer's right from the front. The returned arm starts at 123 degrees. For a wave, use 111 to 135 degrees with `arm:PivotTo(armAt(degrees))`. In the angle check the wrench first touched the cap at 142 degrees.

I ran the function with a local stand-in for Roblox's parts and transforms, then rendered those shapes and colours in background Blender. I checked the shoulder pivot, a second size and rotation, part contacts and the front, side, back and three-quarter views. At 13 studs the smallest spacing I measured between overlapping parallel flat faces was 0.02275 studs. The phone preview is the three-quarter render reduced to a 110-pixel figure, with a little room around it.

## Limits

Plain parts approximate the turned taper with 20 tilted cylinders. There is no printed grain or fabric texture. Close up, slight steps show where the grey card pieces meet at the wrench head and around the pocket. At phone size the wrench opening, smile, straps and buttons remain distinct. These are Blender previews. Roblox Studio was not used.
