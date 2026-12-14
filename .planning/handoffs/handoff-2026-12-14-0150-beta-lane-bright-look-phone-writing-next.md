# HANDOFF — 2026-12-14 — Bright match look published; phone fixes in; next: phone writing, loading clean-up, then phone aim assist

**Labels:** kind=ui+product · lane=beta-lane · branch=main · issues=none · areas=src/client/PaperUI.luau, src/client/Loading.luau, src/client/Audio.luau, src/client/RoomLook.luau, docs/systems, docs/decisions, docs/playtests, docs/world/classroom.md, state/STATE.md
**Time:** 2026-12-14 01:50 -05:00

★ START HERE: Goal: the game reads and plays well on phones. Opening action: make the four phone writings bigger
(Emotes screen 7-8 points, the desk's stats card in a match 8, the main menu's "Planes downed" 10, the Gift Calendar's
prizes 11) to about the skin names' size (14; a little smaller is OK), with nothing overlapping or off its paper.
Done when each is measured at iPhone size and shown to Alan beside the old one. Then the loading clean-up, then
research and a how-it-works note for phone aim assist (his words in the decision note).

> Read on demand: AGENTS.md → this file; `docs/decisions/2026-12-14-phone-writing-loading-then-aim-assist.md` (his
> words, the order); `docs/workshop/lessons.md` ("Clicking a phone-size screen", "Comparing two looks by numbers").
> Memories: pop-ups-fit-the-screen-no-scroll, text-fits-its-box, paper-fits-its-content, plan-before-building-features,
> alan-does-play-checks, mute-studio-tests, design-theory skill before showing a screen.

## STATE (verify before acting)
- HEAD = this handoff's commit on main (after `493aa9ba4`); the commit hook copies to GitHub. Confirm: `git rev-parse --short HEAD`.
- Tests: 949 at `10d473331`, not re-run (only client look/loading code changed). Re-run on the Server in Play:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- **Alan saved AND published the place himself (2026-12-14, after "Good now")** with the bright look and this
  session's fixes (Rojo had synced them). Version number not recorded; check the place's history if needed.
- Studio "FlyFightPaper(First Fold)": Edit, Rojo serve on port 34872 connected; DevMute off; Studio's device was
  last on Studio's own pane (Alan switched it back from iPhone). Other Studios open: DubBattle, Chum-a-Chum and two
  Codex FlightTest copies (one in Play) plus a Codex job: the PC is busy, so no frame-rate numbers are trustworthy now.
- Cost this session: no helpers, no Codex; ~5 web searches; ~70 Studio calls and captures; primary context ~55% at handoff.

## NEXT ACTION + PLAN (his order, 2026-12-14)
1. **Phone writing, all four** (above). Measure at iPhone 17 Pro (Device Simulator; Alan picks the device in Studio's
   device list: ask him for that one click). Text sizes in GUI points: `TextSize` × the sheet's UIScale chain.
2. **Skins load last, or when opened** (his words in the decision note: NOT "only on open"). Check first: `Hangar.warmSkins`
   already starts only after `Loading.finished` and a click already loads its skin at once, so this may already hold;
   if so, tell him so plainly. If anything else should outrank it (the sounds' preload now waits for the same signal),
   order it after them.
3. **Remove the four Creator Store models** from the Workspace (HorseDragoon, meme toy, ungroup pibble, Model): his go
   given 2026-12-14. The removal needs a place save afterwards: his go.
4. **Phone aim assist (the next big item).** Research how others do it (Wings Fight first: a strong guide that holds
   you on a plane you are trying to follow and lets go when you aren't; never a lock-on). A touch aim help already
   exists (STATE "Touch": cone 6 fading from 3, to 800 studs, slowdown 0.65 within 8°; `FlightController`; earlier
   `docs/plan/PHONE-AIM-OPTIONS.md`): start from it. How-it-works note with numbers to Alan before code
   (plan-before-building-features); bots are the balance test.
5. Still owed: 12-plane frame rate with the bright look (when the PC is quiet); the 17 files Roblox reports "being
   generated" at join (performance page); the 1.6 s freeze; the `DailyGift` string id.
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- Gift Calendar floating on his phone = its pictures arrived late (last in the load line; the screen gave up after
  0.5 s). Fixed twice: its 4 files load with the main menu; any late screen steps out (overlays switch their layer off,
  menu still usable) until its pictures are in or refused, 30 s at most (`PaperUI.LATE`).
- `Audio` preloaded ~100 sounds by id text: Roblox fetched them as pictures and failed each 3x every join; now Sounds,
  after the join's load.
- The bright look: Realistic style kept (shadows, bump, shine need it); light retuned by measurement against the old
  look; then highlights pulled down (sun 2.1, exposure 0.3, specular 0.5, bloom 0.3 over 2.0). Known, kept by him: the
  shiny desks hide the wood grain, so the hangar runway reads paler than the old orange wood.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and holds; mute my Plays; never stop Alan's Play (he plays in the same Studio); no quality cuts.

## CARRY NOTES / GOTCHAS
- A "You have a chest waiting!" note pops over the menu in Studio and catches clicks: hide `RewardNotice.Cover` first.
- Clicks at Studio's own pane size land at GUI coordinates as-is (Play button at 1088,329 at 2177x812).
- Bots' smoke can fog a held camera shot for seconds; retake.

## WHAT SHIPPED / OTHER QUEUED
- `22e414498` Screens wait for their pictures on slow phones instead of showing words with no paper (Gift Calendar)
- `f8f3c0aeb` Gift Calendar loads with the main menu; sounds preload properly after the join (no more failed requests)
- `6c55b4d9f` STATE: phone check and loading fixes
- `493aa9ba4` Match look as bright and warm as the old look, light surfaces no longer glare
- (this handoff's commit) Whites toned down record, docs check-up, decision note, STATE, handoff
- Queued: `docs/plan/BETA-ROADMAP.md` section 1b; darkness baked into building textures (his list).

## KNOWLEDGE UPDATED
- `docs/systems/menus-and-hud.md` (Never half-built: the slow-phone wait); `docs/systems/performance.md` (calendar in
  the menu group, sounds, ~2,000 files a join); `docs/world/classroom.md` (bright look, published);
  `docs/decisions/2026-12-13-backlog-trim-and-graphics.md` (bright look, whites); new decision
  `2026-12-14-phone-writing-loading-then-aim-assist.md` + README; new playtest `2026-12-14-phone-check-and-bright-look.md`
  + README; `docs/workshop/lessons.md` (sound preload as text fails; comparing looks by numbers). Checker: at commit.

## POINTERS
- `src/client/PaperUI.luau` (`fetch`, `HOLD`, `LATE`); `src/client/Loading.luau` (`MENU`, `LATER`); `src/client/RoomLook.luau` (MATCH, EFFECTS).
- Pictures: `.planning/match-look/old-vs-bright.jpg`, `old-vs-bright-2.jpg`. His phone pictures: `C:\Users\gutie\.claude\uploads\c935e219-4a4a-4b9b-b29f-63e8b6392014\`.
