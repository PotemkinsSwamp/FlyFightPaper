# HANDOFF — 2026-12-18 — Steam: faces in the game, Flight Lab fixes; next the fog's far edge, the lab door, a real graphics menu

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/game/Assets, D:/FlyFightSteam/steam, D:/FlyFightSteam/tools, docs/decisions
**Time:** 2026-12-18 03:40 -05:00

★ START HERE: the Flight Lab's dry ice without pixel steps along its far edge, with its look unchanged. Done when Alan's own
viewpoint (low over the fog toward the Room 14 door; his screenshot is described in the ruling) shows no blocks, enlarged at
1600x900, and a side-by-side with today's fog shows the same height, puffs and colour. Then show him before he plays it.

> Read on demand: [the ruling](../../docs/decisions/2026-12-18-steam-dry-ice-and-graphics-menu.md), `D:/FlyFightSteam/README.md`,
> `game/Assets/Scripts/Show/Mist.cs` + `game/Assets/Resources/Mist.compute` + `Room.hlsl` (MistTo). Memories:
> fix-the-annoyance-only, test-windows-stay-hidden, look-before-explaining.

## STATE (verify before acting)
- FlyFightSteam `main` at `1f6f7de`, this PC only, clean. Rule tests 1031 passed (`python tools/run_tests.py`).
- Running: Alan's game window, pid 46772, from `build/fog` (opened at his word). Close it only with his yes.
- Build folders: `build/windows`, `build/next`, `build/fog` (`OUT=name ./unity.sh`). Never build into the folder his window runs from.
- Cost since the checkpoint handoff: no helpers, no Codex. One sound downloaded (Freesound 197307, CC0, Defender clean).

## NEXT ACTION + PLAN
1. The fog's far edge (above). Cause: the mist is a grid 240x135 across the screen, 96 layers deep (`Mist.cs` `across`); the dry ice's top is sharp, so
   far off its edge comes out in grid steps. Alan asked why fog isn't plumes of round puffs: answer him in plain words with the fix.
   Rejected today: a new per-pixel height fog that changed the look (too high, layered, "white goo"); never change height, density or colour.
2. The lab's far door: a Room 12 door inside a Room 14 frame. Make one door sized to the outer frame, whole to the floor under the fog. Find its model
   in the lab map (`update1/`), check it against the frame, picture for Alan.
3. The graphics menu as planned with him (ruling): presets + Custom, every switch really cuts work, measured in a 12-plane match with a frame-rate
   table for him, Low still decent, first launch picks a preset, saved per PC. What Low turns off today (unmeasured): sun and lamp shadows, glow,
   draws 75% size, 2x edge smoothing, a fog grid of 96x54x48, simpler far models sooner, cheaper shader paths (`Room.cs` Choose/Resize).
4. Older: the Escape key going back a page; a whole match on each map; the gloat seen in a match; standing blinks.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads
other than sound files, a window on his screen (he asks for it), any change to the fog's look.

## DECISIONS & WHY (this session)
- [2026-12-18 ruling](../../docs/decisions/2026-12-18-steam-dry-ice-and-graphics-menu.md): fog look kept, graphics menu, one door, Roblox refold fault left.
- Faces: every emote has a map; Bubblegum blows through the Small o (bending can't make a round o). [Face ruling](../../docs/decisions/2026-12-17-steam-emote-faces.md).
- Aim: the PC version has no view delay, so the server's 0.18 s look-back made shots on the dot miss; set to 0 (`make_pack.py`, Gameplay.luau).
- From inside a pipe the mist starts exactly where each column's way leaves the eye's pipe (a cylinder), not on the 8-stud pipe grid.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; pictures before building into the game; hidden test windows; safe downloads (CLAUDE.md).

## CARRY NOTES / GOTCHAS
- Pick graphics in a hidden test with Lighting: `GlobalShadows=false` = Low; shadows on, Bloom/SunRays off = Medium; all on = High.
- Fog views: `build/h/fogviews2.txt`..`fogviews4.txt` (`Get-Content f -Raw | python tests/play/live.py go dress 240`); `live.py start ... --exe fog`.
- Next free fix number in `build/h`: fix254.
- AAR: I swapped a look Alan liked to fix one flaw, and checked only from views I chose. Check at his viewpoint, keep the look.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `a79ef3d` face rig and sheet · `f4df83c` face rig in the game · `de91b26` face shader in the build · `4a3df0e` Bubblegum's Small o ·
  `6a0a59b` face maps for every emote · `496fdf7` walkthrough fixes (height, hat, pencil, Save refresh) · `acf52b7` shots on the dot hit ·
  `a133713` gerbil table bar, tube fog, plastic shine, real TV cart sound · `830ede3` per-pixel fog (rejected) · `f44a341` its revert · `1f6f7de` old fog, tube pixels fixed.
- FlyFightPaper: `e7a755830` face ruling note; this handoff with the 2026-12-18 ruling.

## KNOWLEDGE UPDATED
- New `docs/decisions/2026-12-18-steam-dry-ice-and-graphics-menu.md` + README line. Memory fix-the-annoyance-only: the fog example. Docs checker: see commit.

## POINTERS
- [Checkpoint handoff before this](handoff-2026-12-17-2330-steam-lane-face-rig-go.md). Pictures sent: `.planning/steam-fog-low-medium-high.jpg`, `.planning/steam-face-all-emotes.mp4`.
