# HANDOFF — 2026-12-16 — Steam: shorts, shoes, hats and sunglasses are built; seven hairstyles and the dressing screen picture are left

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/tools, D:/FlyFightSteam/art/characters, docs/decisions
**Time:** 2026-12-16 22:12 -05:00

★ START HERE: take in the seven hairstyles Astra is making, then show Alan the dressing screen picture. Done when every piece is worn on the body beside its drawing without faults, Alan has seen them, and he has said yes or no to the picture. Opening step: look for `REPORT.md` and new .glb files in `C:/FlyFightSteam-characters/hair3` and `hair2`.

> Read on demand: [the characters ruling](../../docs/decisions/2026-12-16-steam-block-characters.md), `D:/FlyFightSteam/README.md` (the rows on block characters), [the handoff before](handoff-2026-12-16-2149-steam-lane-fourteen-more-pieces.md). Memories: characters-genderless-pieces, astra-makes-the-models.

## STATE (verify before acting)
- FlyFightSteam `main`, clean, this PC only; last commit "Three sunglasses...". Check: `git log --oneline -3`.
- The built game can't start here and Unity can't build (Smart App Control, Unity licence): Alan's to settle. Characters only seen in Blender; engine edits never run.
- **Two Astra jobs running**: `hair3` (quiff, side part, twists, buzz cut, curtains; `ORDER-SHORT.md`, log.txt) and `hair2` second round (curls, spikes, what a hat leaves of each, the ponytail's low tail `hair_hat`; `NOTES-HAIR-2.md`, log2.txt). If a log doesn't end in "tokens used" and no codex process runs: start again with `build/h/astra-hair3.cmd`, `build/h/astra-hair2b.cmd`.
- Worn and checked: three shorts, three shoes, three sunglasses, beanie, cap, paper crown, glasses, ponytail, bob. A line-up and the shorts and shoes beside their drawing were sent to Alan; no word yet.
- Cost, ChatGPT plan (Astra): hats 179k, hair 238k, sunglasses 134k; the two running on top. No Claude helpers.

## NEXT ACTION + PLAN
1. Judge each hairstyle at full size beside its goal (`renders/NAME-compare.png`, `all-hat.png`). Good ones: .glb to `art/characters`, a `worn(...)` line at the END of the list in `tools/make_pieces.py`, then `heads` in `characters_blender.py` with and without hats.
2. `worn()` knows `hair_top` and `hair_rest`. `hair_hat` needs a zone that is drawn only while a hat is worn: there, in `dressed()` in `characters_blender.py`, and later in the game.
3. Dressing screen: `build/h/dress.py SLOT OUT` draws it from the game's own binder art (Tops, Face, Shoes looked right). Render `cards` again with all the hair first, then the Hair page is the main picture, one or two others beside it. Run the design checklist, then send it. Proposed: opens from the player's card on the main menu; tabs Face, Hair, Hats, Tops, Bottoms, Shoes, Extras; colours on the paper where the stats are; Save look and Surprise me.
4. A mixed class on the emotes with the new pieces, as a video for Alan.
5. When the game starts again: steps 6 and 7 of the handoff before (the seven movements are already refitted; the cross-legged shoe is not).

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen, building the dressing screen before its picture is approved, a lawyer's look before the characters go on Steam.

## DECISIONS & WHY (this session)
- The models' own shading is kept (`b.n`): recomputing it showed a line where hair is cut for hats.
- Glasses are moved to the eyes in `nearer()`: my order had the eyes too low (they are at 4.78, not 4.64).
- The movements in `make_clips.py` now use the block body's arms, so the sixteen old students' hands are a little off until they go.

## CONSTRAINTS / PRINCIPLES
- They/them; pieces, never finished characters; every render looked at beside the drawing before Alan sees it; plain words.

## CARRY NOTES / GOTCHAS
- Sitting in shorts with high-tops or boots, the hem cuts a little into the shoe (told to Alan).
- `build/h` scripts are not in git. Next free number: fix142.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `244c86f` shorts, shoes, hats, glasses · `ea3607f` movements, card pictures · `57ce209` ponytail, bob, line-up · then the sunglasses.
- Queued: [the gaps list](../../docs/plan/STEAM-ROBLOX-GAPS.md); a save kept after reopening; old builds to delete; speed on a quiet PC.

## KNOWLEDGE UPDATED
- The characters ruling; the Steam README. Docs checker: OK.

## POINTERS
- `looks/characters/`, `build/t/line.png`, `build/t/legs.jpg`, `build/t/dress-*.jpg`, `C:/FlyFightSteam-characters`.