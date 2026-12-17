# HANDOFF — 2026-12-16 — Clap and paper balls are OK'd and being built

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client, src/server, tests, docs
**Time:** 2026-12-16 23:10 -05:00

★ START HERE: Goal: every player interaction in the game before the beta, all of it working with bots. Opening action: build **clap and paper balls** in the winners' scene ([how it plays](../../docs/plan/PLAYER-INTERACTION-PLAN.md), piece 4). Done when, in a muted Studio Play at PC and phone size, a watcher can clap and tap a winner to throw, a winner can throw back, bots do all three, and no emote is disturbed.

> Read on demand: [AGENTS.md](../../AGENTS.md) → this file → the plan's piece 4. The lane's fuller record: [the handoff before](handoff-2026-12-16-2235-beta-lane-reactions-built-clap-and-paper-next.md).
> Memories: context-hook-means-hand-off, mute-studio-tests, load-first-reuse-art.

## STATE (verify before acting: state drifts between sessions)
- main holds `298cc8408` plus this commit; no code for clap and paper yet. Confirm: `git log --oneline -5`.
- Tests: 1,024 passed on `68e8f3421`. First Fold: saved and published by Alan 2026-12-16; Studio in Edit; Rojo `serve` running and connected.
- Codex is drawing one sheet, clapping hands and a crumpled ball (`.planning/crowd/hands.txt`, log beside it); not uploaded.
- Cost since the last handoff: no money, one Codex picture job.

## NEXT ACTION + PLAN
1. The build (START HERE), then the sheet to Alan, then one upload on his go.
2. Live, his: one reaction between two real players; mutes through a real room move; voice with two age-checked accounts.

**Holds, his explicit go each:** uploads, place saves, publish, the shop and prices, taking the screen while he is at the PC, new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session)
- **Alan:** "yes build it with tapping a winner and throw back" (instead of a Paper button).
- **Mine, for the build:** names and little pictures show in the two dark gaps between the winners (claps left, balls right), since 2nd place stands at the left edge.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md and the global rules; the design-theory skill before any screen; papers we already have.

## CARRY NOTES / GOTCHAS
- The winners are small copies right at the lens: a point of the big room shows at `eye + (point - eye) / scale`. A ball must use the same sum or it lands behind them.
- `WinnersCutscene.luau` is near Luau's limit of locals: new code goes in a module of its own that reads the scene's state.
- The time there is: from the first spotlight (4.6 s) to the camera leaving (about 17 s); some 1st-place emotes end it sooner or cover the lens (`LensCovered`).
- The menu actions share a budget of 6 quick presses, then one per 0.25 s: claps must be sent in small batches.

## WHAT SHIPPED / OTHER QUEUED
- `983b43139` Handoff (checkpoint): beta lane, reactions built, uploaded and phone-checked; clap and paper balls next
- `298cc8408` Clap and paper balls: how it would play, for Alan's OK; reactions are published

## KNOWLEDGE UPDATED
- The player interaction plan (piece 4 OK'd), the 2026-12-15 decision note, STATE. Checker: docs OK.

## POINTERS
- `RoundEnd` (starts the scene), `WinnersCutscene` (`Cutscene.play`, its `state`), `emotes/SneakyToss` and `PlaneDeaths` (paper balls), `RoundRuntime` (`finish`, `phaseChanged`), `MatchRules.winners`.
