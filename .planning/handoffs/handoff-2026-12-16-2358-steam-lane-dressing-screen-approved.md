# HANDOFF — 2026-12-16 — Steam: every piece is in, the dressing screen is approved and being built, and the PC version starts and builds again

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/engine, D:/FlyFightSteam/steam, D:/FlyFightSteam/tools, docs/decisions
**Time:** 2026-12-16 23:58 -05:00

★ START HERE: finish the dressing screen in the PC version: the photo on the main menu's profile card opens it, it looks like the approved pictures, what is picked is worn at the desk, in the throw and by the winners, and is kept after a restart. Done when Alan has seen pictures of it from the running game. Opening step: `git log --oneline -8` in `D:/FlyFightSteam` and look for `steam/DressingScreen.luau` and `makeBlock` in `engine/people.luau`.

> Read on demand: [the characters ruling](../../docs/decisions/2026-12-16-steam-block-characters.md), `D:/FlyFightSteam/README.md`. Memories: characters-genderless-pieces, test-windows-stay-hidden, steam-real-effects-not-roblox-tricks.

## STATE (verify before acting)
- FlyFightSteam `main` at `fba15a3` when this was written, this PC only.
- **The two blocks are gone (seen 23:50):** `luau.exe` and the built game start, `python tools/run_tests.py` says 1026 passed, 0 failed; Unity builds (`./bake.sh shapes` made 358 new shapes). Smart App Control still reads as on; nothing was changed by us.
- `./bake.sh pictures` and `./unity.sh` ran in the background when this was written. The old exe is from 2026-12-15; the engine's C# has changed since.
- From PowerShell, run the .sh files as `& "C:\Program Files\Git\bin\bash.exe" -c "cd /d/FlyFightSteam && ./bake.sh shapes"`: the Bash tool itself refuses to start in this session.
- Cost since the last handoff, Alan's ChatGPT plan: hats, bow and shades 154k; six hairstyles 865k (two rounds). Claude: one Sonnet checker, 143k.

## NEXT ACTION + PLAN
1. Outfit kept as text in place of the student's number (`student.txt`, `SteamStudent` in `engine/services.luau`, `W.describe` / `W.makeStudent` in `engine/people.luau`). An old number still reads as something.
2. `makeBlock`: the shared body from `generated/Blocks.luau` and the worn pieces from `generated/Pieces.luau`. The rules it follows are `drawn()`, `rest` and `put()` in `tools/characters_blender.py`: what a piece hides; zones ending in " top" / " hat", " sock", " shaft", " on HAIR", " stand" / " sit"; `sits` moves clips and bow by the hair's own numbers. Eyes and mouth are two pictures on one head.
3. `steam/DressingScreen.luau` in place of `steam/StudentPicker.luau`; hook in `tools/make_pack.py` (`ProfileCard.luau`). Picture to match: `.planning/steam-dressing-screen.jpg`, `-pages.jpg`; composed by `build/h/dress.py`, its cards by `characters_blender.py cards`.
4. The photo on the card shows the player's own character. Bots get mixed outfits; then the sixteen old students can go.
5. Look at the body at the desk (chair, backpack), in the launch throw, the fidgets and the winners' scene. Then rule tests, pictures to Alan.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files, a window on his screen, a lawyer's look before the characters go on Steam.

## DECISIONS & WHY (this session)
- Alan, 2026-12-16, on the pictures: "yes build the dressing screen", opening from the player's card on the main menu.
- Long hair parts at the shoulder (chest and back), bun and braids hang clear of the body: one solid piece goes through the arms.
- Wide trousers cover a tall shoe's shaft (" shaft"), slim cargo trousers are tucked into boots.
- 14 colours for clothes, 12 for hair, 6 skins; ring and name on the notebook sheet. Dark letters with a cream edge, as on Customize, its sister screen.

## CONSTRAINTS / PRINCIPLES
- They/them; pieces, never finished characters; no test window on his screen; plain words; every screen looked at full size before he sees it.

## CARRY NOTES / GOTCHAS
- Known, told to Alan: a braid's end pokes through a raised arm (Skeet Shoot); shorts show a little through the open cardigan when leaning; a ponytail goes through the bucket hat's brim; shorts' hem over high shoes when sitting.
- `build/h` scripts are not in git. Next free number: fix180.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `9bf4cdb` a hat's effect on a tail is each hair's own · `4c496db` bow, beret, bucket hat, heart shades · `b562fd0` `2c788e0` `4de9105` six long hairstyles · `cd25e7c` trousers over tall shoes · `fba15a3` card pictures, mixed emote class. FlyFightPaper: `d2c504307` the third set is in.
- Queued: [the gaps list](../../docs/plan/STEAM-ROBLOX-GAPS.md); a save kept after reopening; old builds to delete; speed on a quiet PC.

## KNOWLEDGE UPDATED
- The characters ruling (his yes); testing.md (the PC version starts again). Docs checker: OK.

## POINTERS
- `.planning/steam-block-hair-built.jpg`, `.planning/steam-dressing-screen*.jpg`, `D:/FlyFightSteam/build/characters-emotes-2.mp4`.
