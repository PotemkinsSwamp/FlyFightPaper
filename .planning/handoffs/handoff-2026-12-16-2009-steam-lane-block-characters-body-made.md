# HANDOFF — 2026-12-16 — Steam: Update 1 is the ordinary game; the block characters' body is made, the game can't start on this PC

**Labels:** kind=product+infra · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam, docs/decisions, docs/plan
**Time:** 2026-12-16 20:09 -05:00

★ START HERE: seat the new block body in the real game. Done when Alan has seen it at the desk, in the launch throw and in the emotes, and said yes to size and movement. Opening step: check that the game starts again (below), then `./bake.sh shapes` and `sh build/h/bl.sh` (everybody in the block body, `-option blocks=yes`).

> Read on demand: [the characters ruling](../../docs/decisions/2026-12-16-steam-block-characters.md), [what Roblox gave us for free](../../docs/plan/STEAM-ROBLOX-GAPS.md), `D:\FlyFightSteam\README.md`.

## STATE (verify before acting)
- FlyFightSteam `main` at `206bc59`, clean, this PC only. Check: `git log --oneline -3`.
- **The built game does not start since the PC's restart on 2026-12-16 at 14:00.** Windows' Smart App Control refuses `luau.dll` (unsigned; the same file loaded the night before). It refuses `luau.exe` too, which other sessions' tests use. Check: run any `window.sh` test and look for "DllNotFoundException: luau".
- **Unity has no active licence** ("No valid Unity Editor license found" in `build/bake.log`), so no builds and no `bake.sh`. Alan signs in to Unity Hub.
- Last results before that: 1014 rule tests pass on today's rules; the buyer's build played through a shortened round; all three maps ran without faults.
- The body: `tools/make_blocks.py` (15 pieces, 16,636 triangles), same size as the drawing; every emote plays on it in Blender (`tools/characters_blender.py`). Engine edits in `people.luau` and `boot.luau` have NOT run in the game.

## NEXT ACTION + PLAN
1. The body in the game: the desk, the launch throw (the hand holds the plane), fidgets, winners. Then bigger on the chair, as in `looks/characters/desk.jpg` (the height is `avatar_display.standing_height_studs`, 140; only change it for Steam).
2. Hands: clapping leaves a gap and crossed arms go through each other, because the arms are thicker and further out. Our own seven movements in `tools/make_clips.py` still use the old arms' measures.
3. After his yes the body is locked. Then one skin, one face, one hair (Astra), one hoodie; then the rest and a small dressing screen (his yes on a picture first).
4. Still open from before: a save kept after reopening; delete old builds (`noburst`, `next2`, `next3`, `old.light`, `try.light`, `u1`).

HOLDS, his go each: Windows' protections (his hands only, never worked around), money (signing the game), accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen.

## DECISIONS & WHY (this session)
- The volcano stays as it is (Alan), after three child-made drawings.
- Block characters, not lifelike, paper or toys: the ruling page has his words.
- The body comes from numbers, not from Astra: boxes need accuracy. Square fillers inside knees, elbows and hips make them bend square, as drawn.
- Update 1 is the ordinary pack (`build/pack`); `build/pack-today` is only for the rule tests.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; plain words for Alan; every test window through `tools/quiet.py`; a clips session asks now and then to hold tests while it films.

## CARRY NOTES / GOTCHAS
- Drawings from Codex drift to soft cartoon children: copy the construction from the store picture in words (boxes, no fingers, no nose) and give it the picture.
- Another session also commits in D:/FlyFightSteam (`f86fcf3`). Look at `git log` first.
- Not urgent, for Alan: the sounds page, the small choices in STEAM-PLAN, the controller's questions, a lawyer's look at the characters before release.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `4c997fb` the card's name · `c145ee7` stored light · `9356e0d` Update 1 ordinary · `1d2868f` no wind swirls before the winners · `206bc59` the block body.
- FlyFightPaper: `f2ad60ecc` the gaps list and the volcano ruling · this handoff's commit.

## KNOWLEDGE UPDATED
- New page: the characters ruling, listed in the decisions README; the gaps list's row on you. Steam project: CHECKED.md, README.md.

## POINTERS
- `looks/characters/` (body, pieces, desk), `build/block-body-emotes.mp4`, `build/h/bl.sh`, `build/h/arc.sh` (the winners), `build/h/quick.sh MAP`.
