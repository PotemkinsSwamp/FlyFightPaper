# HANDOFF — 2026-12-18 — Beta lane: the hangar overhaul is built in the editor; next, rebuild its inside WITH Astra in the real Roblox project

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/HangarWalls.luau, src/client/ChaseCamera.luau, src/client/DeskHangar.luau, src/server/FlightService.luau, src/server/RoundRuntime.luau, assets/rug/toy-placements.json, config/gameplay.json, docs/plan, docs/decisions, docs/systems, .planning/hangar-look
**Time:** 2026-12-18 19:01 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: **work with Astra 6.3 as a partner inside the
Roblox project** to recreate the hangar's inside (workshop walls, boards' placement, the mechanic, his sign, set dressing)
from Roblox parts **in the real game, seeing the real camera and light**, not from its own renders. Alan's words: "do it
again, but now have it create it in the actual Roblox game ... work with it ... It's your partner." Done when Alan has
seen it in a Play and says it's right.

> Read on demand: AGENTS.md → this file → [the overhaul plan](../../docs/plan/DESK-HANGAR-OVERHAUL-PLAN.md) (Parts 1b, 4, 5)
> → [the decision](../../docs/decisions/2026-12-18-hangar-you-can-look-around.md) (last bullets: his rulings in his words).
> Astra's last hand-overs: `.planning/hangar-look/workshop/NOTES.md` (layout table, floor plan `view-top.png`, slots,
> camera proposal), `.planning/hangar-look/mechanic/astra2/NOTES.md` (wear map, motion sheet).
> Memories: astra-makes-the-models (how to work with Astra, corrected today), no-more-uploads-roblox-parts,
> hangar-things-are-real-parts, codex-steals-studio-link, flighttest-window-is-codexs, alan-does-play-checks.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `b52247318`; the commit hook copies and pushes to GitHub. `git log --oneline -5`.
- Tests: **1,031 passed, 0 failed** at `b52247318`, without Studio: `FFP_GAME=D:/FlyFightPaper python D:\FlyFightSteam\tools\run_tests.py`.
  Syntax check for a client file: `D:/FlyFightSteam/tools/luau/bin/luau-compile.exe --null <file>`.
- **Nothing here has been checked in a Play by me.** Everything was seen in Studio's editor through the preview tool
  (`.planning/hangar-look/edit-preview.lua`). Alan played early versions himself.
- Studio First Fold, **unsaved**: the 12 numbered hangars are 95 long (as the town data now says); `Assets.HangarBoards`
  (three free board models); `ServerStorage.ClaudePreview` (**remove before any save**). Rojo: stopped; start it and press
  Connect in the plugin's window (docs/workshop/testing.md). Nothing saved, uploaded or published.
- `docs/plan/STEAM-PLAN.md` has another lane's commits in between; not mine.
- Cost: Astra 6.3 on high, four jobs (mechanic 13 min, wear, workshop about 25 min, first three concept pictures on the
  default model), all on Alan's ChatGPT plan; no Claude helpers; no Play started by me. Primary context about 62%.

## NEXT ACTION + PLAN
1. **Recreate the hangar interior with Astra in the Roblox project.** Start it in `D:\FlyFightPaper` with Studio access so it
   builds, looks and corrects in the real hangar. Alan likes the design ("I think it looks good. The walls and whatnot.
   It's like a little workshop"); what he refused is the method (blind, from Blender renders). Keep what works; let Astra
   judge in the game: wall material (I swapped its Cardboard for SmoothPlastic: Cardboard goes olive-brown in the game's
   light), words on the boards (Astra wants the long goal on two lines and bigger page lettering), the bare cork in a bot's
   hangar, the mechanic's place and sign, tablets.
2. **The desk camera (open, Alan has not answered):** Astra proposes a 79° lens with the camera 22.4 behind the plane (a
   tablet: 85°, 20.75, turned 6° right); the plane gets about 6% smaller. The game still has 72° and 24, where the
   mechanic's wrench and the tote are cut off at the screen's edges. Settle it in the real game with Astra, then ask Alan
   with a picture. It also touches the launch throw, which starts from `ChaseCamera.VIEW`.
3. **A Play check, Alan's go or his own Play:** launch; the throw's giant hand between the new walls; landing in the
   longer hangar; tapping the mechanic; looking around (PC, phone drag, controller); two players seeing each other's
   goals (RBXHitman17); frame rate with 12 furnished hangars (about 300 parts each).
4. Then, from the plan: the Pit stop button goes; the first minutes redone around the mechanic (after the first fight
   everything dims except him: "click me to see your plane"); the four small shared hangars; the repair line in the
   sheet; a place save (his go). After that: Rewards and the fused Invite/friends button, his look, live checks.
- **Stop rule:** no design rounds without Alan seeing the real game; one Astra pass in Studio, then his look.

**Holds, his explicit go each:** uploads, place saves, publish, the live testers' list, the shop and prices, taking the
screen while he is at the PC (a Play counts), new mechanics or numbers he hasn't asked for. Never press a Robux button.

## DECISIONS & WHY (this session; his words are in the decision page)
- **The hangar overhaul is agreed:** a workshop built inside a longer hangar, walls only "a little" closer (a narrower
  hangar alone he refused: "we need like 40" studs). Looking around supplies the extra wall.
- **Who does what:** Astra does the visual design; Claude the back end. Corrected at the end: Astra must work in the game.
- **A toy mechanic replaces the Pit stop button** (his idea): a wooden peg doll from Roblox parts ("we don't want to
  upload any more things"), aged like a chewed old toy, beside the loadout board on its right, sign at his waist.
- **Every hangar's things are real for everyone.** My picks, for his review: others see your three goals and your plane's
  bars under your display name (the server doesn't know a plane's name); only your own mechanic waves and has a sign.
- **Hangars 25 studs longer, camera inside:** the plane parks at the old middle again (`hangar_back_studs` 69); the
  cut-off-back copy is gone. Only the 12 numbered hangars; the 4 small blank ones (shared landing desks) are untouched.
- **Why not narrower or a lens trick:** how big a thing on a side wall looks is set only by how far the wall is from the
  middle; a wider lens gains about 7 studs. Worked through in the plan, Part 1b.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; Roblox parts, no uploads; hand-made look; plan before building; Alan does the Play checks when he is here.

## CARRY NOTES / GOTCHAS
- **Astra in Studio:** Codex starts its own Studio link and can take ours ([[codex-steals-studio-link]]); the FlightTest
  window is Codex's own copy. Decide which Studio Astra builds in before starting it, and have it write into
  `src/client/HangarWalls.luau`'s `workshop()` / `mechanic()` (the game builds from code; nothing is stored in the place).
- How Astra was started (works): `codex exec --skip-git-repo-check -m gpt-6.3-astra -c model_reasoning_effort=high -C FOLDER -i picture.jpg - < start.txt`,
  in the background. It leaves `_work` / `.preview-deps` folders (tens of MB): delete them, never commit them.
- **Half-done, set aside since the morning:** `.planning/hangar-look/pitstop-wiggle-repair.patch`. The wiggle is replaced
  by the mechanic's wave; only its repair line ("Repair leaves N max health") is still wanted.
- `HangarWalls.luau` is about 950 lines with Astra's two functions inside `do` blocks; split it when it next changes shape.
- Edit preview: only `HangarWalls` runs fresh; other changed modules keep their old copy until Studio restarts. The
  mechanic's wave leaves one harmless Heartbeat per preview run in the editor.
- `state/STATE.md` is over its 60-line rule (it was before): trim at the next rewrite.
- A bot's cork board says "Today's goals" with nothing under it.

## WHAT SHIPPED / OTHER QUEUED
- `af4d68c48` boards built like the picked picture · `b4fc32c46` boards flat on the walls · `be06d40ac` plane 10 further back
- `99f69a493` handoff (17:01) · `4d102d9f8` overhaul plan · `cc8e895b0` three mechanic concept pictures
- `8e54c7f6a` my first mechanic (refused) · `d3504571c` Astra's mechanic · `b1e940e9e` Astra's mechanic in the code, plan Part 1b
- `668817719` hangars 25 longer, camera inside, furniture kept · `374bed1a3` Astra's aged mechanic (hand-over)
- `76cfa5adb` every pilot's hangar furnished for everyone, aged mechanic and motion · `781a8753d` looking around
- `c1fcde7fc` Astra's workshop (hand-over) · `b52247318` the workshop built in each hangar
- This handoff's commit: his last ruling, the preview tool's current code.
- Queued: the plan's remaining parts (above), then the rest of the beta list.

## KNOWLEDGE UPDATED
- Plan: `docs/plan/DESK-HANGAR-OVERHAUL-PLAN.md` (new today; status line current; Part 1b = what was agreed).
- Decision: hangar page: every ruling of the day in his words, the last one about Astra working in the game.
- Systems: desks and service (`HangarWalls` row rewritten to current truth), flight (`ChaseCamera`: looking around).
- STATE: the hangar paragraph. Lessons: none new since the 17:01 handoff. Memory: astra-makes-the-models (rewritten),
  no-more-uploads-roblox-parts (new), hangar-things-are-real-parts (17:01). Checker: docs OK (467 pages).

## POINTERS
- Pictures: `.planning/hangar-look/` `workshop-design-vs-built.jpg` (latest), `look-around-left-right.jpg`,
  `everyone-sees-hangars.jpg`, `longer-hangar-camera-inside.jpg`; `workshop/view-top.png` (Astra's floor plan).
- Room, measured (studs; z ahead of the parked plane): tunnel half-width 53.5, back wall z -35, mouth z +60; plane 2.8
  above the box's floor; desk camera 24 behind, 8 above the plane, lens 72; 16:9 sees a side wall from z +17.5.
- Server data added today: each plane's `Desk` attribute (its pilot's own desk); each player's `HangarGoals` attribute.

## AAR
- Planned: boards OK'd in a Play, landing, tests. Actual: his Play of the boards turned into a full hangar overhaul, agreed
  and mostly built in one day, but all of it seen in the editor only.
- What went wrong, twice: I built the mechanic myself (refused), then sent Astra off to work blind from renders (refused).
  Both are the same miss: visual work belongs to Astra, in the real game. Now in memory.
- Cost check: the editor preview kept Plays at zero and each look cheap; Astra's blind workshop pass cost it about 25
  minutes of renders that the real game would have made unnecessary.
