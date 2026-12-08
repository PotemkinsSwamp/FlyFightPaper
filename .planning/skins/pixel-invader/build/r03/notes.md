# Pixel Invader round 3

Alan requested halfway thickness, the round-two nose taper, one higher front block on each fin and soft painted cube seams. He asked for the comparison first and the separate cube next. Both are ready for review. No game integration or upload.

## Shape and checks

The 480 by 418 footprint matches round 2. The ridge is 59 high, halfway between 70 and 48. Wing walls are 24.5 thick, halfway between 32 and 17. The nose tip is 10.5 high, halfway between 13 and 8. The lime wing tiles retain their 0.45 relief above the new wing surface. The same narrow shoulders, belly markings and rear light locations remain. The fin width defines one block, 16. Both fins step from 75 through 61 to 49. The front is exactly one block above the ridge. The total height including the belly inserts is 75.7. On a 16.8 stud reference this gives 16.8 by 14.63 by 2.65 studs.

The rear comparison uses the round-two layout with round 2 on the left for the unchanged chase and side cameras. The concept inset still has a wider rear base. The stepped fins read in both the chase and straight rear pictures. The wing colours and cube boundaries are stronger close up. The grille-like effect is absent at a distance where the soft lines fade. The comparison page was inspected in colour, grey and blur.

The colour image has soft Gaussian shading at cube intervals on all orientations. It uses the same coordinates across neighbouring faces. Single square accents shade at their perimeter. No new mesh edges for paint. The height changes left four fewer triangles than round 2. One mesh, 3588 triangles, 32 closed solids, three packed 1024 maps. The top silhouette overlap with round 2 is 1.000 and side overlap 0.771 on the same four-pixels-per-unit ruler. The changed side is intentional.

Each module passed its count, dimensions and attachment checks. Counts including supports are hull 2 / 2724 triangles, stripe 10 / 2820, wings 7 / 3108, tail 9 / 2868 and lights 13 / 3300. See checks.txt for every part. Both files were reopened and checked by verify_round.py. The four unchanged markers in drawing coordinates are Gun1 (266,-69,16), Gun2 (266,69,16), Gun3 (311,-133,16), Gun4 (311,133,16).

## Reproduction

From build, run Python with -B. Use make_spec.py r03 GROUP, then check.py r03/GROUP, then background Blender with the absolute blender.py path and the absolute group folder after --. Groups are hull, stripe, wings, tail and lights. For whole, the folder is r03 itself. Run compare.py r03 for crops. Run side.py inside background Blender with the absolute round folder, then rear_review.py r03. The separate static cube is built by gun/make.py in background Blender. Its preview copies exist only in the renders. Run verify_round.py inside Blender after both builds. Use a fresh folder for further changes. Earlier scripts are in git history.
