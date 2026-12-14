# HANDOFF — 2026-12-14 — Settings is the blue binder (overlay), Alan: "works great"; one Boost-plate fault to find

**Labels:** kind=ui · lane=beta-lane · branch=main · issues=none · areas=src/client/SettingsScreen.luau, src/client/MenuController.luau, src/first/UIAssets.luau, docs/systems/menus-and-hud.md, docs/decisions, docs/workshop/lessons.md, state/STATE.md
**Time:** 2026-12-14 04:20 -05:00

★ START HERE: Goal: find why the PC Settings' Boost key plate once said "Boost" instead of "Shift" (Alan saw it in his
own Play: Settings > Controls on PC, the plate beside the word Boost read "Boost"; he clicked it, pressed Shift, it read
Shift; after a restart it was fine). Opening action: repeat his path several times (fresh Play, main menu > Settings,
and from the pause menu in a match) and read `Controls.PC.boostKey.Label.Text` and its crayon copies the moment the
screen shows. Done when the cause is found and fixed (or it's proven unreachable and Alan is told plainly), checked in
Play. Then the phone aim guide (his OK on its numbers first), Paper Pellet tracers behind the plane, no game sounds at
the main menu.

> Read on demand: AGENTS.md → this file; `docs/decisions/2026-12-14-settings-blue-binder-overlay.md`; the Settings
> paragraph in `docs/systems/menus-and-hud.md`; last lines of `docs/workshop/lessons.md`. Memories:
> ask-what-his-problem-is, visual-qa-before-showing, match-the-approved-concept, play-runs-to-check-are-authorized,
> mute-studio-tests.

## STATE (verify before acting)
- HEAD = this handoff's commit on main; the commit hook copies to GitHub ("github: pushed"; once it raced the marketing
  session and failed: rerun `python tools/push_github.py`, then `git push -q origin github-snapshot:refs/heads/main`).
- Tests: 949 at `10d473331`, not re-run (client UI only). Re-run on the Server in Play:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": Edit, Rojo connected, DevMute cleared, Device Simulator left on iPhone 17 Pro (as
  found). Place NOT saved this session (code reaches it through Rojo; a save is Alan's go). Nothing published.
- Cost: 2 Opus reviewer agents (210k + 184k tokens), no Codex, no uploads; ~10 Play runs; primary context high (~70%).

## NEXT ACTION + PLAN
1. The Boost plate (above). Ideas not yet ruled out: something rewriting the plate's Label or its crayon copies before
   `refresh.keys` runs (update only runs while Settings is the current screen); Settings opened before the profile
   arrived; the screen opened from the pause menu in a match (not tested). No code writes "Boost" on that plate.
2. Not yet tested by me: Settings from the pause menu in a match and over the Hangar (Esc in the Hangar), Move buttons
   on a real phone. Alan's what-to-try is in STATE.md.
3. Then (Alan's order): phone aim guide (plan `docs/plan/PHONE-AIM-GUIDE-PLAN.md`, build only after his OK on the
   numbers), pellet tracers behind the plane (check other weapons), no game sounds at the main menu.
4. Still owed: 12-plane frame rate with the bright look; the 17 files "being generated" at join; the 1.6 s freeze; the
   `DailyGift` string id (Alan's).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- Alan picked concept B (blue binder) of three built only from existing art (A ring planner, C cork board), and asked
  for an overlay: the screen it was opened from stays behind, dimmed (Missions' pattern, DisplayOrder 11, blocker).
- My calls (in the decision note to review): in a match Settings shows over the live game and X returns to the pause
  clipboard (and the Hangar under it); four sections, one at a time, on PC too; "blue" sticker keeps the light-blue
  crosshair; PC keys written on the Controls page with Reset keys (the sticky-note pop-up is gone); a refused key says
  "Not that key" on its plate.
- One layout for PC, tablet and phone; the Settings background picture is no longer loaded (UIAssets.settings.bg gone).
- Brake and Got it both on Space is the game's design (KeyBinds), not a bug.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md holds; mute my Plays; never stop Alan's Play; check before driving Studio (another session may borrow it:
  the marketing lane used it 10 min this session with my OK).

## CARRY NOTES / GOTCHAS
- Device Simulator: tool clicks don't land at phone sizes: `SetDeviceAsync("hd_1080")` from the Client, click with
  `instance_path`, then switch to the phone. Each fresh Play opens the Gift Calendar then a reward note: close both first.
- Choice plates use one word size per row (GetTextBoundsAsync on the longest word): ~13 pt on a phone, a little under
  the skin names' 14.
- Concept pictures and the script that drew them: `.planning/settings-redo/` (concepts.py, lib.py); build shots in
  `.planning/settings-redo/build/`.

## WHAT SHIPPED / OTHER QUEUED
- `df42fe34a` Settings is the blue binder, an overlay over the screen it was opened from
- `549f31776` Settings binder: the concept's lettering, Reset keys under the keys, bigger choice plates, pencil stops at the ruler
- `f462a1373` Decision note: Alan approved the Settings binder; Boost key plate fault noted
- (this handoff's commit) lessons, STATE, handoff
- (other lane, same time: Director and marketing commits `cfb9d03d5`..`dd563bb38`)

## KNOWLEDGE UPDATED
- `docs/systems/menus-and-hud.md`: Settings paragraph rewritten (the binder, overlay, sections, sizes, T()).
- New decision `2026-12-14-settings-blue-binder-overlay.md` + README line (Alan's pick, overlay, approval, the fault).
- `docs/workshop/lessons.md`: PIL-to-Roblox text size 1.594; Studio profiles are fresh each Play; Python Errno 22 on src.
- `state/STATE.md`: beta line (Settings done, fault, next).
- Checker: docs OK (406 pages).

## POINTERS
- Code: `src/client/SettingsScreen.luau` (BX/BY, `T()`, `write`/`loud`/`button`/`choices`/`tickRow`, keys block),
  `src/client/MenuController.luau` (render's `under` for settings; settings `back`), `src/shared/KeyBinds.luau`.
