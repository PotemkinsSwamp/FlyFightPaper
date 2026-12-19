# v5 | Treasure Map chest

[Desk](v5-desk.png) / [Tablet](v5-tablet.png) / [Phone](v5-phone.jpg) / [Close](v5-close.png) / [Outside](v5-outside.png) / [Hop pose](v5-hop.png)

All 12 rooms have the chest at the pilot's end of the cork, opposite the tote. It clears the centreline by 31.03 studs. The plane and star are stickers from the existing Treasure Map sheet. The red X is raised tape. The mark sits to the left of the pins so the goals stay clear.

## Pivots in hangar-local studs

- `Chest` has 27 parts, 12 in the body and 15 in `Lid`. Sole centre (-34, -24.7, 5.85), yaw -107 degrees. Only the home chest casts shadows.
- `Lid` hinges at (-36.015, -21.26, 5.234) along the chest's X axis, or (0, 3.44, 2.107) relative to the sole. Positive X rotation opens it. A sweep of the parked geometry in 0.5-degree steps cleared the floor, brace and mark through 180 degrees. Move the chest first, then apply the lid angle from its closed offset.
- `Bang` is an 8-part sibling of `Chest`, centred at (-34.75, -14.3, 7.31). Its own width, height and depth are 1.72 x 4.90 x 0.82. Both models are anchored and ignore queries, touch and collisions.

## Suggested chest motion every 4.8 seconds

1. At 0.00 to 0.10 s, rock -3 degrees about the supporting sole edge, then spring upright by 0.15 s.
2. Arc up 0.86 studs by 0.32 s, rolling +4 degrees. Bump the lid to +9 degrees at the peak, lifting its front 0.66 studs.
3. Roll back through -2 degrees, close the lid by 0.46 s and land level at 0.49 s. Rock once by 1.5 degrees on the edge and settle by 0.65 s.

## Suggested mark motion while a reward waits

1. From its resting tilt, ease up 0.30 studs, roll +4 degrees and turn +7 degrees over 0.80 s.
2. Ease back to rest by 1.60 s and repeat. At each chest hop, add a 0.20-stud lift at the peak and let it settle 0.12 s after landing.

Compiled and previewed in the editor. The tablet is the 4:3 crop at 93.37 degrees and the phone is a 780-wide resize. The hop is a static pose check. Claude still owns motion, taps, hover and reward visibility. Check these with the HUD in Play.
