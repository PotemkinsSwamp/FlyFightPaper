# HANDOFF — 2026-11-30 — Next is Alan's live frame-rate run (the far-room question is closed)

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=state/STATE.md, docs/plan/TOWN-REBUILD-PLAN.md, docs/workshop/lessons.md
**Time:** 2026-11-30 14:32 -05:00

★ START HERE: Goal: near-instant phone joins and a steady 60 fps in a 12-plane match, with the town looking hand-made. Alan plays in Studio with the window in front; you read his frame rate live while he plays (read only: never drive his plane). Done when you can tell him, in plain numbers, his frame rate in the hangar, flying over the town and in a full match, and (if under 60) what costs most, with a fix proposed as a how-it-works note.

> This replaces only the NEXT step of `handoff-2026-11-30-1425-beta-lane-town-saved-look-pass-far-room.md`; read that one for state, decisions, carries and holds. Memories: studio-play-is-shared, alan-does-play-checks, studio-not-drawing.

## STATE (verify before acting)
- HEAD = this handoff's commit (main), pushed via the hook. Place saved to Roblox v1232. Tests not re-run since 2026-11-28.
- The blue void past the desk hangar was Alan's own graphics setting (Alan, 2026-11-30): no investigation needed.
- Cost since the last handoff: none (notes only).

## NEXT ACTION + PLAN
1. Live frame-rate run with Alan playing (Studio in front). Readings come from the Play client (`Stats.FrameRateManager`, `Stats.PerformanceStats`); a background Studio reads a false 15 fps (lessons.md), so only trust readings while his window is in front. Ask him what he is doing at each reading (hangar, town, match).
2. Tests in Play (his OK), then his phone join after he publishes; then the release backlog walk-through.
- **HOLDS:** as in the 1425 handoff (uploads, place saves, publish, new mechanics/numbers, approved looks, Studio Play while he works, mouse nudge only for pictures, no screen control).

## DECISIONS & WHY
- Far-room investigation dropped: Alan found it was his graphics setting.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above.

## CARRY NOTES / GOTCHAS
- All carries of the 1425 handoff stand (Team Create bursts, Norton certificate, Rojo plugin not connecting, 3 scripts off by 1-4 characters).

## WHAT SHIPPED / OTHER QUEUED
- This handoff's commit: notes only (STATE, plan Status, one lesson). Queued: steps 1-2.

## KNOWLEDGE UPDATED
- STATE town bullet, plan Status next step, lessons.md (graphics setting first). Checker OK.

## POINTERS
- `handoff-2026-11-30-1425-beta-lane-town-saved-look-pass-far-room.md`; `docs/systems/performance.md`.
