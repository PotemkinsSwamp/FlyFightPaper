# Staged room transfers | 2026-12-19 03:06 -05:00

**Labels** kind=product+infra | lane=science-lab | branch=codex/science-lab | areas=future/science-lab, future/update-one

START HERE. Open the existing local ThreeMaps-FlightTest file with Rojo disconnected and audio muted. Try Maps in an active match, especially a return trip from the lab. The regular desk vote uses the same transfer.

## STATE
Lab transfers now spread scenery and pilot replacement across frames. The [timing table](../../docs/playtests/2026-12-19-staged-room-transfers.md) includes all game modes. First Fold is unchanged.

## NEXT ACTION + PLAN
Profile the remaining late hitch on foreground clients and test with release streaming and a phone before integration. Check the real ballot too. Include a late human join and a player leaving while the destination is seating pilots.

## DECISIONS & WHY
[The three-map builder](../../future/science-lab/README.md#three-map-rehearsal) keeps the pilots out of scoring until the desks are ready. Reserve the arriving humans with the roster planner's pending queue. Already-seated actors need team IDs that the upcoming match has yet to assign.

## CONSTRAINTS / PRINCIPLES
Keep DevMute enabled before Play unless Alan requests sound. Stay on the separate local trial, leave First Fold alone and avoid extra places.

## CARRY NOTES / GOTCHAS
Retain direct-child scenery lookups, the window flight, the city train and weather-only swaps. The temporary timing probes belong in Play only. Use RotationChecks on both sides after travel and DeskChecks while the vote is open.

## WHAT SHIPPED / OTHER QUEUED
- Science lab 7d8c64b1a (remote 7671b159c) spreads scenery and pilot seating across the courtyard flight.
- Update 1 649abc728 (remote 455794055) tracks the remaining performance checks.

## KNOWLEDGE UPDATED
The local scoring guide, ThreeMaps build notes, playtest results and Update 1 backlog cover the change. No release performance sign-off yet.

## POINTERS
[Prior lab handoff](handoff-2026-12-18-second-map-lane-podium-entrance.md). The Update 1 checkout retains the December 19 baseline and the follow-up checklist.
