# HANDOFF — 2026-12-17 — Steam: both games joined in again; Alan's go for a face rig

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/tools, docs/decisions
**Time:** 2026-12-17 23:30 -05:00

★ START HERE: build the face rig for the Steam characters and show Alan the sheet. Done when he has a sheet of every eyes piece (9) and mouth piece (6) at each control (eyes open/closed, happy squint, look four ways, mouth open, smile/frown, wide/small), drawn by the rig from the pieces' own pictures. Opening step: read [the ruling](../../docs/decisions/2026-12-17-steam-emote-faces.md), then `engine/people.luau` (faces are two Decals on the head) and `engine/generated/Pieces.luau` (`eyes`, `mouths`).

> Read on demand: `D:/FlyFightSteam/README.md`, `D:/FlyFightSteam/docs/CHECKED.md`. Memories: emotes-show-feeling-in-movement, test-windows-stay-hidden, context-hook-means-hand-off.

## STATE (verify before acting)
- FlyFightSteam `main` at `48b7a35`, this PC only, clean. Rule tests: 1029 passed earlier today (`python tools/run_tests.py`).
- First Fold (`D:/FlyFightPaper` src) has no game changes since `2195187db`, which is joined. Codex's Update 1 place is of 01:44 today and is joined; its only later change, the Cursed Plush's sounds, is in (`tools/make_sounds.py` reads Codex's register). Every sound the game names has a file.
- Nothing running. Cost since the last handoff: no helpers, no Codex.

## NEXT ACTION + PLAN
1. The face rig and its sheet (above). Alan said yes to the plan; the sheet is his next look.
2. Then each emote's face map written as numbered steps for his yes; then into the game. Blinking while standing comes with it.
3. The Escape key going back a page (not started; see the handoff before this one).
4. A whole match on each map; the gloat seen in a match (its new point and laugh are seen only in Blender).

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen, a lawyer's look before the characters go on Steam. Still unanswered: the refold fault in the live Roblox game (one line, `src/shared/ProfileSchema.luau`); he moved on without answering.

## DECISIONS & WHY (this session)
- Face rig (Alan): [2026-12-17 ruling](../../docs/decisions/2026-12-17-steam-emote-faces.md).
- Point (507770453) and laugh (507770818) made in `tools/make_clips.py`; the point aims to one side of the camera, because straight at it the arm hid behind the hand.

## CONSTRAINTS / PRINCIPLES
- They/them; pieces, never finished characters; no test window on his screen; plain words; show pictures before building into the game.

## CARRY NOTES / GOTCHAS
- `tools/make_sounds.py`'s "no stand-in" list now counts only numbers nobody made (crowdClap and crowdSmack share recordings with ggClap and flickSmack).
- The Dev button "Lose a challenge: it gloats" first sends a challenge that runs out unless answered; the gloat needs that challenge won by the bot.
- Next free fix number in `build/h`: fix236.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `48b7a35` Plush sounds, point and laugh. FlyFightPaper: this handoff with the ruling note.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-17-steam-emote-faces.md` + its README line; memory emotes-show-feeling-in-movement (Steam faces). Docs checker OK.

## POINTERS
- [The handoff before this one](handoff-2026-12-17-0230-steam-lane-refold-fixed-stopped.md).
