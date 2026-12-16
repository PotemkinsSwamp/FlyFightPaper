# Update 1 | Meteor and snowball shattering

**Labels:** kind=product · lane=second-map-lane · branch=codex/science-lab · issues=none · areas=future/science-lab,future/snow-day,docs
**Time:** 2026-12-15 19:10 -05:00

START HERE. Try [shattering](../../future/science-lab/README.md#shattering) with Alan in the existing ThreeMaps FlightTest. Check whether the pieces read at chase distance and whether the intercept is practical with both heavy choices.

## STATE
Local c3762ec1b and snapshot dcebf400c agree on the changed paths. The historical trees differ outside the lane. Check local Play with `python tools/studio_cli.py list_roblox_studios`. Same local place saved and checked. See [server and Play checks](../../docs/playtests/2026-12-15-weather-pieces.md). Codex only, no paid services, about 20 minutes including Studio. Token totals unavailable.

## NEXT ACTION + PLAN
Get Alan's flight feedback first. Review [damage and credit](../../docs/decisions/2026-12-15-weather-pieces.md) under multiple human clients before release. The future achievement toast, intermission reveal and disguised map achievements remain separate. Do not add a separate Secrets tab. Alan wants a visible counter and hidden requirements.

## DECISIONS & WHY
Fixed damage protects the distinction between fast and durable planes. A thrown snowball and an airborne meteor can each break once. See the decision for the numbers.

## CONSTRAINTS / PRINCIPLES
Local Update 1 trial only. Keep First Fold and the beta alone. Preserve Update 1's separate journal and album work. No publishing, uploads or new place files.

## CARRY NOTES / GOTCHAS
Set DevNoBots in Play before joining for solo tests. Equip Crayon and Pencil in a test preset so it survives changing maps. The Maps shortcut triggers the eruption without resetting the class pet or the fountains. Run the spec at the desk on an active lab or snow round. Allow for frame delays in tests.

## WHAT SHIPPED / OTHER QUEUED
Eight installed scripts verified in the local file. The shattering installer runs after winter in the three-map build. Alan's other secret goals still need a design pass.

## KNOWLEDGE UPDATED
State, damage page, science guide, decision and playtest updated. Docs checker passed on 441 pages. No incidents.

## POINTERS
[Previous desk review](handoff-2026-12-15-second-map-lane-desk-ballot.md). The complete test logic is in HazardBurst.spec.luau.
