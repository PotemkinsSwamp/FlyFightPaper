# HANDOFF: 2026-12-26: FFP Test 162 is published, with the lessons teaching upgrades; next is a real slow phone

**Labels:** kind=product · lane=beta · branch=part-upgrades · issues=none · areas=src/client
**Time:** 2026-12-26 01:01 -05:00

★ START HERE: compare frame rates on one real slow phone: one match in the public game, then one in FFP Test (place 134748327517583), same phone. Alan plays them; I read the match records. Done = the numbers side by side and his go (or no) for the other 20 parts. If crumpled planes cost a frame, weak phones show today's parts in the air and the conditions only in the Hangar.

> Read on demand: AGENTS.md; [the plan](../../docs/plan/PART-UPGRADES-PLAN.md) (steps 5 to 7); [his rulings](../../docs/decisions/2026-12-25-every-part-free-and-upgraded.md).

## STATE
- FFP Test live on **162** (2026-12-26 00:51), its 276 scripts identical to the branch when saved. Public game live on **2509**, untouched. Check: `python tools/place_versions.py 134748327517583`, and without the number (main folder only).
- Branch `part-upgrades` in `D:/FlyFightPaper-upgrades`, backed up (`git log -1 --format=%s origin/part-upgrades`).
- Tests on the branch: 1,253 passed, 1 known failure (Shapecast): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper-upgrades WIDE=300 python tools/run_tests.py`.
- FFP Test is open in Studio (id `510d1509-c05a-4828-a5ea-124a3d8f55ea`, process 41548), no Play, DevMute cleared.
- Cost since the last checkpoint: no agents, no uploads; about seven short muted Plays while he was away.

## NEXT ACTION + PLAN
1. The phone test. 2. The other 20 parts' bent copies, and copies for planes in a skin. 3. Step 6 (whole play-through, new and old player, PC and phone). 4. Step 7, he plays FFP Test.
- Alan's go, each: another publish of either game, uploads (the 20 parts, the skin copies, the three product pictures), the two new Robux products, taking the 20 part products off sale, the starter pack's new picture and words, bot matches, a Play while he is at the PC.

## DECISIONS & WHY
- Lessons use a practice token and practice upgrades that live only on the player's screen, so a lesson never spends real tokens and works again on a replay. His yes, 2026-12-26.
- In the Crash Course the upgrade comes just BEFORE the wing swap (I had told him after): only the starter wings have bent looks, so there the wings visibly smooth out.
- In the Hangar Tour, other wings change only in numbers until their looks are uploaded.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories no-quality-cuts-for-fps, click-check-like-a-player, play-runs-to-check-are-authorized.

## CARRY NOTES / GOTCHAS
- `tools/read_matches.py` has the public game's universe id fixed in `STORE`; FFP Test is universe 10793011117.
- A test tap on a phone screen needs about 120 ms between down and up; a zero-length click is ignored on the lesson's Got it. A key press flips the phone's words back to PC ones.
- FFP Test's File menu takes only a real mouse: full screen control, File, Publish (never Publish As).
- Built but not yet seen: a part's Mint "Done" card, a gun card with both a Paper and a Robux button, "Next:" near the top level, the token plate moving, Unfold for Paper, a part bought in the old shop, the emote screen's plane, a crash and the winners' scene with crumpled planes. FFP Test 162 has not been joined live.
- A faint seam near the right edge of the "Unfold everything?" paper on a phone; small, not fixed.
- Never press a Robux button in a test: fire `buyUpgrade` instead.
- Rams on 2509 against 365 and 523 in 2,747 minutes: still to read.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`; in the branch folder, the never-committed picture copies.

## WHAT SHIPPED / OTHER QUEUED
- On `part-upgrades`: `255038c5d` the list of bent pieces, `b7a3ada39` the lessons teach upgrading (also: the Range's Hangar shows real tokens and Unfold; a phone's Skip fits its strip), then the version line in the plan. Queued: the cork fix for the public game with its next update, black plane at the start, phone lag, `SkinShadow` error.

## KNOWLEDGE UPDATED
- On the branch: the tutorial page, the plan, his ruling on the lessons. Checker OK.

## POINTERS
- `practise` in `src/client/Hangar.luau`, `partUp` in `src/client/CrashCourse.luau`, the Hangar Tour in `src/client/TutorialLessons.luau`.
