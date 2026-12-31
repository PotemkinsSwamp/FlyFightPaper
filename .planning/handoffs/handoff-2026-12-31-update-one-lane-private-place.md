# Private FFP UPD 1 | December 31, 2026

**Labels** kind=gameplay | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time:** 2026-12-31 01:02 -05:00

## STATE

The [private place](../../docs/decisions/2026-12-31-private-update-one.md) is now the working copy. Roblox confirmed published version 4 and private visibility. Studio is in Edit. Confirm current state with the [private check](../../future/update-one/assets/PARITY.md#private-update-1).

## NEXT ACTION + PLAN

Verify a join through the standalone Roblox client. Keep testing on the approved private experience. No control tuning changes requested.

## DECISIONS & WHY

Alan wants every Update 1 change here. The previous local-only startup assertion left Roblox's automatic walking character enabled on a real server. Require both private IDs for published play. Keep progression temporary and sales simulated.

## CONSTRAINTS / PRINCIPLES

Never target First Fold or FFP Test. Keep Studio tests muted unless evaluating sound. Do not enable Studio data access. The Mesh / Image feature is enabled in the private dashboard.

## CARRY NOTES / GOTCHAS

Studio may still display the former filename. Select by universe and place ID. Saving alone leaves the previous release active. Never re-upload the old ThreeMaps file over the working cloud place. Keep trial-only controls restricted.

## WHAT SHIPPED / OTHER QUEUED

[Checks and limits](../../docs/playtests/2026-12-31-private-update-one.md). Actual client join remains unverified. The simulated aim and roll discrepancies are separate.

## KNOWLEDGE UPDATED

Decision, playtest, integration guide, parity check, hangar system and state. 541 linked pages checked. Handoff memory helper absent.

## POINTERS

[Public import](handoff-2026-12-31-update-one-lane-public-sync.md). [Source comparison](../../future/update-one/assets/private_place.py).
