# Update 1 integration | December 19, 2026

## ThreeMaps FlightTest

One Studio client and eleven bots in the existing local place. Started with the ordinary Stage 0 account. Used the mock Premium and stage skip, equipped Bear Hug, Block Town with Building Brick and Toybox Rookie, then used the test level cap and the normal Prestige hold. Both tracks kept Stage 10, 8,000 pass XP, 55 XP boost minutes and 60 Paper boost minutes at Prestige 1.

## Round sequence

- Used the developer end button on two Snow Day Airspace rounds. Voted back into the same room and mode, then switched to Classroom City team deathmatch. Both rounds counted in the test match totals. Both correctly excluded pass XP and career credit.
- Changed a vote, sent an invalid choice and repeated the final choice. The server kept the last valid selection and counted one vote. The three choices covered the three maps and modes.
- Ran the full eight-minute team round to the timer. The Studio autopilot flew eight launches and the test used four Fold a bot commands. Three folds, seven losses, 407.479 airborne seconds and one completed daily gave 850 pass XP (600 for the first qualifying match plus 250 for the daily). Both stats columns agreed. Career and album completion counts each advanced once. The real podium showed Bear Hug and the equipped pilot card. The pass rejected an in-match boost withdrawal.
- The next ballot chose Science Lab team deathmatch. Before and after transfer, both tracks showed Stage 10 and 8,850 XP. The pass revision stayed at five. Both boost balances, Prestige, card, stamp and title matched. All twelve planes arrived, with the test pilot at the desk. The two forced rounds and one qualifying round produced three total matches and one career and album match.

- Ended the Lab round with the test button and voted for Snow Day free-for-all. The fourth ballot again counted only the final choice. All twelve planes returned. Prestige, title, emote, album, pass XP and balances stayed intact. No extra album or career match.

## Reconnect and rollover

The original mock kept the 310 Paper and 325 XP boost minutes through the break but lost both on replacement. Alan chose [full carryover](../decisions/2026-12-19-pass-boosts.md).

Ran [ContinuityChecks](../../future/update-one/ContinuityChecks.luau) after saving and reopening the place. In a disposable record, used 15 minutes of Paper before the break and 15 minutes of XP during it. All 295 Paper minutes and 310 XP minutes remained on a fresh pass. Spent another XP boost before earning the new season's first XP. A stale repeat did not start another boost. A legacy 7-minute balance paid just 7 minutes. New earnings added to the carried balance.

Seven simulated reconnects attached copied records to new mock services. Replayed results, a previous-session order and a second Premium request gave no duplicate prizes. The new season showed one match while the lifetime column showed four. Both podium slots, the equipped fold, album, title, three-match card and double-fold stamp survived. All 1,200 generated ballots represented the available maps with no immediate repeat of the entire slate.

PassChecks, AlbumChecks (272 combinations) and PerkChecks passed on the clean Play server. The first exploratory test looked up the wrong album key. Checking the returned inventory identified the correct key, album_card_plane. No game change was needed for that card.

## Performance and limits

Studio ran at about 67 ms per frame during the background sample. The worst frame in the window animation was 366 ms. A frame on arrival took 412 ms. The corresponding Lab to Snow Day samples peaked at 374 ms and 512 ms. These are observations from one Studio client, not a 60 FPS sign-off. Streaming was off. Profile the transition in the foreground with multiple clients, release streaming and real mobile hardware.

Only the isolated test pass was exercised. Live billing, real player saves, a second server, the production calendar and First Fold are outside this test.

## Transition stall diagnosis

Used the existing muted ThreeMaps Play session. Recorded client render intervals, server heartbeat intervals, map and roster changes and large model moves against the same Studio clock. Used the Maps shortcut to isolate travel. Background client median was 67 ms throughout. Server and client share Studio here. Do not add their timings.

| Route | Pilots | Worst client frame per run, ms |
|---|---:|---|
| Classroom City to Lab | 12 | 632 |
| Lab to Snow Day | 12 | 689 |
| Snow Day to Classroom City and back | 12 | 88, 85 |
| Snow Day to Lab | 12 | 606 |
| Lab to Classroom City | 12 | 2020 |
| Classroom City to Lab | 1 | 396, 381 |
| Lab to Classroom City | 1 | 413, 416 |

Two bursts affect lab travel. MapRotation.prepareRoom begins staging after 1.28 seconds. It checks the 1,560 descendant budget **after** moving each whole model. Clear tubes alone has 6,700 descendants, including 5,926 parts. Other large models follow in adjacent heartbeats. In enterMap, CityToys is excluded from staging and crosses the workspace boundary whole. The classroom copy had 15,024 parts, 21,871 server descendants and 24,788 client descendants. The same handoff removes the roster, refreshes room services and starts new pilots. Classroom City and Snow Day share scenery and seats, so their direct switch skips this path.

### Isolation checks

In the lab with the pilot parked and bots off, moved the inactive CityToys between storage parents. No frame exceeded 95 ms. Moving it into the live world and back alone produced spikes up to 608 ms. Adding and removing eleven bots separately without switching rooms produced spikes up to 181 ms. These costs overlap. The data does not fully explain the single two-second outlier.

For a controlled comparison, temporarily grouped the inactive scenery before timing. Moved the same groups under one parent in one go, then transferred one group per server heartbeat. Compared worst client frame times through 850 ms after each move. No camera travel, room service refresh or roster rebuild.

| Scenery | Group budget | Whole in / out, ms | Staged in / out, ms |
|---|---:|---:|---:|
| CityToys | 1,150 | 284 / 319 | 84 / 76 |
| Clear tubes | 810 | 117 / 100 | 78 / 74 |

Staging spreads work across frames. It took 367 ms to add the city groups in this trial. This is a temporary experiment, not a full transition result. Original parents were restored and Play restarted with bots enabled and mute verified. No probe or gameplay change was saved.

## Full transfer retest

The local ThreeMaps trial now stages scenery and seats pilots over several frames. Keep the city train and the original direct-child lookups intact. A ballot test exposed an early team assignment failure. The planner now reserves seats for arriving humans before filling empty desks. Rebuild and test from the science-lab checkout, which owns the transfer code and the route results in docs/playtests/2026-12-19-staged-room-transfers.md. Foreground and multi-client release checks remain open.
