# Combo chain: 6 seconds, folds only, the bonus doubles each step

**Decided:** 2026-12-08 (Alan)  
**Status:** built 2026-12-08 (Studio, not yet played by Alan); the payout sound is his pick by ear

## Decision
- A pilot's folds in one life chain when each comes within **6 s** of the last. Only folds count as steps (not
  assists, zone points, targets or props); a fold's extras (streak, revenge, first fold) don't add steps.
- When the chain ends (6 s pass, the pilot is folded, or the match ends) it pays: **x2 +50, x3 +100, x4 +200,
  x5 +400**, doubling each step after (`economy.points.combo_bonus`, `combo_window_seconds`). It counts as points, so
  it moves the results.
- The screen shows "x2", "x3"... beside the pop-ups with a line running out over the 6 s, then "+100 COMBO x3".
- Hits rise in pitch while they keep landing (each within 1 s of the last), over 3 s to 7 half steps higher (first
  built per hit; a pellet gun topped out at once, Alan 2026-12-08). The payout sound is paper crumpled into a ball,
  played at each step and at the payout, three half steps higher per step (Alan: the coin sounds were "horrible").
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
