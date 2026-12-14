# HANDOFF — 2026-12-14 — One match look done (shine, room reflections, lit hangars), uploaded and saved; next: a full mobile check and slow loads on low-storage phones

**Labels:** kind=ui+product · lane=beta-lane · branch=main · issues=none · areas=src/client/RoomLook.luau, tools/art/room_reflection.py, assets/room-reflection, docs/world/classroom.md, docs/decisions, docs/playtests, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-12-14 00:55 -05:00

★ START HERE: The match look is finished and saved (Alan: "it looks good"). Next goal: **a full mobile check** of every screen in Studio's phone view (Device Simulator) plus a real-phone question, and **what we can do about slow loads on phones low on storage**. Opening action: in the phone view, open the main menu with the Gift Calendar up (his real-phone picture shows its day numbers and prizes floating over Play/Hangar/Settings with no paper behind them) and find out why. Done when every screen fits on a phone with nothing floating or overlapping, Alan has seen the vignette fix in the phone view, and he has a plain answer on low-storage loading (what Roblox does, what other developers report, what we can change) with any fix built on his OK.

> Read on demand: AGENTS.md → this file; `docs/playtests/2026-12-14-shine-hangars-and-phone.md` (his words); `docs/workshop/lessons.md` (search "Clicking a phone-size screen", "ScreenInsets", "Room reflections"); `docs/systems/menus-and-hud.md` for the menus. Memories: pop-ups-fit-the-screen-no-scroll, text-fits-its-box, paper-fits-its-content, look-before-explaining, alan-does-play-checks, mute-studio-tests, load-first-reuse-art.

## STATE (verify before acting)
- HEAD = this handoff's commit on main (after `66ee27f2b`); the commit hook copies to GitHub (a plain `git push` says "no upstream": expected). Confirm: `git rev-parse --short HEAD`.
- Tests: 949 at `10d473331`, not re-run (client look code only). Re-run on the Server in Play: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" (place 132768925825316): Edit, **saved to Roblox as version 1896 (not published)** with all of tonight's work; Rojo serve running (PID from last night, port 34872) and connected; Studio's RoomLook == repo (15,605 bytes at save). New in the place: MaterialService "FFP Carton Gloss" (FFP Carton + the metal's flat roughness map 87488713775060).
- Six room pictures uploaded (ids in `RoomLook.ROOM_SKY`, records `assets/room-reflection/room<face>.json`), moderation "Reviewing" at upload time. Check they are approved before a publish.
- Spare copy `UpdateOne-Classroom-FlightTest.rbxlx` is open in Studio with my test lighting numbers (never saved; harmless; close without saving).
- Cost this session: no helpers, no Codex; 6 uploads; ~45 Studio captures; primary context ~45% at handoff.

## NEXT ACTION + PLAN
1. Mobile check (Studio Device Simulator, iPhone size; method in lessons "Clicking a phone-size screen"): Gift Calendar over the main menu first, then every menu, pop-up and the match HUD; compare against his two phone pictures (`C:\Users\gutie\.claude\uploads\c935e219-4a4a-4b9b-b29f-63e8b6392014\`). Fix what's broken; each fix checked on a screenshot.
2. Low-storage loading: research (Roblox docs, DevForum reports) what happens to Roblox's cache on a nearly full phone, then list what we control (what loads before the menu, picture sizes and counts; the loading screen rules in STATE "Phone loading"). Measure what the first screen pulls before proposing cuts. Plain-words answer to Alan; build only on his OK (no quality cuts: memory no-quality-cuts-for-fps).
3. Then (from the look work, not done): re-measure 12 planes for FPS with the shine (fresh join, chase view); "bigger lamps" (vents/hangars) only if Alan still wants them (hangar lamps are gone by his ruling).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- Roblox reflects only the Sky (tested: a shiny floor showed blue sky); last night's "indoor probes reflect the room" was wrong. Reflections are six pictures of the classroom from its middle used as the match's sky (client swap, menus keep the old sky); sky painted where the pictures look out the windows.
- Shine is client-side in `RoomLook` through `set()` (Dev Look stays an exact compare): toy Plastic → SmoothPlastic + 0.08; glossy-object buildings' carton → "FFP Carton Gloss"; panes 0.25; floor 0.2 and desks 0.15 as SmoothPlastic (WoodPlanks showed no shine).
- Desk hangars: Alan rejected a hard light line and then a spill light ("light pouring out"); his fix: the hangar casts no shadow, no hangar lamps.
- Vignette `ScreenInsets = None` (it stopped at the phone's safe area).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and holds; menus unchanged by the look; no-quality-cuts-for-fps; look at textures before upload; mute my Plays; never stop Alan's Play.

## CARRY NOTES / GOTCHAS
- The six pictures were captured from (180, 380, 180) with the classroom's match lighting and the ceiling glow on; to remake them: `tools/art/room_reflection.py` (frames and face map in lessons.md).
- A stand-in copy of the faces is still in Studio's install folder (`content/textures/ffpsky/`, unused now); delete it if tidying.
- Still owed from before: the 1.6 s freeze; the `DailyGift` string id; publish of everything since the time capsule.

## WHAT SHIPPED / OTHER QUEUED
- `753f05e13` No more window sun shafts in the match look
- `2b5c5a0b6` Shine in the match: glossy toys, polished floor and desks, window panes, all reflecting a picture of the room
- `0fa538716` Desk hangars: room light pours in at the mouth and fades inward, no hard line; whiter, softer hangar lamp
- `cf23ecddc` Desk hangars lit inside like the desk: no shadow from the hangar, no lamps, no glow at the mouth
- `e0e8c6ec1` Match vignette reaches the screen edge on phones (no lighter strip by the notch)
- `66ee27f2b` Room reflection uses the six uploaded pictures
- (this handoff's commit) Docs check-up, STATE, handoff
- Queued after: `docs/plan/BETA-ROADMAP.md` section 1b; darkness baked into building textures (Blender + uploads, his list).

## KNOWLEDGE UPDATED
- `docs/world/classroom.md`: Where it stands 2026-12-14 (saved, shine, lit hangars), Code row for `tools/art/room_reflection.py`.
- `docs/decisions/2026-12-13-backlog-trim-and-graphics.md`: shine/hangars/uploads rulings in his words; undo adds "FFP Carton Gloss".
- `docs/playtests/2026-12-14-shine-hangars-and-phone.md` (new) + README line. `docs/workshop/lessons.md`: wrong "room probes" entry rewritten (supersedes), room-picture sky with face map, hangar CastShadow, ScreenInsets None. `state/STATE.md`: match-look line. Checker: run at commit.

## POINTERS
- `src/client/RoomLook.luau` (ROOM_SKY, GLOSSY, shine, apply, vignette); `tools/art/room_reflection.py`; `assets/room-reflection/`.
- Pictures: `.planning/room-reflection/faces-sheet.jpg`, `hangar-before-after.jpg`.
