# HANDOFF — 2026-11-29 — The Rewards screens are done on phone and PC (Alan: "ok I think thats done now"); next, a full analysis toward release

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client/PickOne.luau, src/client/TreasureMap.luau, src/client/MenuBoard.luau, src/client/MenuController.luau, src/client/DeskHangar.luau, src/client/DevTools.luau, src/client/Audio.luau, src/client/ChestOpening.luau, src/first/UIAssets.luau, assets/ui/playtime, .planning/playtime, docs/decisions, docs/playtests, docs/systems, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-11-29 01:39 -05:00

★ START HERE: Alan wants a **full analysis toward release**: what the game has today, what it lacks that would really get players hooked, set beside the other dogfight game that is popular on Roblox right now. Open by asking him which game he means (he did not name it), then study it and ours and give him one plain-English analysis with the gaps ranked by how much they would hook players. Done when Alan has read it and picked what to build. Nothing is built from it before his pick.

> Read on demand: AGENTS.md → this file → `docs/vision/VISION.md` and `docs/plan/MILESTONES.md` (what the game is meant to be and where it stands) → `state/STATE.md`. Skills: `player-psychology` (why players come back, buy, share; its folder `.claude/skills/player-psychology/` is another session's and still untracked: use it, don't commit it), `design-theory` for anything shown. Memories: plan-before-building-features, prices-need-other-games-first, beta-feels-finished, familiar-roblox-layouts, explain-plans-in-text, look-up-roblox-ui-steps.

## STATE (verify before acting — state drifts between sessions)
- HEAD is this handoff's commit on `main` (code at `454864790`), pushed (the hook copies each commit to GitHub). Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 810 of 810 pass (54 suites), run in my muted Play 2026-11-29 after the Collect all change and the phone work; client-only changes since (sounds, music dip, floating map). Re-run in Play, server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` (DevMute on first, off after). Docs: `python tools/check_docs.py` OK (275 pages).
- Studio: Edit, Rojo serving, no preview pieces left in StarterGui, device emulation off, `DevMute` cleared. Client folder has 70 children = 69 files + `emotes` on disk.
- Cost this session: 2 reviewer passes (about 130,000 and 111,000 Claude tokens, 2 min and under 1 min); 1 Play run of mine (about 4 min, Alan's go); 4 free uploads (the cut-out map tiles); no Codex jobs; one free Python package (scipy). Primary context about 45% at handoff.

## NEXT ACTION + PLAN
1. The release analysis (START HERE). Check: Alan has the written analysis and has chosen. The method is yours; keep it cheap and tell him the cost. Compare what players do in their first five minutes, what brings them back the next day, what they buy and show off; our own facts come from the docs and the game, the other game's from playing or watching it and its store page.
2. Then whatever he picks, through the usual plan-first note (new mechanics and numbers need his OK before code).
- HOLDS (his explicit go, each): place saves (including a fresh local copy), publish (he does it), generator calls other than Codex pictures (price first), any new mechanic or number, any change to an approved concept look, any Studio Play run while he works. No desktop control while he is at the PC. Uploads for the playtime screens: yes after my safety look.
- Stop rule: one analysis, one round of his questions; no second research pass unless he asks.

## DECISIONS & WHY (this session)
All in `docs/decisions/2026-11-28-treasure-map-moves.md` ("After trying it" onward and "At the desk"); the ones that look odd without context:
- **Phone main menu:** Shop, Missions, Emotes, Rewards are one column of big strips and the photo is hidden, on phone-size screens only ("yes, build it only for mobile").
- **The "?" on "Pick one!" is a small taped sticky note** up and right of the wheel (the game's own sticky-note art). Two earlier tries failed: a cream disc on the coins (bad spot, too loud), a drawn grey ring (did not match the painted pieces).
- **The line above Play** is cleared when you come back to the main menu from another screen; inside shop, missions and hangar the reply line still shows.
- **Chest sounds are Alan's picks by ear:** lid 2, coins 3, and for the rattle wood knock 1 plus metal 1 played once per lid bump (a long rattle recording was out of sync). The lid plays from 0.55 s at volume 4 because its recording is very quiet (measured).
- **Music dips to a tenth** under "Pick one!" and every chest opening and comes back after (`Audio.quiet(name, on)`; gift and unlock moments use it too). The map's quick stamps and stars do not dip it (my call).
- **Rewards at the desk shows only the map** over the live game: no board, no dimming, no tape. The sheet is a cut-out of the same picture (`.planning/playtime/cut_sheet.py`), since the original has cork and tape painted in. "Pick one!" over it still dims; taps beside the map reach the desk's buttons (my calls).
- **Desk strips on a phone** are 148 sheet pixels apart (they were 100, and each tap box covered the next).

## CONSTRAINTS / PRINCIPLES
AGENTS.md (hard limits, docs rules, model router). Memories that bit this session: ask-what-his-problem-is, load-first-reuse-art, hand-made-not-generic-roblox, visual-qa-before-showing, audio-picks-links-and-studio (now with: measure loudness first, one hit per movement, keep candidates until he picks), alan-does-play-checks, mute-studio-tests, playtest-notes-before-handoff.

## CARRY NOTES / GOTCHAS
- Alan's closing word covered the session as a whole. Not named one by one by him: the desk's strips at phone size (the missions list now starts 96 pixels lower there and shows less at once), the line above Play clearing, Collect all's stamps, the pencil tip, Open now.
- The floating map and the final sound cleanup were compile-checked and pictured in Edit, not run by me in Play; he played after them and called it done.
- **Dev: open chest** (F8, Studio only) stays: it opens the chest from any menu screen; a prize is real only if the map's chest is ready.
- A metal hinge squeak ("Metal Hinge Open Locker Series Of Squeaks 1", 9116646197) was found for the latch but never measured or tried.
- Clean up Studio previews by exact name: a pattern once removed `HangarTrailPreview` and the menu would not load (lessons.md).
- `require` in Edit caches modules for the Studio session: a rebuilt preview can show old ids (UIAssets did); set them by hand for the picture.
- New uploads draw blank for a few minutes while Roblox reviews them.
- `.claude/skills/player-psychology/` and many `.planning/` pictures and videos are untracked files of other sessions: leave them.

## WHAT SHIPPED / OTHER QUEUED
Shipped (all on `main`, pushed):
- `8da8ed709` Main menu on a phone: four finger-sized strips in a column
- `46740cee6` Phones: a bigger ? on Pick one!, finger-sized tap areas on it and both X buttons
- `7eb4a3e13` The ? as a pencil mark; a chest's reply no longer stays above Play
- `ad67a35b0` The ? is a small taped sticky note
- `ee053e949` Alan: the sticky-note ? is fine
- `e0dfee137` Chest opening: sound candidates and Dev: open chest
- `ad6536d7e` Chest opening sounds: lid 2, coins 3
- `a3760fe48` Chest rattle: three wood candidates
- `448c1d628` Desk on a phone: strips spaced; 810 tests pass
- `97988df67` Lid loud enough and starting at its knock; loud rattles (measured)
- `07828b515` Rattle: a wood knock on each lid bump
- `e78790f71` Dev: open chest steps through six rattles
- `0212aacfb` Music dims under Pick one! and every chest opening
- `60f8283e9` Knock 1 with a metal latch clink, three to choose from
- `17bd901d8` Rattle settled: knock 1 with metal 1
- `94bf6e93b` Rewards at the desk shows only the map over the live game
- `454864790` Lesson: clean up Studio previews by exact name
Queued, not started: the release analysis (next); everything under "Now: finish the game for the beta" in `state/STATE.md`.

## KNOWLEDGE UPDATED
- `docs/decisions/2026-11-28-treasure-map-moves.md`: phone strips, the "?", the line above Play, the chest's sounds, the music dip, the map at the desk.
- `docs/playtests/2026-11-28-treasure-map-in-studio.md`: real phone sizes, my Play run (tests, desk strips, "Pick one!" at phone size), Alan's closing word.
- `docs/systems/menus-and-hud.md` (phone menu, the reply line), `docs/systems/sound-and-effects.md` (the music dip and `Audio.quiet`), `docs/systems/economy-and-shop.md` (the floating map).
- `docs/workshop/lessons.md`: sizes are already points; a menu picture at phone size with no Play run; measure a sound before offering it; clean up previews by exact name.
- `state/STATE.md`: rewritten top line for 2026-11-29, 60 lines. Checker: OK.

## POINTERS
- Pictures: `.planning/playtime/phone-main-menu-big-strips.jpg`, `pick-one-question-note.jpg`, `desk-phone-strips-before-after.jpg`, `map-floating-at-the-desk.jpg`.
- Code: `src/client/Audio.luau` (chest sounds, `start`, `Audio.quiet`), `PickOne.luau`, `TreasureMap.luau` (`float`), `MenuController.luau` (`home`, `render`), `DeskHangar.luau`, `DevTools.luau`.
- For the analysis: `docs/vision/VISION.md`, `docs/plan/MILESTONES.md`, `docs/HOME.md` (map of every doc), `docs/systems/`, `docs/research/`.
