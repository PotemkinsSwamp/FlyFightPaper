# HANDOFF — 2026-12-08 — Combo chain built to Alan's picks; next the "bots at the players' skill" note

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues= · areas=src/server/MatchService.luau, src/server/RoundRuntime.luau, src/server/Telemetry.luau, src/client/ScorePopups.luau, src/client/CombatEffects.luau, src/client/Audio.luau, src/client/DevTools.luau, config/economy.json, tests/unit/Match.spec.luau, tests/unit/RoundRuntime.spec.luau, docs/systems/modes-and-scoring.md
**Time:** 2026-12-08 02:18 -05:00

★ START HERE: Goal: a public beta that can reach the charts and go well. The combo chain is built and Alan said "it's looking good" (only the money counter's volume changed after, to his .2). Next: write the how-it-works note for **bots at the players' skill** (backlog I4; his rule: note first, his OK, then build). Done when he has OK'd the note.

> Read on demand: CLAUDE.md → this file; [combo decision](../../docs/decisions/2026-12-08-combo-chain-6s-doubling.md), [scoring page](../../docs/systems/modes-and-scoring.md) (fold list paragraph), [before-the-beta decision](../../docs/decisions/2026-12-07-before-the-beta-engagement.md), [backlog I4/H8](../../docs/plan/RELEASE-BACKLOG.md), `docs/systems/bots.md`. Memories: plan-before-building-features, bots-only-fill-empty-seats, bots-are-the-balance-test, alan-does-play-checks, mute-studio-tests, audio-picks-links-and-studio, effect-beats-before-building.

## STATE (verify before acting)
- HEAD `34a8fd386`+ this handoff's commit on main (the hook pushes to GitHub). Skins lane commits interleave on main. Confirm: `git log --oneline -3`.
- Tests 919/919 in Play (2026-12-08). Re-run: DevMute on in Edit, Play, Server `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio (FlyFightPaper(First Fold), id from `list_roblox_studios`): Edit, scripts match HEAD (pushed with `tools/studio_push.py`; test files need bracket paths like `'game.ServerStorage.FlyFightPaperTests.unit["Match.spec"]'`). DevMute clear. Not saved or published since.
- Cost this session: no agents; about 25 muted Play runs of mine (three bot timing runs ~16 min of Studio, the rest short checks); primary context ~50% at handoff.

## NEXT ACTION + PLAN
1. Bots at the players' skill: how-it-works note (moment + feeling, principles with strength, numbers flagged as his, what we measure) → Alan's OK → build → his check. Remember his standing rule: bots only fill empty seats; a strong reasonable bot build is never weakened (fix weapons instead).
2. Then room liveliness (H8), note first. The store page last. Before the beta: a second try at the shelved aim-cheat recording.
3. Open, Alan's: a real chain in a match not yet seen by anyone (Range only); keep the money-counter sound before publishing? (a member's upload, 111195643148545, source unknown; the licensed library has no counting machine); the live Free chest test after a publish; the two Studio-only pictures still need uploads before any publish.
- HOLDS (Alan's go each): any new mechanic or number; uploads (preview first); place saves; switching sales live / renaming products; publish (Alan); going public; taking the screen while he's at the PC. Play runs to check own changes need no go (muted; never stop a Play that isn't mine: check `get_studio_state` and say so if his Play is running).
- Stop rule: one design pass per screen on a real screenshot, then it goes to Alan.

## DECISIONS & WHY (this session; full list in the combo decision)
- Window **6 s** from measured time-to-fold: arena and 12-plane bot runs gave a fold ~4.5 s from first hit; of 48 second folds only 1 came within 4-5 s, 3 within 6 s. Alan: window around the time to fold.
- Bonus **+25 more per fold up to +150 a fold, paid on the fold** (Alan's "Reading 1"; x11 of plain folds = 2,225, about double). The first build doubled per step at the end with no ceiling: an x11 paid ~25,600 in the Range ("way too high"; xN = folds, not a multiplier). Paying per fold keeps every row equal to the score at the top.
- **Streak stays a flat +25** from the 3rd fold in a life (Alan: a growing streak "would grow way too powerful").
- Folds only are steps (assist chains would farm the bonus).
- Screen = Alan's beats: short lines ("+100 FOLD", "+50 COMBO", "+25 STREAK"), at most 5, oldest slides away, to the right of the aim point (out of the line of sight); slam per step rising; count-up with a money counter, total flies to the score.
- Sounds: slam = PSE "Boxing Hits 5" (his pick by link); money counter at volume .2 (his slider pick); the hit-marker ping deepened (speed 3 → 2.2) and climbs two half steps per chain step (he: "perfect"). Dropped the same day: coin/shimmer and crumple payouts ("horrible"), a metal triangle ting ("too high"), a per-hit rising pitch (a reload broke the climb).
- Telemetry: TimeToFold (human folds), Combo (each chain step, its length), MatchBestCombo (per match).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; `player-psychology` for the next note; `design-theory` checklist after every UI piece; memories above.

## CARRY NOTES / GOTCHAS
- The Range test (Dev > Match > Range combos) acts out the server's numbers on the client; its streak counts Range folds since it was turned on (toggle to reset). It is Studio-only; keep it while combos are being tuned.
- `studio_push.py` fails silently-ish with "Edit datamodel is not available in Play mode": check `get_studio_state` first; I wrongly told Alan his Play was running once when it had just stopped.
- The Gift Calendar opens on Play and covers the HUD: join a match from the client (`RoundAction` mapReady, join) before screenshots.
- Writing files with Python `open(...,'w')` on Windows turns LF into CRLF; use `newline=''`.

## WHAT SHIPPED / OTHER QUEUED
- e0a80df44 Combo chain: folds within 6 s chain and pay a doubling bonus, x2 counter and payout pop-up, hits rise in pitch, beta telemetry
- a77ea6889 Combo payout crumpled paper (3 candidates); Studio Dev buttons: Range combos and Combo sound
- e51922b28 Dev: Range combos and Combo sound rows move to the Match section
- 5f1a5eb2c Combo crumple at every step; hit pitch climbs over 3 s
- edabf13d9 Combo becomes a fold list: rows slam in and stay, slams rise, total counts up and flies to the score; hit sound plain again
- eb694a993 Pop-ups and the fold list sit right of the aim point; hit ping deeper and climbs with the chain
- 3aeaca72c Combo slam and count-up louder; music dips during the count-up
- 5c13029ea Note: the streak bonus stays a flat +25 (Alan)
- 4da39aab8 Combo pays on each fold, 25 more each step up to 150; rows show streak and combo; a fold ends the chain
- e7a278a03 Fold list: one short line per score piece, 5 at most; money-counting machine count-up
- a018f6312 Dev loudness panel: the money counter first, slider up to 2
- 34a8fd386 Money counter at Alan's volume (.2); its loudness slider removed
- (Skins lane commits in between are not this lane's.)
- Queued, Alan's go: the two picture uploads; a trail chest print; the `DailyGift` string id; place save; publish; the live Free chest test.

## KNOWLEDGE UPDATED
- decisions: new 2026-12-08-combo-chain-6s-doubling (curve, window, screen, sounds, telemetry, flat streak) + README line. modes-and-scoring: points table row + fold list paragraph. economy-and-shop: Combo telemetry. RELEASE-BACKLOG: B1 built, H3 dropped. STATE beta line. Checker: OK (358 pages).

## POINTERS
- `src/server/MatchService.luau` (fold block: combo + streak), `src/client/ScorePopups.luau` (fold list, Range test), `src/client/CombatEffects.luau` (hit ping), `src/client/Audio.luau` (comboSlam, comboCount, hit), `config/economy.json` points.combo_*.
