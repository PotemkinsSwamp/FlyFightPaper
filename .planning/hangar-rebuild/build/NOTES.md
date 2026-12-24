# Customize board | Studio editor | 2026-12-24

The painted plane is too big for unrestricted turning at a fixed size. At that scale the swept wing could cross both the clipboard and the board. I kept the two clear, so the plane in these views is smaller. The right board, clipboard and wheel keep their painted positions. [Compare the three paintings on the left with Studio on the right](comparison.png).

The editor helper had measured parts along their own axes after turning them. That made the barrel length count against the depth of a hook, and let wings cover words. I corrected the measurement in `preview.lua`, set the sample parts to show their sides and folds, and added an optional roll for the floating plane. These changes only affect the previews. The caller chooses the actual poses in the game.

## What is here

- `HangarPartsBoard.build` starts closed. Use `open`, `show`, `cameraFor`, `hoverFor`, `perPage`, `spots`, `holds` and `step` as in the order. No settling animation. The caller owns the plane, hung models, marks, taps, Back, Paper, Undo and Fly. Those screen controls and outlines are intentionally absent from the captures.
- `HangarShowroom` now groups its first rack, easel and mechanic so they can be put away together. It exposes the existing clipboard construction for the new page. The room, turntable, first camera, stats and sign still use their original layout. The caller puts away its own hung planes.
- A full board adds 60 physical pieces including the new easel, back flaps, light and hooks. A fresh four-card phone board adds 52. The shared room and wheel already use 273, so the editor counts 333 and 325 respectively. Hooks are reused after paging. The count excludes the caller's aircraft and parts.
- Phones have two rows of two. A gun's boxes and firing tag sit on a small paper beside the barrel, with the full name below. Skin and trail names sit beside their pictures. The top right stays clear for Back. The extra footer room pays for the description, paging and both currencies together.

## Camera and size

Positions are in studs from the showroom origin, looking down 10.7 degrees. The last column gives the centre and maximum plane dimension supplied to the caller.

| View | Eye | Vertical field | Hover and size |
| --- | --- | --- | --- |
| 16:9 | 3.45, 18.9, 51 | 37.6 degrees | -0.96, 17.4, 0 at 18.8 |
| 4:3 tablet | 3.45, 18.9, 51 | 47.9 degrees | -0.96, 17.4, 0 at 18.8 |
| 2.4:1 | 3.45, 18.9, 51 | 37.6 degrees | -0.96, 17.4, 0 at 18.8 |
| 19.5:9 phone | 10.6, 18.9, 51 | 37.6 degrees | -0.45, 17.4, 0 at 17.4 |

## What I checked

- Studio's editor capture is 768 pixels tall. I measured ink in those images and converted by height to the requested 864 pixels or 390 points. This is a phone-shaped editor preview, not a physical device test. On desktop, H in Hit and W in Weight each measure 10 captured pixels, about 11.3 at 1536 x 864.
- At 844 x 390, sampled capitals in Paper Pellet Gun, Rubber Band Repeater, Swept Wings and Hazard Stripes measure about 12.2 to 12.7 points. FIRE measures 11.2 and the price and hint about 10.2. The smallest projected tab is 45 points tall. Arrows and actions are 46, and the cards are larger. Long names and unusually long descriptions still scale to fit. These measurements cover the samples, not every possible label.
- Read full-size crops and checked grey and blurred copies. Sampled dark lettering on cream and yellow measured 9.9:1 to 11.8:1. Checked a 20-character build title, 10 weight boxes, a five-box gun, three actions and a long two-sentence warning together.
- Swept the visible part corners in 10-degree increments around two axes, 1,296 orientations per sample. The tightest sampled swept-wing clearance at the clipboard corner was about 14 desktop pixels and 6 phone points. The board had about 29 pixels and 22 points clear. This covers the samples at the hover centre, not all aircraft, moving marks or bobbing.
- Repeated refreshes kept the same paper instances. Switching to two tabs, fewer cards, no actions, no paging and no pencil removed stale spots. All 439 original showroom parts retained their transforms, sizes, transparency and parents over three open/close cycles. See [front](front.png). Its sample plane angle and stat values come from the helper.
- Captures use `look.py` in FFP Test Edit with turn 33, tip -26 and roll -11 for Customize. No Play, save, uploads or Git. Real inputs, the camera glide, packed artwork and purchases still need integration testing.
