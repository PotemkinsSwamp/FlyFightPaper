# HANDOFF — 2026-12-04 — Fold cam box built to Alan's notes; phone desk fixes; match tips and blurry phone HUD art next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/FoldCam.luau, src/client/FlightHUD.luau, src/client/DeskHangar.luau, src/client/MenuController.luau, src/client/Hangar.luau, src/client/MissionsScreen.luau, src/client/FriendsTag.luau, src/client/NameLine.luau, src/first/UIAssets.luau, config/looks.json, .planning/first-minutes/fold-cards, docs
**Time:** 2026-12-04 03:45 -05:00

★ START HERE: Goal: Roblox's charts, starting with a new player's first minutes. Alan's latest note (phone view, screenshot in chat): **match tips** must scale, never collide with other UI, and once flying never cover the view (at the desk they may); today the tip is too big and sits over the desk's photo/stat sheet. Also on phones the **match strip's paper looks blurry** ("all assets must be sharp, high resolution, always"). Fix both, push to Studio, check on the phone view and 1080p on screenshots. Done = Alan's look on his phone view.

> Read on demand: CLAUDE.md → AGENTS.md → state/STATE.md → this file. Previous: [fold cam cards](handoff-2026-12-04-beta-lane-fold-cam-cards-printed-pictures.md). Memories: studio-play-is-shared, alan-does-play-checks, text-fits-its-box, paper-fits-its-content, overlays-catch-taps, in-game-menus-match-main-menus, look-at-textures-before-upload.

## STATE (verify before acting)
- HEAD `e279fc366` + this handoff's commit on main, pushed by the hook's mirror. Confirm `git rev-parse --short HEAD`, `git status -sb`.
- **Studio is NOT up to date with `e279fc366`** (Alan was in Play): push `src/client/FlightHUD.luau` with `python tools/studio_push.py a149abd1-e902-42ce-ad32-024b05b5a725 src/client/FlightHUD.luau "game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.FlightHUD"` once Studio is in Edit. Everything else is in the place. Place **not saved** (Alan's go).
- Studio's Device Simulator is on Alan's iPhone (he switches it himself); `DevMute` cleared. Chum-a-Chum Studio: not ours, never touch.
- Tests: full suite still not run in Play (`require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`, his go).
- Cost this session: 3 sessions started on his asks (dev menu, weapon pictures; both done, idle), 5 Codex picture jobs (~155k Codex tokens, ChatGPT plan), 1 Sonnet reviewer (126k), 6 uploads (all Approved), Studio Play ~25 min in short runs on his go; primary context ~55%.

## NEXT ACTION + PLAN
1. **Match tips** (`src/client/MatchTips.luau`: sticky note 600x212 at y 130, `ScreenFit.inColumn(note, 5, true)`): scale to the screen, never overlap other UI (desk photo/stats, strip, kill feed, Menu), and while flying keep out of the view. Check on phone view + 1080p screenshots, desk and flying.
2. **Blurry strip paper on phones** (`UIArt.hud.notebook`, 984x124 file, sharp itself): find why a phone draws it soft (suspect: Loading's kept-drawn preload sizes, "a phone fetches a picture only as sharp as it's drawn", `src/client/Loading.luau`); fix the cause for every HUD picture, no quality cuts.
3. Push FlightHUD (above); Alan taps the phone **Menu** scrap and the floating **Missions X** (Studio MCP clicks can't reach the top-bar band, lessons.md).
4. **Untaped Missions sheet**: `assets/ui/hangarshelf/ready/stats-wide-untaped.png` made (preview sent); upload on his go, add `hangarShelf.statsWideUntaped` to UIAssets (code already falls back to the taped one).
5. **Hangar buttons**: Paper Buy and Robux Unlock now side by side for weapons and skins/trails (placeholder prices; looks have no direct sale, server `buyLook` says "find it in chests"); needs a screenshot of the Customize bottom row first.
6. Then piece 6c the first fold (100 Paper gift), piece 7 end-of-first-match screens.
- **Holds (his go, each):** uploads (preview first); place saves; publish (he does it); new mechanics or numbers; changing an approved look; Studio Play while he's working; mouse nudge only for a picture; no screen control; going public.

## DECISIONS & WHY (this session)
- Fold cam: printed cards (41, OK'd; Comic Book recut with its POW/ZAP), **charcoal plates** (his pick over kraft/walnut), prints packed at the box's own size (15 a sheet) because the first packing blurred them; cards **row at the bottom on PC, column at the left on phones** (side on PC "you don't notice it"); Buy strip on every card's corner opens the Hangar on it (`Menu.show(..., part)`), Back there returns to the game; "Yours"/"Level N" plate instead when owned; card words end above the strip and shrink. Rank in front of the name; "Tap to refold" paper darkens light→deep green over the 4 s wait (deeper than Buy's green). Only match strip + kill feed over the shot.
- Trail "Mini Paper Planes" → **Mini Planes** (his ask).
- Phones: Missions opens the sheet floating over the game (no room for the drop-down); Menu is the friends-tag scrap in yellow (a strip that narrow would squash). Desk service strips at the bottom on PC too (his ask).
- Mine, his to reverse: Dev button overlaps Customize's corner (dev-only, left).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; the memories above; design-theory skill before any screen; Studio Play only with his go while he works.

## CARRY NOTES / GOTCHAS
- `user_mouse_input` with `instance_path` aims wrong for anything in the top bar (AbsolutePosition is below the inset); MCP clicks can't reach it at all.
- A phone `Hit` tap area takes taps: a button's action must be its PaperUI callback (the Menu bug).
- Loading's KeepDrawnPlay (~25 pictures at 99% clear, top-left) stack into a faint shape; hidden during the fold cam and winners' scene. If Alan sees it elsewhere, hide there too.
- `fold-cards/refs/` and `shots/` untracked: delete when convenient. `src/server/FlightService.luau` + `fd3023d37` (rams) are another session's work.

## WHAT SHIPPED / OTHER QUEUED
- df3ec39ef, ed71cff65, bf81b784d, b7a61b9be, 13b13a99e, cf0f9d6c9, 1036bf1e6, e0fd52379, b086ea39f, 19bd6e11b, 0df9c57e7, 17b1caf26, 5a2f8f266, 6e1a75998, c84b829bb, 6a6e22d11, 43030cce4, e279fc366 (this session); e6a30d0ef (dev menu session), ce671248d, 786c1845d, f93b5548a, 2dd80e520 (weapon pictures session).
- Queued: Missions redo ("boring", backlog); locked parts' Buy could offer 2x XP (backlog); plane mastery; weekly/surprise events; come-back reminders.

## KNOWLEDGE UPDATED
- docs/systems/tutorial.md (fold cam box), docs/systems/menus-and-hud.md (phones and desk), docs/decisions/2026-12-04-fold-cam-cards-printed-pictures.md (charcoal, uploads), docs/decisions/2026-11-16-first-skin-set.md (Mini Planes), docs/workshop/lessons.md (top-bar taps), state/STATE.md. Checker: OK (318 pages).

## POINTERS
- `.planning/first-minutes/fold-cards/cards.py` (`pack`, `plates`), `src/client/FoldCam.luau` (`place`, `buy`, `printed`), `src/client/MatchTips.luau`, `src/client/Loading.luau`.
