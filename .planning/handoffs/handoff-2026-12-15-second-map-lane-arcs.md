# Update 1 | Longer meteor arcs

**Labels:** kind=product · lane=second-map-lane · branch=codex/science-lab · issues=none · areas=future/science-lab
**Time:** 2026-12-15 19:57 -05:00

START HERE. Check the [new arc timing](../../docs/playtests/2026-12-15-meteor-arcs.md) with Alan. Use Maps > Test eruption in Science Lab. Look for enough time to dodge a falling rock or break it.

## STATE
Local b449f32f9 and snapshot 7aeb8d493 agree on the changed paths. The two saved modules matched the source. Local ThreeMaps Play was restarted at the lab desk, bots off, with both heavies. Verify with `python tools/studio_cli.py list_roblox_studios`. No agents or paid services. About six minutes. Token figures unavailable.

## NEXT ACTION + PLAN
Get flight feedback. Check rendering load in a full lobby and on mobile before release. Keep snowballs on their own clock.

## DECISIONS & WHY
[Longer descents](../../docs/decisions/2026-12-15-meteor-arcs.md) preserve fast launches. More concurrent rocks need longer tracking and fewer particles per rock.

## CONSTRAINTS / PRINCIPLES
Use the isolated trial only. Preserve the other lane's changes in the same local file. No beta edits or publishing.

## CARRY NOTES / GOTCHAS
Run HazardBurst.spec.luau on the server in an active round with a test pilot. Include late descents and check slot reuse after changing speeds. The quick eruption leaves the round clock running.

## WHAT SHIPPED / OTHER QUEUED
Updated LabEvents, HazardBurst and its checks. Secret achievements are still future work.

## KNOWLEDGE UPDATED
Trial guide, damage rules, decision, checks, indexes and state. 443 pages passed. No incidents.

## POINTERS
[Shattering and solo setup](handoff-2026-12-15-second-map-lane-shattering.md).
