# Workshop in First Fold | 18 December 2026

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
