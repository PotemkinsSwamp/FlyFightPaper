# Snow Day on Low | December 31, 2026

**Labels** kind=gameplay | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time** 2026-12-31 01:59 -05:00

## STATE

Roblox confirmed private FFP UPD 1 version 10 published. Stopped Studio Play, restored normal map, mode and builds. All 467 scripts matched.

## NEXT ACTION + PLAN

Profile a real phone in Snow Day and compare memory after repeated trips. Use [the match test](../../docs/playtests/2026-12-31-light-snow.md) for the PC comparison. Studio memory was higher even though the flight frames improved.

## DECISIONS & WHY

Alan asked for the winter graphics pass without changes to the hazards. Retain the actual snow and ice for contact, warning, transition and close views. Use the [existing private checker](../../future/update-one/assets/PARITY.md#private-update-1) before editing.

## CONSTRAINTS / PRINCIPLES

Only FFP UPD 1. Leave First Fold and FFP Test alone. Keep Studio muted. Never ship the temporary roster. Skip intermediate Studio saves 6 through 9 when recovering changes because those may have test settings.

## CARRY NOTES / GOTCHAS

PondMood can remain after a reaction. Do not use its presence to disable the distant snowman. A release can be received just before the render callback. Check actual highlighted and falling points. A wall-facing flight can inflate FPS.

## WHAT SHIPPED / OTHER QUEUED

[Winter meshes, code and receipts](../../future/update-one/light-snow/README.md). On-device quality and sustained frame rates still need checking.

## KNOWLEDGE UPDATED

Updated the system, test, state, verification and rebuild notes. Documentation checks passed. No handoff memory helper in this checkout.

## POINTERS

[Previous Lab and assistance work](handoff-2026-12-31-update-one-lane-light-lab.md).
