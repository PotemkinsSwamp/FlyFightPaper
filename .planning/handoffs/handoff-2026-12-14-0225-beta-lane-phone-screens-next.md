# HANDOFF — 2026-12-14 — Phone writing grown, skins last, aim guide note written; next: phone screens (desk names, overlap, Settings booklet)

**Labels:** kind=ui+product · lane=beta-lane · branch=main · issues=none · areas=src/client/DeskHangar.luau, src/client/DailyGiftScreen.luau, src/client/ProfileCard.luau, src/client/EmoteShop.luau, src/client/Audio.luau, src/client/Hangar.luau, docs/plan, docs/decisions, docs/playtests, docs/systems, state/STATE.md
**Time:** 2026-12-14 02:25 -05:00

★ START HERE: Goal: the game reads and fits on phones. Alan's order: phone screens first. Opening action: get Alan's
phone screenshot of the overlap (and ask whether his phone ran today's change: it was not published by me), then make
the desk's loadout names (6 points) and preset names (smaller, six of them) readable on a phone, and remove every
overlap on phone screens by scaling pieces to fit (LAUNCH and the "Safe in the hangar" note can be smaller). Done when
each phone screen is measured at iPhone 17 Pro AND a small phone (e.g. Galaxy A06) with nothing overlapping or off its
paper, shown to Alan beside the old one.

> Read on demand: AGENTS.md → this file; `docs/decisions/2026-12-14-phone-check-two-and-before-beta-fixes.md` (his
> words and order); `docs/workshop/lessons.md` (last four lines: measuring phone writing, Kalam's bold step, the shared
> stroke, the Emotes X). Memories: pop-ups-fit-the-screen-no-scroll, text-fits-its-box, paper-fits-its-content,
> look-before-explaining, ask-what-his-problem-is, mute-studio-tests, play-runs-to-check-are-authorized; design-theory
> skill before showing a screen.

## STATE (verify before acting)
- HEAD = this handoff's commit on main (after `e49bcb3be`); the commit hook copies to GitHub (`main` has no upstream;
  "github: pushed" is the push). Confirm: `git rev-parse --short HEAD`.
- Tests: 949 at `10d473331`, not re-run (client UI code changed only; `AimHelp` untouched). Re-run on the Server in Play:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": Edit, Rojo connected (port 34872), DevMute off, Device Simulator back to default
  (scaling mode ScaleToPhysicalSize). **Four Creator Store models removed from Workspace, NOT saved** (Ctrl+Z restores;
  saving needs Alan's go). Nothing published this session.
- Cost this session: 1 web-fetch helper (~49k tokens), 4 web searches, ~90 Studio calls, 5 Play runs; no Codex, no
  uploads. Primary context ~45% at handoff.

## NEXT ACTION + PLAN (Alan's order, 2026-12-14)
1. **Phone screens** (START HERE): desk loadout/preset names readable; no overlap anywhere on phones (look at every
   screen at two phone sizes, starting from his screenshot); **Settings as a booklet with pages** (his idea: settings
   sit off the paper on a phone). The phone writing rule: about the skin names' 14 points, a little smaller is OK.
2. **Phone aim guide**: note written, Alan's OK on its numbers NOT yet given
   ([plan](../../docs/plan/PHONE-AIM-GUIDE-PLAN.md): follow 70%, pull 2.5x gap/s capped 15 deg/s, only while steering
   toward, 10 deg cone, 800 studs, Settings switch). Build only after his yes.
3. **Before the beta**: Paper Pellet tracer lines show behind the plane (should only come forward from the straws;
   check the other weapons); no game sounds at the main menu.
4. Still owed: 12-plane frame rate with the bright look (PC quiet); the 17 files "being generated" at join; the 1.6 s
   freeze; the `DailyGift` string id.
- **Open questions Alan didn't answer (ask once, early):** did his phone run today's change (did he publish)? Is
  "Folds" on phones OK? Go to save the place with the models removed?
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- "Planes downed" says **"Folds"** on phones only: at 14 points it can't fit its square; "fold" is the game's own word
  (tips, missions). My call, in STATE for review.
- Gift Calendar prizes on phones sit on **their own torn plate** (`torn9`, drawn with `piece`, not `plate`, so the
  PC's plate tilts don't shift): the painted plates are too small for 14-point words.
- Emotes' card names are **one size (36)** on phones: under 40 the crayon's bold weight drops, so a shrunk name looked
  lighter than its neighbours.
- Desk stats card on phones: a `StatsCard` frame with UIScale 1.5; the four strips moved down 170 to fit.
- Skins wait for `SoundsLoaded` (60 s cap) after `Loading.finished`; Play run: load 3.4 s, sounds 4.0 s, skins 4.4 s.
- Roblox's Aim Assist (template module, Nov 2025) turns the camera; our aim isn't the camera, so the guide goes in
  `AimHelp` instead (stated in the plan for Alan to reverse).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits and holds; mute my Plays; never stop Alan's Play; phone-only changes keep the PC as drawn
  (`PaperUI.phone`); no quality cuts.

## CARRY NOTES / GOTCHAS
- Device Simulator: clicks don't land as touches; click at PC size, then `SetDeviceAsync` from the Client; set
  `ActualResolution` for full-size captures (874x402).
- The Emotes page's X is unreachable at the PC pane size (under the top bar): stop Play to leave it.
- A "You have a chest waiting!" note pops after the calendar closes: hide `RewardNotice.Cover` again before clicking.
- Alan saw first-open loading of Emotes and the planner (~10 s blurry/half-missing): fine for now, his call.

## WHAT SHIPPED / OTHER QUEUED
- `6be916849` Phone writing as big as the skin names: desk stats card, menu card, Gift Calendar prizes, Emotes
- `0a12b400f` Skins warm up last, after the sounds; a click still loads its skin at once
- `292844e12` Phone aim guide: how-it-works note for Alan
- `e49bcb3be` Decision note: Alan's second phone check and two fixes before the beta
- (this handoff's commit) lessons, playtest note, STATE, decision order line, handoff
- Queued: `docs/plan/BETA-ROADMAP.md` section 1b.

## KNOWLEDGE UPDATED
- `docs/systems/menus-and-hud.md` (phone writing sizes, still-small desk names); `docs/systems/performance.md` (skins
  after sounds); new `docs/plan/PHONE-AIM-GUIDE-PLAN.md` + HOME; new decision
  `2026-12-14-phone-check-two-and-before-beta-fixes.md` + README; new playtest `2026-12-14-phone-check-two.md` + README;
  `docs/workshop/lessons.md` (four lessons); `state/STATE.md`. Checker: docs OK.

## POINTERS
- Pictures: `.planning/phone-writing/for-alan-1..4-*.jpg` (before/after), `old/` and `new/` captures.
- Code: `src/client/DeskHangar.luau` (StatsCard, phone strip positions), `src/client/PaperUI.luau` (`phone`, `fitWords`,
  `crayon`), `src/client/SettingsScreen.luau`, `src/client/DeskHangar.luau` (loadout and preset boards), `src/shared/AimHelp.luau`.
