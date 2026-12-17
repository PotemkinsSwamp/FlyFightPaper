# HANDOFF — 2026-12-16 — Steam: the block characters get their loose pieces; the game still can't start on this PC

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/tools, D:/FlyFightSteam/art/characters, docs/decisions
**Time:** 2026-12-16 21:43 -05:00

★ START HERE: finish the sheet's pieces. Done when four more hairstyles, three hats and glasses fit the body beside the goal pictures and Alan has seen them. Opening step: look at what Astra left in `C:/FlyFightSteam-characters/hair2` and `hats` (REPORT.md, renders), then take the .glb files into `art/characters` and `tools/make_pieces.py`.

> Read on demand: [the characters ruling](../../docs/decisions/2026-12-16-steam-block-characters.md), `D:\\FlyFightSteam\\README.md`, the previous [handoff](handoff-2026-12-16-2009-steam-lane-block-characters-body-made.md) for the state of the game itself.

## STATE (verify before acting)
- FlyFightSteam `main` at `574c1b5`, clean, this PC only. Check: `git log --oneline -3`.
- **The game still can't start here:** Windows' Smart App Control was on at 20:27 and refuses `luau.dll`; Unity had no licence at 20:00. Both are Alan's to settle; don't work around them. So nothing of the characters has run in the game: only Blender has shown them.
- Two Astra jobs were started at about the time of this handoff (`build/h/astra-hair2.cmd`, `astra-hats.cmd`). If their folders have no REPORT.md and no codex process runs, start them again.
- Show things with `blender --background --python tools/characters_blender.py -- wear`, `-- stand "Hoodie,Messy hair" FILE`, `-- emotes 14`.
- Cost since the last handoff: Astra 185k + 179k (messy hair twice, headphones) on the ChatGPT plan, the two running jobs on top; no Claude helpers but one page reader (65k).

## NEXT ACTION + PLAN
1. The pieces above. Hats hide the hair's part called "main top"; the crown doesn't.
2. All pieces mixed, on the emotes, for Alan's look.
3. A picture of a small dressing screen, for his yes, before building it. Colours: each piece has a main and sometimes a second colour the player picks.
4. Once the game starts: `./bake.sh shapes` and `pictures`, `people.luau` learns to dress the body (Pieces.luau: `hides`, zones, eyes and mouth over the head's picture), the desk, the launch throw, fidgets, winners; then the old sixteen students go.
5. Our own seven movements (`make_clips.py`) get the new arms' measures: clapping hands don't meet yet. Cross-legged, a shoe goes through the shin a little.

HOLDS, his go each: Windows' protections, money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen, the dressing screen before its picture is approved.

## DECISIONS & WHY (this session)
- All on the ruling page. The body is built in the drawing's measures and then moved to the stout ones in one place (`fit` in `make_blocks.py`), so pieces are still made on the old `body.blend`: the head is the same.
- A piece hides the body part it covers: nothing pokes through in a twist.

## CONSTRAINTS / PRINCIPLES
- They/them for characters; never "the boy". AGENTS.md; plain words for Alan.

## CARRY NOTES / GOTCHAS
- Two zones of one garment in the same plane flicker where a limb bends: make one a little narrower.
- The vertex shade from Blender is linear, our old models' colours are not: check in the game.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `206bc59` the body · `a4605d2`, `c89b032` first pieces · `dc36805`, `53b3f66` messy hair, headphones · `c40886b` stout · `5918ab9` shoulders · `574c1b5` three tops.
- Queued as in the previous handoff.

## KNOWLEDGE UPDATED
- The characters ruling; memory: genderless pieces.

## POINTERS
- `looks/characters/` (his approved pictures), `build/characters-emotes.mp4`, `C:/FlyFightSteam-characters` (Astra's workshop).
