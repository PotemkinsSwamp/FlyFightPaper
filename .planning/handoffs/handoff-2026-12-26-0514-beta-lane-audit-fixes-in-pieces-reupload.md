# HANDOFF: 2026-12-26: the audit's speed fixes are in and checked; the plane pieces had slits, fixed, 278 to upload again

**Labels:** kind=product+infra · lane=beta · branch=part-upgrades · issues=none · areas=src/client, src/server, tools/art, assets/models/planes/conditions
**Time:** 2026-12-26 05:14 -05:00

★ START HERE: Alan's go to upload the 278 fixed plane pieces (asked in chat with `.planning/part-upgrades/twenty-parts-fixed.jpg`, on the branch). Then put them in FFP Test's Studio. Done = every part shows its condition in the Hangar and in flight, PC and phone, no sky through the paper, tests pass.

> Read on demand: AGENTS.md; [the audit](../../docs/research/FULL-AUDIT-2026-12-26.md) and [the plan](../../docs/plan/PART-UPGRADES-PLAN.md), both newest on the branch.

## STATE
- FFP Test live on **162**; public game live on **2509**, untouched. Check: `python tools/place_versions.py 134748327517583`, and without the number (main folder only).
- Branch `part-upgrades` in `D:/FlyFightPaper-upgrades`, pushed (`git log -1 --format=%s origin/part-upgrades`).
- FFP Test's Studio (id `510d1509-c05a-4828-a5ea-124a3d8f55ea`, process 41548) holds the branch's scripts and today's plane pieces; not saved, not published. No Play running, DevMute cleared.
- Tests on the branch: 1,253 passed, 1 known failure (Shapecast). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper-upgrades python tools/run_tests.py`.
- Cost: five audit helpers about 1.3M Sonnet tokens, two fixing helpers about 424k; 344 uploads; about 5 hours, much of it Blender and uploading.

## NEXT ACTION + PLAN
1. On his go: `python tools/art/upload_paper.py conditions` (resumes; re-run if it stops), then `conditions lua`, run it in Studio, `conditions meshes FILE`, `tools/generate_config.py`, `tools/art/plane_pieces.py`; set the 86 base pieces' meshes in Studio, run `tools/hit_shapes.lua`, push `src/generated/PartConditions.luau`; look close up and play a match.
2. Rest of the audit list that looks the same (its "not done yet" list), skins first: before-and-after pictures, uploads after his OK. Use `holes` on each. 3. Step 6 (whole play-through, new and old player, PC and phone). 4. Step 7, he plays FFP Test.
- Alan's go, each: the 278 uploads, publishing either game, other uploads, the two new Robux products, taking the 20 part products off sale, the starter pack's new picture and words, bot matches, a Play while he is at the PC. His three choices are at the end of the audit page.

## DECISIONS & WHY
- No light copies of skins (Alan 2026-12-26: more to load, and looks are what makes them wanted). Thin them only where nothing shows.
- Crumpled is heavier than today on four planes (starter 888 triangles against 730): fewer joined folds is what closed the slits. Small beside the town's 1.76 million.
- FireShot's 400-stud limit on specks was taken out: far shots would have looked different.
- Bots' steering stays on the plane: moved off it, the bot stops flying.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories no-quality-cuts-for-fps, look-at-textures-before-upload, click-check-like-a-player, skins-look-the-same rulings above.

## CARRY NOTES / GOTCHAS
- Blender draws both sides of paper, the game one: turn on back-face culling before judging a thinned model (lessons, Making 3D models).
- In the last check Auto switched to light mode by itself while Blender kept the PC busy: close heavy jobs before judging looks.
- Script time before and after: about a quarter less in light mode, a tenth less in full, one match each. Don't quote it as a number.
- Not yet looked at after the audit: the Missions page, moving skins close up, Airspace Control, the fold camera on another plane, the crash course.
- Long Luau into Studio: `.planning/part-upgrades/run_luau.py STUDIO_ID FILE` (in the branch folder, not committed); `putslim.lua` beside it sets the base pieces' meshes (its ids are the old upload's).
- FFP Test's File menu takes only a real mouse: full screen control, File, Publish (never Publish As). Never press a Robux button in a test.
- Still unseen: a part's Mint "Done" card, a gun card with Paper and Robux, "Next:" near the top level, the token plate moving, Unfold for Paper, an old-shop part, the emote screen's plane.
- Rams on 2509 against 365 and 523 in 2,747 minutes: still to read. Creator Hub's performance page would not load.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`; the branch folder's picture copies.

## WHAT SHIPPED / OTHER QUEUED
- On `part-upgrades`: `69345fcb7` Plane pieces: the Classic tail is fixed, so its slim shape is used too; `3958efe70` Plane parts: slits where the sky showed through are fixed, and the piece maker now counts holes itself; `9cb2962e1` Full audit: 38 scripts do less work and look the same;  a plane changing its paper no longer stops the game. Queued: the cork fix for the public game with its next update, black plane at the start, phone lag, `SkinShadow` error.

## KNOWLEDGE UPDATED
- On the branch: the audit page (new), performance, the plan, lessons (count the holes; `ApplyMesh` stops the game). Checker OK.

## POINTERS
- `seen`, `holes`, `joining` in `tools/art/part_conditions.py`; `shaped` in `src/client/PlaneLooks.luau`; `tools/hit_shapes.lua`.
