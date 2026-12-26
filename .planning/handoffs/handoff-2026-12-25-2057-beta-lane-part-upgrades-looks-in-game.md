# HANDOFF: 2026-12-25: part upgrades step 5 works for the starter plane; next is a real slow phone, which needs FFP Test published

**Labels:** kind=product+art · lane=beta · branch=part-upgrades · issues=none · areas=src/client,src/shared,tools/art,assets/models/planes,config
**Time:** 2026-12-25 20:57 -05:00

★ START HERE: with Alan's go, save and publish the branch to **FFP Test only** (place 134748327517583), then have it flown on a real slow phone: today's planes against Crumpled ones. Done = the phone's frame rate is the same, and he has said go to the other 20 parts. If it costs a frame, weak phones show today's parts in the air and the conditions only in the Hangar.

> Read on demand: AGENTS.md; [the plan](../../docs/plan/PART-UPGRADES-PLAN.md) (steps 5 to 7); [his rulings](../../docs/decisions/2026-12-25-every-part-free-and-upgraded.md).

## STATE
- Branch `part-upgrades` in `D:/FlyFightPaper-upgrades`, backed up on GitHub (`git log -1 --format=%s origin/part-upgrades`). main has only words since 2509.
- Tests on the branch: 1,253 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper-upgrades WIDE=300 python tools/run_tests.py`.
- FFP Test is open in Studio (id `510d1509-c05a-4828-a5ea-124a3d8f55ea` while that window lives, process 41548) with the branch's code in it, **not saved, not published**. No Play running, DevMute cleared.
- Public game live on **2509**, untouched.
- Cost since the last checkpoint: no agents, no Codex; 36 small model uploads (approved); about six short muted Plays while he was away.

## NEXT ACTION + PLAN
1. The go above. 2. The phone test. 3. The other 20 parts' bent copies, and copies for planes in a skin. 4. Step 6 (whole play-through, new and old player, PC and phone). 5. Step 7, he plays FFP Test.
- Alan's go, each: saving or publishing FFP Test, any further upload (the 20 parts, the skin copies, the three product pictures), the two new Robux products, taking the 20 part products off sale, the starter pack's new picture and words, bot matches, the public game, a Play while he is at the PC.

## DECISIONS & WHY
- He approved the four looks and asked for fewer triangles: Crumpled 1,943 to 1,162, Creased 864, Mint 814, today 730 (plane without guns or stickers).
- Bent pieces wear no paper picture. The picture hid the painted creases in every mode; without it they look right, cannot be told from the grained version close up, and are cheaper to draw. Frame rate decides, his rule.
- The swap is made on each player's screen (`PlaneLooks`), like skins. The server's plane and hit shape stay today's.
- A plane in a skin keeps today's shape for now: its picture needs its own bent copies. A plain `TextureID` lets the creases show through a skin (tested), so those copies should wear that instead of a `SurfaceAppearance`.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories no-quality-cuts-for-fps, no-meshy-blender-only, match-the-approved-concept, look-at-textures-before-upload.

## CARRY NOTES / GOTCHAS
- Frame time on his PC, 12 planes in view, Crisp against Crumpled: no difference above the noise, 1.5% more triangles, same draw calls. A PC says nothing about a slow phone.
- `.planning/part-upgrades/four-looks.jpg` is Blender's picture; `looks-in-game.jpg` is the game.
- Moving a welded piece: `Position` and `Orientation`, never `CFrame` (it takes the plane with it).
- A brand-new module must be made in Studio before `studio_push.py` can fill it (`Generated.PartConditions` was).
- `execute_luau` keeps its own copies of modules: show the backpack with `Root:SetAttribute("DevUnlock", 6)`.
- Built but not yet seen: a plane upgraded to Mint in Customize and its "Done" card, a gun card with both a Paper and a Robux button, "Next:" near the top level, the token plate moving, Unfold for Paper, a part bought in the old shop, the Range, the emote screen's plane, a crash and the winners' scene with crumpled planes.
- Never press a Robux button in a test: fire `buyUpgrade` instead.
- Rams on 2509 against 365 and 523 in 2,747 minutes: still to read.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`; in the branch folder, the never-committed picture copies.

## WHAT SHIPPED / OTHER QUEUED
- On `part-upgrades`: `221a64a55` the four looks in Blender, `99e4c00a2` the looks in the game, `bdc70cbc0` the level-up card's wings. Queued: the cork fix for the public game with its next update, black plane at the start, phone lag, `SkinShadow` error.

## KNOWLEDGE UPDATED
- On the branch: the plan (steps 4 and 5), planes and hangar, damage and deaths, two lessons (paper picture hides painted shading; moving a welded piece). Checker OK.

## POINTERS
- `tools/art/part_conditions.py` (`export PART...`), `tools/art/upload_paper.py conditions`, `config/part-conditions.json`, `PlaneLooks.fold`, `PaperBites`, `PaperCut`.
