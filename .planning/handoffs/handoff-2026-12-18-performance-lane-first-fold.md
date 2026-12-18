# HANDOFF - 2026-12-18 - First Fold startup and idle effects

**Labels:** kind=infra · lane=performance · branch=main · issues=none · areas=src/client, tests/unit, docs/systems, docs/playtests
**Time:** 2026-12-18 01:03 -05:00

★ START HERE - Check First Fold alone in the foreground in a matched 12-plane fight. The missing evidence is
whole-frame and memory performance with the same scene, resolution, bot mix and fight length.

> Read on demand [performance](../../docs/systems/performance.md), [measurements](../../docs/playtests/2026-12-18-first-fold-performance.md).

## STATE
- Code HEAD `6e800a69a` on main before this record. Snapshot `4a36e0991` matched GitHub main.
  Check with `git rev-parse --short HEAD`, `git log -1 github-snapshot` and `git ls-remote origin refs/heads/main`.
- First Fold Play server passed 1,031 checks. Recheck with `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Stopped our test. Checked all nine affected production sources against First Fold in Edit after Rojo sync.
  Check `python tools/studio_cli.py list_roblox_studios "{}"` for place 132768925825316. No cloud save or publish.
- No subagents. About 20 minutes elapsed. Primary token count unavailable.

## NEXT ACTION + PLAN
- Compare the same foreground scene at 1280 by 720 or larger before drawing conclusions about total FPS or MB.
  Check the render costs first if it misses 60. Leave the concurrent pit stop files alone.

## DECISIONS & WHY
- Keep every visible piece and the existing loading order. Only spare capacity above recent demand expires.
  Count idle pieces separately from whole-client memory. The Studio runs had different histories.

## CONSTRAINTS / PRINCIPLES
- [Project rules](../../AGENTS.md) and [beta holds](handoff-2026-12-17-2355-beta-lane-pit-stop-screen-picked.md).
  No Update 1 content, new place copies, desktop control, paid actions, cloud saves or publishing.

## CARRY NOTES / GOTCHAS
- Another Studio was in Play. The existing repo work on the pit stop and service rules stayed outside these commits.
- The test overrode trail and shot styles only in our Play client, then cleared both. No overrides persisted.

## WHAT SHIPPED / OTHER QUEUED
- `691856491` Find moving classroom parts in one pass and skip copying children during loading
- `6e800a69a` Retire idle trail and shot pieces and skip unchanged streak updates

## KNOWLEDGE UPDATED
- Performance rules and code table updated. Studio measurements in playtests. No product decisions or incidents.
  `python tools/check_docs.py` passed with 463 reachable pages.

## POINTERS
- [Studio testing](../../docs/workshop/testing.md), [performance](../../docs/systems/performance.md).
