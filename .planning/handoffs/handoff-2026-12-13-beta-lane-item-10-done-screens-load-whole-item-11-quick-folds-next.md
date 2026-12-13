# HANDOFF — 2026-12-13 — Item 10 done, screens load whole, item 11 built three times; his quick-folds refold is next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/RefoldShow.luau, src/client/PaperUI.luau, src/client/Loading.luau, src/client/DeskHangar.luau, src/client/LaunchThrow.luau, src/client/UnlockMoment.luau, src/client/DevTools.luau, src/client/Bootstrap.client.luau, src/server/DeskService.luau, src/server/HangarService.luau, docs/systems, docs/decisions, docs/plan, docs/workshop
**Time:** 2026-12-13 00:04 -05:00

★ START HERE: The goal is a finished beta: the small agreed things on `docs/plan/BETA-ROADMAP.md` section 1b done one at a time, then saved and published on Alan's go. Open with item 11's last piece: build the refold as Alan described it and agreed ("looks good, build"): the old plane presses flat into an off-white sheet, the sheet folds itself into a dart in four quick folds, pops into the new plane, and the skin sweeps on. The five beats are in `docs/decisions/2026-12-13-refold-you-can-watch.md`. Done when Alan has watched it at his desk and said so. Then items 12, 13 and 14.

> Read on demand: AGENTS.md → this file; then the decision note above, `src/client/RefoldShow.luau` (what exists) and `docs/systems/desks-and-service.md` ("Every change to the plane on your desk"). Skill before any screen: `design-theory`. Memories: plan-before-building-features, effect-beats-before-building, watch-in-studio-not-films, dev-button-not-workspace-switch, mute-studio-tests, play-runs-to-check-are-authorized, look-before-explaining.

## STATE (verify before acting)
- HEAD `5901a0771` on main plus this handoff's commit; pushed by the hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 946 of 946 passed in Play at `b3876ad02`; the two commits after it changed one client file and docs. Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": in Edit, `DevMute` cleared, nothing of mine in the place. Rojo serve was syncing all session (new files too).
- **The published game still has the time capsule only.** Everything since is in Studio: not saved, not published.
- Cost: no agents; about 17 short muted Plays, five short recordings; no uploads. Primary's context at handoff: about 50%.

## NEXT ACTION + PLAN
1. **The quick-folds refold** (item 11). Proof: watched in Play by me, then Alan at his desk (change a skin in the Hangar and Save & fly; Dev > Room > "Refold show"). Agreed: one folding sequence for every plane, built from flat pieces in the game, no upload. If the folds look stiff, a Blender-made fold is the next step and needs his upload go.
2. **Items 12 and 13** (the kill feed marks your own rows; a crash right after a hit always credits the hitter), then **item 14** (the Prestige warning on Robux part purchases). Tell him in three plain lines what each is before building it; each needs his look before the next.
3. **Known bugs:** the Shark's fin through walls; the shake with slow planes.
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- **Item 10 (pop-ups pop in) is done**: "it looks good ... it does what it's supposed to", "apply it everywhere that it can be applied". One place (`PaperUI.popUp`), called by `PaperUI.screen` for dimmed pop-ups. Whole screens, the Gift Calendar, the report card and the tally help note are left out on purpose (reasons on the menus page).
- **He did not know what item 10 was**: "He kind of just jumped into building it." From item 11 on, each item gets a plain what-it-is and options first. Saved to the memory plan-before-building-features.
- **Loading, his new ask** ("you'll see the buttons on top of it, but you won't see the background"; "let's build both"): every screen's pictures now load behind the menu AND are drawn once, small and nearly see-through. Measured: a fetched picture that was never drawn still takes about 0.3 s to show; one drawn once shows in two frames. An early open waits up to 0.5 s (his go on the number) and arrives whole.
- **My first loading version held every open back half a second** (it judged by a label's `IsLoaded`, which is false for any freshly drawn label). Caught in the check, never committed. The rule is now by picture id.
- **Item 11, three builds.** His notes are quoted in the decision note. In short: every change at the desk folds, never an instant swap; it starts from the plane he left and only once the desk is on screen; the sheet is off-white card, no tape, not notebook paper.
- **The plane presses flat at wing height**, not on the hangar floor: from the desk's camera the note and LAUNCH cover everything lower. That was his "only a third of it shows".
- **LAUNCH is greyed, says "Folding..." and waits while the refold plays** (about 2 s added to changes that were instant). My call from "never an instant swap"; I asked twice and he did not answer either way.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; the holds above; one set of rules for every player. Design pass on enlarged crops before he sees a new screen piece.

## CARRY NOTES / GOTCHAS
- **Not seen in Play:** the pop on the pause menu's "Leave the match?" note and the Missions chest choice; the 3D part fade-in on shop cards, the backpack and the fold card; a paid refold after a real flight; a skin changed through the real Hangar screen (I set the menu flag by hand); "Taping..." and "Refilling..." on LAUNCH.
- **Watch for** a flicker of the new plane as the Hangar closes, before the old one takes its place (a few hundredths of a second in my simulated run).
- **The wing "built piece by piece"** he described was not reproduced, and he did not say which picture it was. The Hangar's big plane photo already swaps in whole and was not changed. Ask him to point at it.
- **Loading on a phone is not measured.** A phone fetches a picture only as sharp as it is drawn, so a first open there may be soft, then sharp. The background load now ends at 11.2 s in Studio (was 9.5); the loading screen itself is unchanged.
- Two pictures still load slowly however they are asked for: Roblox's log says it is still preparing them (the Settings "Back" strip, one chest picture).
- `DevScreen` "home" is the main menu; an unknown name hides every menu.
- Unchanged from the last handoff and still owed: his look at the box from the desk camera on PC; top half of the whole scoreboard or of your own team; the Noob Blade in flight; the cheeky line's wording; nine guns not fired in a real flight; the hangar's picture of the trail since the swirl change; did the welcome show once on his phone after the publish; the three shop-tied buttons.
- While Alan's own Play runs, the tool cannot reach Edit and a Play of mine would end his: say what was not run and ask him to stop it.
- STATE.md is at its 60-line limit.

## WHAT SHIPPED / OTHER QUEUED
- `ec0382771` Item 10: pop-ups pop in (94% to 101% to full size in a quarter second)
- `4d82353bf` Item 10 done: Alan's ok on the pop; the Leave note and the Missions chest choice pop too
- `02df6ef44` Screens no longer open half-built: every screen's pictures load and are drawn once behind the menu; an early open waits up to half a second and arrives whole
- `93a9594db` Item 11: the plane presses flat into a sheet and springs up during a refold; LAUNCH is greyed and says why while the desk is busy
- `b3876ad02` Item 11 after Alan's notes: every change at the desk is a refold (skins and swapped planes too), the sheet is notebook paper and shows whole, LAUNCH waits for it
- `226f98f8f` Item 11, Alan's second notes: the refold waits until you are back at the desk and starts from the plane you left; the sheet is plain off-white card
- `5901a0771` Decision: the refold you can watch (every change folds, off-white card, the quick-folds version agreed)
- Queued, needs his go: a place save and a publish of everything since the time capsule; the shop-tied buttons.

## KNOWLEDGE UPDATED
- `docs/systems/menus-and-hud.md` "Rules": pop-ups pop in (where, and what is left out); "Never half-built".
- `docs/systems/performance.md`: every screen's pictures load behind the menu and are drawn once; the Studio times.
- `docs/systems/desks-and-service.md`: every change to the plane on your desk is a refold you can watch; the greyed LAUNCH words; what was and was not seen; `RefoldShow.luau` in the Code table.
- `docs/decisions/2026-12-13-refold-you-can-watch.md` (new, listed in the README): his rulings in his words, the five agreed beats, my calls he can reverse.
- `docs/plan/BETA-ROADMAP.md` section 1b: item 10 struck with his words; item 11's state.
- `docs/workshop/lessons.md`: a fetched picture is not a ready picture; `IsLoaded` is per label; "being generated"; the desk camera's blind band; rays pass through the hangar; a Hangar change lands on the click; free swap before the first launch; recordings into one picture of frames.
- `state/STATE.md`: items 10 and 11, the loading work.
- Memory: `plan-before-building-features` (roadmap items too).
- Checker: `python tools/check_docs.py` OK (387 pages).

## POINTERS
- The refold: `src/client/RefoldShow.luau` (all of it: the spare copy, `pending`, the stages), `src/client/LaunchThrow.luau` (`planeCopy`, `Throw.show`), `src/client/DeskHangar.luau` (`BUSY`, the LAUNCH word), `src/client/Bootstrap.client.luau` (LAUNCH waits on `Refolding`), `src/server/DeskService.luau` (`Service`), `src/server/HangarService.luau` (`devRefold`), `src/client/PlaneLooks.luau` (how a skin goes on, part by part).
- Loading: `src/client/PaperUI.luau` (`warm`, `missing`, `fetch`, `popUp`, the handler in `screen`), `src/client/Loading.luau` (`LATER`, the worker's warm), `src/client/UnlockMoment.luau` (`view`'s `arrived`).
- Pictures: `.planning/item11-refold-strip.jpg` (the second build's frames: the notebook sheet, since replaced by card).
