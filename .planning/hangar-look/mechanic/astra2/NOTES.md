# The hangar mechanic

**110 parts** including 40 wear pieces. The body has 82 parts, the lowered arm has 5 and the wrench arm has 23. All 70 original pieces keep their sizes, shapes, colours and positions. The return values are still the wrench arm and `armAt(degrees)`. No extra joint is needed.

## Finish

| Parts | Roblox material | Reason |
| --- | --- | --- |
| Head, arms, hands and sole | Wood | The grain shows through the warm stain. The sole keeps its darker finish. |
| Crown, peak, shirt, shoulders, straps, bib, trousers, waist, pocket and binding | Wood | The fine grain in the hangar sample shows through the blue and cream without plank seams. |
| Handle, heel, socket, neck, corners, jaws and tips | Wood | The grey is silver paint on a carved toy wrench. The tips wear through to the same wood as the cap. |
| All chips, scuffs and dent details | Wood | Pale honey marks fresh breaks, amber marks their edges and lighter blue suggests rubbed paint. |
| Eyes, smile, cheeks and buttons | SmoothPlastic | The small painted details keep clean edges, especially the eyes and smile at phone size. |

## Wear map

Left and right below are as seen looking at him from the front. The wrench is on the right.

- **Foot and trousers, 14 parts.** A knock crosses the front right hem and sole. A smaller scrape sits low on the left rim. A third knock crosses the heel at the back. Two faded strokes sit on the right hip, one low on the left and two on the back.
- **Pocket, 3 parts.** A chip runs from the upper right binding into the blue corner.
- **Cap, 11 parts.** A wide chip rolls under the left side of the peak. A smaller nick breaks its right edge. The crown has a chip just above the wrench-side end of the peak, another low on the opposite side at the back and two pale blue rubs above the forehead.
- **Hands, 8 parts.** The low hand is worn on its outer palm. The wrench hand has a scrape on its outside and two tooth marks across the front. Each pit is an illusion made with a dark centre above a pale lower lip. The hand is still solid.
- **Wrench, 4 parts.** Unequal chips wrap over both bevels onto the back, with a smaller bare patch below each on the front.

## Motion sheet

Times are seconds from the start of each row. Ease in and out with a half cosine between poses. Hold repeated values. Angles are degrees up from hanging. A positive rock tips the whole toy toward the wrench about the sole's wrench-side edge.

| State | Time / arm angle | Body |
| --- | --- | --- |
| Waiting, repeat every 2.8 s | 0 / 123, 0.24 / 135, 0.67 / 111, 1.10 / 135, 1.53 / 111, 1.78 / 123, 2.80 / 123 | Rock from 0 to 1 degree at each high point and back to 0 at each low point. Stay upright through the pause. |
| Tap, once | Start at the current pose, 0.09 / 114, 0.26 / 135, 0.43 / 120, 0.56 / 126, 0.76 / 117 | Return upright by 0.09, rock 2 degrees at 0.26, return upright by 0.43 and stay there. Then enter idle. |
| After tap, repeat every 3.6 s | 0 / 117, 1.80 / 122, 3.60 / 117 | Stay upright. |

Use the original standing frame for every pose. For the rock, turn about local Z at local X = -0.254 times tall, Y = 0, Z = 0. Apply the same whole-body movement to the world frame returned by `armAt` before positioning the wrench arm. This keeps the shoulder attached. Both hands carry their own wear.

## Preview checks

Blender rendered the part positions from the function. The wood grain and lighting approximate the supplied hangar photo. Roblox Studio was not run. The phone image shows 110 pixels from crown to sole. At that size the larger chips read best. The close-ups show the peak and crown, wrench and grip, then pocket and foot.

At tall = 13, all 40 wear pieces intersect their supporting parts and project at least 0.02 studs past the surface. Checking the grip and tool at every whole degree from 111 to 135 gave at least 0.54 studs of clearance from the head and cap. The closest approach was the jaw beside the peak at 135 degrees.
