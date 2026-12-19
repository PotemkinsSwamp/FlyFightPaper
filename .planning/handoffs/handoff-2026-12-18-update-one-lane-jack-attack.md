# Jack Attack | December 18, 2026

**Labels:** kind=product · lane=update-one · branch=codex/update-one · issues=none · areas=future/update-one
**Time:** 2026-12-18 23:33 -05:00

START HERE. [Replay Jack Attack](../../future/update-one/jack-attack/README.md) in the existing ThreeMaps FlightTest. Alan is judging the straight launch and wider camera.

## STATE
- Local 212d2988f and remote bc737bc9c have identical trees. Verify with `git diff --exit-code HEAD origin/codex/update-one`.
- [Play checks](../../docs/playtests/2026-12-18-jack-attack.md) passed for this review. Rerun `python -B tools/check_docs.py`.
- ThreeMaps was running locally. No First Fold edits. No subagents. About 22 minutes since storyboard commit. Token usage unavailable.

## NEXT ACTION + PLAN
- On motion approval, complete the [upload checkpoint](../../future/update-one/assets/README.md#rule) for JackAttackClip before other work. Check a fresh Play on the uploaded asset. Until then keep the draft local to FlightTest. No pass inventory or TV changes yet.

## DECISIONS & WHY
- [Pilot points the box at the lens](../../docs/decisions/2026-12-18-toybox-podium-and-previews.md). The old close-up and sideways spring path were rejected.

## CONSTRAINTS / PRINCIPLES
- [Vault rules](../../future/update-one/AGENTS.md). Keep the existing ThreeMaps file and use the shared podium pipeline.

## CARRY NOTES / GOTCHAS
- Resolve the crank grip by name. The last child can be the axle hub. Confirm timing and sound with Alan.

## WHAT SHIPPED / OTHER QUEUED
- e39552a06 Storyboard Jack Attack with the single clown head on a spring.
- 212d2988f Point Jack Attack at the lens and keep both runners in frame.
- [Backlog](../../future/update-one/BACKLOG.md).

## KNOWLEDGE UPDATED
- Updated podium rules, tests, build and replay notes, backlog and state. Docs check passed, 502 pages.

## POINTERS
- [Previous handoff](handoff-2026-12-18-update-one-lane-bear-hug.md).
