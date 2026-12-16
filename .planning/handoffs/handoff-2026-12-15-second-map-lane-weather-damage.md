# Update 1 | Cumulative hazard damage

**Labels:** kind=product · lane=second-map-lane · branch=codex/science-lab · issues=none · areas=future/science-lab
**Time:** 2026-12-15 20:11 -05:00

START HERE. Have Alan test [the new threshold](../../docs/decisions/2026-12-15-weather-damage.md) in the existing local ThreeMaps place. Try both triggers on the same meteor or snowball.

## STATE
Local 1e3112d52 and snapshot d4c9317fd agree on changed paths. Saved HazardBurst matched the vault. Play restarted solo at the lab desk. Check with `python tools/studio_cli.py list_roblox_studios`. Codex only. No paid services. About six minutes. Token figures unavailable.

## NEXT ACTION + PLAN
Alan to judge how long a light or medium build takes to break a moving hazard. Check real multiple pilots and performance before rollout. Keep the future achievement work separate.

## DECISIONS & WHY
[The decision](../../docs/decisions/2026-12-15-weather-damage.md) supersedes the heavy-only gate. Alan rejected 12. The 24-point trial preserves both one-hit heavies.

## CONSTRAINTS / PRINCIPLES
Same isolated place, no beta changes or publishing. No new assets. No changes to regular plane damage.

## CARRY NOTES / GOTCHAS
Run HazardBurst.spec.luau on the server during an active Snow Day for all ten catalogue entries. Recheck lab trajectories separately. Solo Play uses DevNoBots before joining and a mock preset containing two pellet mounts and one thumbtack.

## WHAT SHIPPED / OTHER QUEUED
The server counts actual impact damage on the individual object and consumes partial hits. The client shows a small contact cue. Fold rules for the six pieces remain unchanged.

## KNOWLEDGE UPDATED
Damage rules, trial guide, decision, test record and state updated. 445 pages passed. No incidents.

## POINTERS
[Controlled Play checks](../../docs/playtests/2026-12-15-weather-damage.md) and [previous trajectory work](handoff-2026-12-15-second-map-lane-arcs.md).
