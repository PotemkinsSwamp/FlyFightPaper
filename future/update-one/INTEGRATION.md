# Update 1 integration checklist

**Work in [private FFP UPD 1](assets/PARITY.md#private-update-1). No public release approved.** ThreeMaps includes the [December 20 pre-beta refresh](../../docs/playtests/2026-12-20-prebeta-refresh.md). The smaller standalone trials have older dependencies. Keep the current game as the base. Transfer one reviewed feature at a time. Never upload the combined test as First Fold.

## Pre-beta comparison

Run the [read-only comparison](assets/PARITY.md) on the saved ThreeMaps file before and after every pre-beta refresh. The final asset checkpoint also runs this check. Unexplained differences block sign-off. [December 20 results](../../docs/playtests/2026-12-20-parity.md).

## Approved art

Follow the [permanent rule and binding step](assets/README.md) for every staged export. Recheck the [editable memory results](../../docs/playtests/2026-12-17-approved-art.md) after all preloads. Keep prototype paths out of any release.

## Cosmetic performance

- [ ] Review the [cosmetic checklist](COSMETIC-CHECKLIST.md) for new or changed art. Record the full-lobby and low-device results for each new fold effect. The [first matched study](../../docs/playtests/2026-12-18-fold-load.md) covers Stuffing Burst in Studio.

## Scope hold

Desk and hangar customization and launch effects are parked for Update 2. No desk fixtures, inspection controls or alternate launch cues belong in this build. Seven album swaps are active in FlightTest. Resolve the [remaining drafts](TOYBOX-PROPOSAL.md), six career displays and affected Prestige rewards before release.

## Start a release rehearsal

- [ ] Agree which rows belong to this release. Record the current beta revision, vault revisions, place backup and reviewer. Use a disposable copy of that beta with local test data.
- [ ] Run `python -B future/update-one/flight_test.py --stage` in the update-one checkout. It uses the independent Science Lab export. Check [the setup](README.md) and keep both source places intact.
- [ ] Compare the running beta to the source the vault used. Review each change in flight_test.py and flight_perks.py against the new code. Do not replace entire menus, game services or profile writers with the December copies.
- [ ] Define a disabled switch and a safe way back for each feature. Keep the old reader compatible with any new save fields. Rehearse recovery with a test profile that already earned a reward.

## Feature register

A checked box means verified in a separate release rehearsal, including the tests in its row. A local prototype alone leaves it open.

| Gate | Vault contents and dependencies | Required before import |
|---|---|---|
| [ ] My profile | ProfileView, ID, level bar and menu hooks. Needs real match summaries and progress snapshots. | Check home and pause paths, long names and phone layout. Label new statistics from their start date. Keep prior totals. |
| [ ] Pilot album | [Studio collection](README.md) with 17 cards and 15 stamps, mock profile only. | Migrate trial ownership to durable records, retaining historical earned IDs. Preserve stable keys and titles, allow no stamp, test mixed collections, unlocks and migrations. Verify joins and departing pilots in a two-client match. Refit to the current beta fold cam and its sales sticker. Check both 3D scenes and replace local textures with approved assets before any release. |
| [ ] Rank frames | RankSheet, PrestigeFrame and existing rank symbols. | Replace Studio-local sheets with approved assets. Check all ranks at fold feed, plane and ID sizes. Remove gallery overrides. |
| [ ] Prestige | Progress, Ladder, review, ceremony and server transaction. | Verify the [public refresh](assets/PARITY.md) and keep purchased upgrade credits through every reset. Migrate [token history](PRESTIGE-PLAN.md#permanent-unlock-tokens), protected items and parked recipes. Test atomic Paper debits and full token returns across retries. Audit prior purchases, disclosures and pending refolds. Verify free return at level, canceled holds, replay, cap and reconnect. No paid reset without a separate decision. |
| [ ] Level gifts and perks | LevelGifts and FlightEconomy. Preserve the per-climb cursor, chest stock, saved slots, timers and receipt history. | Rehearse all XP sources, repeated save requests and stale servers. Run [reward checks](../../docs/playtests/2026-12-12-flight-perks.md) and review the [balance thresholds](PRESTIGE-PLAN.md). |
| [ ] Achievements | [Pilot achievements](ACHIEVEMENTS.md), earned IDs, 12 draft cosmetic keys and one equipped title. Depends on real flight, match and reward transactions. | Settle targets, ownership grants by ID and backfill rules. Check saved progress across a real season rollover and Prestige. Retain earned pass designs and the equipped title. Verify route markers against both shipping maps and recheck thresholds with live flight data. Verify one grant, no client awards, reconnect, respawn, late joins and title visibility. |
| [ ] Prize art | [Prestige art list](COSMETICS.md). | Approve art, ownership and IDs. No mystery prizes as final rewards. |
| [ ] Season pass | [Local Flight Pass](README.md) tested with single-session records. Uses match results, mission completions, temporary inventory and a Studio clock. | Complete the [title art review](BACKLOG.md) and approve costs and calendar. Add a shared season ID, permanent grant history and cross-server receipt tests. Review paid random reward eligibility, disclosures and alternatives for all five additional Premium chests before any sales. Test offline settlement and expiry. Preserve [unused minutes](../../docs/decisions/2026-12-19-pass-boosts.md) when replacing the season. Verify on a second server with the intended release calendar. Remove every shortcut. |
| [ ] Mastery | Planned. Needs approved progression rules and a separate record per item. | Decide scope, measure pace and verify Prestige retention. |
| [ ] Events | Planned weekly and surprise events. | Define eligibility, schedules, warnings, payout IDs and a stop control. Check overlap, disconnect and late arrivals. |
| [ ] Fold card and podium | Planned looks and emote links. Needs current catalog and ownership. | Check exact item previews, return path, unavailable items and owned items. Keep commerce simulated. |
| [ ] Science Lab | Plan for the lab and weather in Update 1. Includes the volcano eruption. | Confirm release scope. Bring Arena, map settings, LabFog and LabEvents together. Switch desk, collision, pickup and weather logic by map. Check both maps, transitions, bot routes and performance. |

## Final gates for every included row

- [ ] Replace temporary adapters with reviewed game code. Strip Trial, Preview, TryBadge, sample payouts, test levels, early test reset, local art paths and Studio account overrides. Restore normal startup, calendar prompts, bots and sound settings.
- [ ] Use one profile writer. Test old and new profiles, server handoff, concurrent claims, retries, reset, rollback and purchases in mock mode. No live receipts or real player data in rehearsal.
- [ ] Check keyboard, touch and controller in actual Play. Verify text fit, 12-pilot performance, a full match, late join and clean server and client output.
- [ ] Record what changed, tests, known gaps, disabled behavior, revert instructions and Alan's decision for each row. Confirm no test files in the release build. Save, publishing, real products and the group move each need a separate release decision.

## Evidence to record

For each selected feature, record the source revision, target revision, importer, assets, save fields and defaults, switch, proof of tests, rollback result, remaining decisions and sign-off. Link the playtest note from its row. Check the box only after all gates pass.
