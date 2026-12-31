# Public release and Mint protection | December 31, 2026

**Labels** kind=gameplay | lane=update-one | branch=codex/update-one | areas=future/update-one
**Time:** 2026-12-31 00:39 -05:00

## STATE

Saved the existing local ThreeMaps place. Play stopped. Check with `python -B tools/studio_cli.py list_roblox_studios`. The [published audit](../../future/update-one/assets/PARITY.md) passes on the saved file.

## NEXT ACTION + PLAN

Alan can review [Mint protection](../../future/update-one/PRESTIGE-PLAN.md#permanent-unlock-tokens). Before any public import, recheck the [integration checklist](../../future/update-one/INTEGRATION.md) including paid receipts, persistent history and relocking on respec. Keep tuning changes separate.

## DECISIONS & WHY

[Mint protection and purchased upgrades](../../docs/decisions/2026-12-31-mint-prestige.md). The public build makes all structural parts free. Avoid giving a free selection of upgrade paths. The active preview preserves the pilot's choices. Alan can revise that interpretation.

## CONSTRAINTS / PRINCIPLES

Use the same local place, muted. Never copy the trial commerce mode, dev controls or test profiles into First Fold. No published edits, live purchases or extra places. Later changes on main are outside this pin.

## CARRY NOTES / GOTCHAS

Run the full suite once on a fresh Classroom City Play server. Running twice leaves state behind. Three flight assertions also fail with published code in isolation. Recheck room pacing for six-minute rounds. Watch for stale PracticeID bindings after any future LevelBar change. Public InView moved to Shared.

## WHAT SHIPPED / OTHER QUEUED

[Studio test record](../../docs/playtests/2026-12-31-public-refresh.md). The saved room and the replayed migration matched all 467 script sources. Keep the actual saved place. The one-time migration needs the older wallet export and a Studio mesh step. The current binder operates directly on the migrated place.

## KNOWLEDGE UPDATED

Updated the decision, test record, state, system page, Prestige plan, backlog, integration checklist and audit. Documentation check passed with 539 pages. No handoff memory tool in this checkout.

## POINTERS

[Prior wallet](handoff-2026-12-22-update-one-lane-token-wallet.md). [Migration](../../future/update-one/assets/release_2520.py). [Trial test runner](../../future/update-one/assets/trial_suite.py).
