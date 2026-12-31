# HANDOFF — 2026-12-31 — 0.5: everything is written, the real models are made, 11 uploads wait for Alan's go

**Labels:** kind=product · lane=beta-lane · branch=main · issues= · areas=src,assets/models/blimp,assets/models/day-modes,.planning/beta-05
**Time:** 2026-12-31 03:07 -05:00

★ START HERE: with Alan's go, upload the 11 files below, put their ids in `UIAssets.day` and the two model folders into FFP Test's place, then the one big muted Play test of every mode and screen (PC, phone view, low mode). Done when each mode plays a whole match without errors and he can test in FFP Test by Wednesday January 6.

> Read on demand: docs/systems/day-modes.md, docs/systems/duels.md, .planning/beta-05/build/. The checkpoint before this: handoff-2026-12-31-0244-beta-lane-modes-playable.md (older queue in handoff-2026-12-31-0155-beta-lane-rank-points.md).

## STATE
- Tests 1443 passed, 1 failed (Shapecast, known): `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`. Nothing of 0.5 is published or saved into a place.
- Cost since the last checkpoint: 2 helpers (382k and 177k tokens), Codex Astra 3 jobs.

## NEXT ACTION + PLAN
1. Uploads (HOLD, his go): `.planning/beta-05/build/upload/` small-1, small-2, cards-1, cards-2, cards-3 .png (places in rows.txt); `assets/models/day-modes/` day-things.fbx, homework.png, splats.png; `assets/models/blimp/` blimp.fbx, atlas-color.png, balloon-color.png.
2. `ReplicatedStorage.FlyFightPaper.DayParts` (ball, slice1..6, splat1..3) and `BlimpParts` (28 parts; CFrame = `gamePosition` in parts.json, nose to -Z; FBX comes in turned 180 degrees). Until then plain shapes stand in.
3. Play test: vote screen, Gold Rush, Last Plane's dark and glass box (avatar standing on the floor?), blimp (list in the blimp part of day-modes), duel bot's plane change and height, results, What's new, choose the mode, phone view, low mode, frame rate per mode.
4. Blimp left open: names of the top three on its side, bell and burst sounds, a "Next: Blimp" dev button, a death line, strip.
- HOLDS: uploads, the 49 Robux product, the free try of a 2x pass, publishing, Plays while he is at the PC, the two-player duel test.

## DECISIONS & WHY
- The ball has no crease picture: its paint had grid-like hooks, and a symbol-like upload got the account banned before. The creases are corner colours.
- The blimp has no server body: hits are worked out by the same sums on both sides, so no moving part is sent to phones.
- BLIMP counts as built since this commit: the schedule offers it from January 12; the live setting `daysOff` can take it off.
- The blimp pays only its own Paper (up to 1,000), nothing for takedowns or winning.

## CARRY NOTES / GOTCHAS
- A new player's lessons and the Crash Course offer cover the vote in Studio; Back does nothing during a lesson. Test the vote with those lessons done.
- Click by instance path; the Studio view is larger than the picture.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, the memory index.

## WHAT SHIPPED / OTHER QUEUED
- cd5f85c73 modes with their screens · 65dee5058 duel bot, best rank, rematch fix · d046ea707 real models and cards · the commit with this handoff: the blimp.

## KNOWLEDGE UPDATED
- day-modes, duels, ranks pages; decision 2026-12-31-pictures-from-the-real-models. Checker OK.

## POINTERS
- `.planning/blimp/6-model-beside-pictures.jpg`, `7-card-from-the-model.jpg`.
