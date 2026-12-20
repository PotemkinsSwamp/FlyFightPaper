# ThreeMaps pre-beta refresh | December 20, 2026

**Labels** kind=product | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time** 2026-12-20 01:10 -05:00

START HERE. [Playtest and scope](../../docs/playtests/2026-12-20-prebeta-refresh.md).

## STATE

The existing local ThreeMaps is saved, reopened, tested and back in desktop Edit. Streaming and DevMute on. No forced room or roster. First Fold untouched. The pre-beta source was read only.

## NEXT ACTION + PLAN

Keep the [integration gates](../../future/update-one/INTEGRATION.md) open. Next integration check is two independent human clients and physical phone coverage when available. Alan deferred performance to [backlog 07](../../future/update-one/BACKLOG.md#07--flight-performance-deferred). Do not resume benchmarks by default.

## DECISIONS & WHY

Carry over the weekly shop and phone changes without replacing the Update 1 binder, fold previews or desk ballot. Keep pass minutes separate from the new inventory.

## CONSTRAINTS / PRINCIPLES

[Vault instructions](../../future/update-one/AGENTS.md). No public release, real purchases, live feedback or First Fold writes. Test on disposable profiles.

## CARRY NOTES / GOTCHAS

[Refresh script](../../future/update-one/assets/refresh_beta.py) runs last in bind.py. Its pin is the December 20 mechanic sign and phone Back fix. The 2,000-letter feedback edits were still in progress in main, so [the exact delta](../../future/update-one/assets/feedback.patch) is included for repeat builds. Retire it when the next pre-beta pin contains both changes. Merge future changes against the actual source in ThreeMaps. Do not use the old December 19 input as the new baseline.

## WHAT SHIPPED / OTHER QUEUED

Local vault only. Eight new modules and 56 revised scripts. [Desktop and phone checks](../../docs/playtests/2026-12-20-prebeta-refresh.md). The performance target remains open.

## KNOWLEDGE UPDATED

Refresh instructions, integration checklist, hangar page, pass tests, decisions, playtest, state and backlog updated.
