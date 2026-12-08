# Combo chain: 6 seconds, folds only, each fold pays 25 more up to 150

**Decided:** 2026-12-08 (Alan)  
**Status:** built 2026-12-08 (Studio, not yet played by Alan); the payout sound is his pick by ear

## Decision
- A pilot's folds in one life chain when each comes within **6 s** of the last. Only folds count as steps (not
  assists, zone points, targets or props); a fold's extras (streak, revenge, first fold) don't add steps.
- Each fold after the first in a chain pays a combo bonus at once, 25 more than the last: +25, +50, +75, +100, +125,
  then +150 a fold at most (`economy.points.combo_bonus`, `combo_bonus_max`, `combo_window_seconds`). It counts as
  points. An x11 chain of plain 100-point folds totals 2,225, about double (Alan: "slightly higher than doubling").
  First built as an end bonus doubling each step (x2 +50, x3 +100, x4 +200 ...): with no ceiling an x11 paid about
  25,600 in the Range (Alan: "way too high"; xN is how many folds, not a multiplier).
- The screen (Alan's beats, 2026-12-08): each fold's row slams in and stays while the chain can grow, a slam sound
  rising each step; at the end the rows count up into a total with money-counter tings and it flies to the score
  ([how it looks](../systems/modes-and-scoring.md#personal-points-alans-points-workshop-2026-10-14)). Tried first and
  dropped the same day: a rising hit pitch (a reload broke the climb; Alan: the climb belongs to the chain, and we need
  not copy the other game's method), coin and crumple payout sounds ("horrible").
- The streak bonus stays a flat +25 per fold from the 3rd in a life; it does not grow (Alan, same day: a growing
  streak "would grow way too powerful"). Fold points never multiply; only the combo bonus doubles.
- Beta telemetry: **TimeToFold**, **Combo**, **MatchBestCombo** ([economy page](../systems/economy-and-shop.md#measurement)).

## Why
- Alan: a combo is a streak against the clock, so it takes more skill than a streak and should grow exponentially, not
  up to 25%; realistically players reach 3, 4 if lucky.
- The window must sit around the time to fold (Alan). Measured 2026-12-08 in Studio with ace and veteran bots: a fold
  takes about 4.5 s from the first hit (most 1 to 10 s). In a 12-plane match, of 48 second folds, 1 came within 4 or
  5 s, 3 within 6 s, 8 within 8 s. 6 s is the smallest window where a good pilot sees x2 now and then (about 4 a
  match across the lobby); with 4 to 5 s almost nobody would ever see it.
- Folds only: with doubling bonuses, chained assists in a crowded fight would pay big without folding anyone.
- Rising pitch: no research behind it (an opinion, from the game studied for the backlog). Alan: the higher note tells
  you there is more to reach, and drives you to hear it.

## What would undo it
Telemetry shows almost no human reaching x2, or players find it noisy. Real players chain less than the bots tested.
