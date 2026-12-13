# HANDOFF | 2026-12-13 | Flight Pass player view

**Labels:** kind=product+docs | lane=update-one | branch=codex/update-one | issues= | areas=future/update-one
**Time:** 2026-12-13 01:32 -05:00

START HERE. [Setup and assets](../../future/update-one/README.md). [Earlier pass work](handoff-2026-12-13-0109-update-one-lane-pass-flight-test.md).

## STATE
Local combined test saved and left in Play on a fresh pass. No changes in the beta or cloud. No delegation. Check git status -sb and git log -3 --oneline. Local hooks, first-visit and two helper scripts remain unrelated.

## NEXT ACTION + PLAN
Get Alan's view on the skyline, scrolling and prices. Check real phone touch and full multiplayer rounds before release. The season-exclusive 3D designs and emotes still need a separate art pass.

## DECISIONS & WHY
[Independent Premium and repeatable skips](../../docs/decisions/2026-12-13-flight-pass.md). The highest-priced later stages reflect the increasing XP and prizes. No full unlock or combination product.

## CONSTRAINTS / PRINCIPLES
No real payments, no direct uploads and no public release. Do not change First Fold or use desktop input. Keep the desktop simulator at default.

## CARRY NOTES / GOTCHAS
Run pass_cache.ps1 and rank_cache.ps1 after Studio updates. Only the combined test uses the local pass art. Rebuild with flight_test.py when closed or stage for comparison. The navigation check uses simulated purchases and leaves the pass complete. Restart Play after that check. No player-facing test buttons.

## WHAT SHIPPED / OTHER QUEUED
f724cc57c Give Flight Pass a scrolling paper skyline and separate Premium and stage purchases. Vault only.

## KNOWLEDGE UPDATED
[Player view checks](../../docs/playtests/2026-12-13-flight-pass.md), pricing decision and STATE.
