# HANDOFF: 2026-12-26: all 24 parts redrawn: Mint without dark lines, about half the triangles; waiting for Alan's OK

**Labels:** kind=product · lane=beta · branch=part-upgrades · issues=none · areas=tools/art, src/client
**Time:** 2026-12-26 02:43 -05:00

★ START HERE: Alan's yes or notes on the second `.planning/part-upgrades/twenty-parts.jpg` (on the branch), sent to him this turn. On his yes: let the export write Crisp too, look at the pieces on one sheet, upload about 340 of them, and see them in FFP Test's Studio. Done = any mix of parts shows its condition in the Hangar and in flight, PC and phone, with the new triangle counts.

> Read on demand: AGENTS.md; [the plan](../../docs/plan/PART-UPGRADES-PLAN.md) (steps 5 to 7); [his rulings](../../docs/decisions/2026-12-25-every-part-free-and-upgraded.md).

## STATE
- FFP Test live on **162**; public game live on **2509**, untouched. Check: `python tools/place_versions.py 134748327517583`, and without the number (main folder only).
- Branch `part-upgrades` in `D:/FlyFightPaper-upgrades`, backed up (`git log -1 --format=%s origin/part-upgrades`).
- Built, not published: slow devices (light mode) fly today's plain parts and see conditions only in the menus. It is in FFP Test's Studio (id `510d1509-c05a-4828-a5ea-124a3d8f55ea`, process 41548), pushed but not saved. No Play running, DevMute cleared.
- Tests on the branch: 1,253 passed, 1 known failure (Shapecast), run before the art tool changed; only `tools/art/part_conditions.py` and the plan changed since.
- Cost since the last checkpoint: no agents, no uploads, about an hour of Blender pictures, no Play.

## NEXT ACTION + PLAN
1. The 20 parts' upload after his OK. 2. Slim the skins, Dragon and Phantom first, then the town's lamps and trees: before-and-after pictures first, uploads after his OK. 3. Bent copies for planes in a skin. 4. Step 6 (whole play-through, new and old player, PC and phone). 5. Step 7, he plays FFP Test.
- Alan's go, each: another publish of either game, uploads (the 20 parts after the picture, the skin copies, the three product pictures), the two new Robux products, taking the 20 part products off sale, the starter pack's new picture and words, bot matches, a Play while he is at the PC.

## DECISIONS & WHY
- No slow phone test: he has none. Slow devices never fly the bent parts instead, so they cost no frame there.
- Swept Wings fold across and Delta folds from its back corner: the starter's fan lay along their edge.
- Mint is shown by shape alone (his ruling 2026-12-26: no dark lines). Real folds down each flank were tried and dropped: they looked worn and doubled the triangles.
- Every part is slimmed before it is bent, Crisp included, so today's plane gets lighter as well. A 12-sided tube was tried for the Toilet Roll and dropped: it looked like a nut and its shading streaked.
- All 24 parts are exported again, so the 36 pieces already uploaded are replaced.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories look-at-textures-before-upload, no-quality-cuts-for-fps, click-check-like-a-player.

## CARRY NOTES / GOTCHAS
- `upload_paper.py conditions` writes its config from `conditions/pieces.json`; `export` writes steps 0, 1 and 3 only. Crisp needs step 2 there and in `PlaneLooks.bentName`, on slow devices too.
- `PLANES=body,nose,wings,tail;...` draws whole planes; a sticker is one shared piece for every wing.
- The parts were judged as five whole planes; other mixes of body and wings are still to be seen in the game.
- `tools/read_matches.py` has the public game's universe id fixed in `STORE`; FFP Test is universe 10793011117.
- FFP Test's File menu takes only a real mouse: full screen control, File, Publish (never Publish As).
- Built but not yet seen: a part's Mint "Done" card, a gun card with both a Paper and a Robux button, "Next:" near the top level, the token plate moving, Unfold for Paper, a part bought in the old shop, the emote screen's plane, a crash and the winners' scene with crumpled planes. FFP Test 162 has not been joined live.
- Never press a Robux button in a test: fire `buyUpgrade` instead.
- Rams on 2509 against 365 and 523 in 2,747 minutes: still to read.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`; in the branch folder, the never-committed picture copies.

## WHAT SHIPPED / OTHER QUEUED
- On `part-upgrades`: `e918491fe` slow devices fly the plain parts, `e3a2d14e7` the 20 parts' looks (tool, two pictures, plan), then Mint without lines and the slimmed parts. Queued: the cork fix for the public game with its next update, black plane at the start, phone lag, `SkinShadow` error.

## KNOWLEDGE UPDATED
- On the branch: the plan, his ruling, and on the performance page what skins and the town could shed. Checker OK.

## POINTERS
- `slimmed`, `bend`, `follow` and `look_of` in `tools/art/part_conditions.py`; `src/client/PlaneLooks.luau`.
