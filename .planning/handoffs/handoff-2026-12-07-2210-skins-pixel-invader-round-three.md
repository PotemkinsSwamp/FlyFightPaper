# HANDOFF - 2026-12-07 - Pixel Invader round 3 and separate cube ready for Alan

**Labels:** kind=product · lane=skins · branch=main · issues=none · areas=.planning/skins/pixel-invader,docs/decisions
**Time:** 2026-12-07 22:10 -05:00

★ START HERE. Alan has the round 3 comparison and cube preview. Check his response. The next decision is whether he accepts this exact look or wants a specific change. Keep the current chat.

> Read on demand from the project rules, the skin decision and the round notes below.

## STATE

- Last asset commit d0f736620 on main. Verify with `git log -1 -- .planning/skins/pixel-invader`. Other lanes share main. GitHub mirrors filtered content on a separate history and excludes Blender binaries.
- Both local files reopened in Blender 5.1.1. From .planning/skins/pixel-invader/build run `D:/Blender/blender.exe -b --python-exit-code 1 -P "$pwd/verify_round.py"` and `python -B check.py r03`. Both passed. No Studio or live game check. No server started.
- Codex, GPT-6 family, no subagents. Exact variant and token count unavailable. About 62 minutes elapsed from the initial PC check through the record, including Alan's review time. No paid tools or credits.

## NEXT ACTION + PLAN

Read Alan's verdict on the two assets. If accepted, stop iterating. If he identifies a difference, check that view once and address the specific change. Runtime fitting for each body and wing mix, integration and effects remain separate work.

## DECISIONS & WHY

See the Pixel Invader entry in the skin ladder decision. The concept and game cameras differ. The comparison holds the game camera fixed across rounds. Alan wants to see actual numbered measurements before a build.

## CONSTRAINTS / PRINCIPLES

Follow AGENTS.md and the skin brief. No upload, Studio, place, game code or spending in this job. Alan's visual approval remains open.

## CARRY NOTES / GOTCHAS

The original six-view sheet disagrees with the approved wing notch. Use the traced concept and current round cards. The rear inset has a wider tail base. Widening it changes the bottom outline Alan kept. The separate cube appears twice in preview only. Each saved file has one mesh and packed textures.

## WHAT SHIPPED / OTHER QUEUED

Local Blender assets only. No game release.

- c41f5183d also captured the initial trace in a concurrent beta commit.
- 9fa14641a first measurements and hidden-face proposals.
- 679865ef6 numbered structure and corrected wing.
- bbe1491c6 individual sections.
- ce7ca6bfa first assembled review.
- 21fb44971 slim taper and visible rear lights.
- 39339b495 intermediate thickness, raised fin steps and painted seams.
- d0f736620 separate cube and temporary mounted preview.

## KNOWLEDGE UPDATED

Updated the existing skin ladder decision and the skins pointer. The docs checker passed on 357 pages. No shared runtime system changed.

## POINTERS

Under .planning/skins/pixel-invader, see build/r03/notes.md, rear-comparison.jpg and model.blend in that round. The separate files are gun/model.blend, preview.png, both.png and on-plane.png. The numbered drawings are in measure. Earlier versions remain in their round directories.
