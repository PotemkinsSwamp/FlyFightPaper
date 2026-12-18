# HANDOFF — 2026-12-18 — Steam: fog edge, lab door and the full graphics menu built; all three wait on Alan's look

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/game/Assets, D:/FlyFightSteam/tools, D:/FlyFightSteam/docs/SPEED.md, docs/decisions, docs/plan/STEAM-PLAN.md
**Time:** 2026-12-18 17:05 -05:00

★ START HERE: Alan tries three finished things in the Steam version: the Flight Lab's dry ice, its far door, and the graphics menu. The first step is a
question he has not answered: may I open the new build in a window on his screen? On his yes, open `build/next` and give him a short what-to-look-at list.
Done when he has judged all three and what bothers him is fixed. The goal behind it: an exact working copy of the game in Unity, minus the
Roblox-only things.

> Read on demand: [the ruling](../../docs/decisions/2026-12-18-steam-dry-ice-and-graphics-menu.md), `D:/FlyFightSteam/README.md`,
> `D:/FlyFightSteam/docs/SPEED.md` ("The Graphics screen"). Memories: pc-graphics-standard-options, fix-the-annoyance-only, test-windows-stay-hidden.

## STATE (verify before acting)
- FlyFightSteam `main` at `9a61918`, this PC only (no GitHub), clean: `git -C D:/FlyFightSteam status -sb`. `build/next` is built from it.
- Rule tests 1031 passed on that code (`python tools/run_tests.py`).
- No game window is open: not Alan's, none of my hidden ones.
- Cost since the last handoff: one small helper (34k tokens, read Nvidia's licence), no Codex, about 20 game builds, about two hours of hidden speed
  tests on the weak chip. Main session about 630k tokens in context at the end.

## NEXT ACTION + PLAN
1. Ask for the window (above). What to look at: the fog low over it toward the far door; that door, whole to the floor; Settings > Display, Graphics, Lighting,
   Detail: press Low, then change one switch (it says Custom), Upscaling > DLSS, Show FPS.
2. His notes fixed, each shown to him before he plays it again.
3. A release build (`RELEASE=1 ./unity.sh`) has not been made since the upscalers went in. It also covers DirectX 11 and Vulkan cards, where only some upscalers
   run. Check that it builds, starts, and offers only what the card has.
4. The speed of DLSS on the RTX 5080 is not measured, only its look.
5. Older: the Escape key going back a page; a whole match on each map; the gloat seen in a match; standing blinks.

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads
other than sound files, a window on his screen, any change to the fog's look.

## DECISIONS & WHY (this session)
- The graphics menu uses PC players' names and options, and a missing standard one gets built (ruling; memory pc-graphics-standard-options).
- Unity's own last colour step is replaced by a pass-through (`Through.shader`, `PostProcessData.asset`), because our picture is kept in screen brightness with
  the blur of each dot in its fourth number. It looks like a missing step; it is on purpose.
- DLSS and FSR come from Unity's built-in modules `nvidia` and `amd` (signed files in the installed editor). Nothing was downloaded.
- Medium and Low smooth edges with SMAA instead of MSAA 2x: the same look, 2 to 5 ms quicker. Upscaling stays off in every preset.
- Parallax is on in High only. Textures change after a restart, and the page says so.
- The fog's edge is read with a smooth curve only near its top (2.5 ms on the weak chip's High).
- Not there, and Alan was told: ray tracing, Intel XeSS, DLSS frame generation, Nvidia Reflex. FSR 4 is untested (it needs a newer AMD card).

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; pictures before building into the game; hidden test windows; safe downloads (CLAUDE.md).

## CARRY NOTES / GOTCHAS
- Run `live.py stop NAME` before every `live.py start NAME`. Two hidden games on one name read the same steps and press the same buttons, and their
  pictures come out wrong (it cost one round today). Worth making `start` do it by itself.
- `snap` shows the real window; `shot` leaves out what Unity draws over it. `tests/play/views.luau` holds the camera; don't mix it with `build/h/look.luau`.
- Compare modes from one spot: `build/h/modes.py PREFIX "eye" "at" name=steps`, then `build/h/sheet.py` for enlarged crops (not in git).
- Measure switches: `WAYS=tests/play/ways-menu.txt ONLY="High SMAA ..." CARD=1 EXE=next python tests/play/cost.py NAME 1280 720` (with `ROOM=Lab` for the lab).
- In this session the Bash tool refused to run (its start-up text is too long); PowerShell worked.
- Next free fix number in `build/h`: fix278.
- AAR: measuring every switch found three that did not do their job (Sunbeams off was slower, the FPS counter never showed, Textures Low saved 15%).
  Inventing plain names for standard settings made Alan think they were missing.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `fa93e9e` the fog's far edge and the lab door · `f3177fb` the first graphics menu, every switch measured · `9a61918` the standard options and names.
- FlyFightPaper: this handoff with the ruling and the Nvidia step in the Steam plan.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-12-18-steam-dry-ice-and-graphics-menu.md` (standard options; fog edge and door done, verdict open) and its README line;
  `docs/plan/STEAM-PLAN.md` section 10 (what Nvidia asks before release). `D:/FlyFightSteam/docs/SPEED.md` and README. New memory
  pc-graphics-standard-options. Docs checker: run by the commit.

## POINTERS
- Pictures sent (local files): `.planning/steam-fog-edge-and-door.jpg`, `.planning/steam-graphics-menu-standard.jpg`, `.planning/steam-parallax-and-dlss.jpg`.
- [Handoff before this](handoff-2026-12-18-0340-steam-lane-fog-door-graphics.md).
