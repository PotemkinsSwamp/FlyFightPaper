# HANDOFF — 2026-12-16 — Steam: the block characters look right; fourteen more pieces are picked and to be built

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/tools, D:/FlyFightSteam/art/characters, docs/decisions
**Time:** 2026-12-16 21:49 -05:00

★ START HERE: build the fourteen pieces Alan picked, each a loose piece on the shared block body. Done when all fourteen, and the eight Astra is still making, are worn on the body beside their drawings without faults, and Alan has seen them. Opening step: the three shorts and three shoes in `tools/make_pieces.py`, by numbers, from `looks/characters/shoes-shades-shorts.png`.

> Read on demand: [the characters ruling](../../docs/decisions/2026-12-16-steam-block-characters.md) (his words, all picks), `D:/FlyFightSteam/README.md` (the two rows on block characters), [the handoff on the game's own state](handoff-2026-12-16-2009-steam-lane-block-characters-body-made.md). Memories: characters-genderless-pieces, astra-makes-the-models.

## STATE (verify before acting)
- FlyFightSteam `main` at `cdaa411`, clean, this PC only. Check: `git log --oneline -3`.
- **The built game can't start on this PC and Unity can't build:** Windows' Smart App Control still on, Unity had no licence. Alan's to settle, told twice; never worked around. Everything about the characters has only been seen in Blender; the engine edits (`people.luau`, `boot.luau`, `-option blocks=yes`) have never run.
- **Two Astra jobs were running when this was written**, both in `C:/FlyFightSteam-characters`: `hair2` (ponytail, bob, curls, spikes; `ORDER-HAIR.md`) and `hats` (beanie, cap, paper crown, glasses; `ORDER-HATS.md`). Finished means a REPORT.md and new .glb files. If neither is there and no codex process runs: start them again with `build/h/astra-hair2.cmd`, `build/h/astra-hats.cmd`.
- Done and shown to Alan: body, neck, messy hair, headphones (ears, neck), hoodie, zip jacket, T-shirt, striped sweater, cargo trousers, block sneakers, 5 eyes, 5 mouths, 6 skins.
- Cost this session, ChatGPT plan: Astra 185k + 179k, drawings about 460k; the two running jobs on top. Claude: one page reader, 65k; the main session to 81% of its window.

## NEXT ACTION + PLAN
1. Shorts (P1-P3) and shoes (S1-S3) by numbers. Shorts hide only the thighs, so the knee and shin show skin; shoes hide the foot, the high-top and boot cover the lower shin too and must go over or under trousers without flicker.
2. Astra: an order for the five short hairstyles (`looks/characters/hair-short.png` shows front, side, back) and one for the sunglasses. Take ORDER.md, NOTES-2.md and ORDER-HAIR.md as the pattern: brows free, no tidy rows, tips out, split for hats.
3. Take Astra's models in: .glb to `art/characters`, a function beside `messy_hair()` in `make_pieces.py`; add new pieces at the END of the list (the model numbers count from it).
4. Show Alan: every piece worn, and a mixed class on the emotes.
5. A picture of a small dressing screen for his yes, then build it.
6. When the game starts again: bake, `people.luau` dresses the body (Pieces.luau: `hides`, zones, "top" of the hair under hats, eyes and mouth printed on the head, the neck), desk, launch throw, fidgets, winners, bigger on the chair (`looks/characters/desk.jpg`); then the sixteen old students go.
7. The seven movements of our own in `make_clips.py` need the new arms' measures (clapping hands don't meet); cross-legged, a shoe goes a little through the other leg.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen, the dressing screen before its picture is approved, a lawyer's look before the characters go on Steam.

## DECISIONS & WHY (this session)
- All on the ruling page. Not obvious from the code: pieces are made on the OLD, taller mannequin (`body.blend`) and moved to the stout body by `fit`; the head is the same on both, so hair orders keep using it.
- The volcano stays as it is. Update 1 is the ordinary Steam game.

## CONSTRAINTS / PRINCIPLES
- They/them, never "the boy"; pieces, never finished characters. AGENTS.md; plain words for Alan; look at every render beside the drawing before he sees it.

## CARRY NOTES / GOTCHAS
- Two colour zones in one plane flicker where a limb bends: make one a little narrower. Joint fillers must stay small enough for a twist (see `waist`).
- Drawings drift to soft cartoon children unless the construction is spelled out (boxes, no fingers, no nose) and the picture attached.
- `build/h` scripts are not in git. Next free number there: fix128.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam since the last handoff: `e503e6d` the neck · `daf4e95` the new drawings · `cdaa411` README.
- Queued: [the gaps list](../../docs/plan/STEAM-ROBLOX-GAPS.md); a save kept after reopening; old builds to delete; speed on a quiet PC.

## KNOWLEDGE UPDATED
- The characters ruling; the Steam README; memory on genderless pieces. Docs checker: OK.

## POINTERS
- `looks/characters/`, `build/characters-emotes.mp4`, `build/tops-for-alan.jpg`, `C:/FlyFightSteam-characters`.
