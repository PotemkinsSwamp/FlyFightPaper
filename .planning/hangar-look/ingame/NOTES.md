# Workshop in First Fold | 18 December 2026

## v4

- [Inside](v4-back-inside.png), [from the mouth](v4-back-from-mouth.png) and [behind the hangar](v4-back-outside.png) show the centre seam, folded card edges, teal tape hinges and two separate red tabs with brass fasteners.
- 20 parts per hangar, 10 per flap. All are direct children of the room folder, named `FlapLeft` or `FlapRight` plus the detail. The join is at local X = 0. The vertical hinge axes are X = -55 (left) and +55 (right), both at Z = +47.5 studs. The closed plate spans Z = +45.87 to +47.5.
- All 12 rooms passed the editor check. Sampling the swing through 121 degrees including overshoot left at least 0.12 studs to the fixed workshop. The actual throw still needs a Play check.

## v3

- [Before and after](v3-before-after.jpg) shows the new order. The goals board moved 6.7 studs closer, to 25.2 ahead of the plane. It's 27.4 wide so the whole frame fits. Short tallies leave more room for long goals.
- The [tote](v3-outside-front.png) moved from 11.1 to 42.7 studs ahead, under the relocated badge spot. I turned it and raised the brush and glue so they show from the desk. The walls, right side and camera are unchanged.
- All 12 rooms built with the same part counts. The nearest rivet clears the centreline by 32.2 studs. The workshop still ends 11 studs inside the rim.
- I could read all three goals from Alan's Play shot in the straight [desk](v3-desk.png), [tablet](v3-tablet.png) and [780-wide](v3-phone.jpg) views. Four-digit progress counts are the smallest print. These are editor previews without the live buttons.

## Previous pass

Start with [Alan's two outside views](before-after-outside.jpg) and [the desk](before-after.jpg). The new shots are on the right.

## What changed in HangarWalls

- The card now meets the sloping roof and folds out to the sleeve at both ends. The rear feet clear the closed doors by 0.22 studs.
- The uploaded rim is 60 studs forward at every height. The furthest foot reaches 48.95, leaving 11.05 studs of visible sleeve. The nearest part is 32.20 studs from the centreline, including tap areas in the check.
- Warm Plaster gave the walls fine paper grain in this light. Cardboard looked muddy and Sand had ripples.
- Taller boards sit further inside. The Paper goal breaks before "in one match", the clipboard uses larger lettering and old pins leave with their slips.
- The mechanic has a lighter face, darker wrench and a backed waist sign. Both crayons clear his cap. The tote and wrench fit at rest and during the wave.
- A [pinned flight sketch](final-bot.png) fills a board with no shared goals. All 11 stand-ins had it and only the player had a sign.

## Camera for Claude

Use **77 degrees vertical, 22.8 studs back, centred** while parked. Keep the current height, aim and 40-degree turns. The starter plane spans 479 of 1,565 pixels (30.6%), down from 491 (31.4%). Leave flight alone and match the start of the throw to the parked view.

On screens narrower than 16:9 keep the same horizontal view. Use `2 * math.deg(math.atan(math.tan(math.rad(77 / 2)) * math.max(1, (16 / 9) / aspect)))` with width divided by height. That gives [4:3](final-tablet.png) 93.37 degrees and the same 30.6% plane width. Fixed 77 crops the sign. Turning right 6 degrees cuts off goal text.

## Checks and limits

Compiled. The editor returned `ok true` for all 12 rooms, 338 parts at home and 323 per stand-in. Checked both sides, looking up, [above the roof](final-outside-above.png), and [the row](final-all.png). Studio sometimes held the previous aim, so I used look.py's free camera for the turned views. The desk shot is the direct preview.

The [780-wide photo](final-phone.jpg) and tablet crop are editor checks. Sampled ink contrast was 9.7:1 or better. Long conditional goals and four-digit counts are still small on a phone. Please check the Missions tap, sign and mechanic taps with the HUD up, packed paper art, launch and landing clearance in motion, and frame rate in Play. No data changes needed.
