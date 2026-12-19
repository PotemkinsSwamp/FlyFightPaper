# HANDOFF — 2026-12-18 — Beta lane: Astra's workshop rebuilt in the real game over three of Alan's Plays; next his look at the last changes, then the desk's missing buttons and the tutorial

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/HangarWalls.luau, src/client/ChaseCamera.luau, src/client/DeskHangar.luau, src/client/FirstVisit.luau, src/client/LaunchThrow.luau, src/client/TutorialLessons.luau, docs/systems, docs/decisions, docs/playtests, .planning/hangar-look/ingame
**Time:** 2026-12-18 20:52 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: **get Alan's look, in a new Play, at what
he has not yet seen** (list in NEXT ACTION), fix what he finds, then build the desk's two missing buttons: **Rewards
bottom left, and the friends tag as an "Invite friends" button bottom right, off the match timer**. Done when he has
played it and says it's right.

> Read on demand: AGENTS.md → this file → [tonight's Plays](../../docs/playtests/2026-12-18-hangar-workshop-night-plays.md)
> (his words, numbered) → [the decision page](../../docs/decisions/2026-12-18-hangar-you-can-look-around.md) (last four
> bullets: every ruling of the night, and the agreed tutorial and tips plan with its numbers). Astra's notes and
> orders: `.planning/hangar-look/ingame/` (`NOTES.md`, `ORDER*.md`).
> Memories: astra-makes-the-models (how the four passes were run), view-stays-still-unless-asked, hangar-things-are-real-parts,
> alan-does-play-checks, studio-play-is-shared, mute-studio-tests, count-everything-in-beta, familiar-roblox-layouts.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `c49e258bc`; every commit is pushed by the hook. `git log --oneline -5`.
- Tests: **1,031 passed, 0 failed** at `c49e258bc`, without Studio: `FFP_GAME=D:/FlyFightPaper python D:\FlyFightSteam\tools\run_tests.py`.
  Syntax check: `D:/FlyFightSteam/tools/luau/bin/luau-compile.exe --null <file>`.
- Studio First Fold: Edit mode, **unsaved**, DevMute off, the editor preview cleaned out. Still only in Studio's editor:
  the 12 hangars 95 long, `Assets.HangarBoards`, `ServerStorage.ClaudePreview` (**remove before any save**).
  Rojo: `rojo serve` was running and connected on port 34872 when this was written; if Studio shows it disconnected,
  start it and press Connect (docs/workshop/testing.md).
- The other Studio window (ThreeMaps-FlightTest) is Codex's. `docs/plan/STEAM-PLAN.md` has another lane's edits: not mine.
- Cost: Astra 6.3 on high, one conversation, five runs (about 4, 20, 15, 15 and 15 minutes; the second alone was
  285,000 of its tokens), all on Alan's ChatGPT plan; no Claude helpers; one Play started by me. Primary context about 42%.

## NEXT ACTION + PLAN
1. **Alan's look, in a new Play (he plays; he was told the list).** Not yet seen in any Play: the staggered left side;
   the goals no longer flickering; the fixed view (flick the plane); **the mechanic's and the goals board's taps**
   (my test clicks proved nothing: his pointer was moving the view); the pointer highlight; the back flaps and
   **their swing with the doors in the launch throw**; "Repair leaves N max health" in the sheet; landing back in;
   Y on a controller; the first-visit ring round the mechanic (Dev > Account > First visit); the landing lesson's
   last step, which spotlights the clear `Mechanic` frame. Check is his word.
2. **The desk's buttons (agreed, his words in the decision page):** Rewards bottom left; the friends tag at the desk
   becomes a button bottom right: the same tape (smiley and percentage) with a blue tape under it saying "Invite
   friends"; out of the hangar it is the plain strip again; nothing over the match timer. My pick for his review:
   Repair, when hurt, sits just above Invite friends. Count each new button (seen, tapped), and the mechanic's taps,
   which are not counted yet.
3. **A sheen on tappable things on a phone** (the mechanic, the goals board): a gliding shine about every 10 seconds.
   A look: Astra's, in the real game.
4. **The agreed tutorial and tips plan** (numbers in the decision page): the first visit becomes fly first, then the
   mechanic after the first fight with everything else dimmed; four tips for a lost player; play every Training
   lesson and fix the stale steps.
5. **Every screen at an average window size** (he tests on a wide one; 1366 x 768 and 1920 x 1080), then the four
   small shared hangars, two players seeing each other's goals (RBXHitman17), frame rate with nothing else running,
   a place save (his go).
- **Stop rule:** no further design rounds on the workshop unless he raises one; his Play decides.

**Holds, his explicit go each:** uploads, place saves, publish, the live testers' list, the shop and prices, taking the
screen while he is at the PC (a Play counts), new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session; his words are in the decision page and the playtest note)
- **Walls close the room in; nothing passes the hangar's rim.** He saw behind them from the room in his first minute.
- **Desk camera 77 degrees, 22.8 back** (his yes; Astra's pick in the real game), widened on screens narrower than
  16:9 so a tablet sees the same width. Flight is unchanged (72, 24). The throw starts from it (`Camera.VIEW`).
- **Looking around is scrapped** (may return): pointer-following was queasy and moved the buttons; hold-and-drag fought
  the plane's flick. The code is removed, not switched off.
- **The left side is staggered against the right**, not mirrored (his idea).
- **The Pit stop button is gone;** the mechanic is the way in. So a controller got Y, and his sign says "Press Y".
- **The back wall is two flaps** because it opens as two doors in the throw; its pieces are named `FlapLeft...` /
  `FlapRight...` so the throw can swing them.
- **The goals' flicker** was the slips being redrawn on every profile send; they now compare the words shown.
- **Astra's Studio link stays off:** it reaches Studio through `tools/studio_cli.py`, so mine keeps working.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; Astra does what a player looks at, in the real game; plain parts, no uploads; plan before new
  mechanics; Alan does the Play checks when he is here.

## CARRY NOTES / GOTCHAS
- **Astra's conversation:** `codex exec resume 01a28ba2-7a5f-7720-8516-d04730ad2bb2 --skip-git-repo-check -m gpt-6.3-astra -c model_reasoning_effort=high -o <last.txt> -i <picture> - < order.md`,
  in the background, from `D:\FlyFightPaper`. It owns `src/client/HangarWalls.luau` while it runs; Studio must be in
  Edit; run the preview's clean afterwards (`look.py --lua` with `{ clean = true }`).
- **In his Play I sent test clicks and left DevMute on** (he played silent once). Before driving the mouse, read
  `GetMouseLocation` twice; if it moves by itself, he is in there.
- 59 frames a second with 12 furnished hangars was read while Codex's Play ran in another window: rough.
- `HangarWalls.luau` is about 1,150 lines now; split it when it next changes shape.
- `state/STATE.md` is 76 lines against its 60-line rule (it was before): trim at the next rewrite.
- The set-aside `pitstop-wiggle-repair.patch` is used up and deleted.
- His mouse left for his second monitor while parked: the pointer is free at the desk by design; not looked into.
- The Pit stop wrench picture (`Desk.wrench`) is no longer used by the desk; left in the art list.

## WHAT SHIPPED / OTHER QUEUED
- `c09532e4d` Astra's order, the preview shows the real plane, the picture tool · `f45e5d8d6` "Repair leaves N max health"
- `2d7773458` Astra: walls to the roof, closed ends, inside the rim · `8a2c9412b` decision: walls and edge
- `2c4224be8` desk camera 77 / 22.8; view still unless dragged · `a84eaab2c` Astra: goals board near, tote far
- `24760c920` flicker fix, pointer highlight · `5f6ae3e54` look-around scrapped, Pit stop button gone, notes point at the mechanic
- `540a727a9` playtest note and rulings; flap pieces swing with the doors · `c49e258bc` Astra: the back as two flaps
- This handoff's commit: systems page, plan status, STATE, lessons.
- (`137863d06`, `d061d7fc0` are the Steam lane's.)
- Queued: the plan above, then the rest of the beta list (`docs/plan/BETA-ROADMAP.md`).

## KNOWLEDGE UPDATED
- Systems: desks and service (`HangarWalls` row rewritten: closed walls, stagger, flaps, highlight, what a Play has
  and has not shown; `DeskHangar` row: no Pit stop button), flight (`ChaseCamera`: desk camera, look-around scrapped),
  menus and HUD (no Pit stop button).
- Decision: the hangar page, four new bullets (walls and edge; still view and camera; scrap, button, highlight; the
  tutorial and tips plan, the desk's buttons, the sheen, average windows).
- Playtest: `2026-12-18-hangar-workshop-night-plays.md` (new, indexed). Plan: the overhaul plan's status line. STATE: the hangar paragraph.
- Lessons: "Astra builds in the real game through the command-line Studio tool" (six points).
- Memory: view-stays-still-unless-asked (new), astra-makes-the-models and hangar-things-are-real-parts (added to).
- Checker: docs OK (468 pages).

## POINTERS
- Pictures, `.planning/hangar-look/ingame/`: `before-after-outside.jpg`, `v3-before-after.jpg`, `v4-back-from-mouth.png`,
  `v4-back-outside.png`, `final-tablet.png`, `play-desk-with-hud.png` (his Play, with the real buttons).
- Code: `HangarWalls` (`workshop()`, the flaps near line 178, `glow`, `self.mechanic`), `DeskHangar` (`mechanicSpot`,
  the Y button), `ChaseCamera` (`DESK`, `deskFov`), `LaunchThrow` (`flaps`), `FirstVisit` (the `pit` step),
  `FriendsTag` and `MenuController` for the next step.

## AAR
- Planned: recreate the workshop with Astra in the game, settle the camera, the Play checks, the button's removal,
  the first minutes, a save. Actual: the workshop, camera and button's removal are done across three of his Plays;
  the Play checks of the last changes, the first minutes and the save are not.
- Why: his Plays turned up eight new things, each fixed the same night; looking around was built twice and then scrapped.
- Same next time: Astra in the real game with his marked screenshots (four passes, each accepted). Differently: take
  the outside pictures before he looks; never drive the mouse or leave my mute on in a Play he may be in.
- Cost check: about 70 minutes of Astra for an accepted room is fair; the hold-and-drag look-around (about half an
  hour of mine) was thrown away an hour later.
