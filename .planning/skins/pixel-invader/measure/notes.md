# Pixel Invader, measurement review

Pending Alan's first decision. No geometry or in-game changes. The left side of review.jpg is the approved art. The right shows a proposed belly and a measured rear elevation. Ignore the raw generator's rear in proposal.png. It repeated the hanging blocks and raised fins. The belly sketch is for colour placement only.

## Revised review after comparing Pirate and Mech

Use numbered-art.png, structure.png, dimensions.png, wing-study.png and underside.png together. Run dimensions.py and source_marks.py with python -B. These are measured drawings, not an approved build. The six-view piece-map.json keeps the original sheet marks and preliminary estimates for comparison. Do not build from its old sizes. Reconcile its cards with Alan's choices before modeling.

The original trace missed the separate rear step at offset 73. The corrected trace follows the sheet. The approved art differs further. Its near wing has a longer straight front edge and a notch at the back. The 20 corner readings and local axes are in structure.py. Dividing the first outward run by total reach gives about 46 percent from the picture and 30 percent from the sheet. The proposed mirrored outline uses 77 of 170 units (45 percent). It preserves the notch. Perspective and the partly hidden tip joint limit precision. The dots show the remaining differences.

The proposed dimensions round span to 418. Width changes and height changes have independent stations. Stripe widths fit the narrower nose steps. Move the rear lime square seven units forward to clear the dropped deck. The fin feet overlap the deck by four units. Wing depth, deck drop, insert depths and hidden joins are choices where the drawings disagree or hide a surface. All remain open. The approved art takes priority over the sheet.

## Original sheet findings and preliminary choices

- Raw coloured bounds in pixels are 481 by 385 above, 481 by 386 below, 495 by 94 side, 417 by 118 front and 417 by 98 rear. The last two draw the same span but disagree on height by 20 pixels. The front shows the nose hanging below the keel. Follow the side's level keel. Use the top for stations, the side for rises and the approved art for visible details.
- Keep 480 nose to tail and widen the span from 384 to 417.39, matching the end views and the requested 1.15 ratio. Widen about the centre, keep lime tiles square. The plain plane picture has no physical ruler. Cards give fractions of fitted length so no guessed stud scale is baked in.
- The angled art shows pink to the leading edge. Keep the dark lip from above as the navy vertical wall only. Mirror the clearer wing steps. The side pushes the pink tip to column 499 instead of 423 and opens a gap below the tail. Follow the continuous bottom and shorter top wing. No extra hanging blocks. Keep four clear underside locations for separate accessories.
- The sheet puts the crest at row 203 and the ridge at 224. Drop the deck beneath the rails. Both peaks reach height 70, the same as the ridge. Keep the rear extensions, two heights and three cyan pads per side seen in the approved picture. The top omits the forward pad and the underside draws the overhang narrower. Follow the angled art and top rail width.
- The bottom and rear lack markings. Proposed additions are three inset belly stripe sections, two lime belly squares and three static rear squares. The outer squares sit on the shoulders and the middle one on the projecting centre. No trails. All are separate solids. Their thickness is a design estimate because the sheet omits them. Keep underside inserts nearly flush.
- The two angled cameras are initial fits to five landmarks. Their residuals are stored with the cameras. Refit perspective against the actual build before comparing. For outline scores transform the raw transverse scale to the agreed span, preserve the original for comparison and exclude only approved conflicts. Do not score a revised outline against itself.

## Surface and checks

Use one 1024 set. The approved picture's median lit samples in traced.py are cyan (4,252,254), lime (196,252,29), wing pink (244,2,195), navy (33,49,119) and tip pink (253,3,229). Match lit faces under the comparison light. Use the same solid colours everywhere, soft shading at joins and no drawn borders. Carry cyan over stair risers. Sink raised roots about one eighth of thickness. Recess the square inserts so they read as nearly flush.

Run traced.py, make_map.py and review.py from the root with python -B. Then run the concept skill's sheet_tools.py map on piece-map.json. The yellow and white traces were checked over the original. Straight steps use explicit corners to avoid rounding. The map checks reference counts only. There are 24 reference solids plus 8 proposed across five groups. No mesh, attachment, triangle, render or gameplay checks have run. The review page was checked in colour, grey and blur. Label contrast exceeds 15 to 1.

The next step after Alan's decision is to revise the cards to his choices and check each group alone.
