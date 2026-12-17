# HANDOFF — 2026-12-16 — Steam: the second set is done, the third set's clothes are built; six hairstyles, a bow, two hats and heart shades are with Astra

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/tools, D:/FlyFightSteam/art/characters, docs/decisions
**Time:** 2026-12-16 23:12 -05:00

★ START HERE: take in what Astra is making (six hairstyles, bow, beret, bucket hat, heart shades), then show Alan the dressing screen picture. Done when every piece of the three drawing sheets except the earrings is worn on the body beside its drawing without faults, Alan has seen them, and he has said yes or no to the picture. Opening step: look for `REPORT.md` and .glb files in `C:/FlyFightSteam-characters/long1`, `long2` and `soft`.

> Read on demand: [the characters ruling](../../docs/decisions/2026-12-16-steam-block-characters.md), `D:/FlyFightSteam/README.md` (the rows on block characters), [the handoff before](handoff-2026-12-16-2212-steam-lane-hats-shoes-shades-built.md). Memories: characters-genderless-pieces, astra-makes-the-models.

## STATE (verify before acting)
- FlyFightSteam `main` at `8e53a99`, this PC only. Check: `git log --oneline -3`.
- The built game can't start here and Unity can't build (Smart App Control, Unity licence): Alan's to settle. Characters only seen in Blender; engine edits never run.
- **Three Astra jobs running** (since about 22:50), each with `ORDER.md` and `log.txt`: `long1` (long straight, long waves, two braids), `long2` (space buns, two puffs, low bun), `soft` (bow, beret, bucket, shades-heart). If a log doesn't end in "tokens used" and no codex process runs: start again with `build/h/astra-long1.cmd`, `-long2`, `-soft`.
- Sent to Alan, no word yet: the five short hairstyles, curls, spikes, the hats on real hair, the third set's clothes beside their drawings.
- Cost, ChatGPT plan: Astra 551k (hats, first hair, shades) + 393k (curls, spikes) + 231k + 290k (short hair); drawings 118k; the three running on top (guess told to Alan: 600k to 900k for the hair). No Claude helpers.

## NEXT ACTION + PLAN
1. Judge each piece at full size beside its goal (`renders/NAME-compare.png`). Good ones: .glb to `art/characters`, a `worn(...)` line before `headband(...)` in `main()` of `tools/make_pieces.py` (the headband makes itself a shape for every hair in the list, so it stays last). Hair: slot "hair"; bow: slot "hat", `.sits = "bow"`; beret and bucket: slot "hat", hides "top"; heart shades: slot "glasses".
2. `worn()` moves zone "second" and whatever sits further back than 0.85 down under a hat: right for the ponytail only. Make it an option before the braids, puffs and low bun go in. Look at each with beanie, cap and the two new hats, in the hoodie and with the backpack.
3. Dressing screen: `build/h/dress.py SLOT OUT`; render `cards` again first with everything. Seven tabs were planned; the backpack has a slot of its own ("back") now. Design checklist, then send the picture. Proposed: opens from the player's card on the main menu.
4. A mixed class on the emotes as a video for Alan (`emotes 14`).
5. When the game starts again: bake; `people.luau` dresses the body. The rules it must follow are `drawn()`, `rest` and `put()` in `tools/characters_blender.py`: zones ending in " top" / " hat", " sock", " stand" / " sit", " on HAIR"; `sits` moves clips and bow by the hair's own numbers. At the desk the backpack would go through the chair: hang it on the chair's back. Then desk, launch throw, fidgets, winners; then the sixteen old students go.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen, building the dressing screen before its picture is approved, a lawyer's look before the characters go on Steam.

## DECISIONS & WHY (this session)
- Under a hat the same hair is pressed flat, not swapped (`pressed()`): Alan saw the beanie "cutting" the hair.
- The head has points of its own behind the face: sharing them drew a squeezed copy of the face as a thin line down its sides.
- Clothes, shoes and simple accessories by numbers (free); hair and soft shapes by Astra.

## CONSTRAINTS / PRINCIPLES
- They/them; pieces, never finished characters; every render looked at beside the drawing before Alan sees it; plain words.

## CARRY NOTES / GOTCHAS
- Astra's hair comes back as round sausages in round one; the order now asks for broad flat bands and shows two approved pieces.
- Known, told to Alan: in shorts, sitting, the hem cuts a little into high shoes; cross-legged a shoe pokes through the other leg.
- `build/h` scripts are not in git. Next free number: fix159.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `3f2f90f` mixed emote class · `d1d215c` hats press the real hair · `048d78f` curls, spikes · `b323f56` five short hairstyles · `8e53a99` the third set's clothes, shoes, accessories, faces. FlyFightPaper: `cc1411d24` the third set picked.
- Queued: [the gaps list](../../docs/plan/STEAM-ROBLOX-GAPS.md); a save kept after reopening; old builds to delete; speed on a quiet PC.

## KNOWLEDGE UPDATED
- The characters ruling; the Steam README. Docs checker: OK.

## POINTERS
- `looks/characters/second-*.png`, `build/t/look-a.jpg`, `build/t/short-worn.jpg`, `C:/FlyFightSteam-characters`.
