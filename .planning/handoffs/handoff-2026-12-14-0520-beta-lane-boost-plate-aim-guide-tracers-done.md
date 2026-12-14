# HANDOFF — 2026-12-14 — Boost plate fixed, phone aim guide built, pellet lines behind the plane fixed; menu sounds next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/TouchControls.luau, src/client/FlightController.luau, src/shared/AimHelp.luau, src/shared/Aircraft.luau, src/client/SettingsScreen.luau, config/gameplay.json, tests/unit, docs/systems, docs/decisions, docs/playtests
**Time:** 2026-12-14 05:20 -05:00

★ START HERE: Goal: at the main menu the game's sounds (shooting, planes, the rest) must not be heard: "I'm in the menu,
not the game" (Alan, [decision](../../docs/decisions/2026-12-14-phone-check-two-and-before-beta-fixes.md)). Opening
action: in Play, sit at the main menu while bots fight and list which sounds are audible and where they come from.
Done when none of the match's sounds reach the main menu (menu music and menu sounds stay), checked in Play, Alan told.

> Read on demand: AGENTS.md → this file; `docs/systems/sound-and-effects.md` for the sound step. Memories:
> ask-what-his-problem-is, look-before-explaining, play-runs-to-check-are-authorized, mute-studio-tests,
> studio-play-is-shared.

## STATE (verify before acting)
- HEAD `75ba89a08` + this handoff's commit on main; the commit hook copies to GitHub ("github: pushed"). `origin` is the
  GitHub snapshot (different history): never `git push origin main` (it is refused; the hook does the push).
- Tests: 954 pass (2026-12-14, Play, Server): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": Edit, Rojo connected, DevMute/DevTouch/DevStick cleared, Device Simulator back
  on iPhone 17 Pro (as found). Place NOT saved this session; nothing published, nothing uploaded.
- `tools/cut_clip.py` shows modified: the marketing lane's, not mine; leave it.
- Cost: no agents, no Codex; ~25 Play runs; primary context ~55% at handoff.

## NEXT ACTION + PLAN
1. No game sounds at the main menu (above).
2. Then, from STATE.md: still owed: 12-plane frame rate with the bright look; the 17 files "being generated" at join;
   the 1.6 s freeze; the `DailyGift` string id (Alan's).
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- **Boost plate:** on a touch screen `TouchControls.fix` rewrites every text with phone words ("Shift" → "BOOST") and
  never turned them back; the Device Simulator left on iPhone was the trigger. Now the PC words come back when the mouse
  takes over (the whole game, not just the plate).
- **Aim guide (Alan: "yes" to the plan's numbers)** — my calls, in STATE "Decisions to review" and
  [the decision note](../../docs/decisions/2026-12-14-phone-aim-guide-approved.md): only a HARD push away (75% of the
  stick) lets go: counting every push away kept it off ~80% of the time in the chase sim and it gained nothing; the
  follow tops out at 40°/s. Sim: thumb 20% on the plane, thumb + guide 36%, mouse 33% (a little above the mouse, by my
  rough pilot models; his phone play decides). Play: still thumb after a lock stays on 41–52% of 4 s (13% without);
  a full push away escapes in 0.11 s (0.10 without).
- **Pellet lines:** Alan's clip showed his own two guns drawing backward while Pibbler sat on top of his plane at the
  clock tower. `Aircraft.converge` aimed both guns at the target's distance; under ~3 studs (the guns' place) the
  meeting point was behind them. The server already floored that distance at 20; the drawing now does too
  (`CONVERGE_MIN=20`). Real shots were never wrong.
- Settings from the pause menu in a match works (tested); the earlier "clicks don't land" was Studio's own Esc menu.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md holds; mute my Plays; never stop Alan's Play; check before driving Studio (other lanes borrow it).

## CARRY NOTES / GOTCHAS
- Phone-mode checks: Root attribute `DevTouch` (phone layout) and `DevStick` (Vector2 = a thumb on the stick, Studio
  only). Tool clicks need the Device Simulator on `hd_1080` (`StudioDeviceSimulatorService:SetDeviceAsync`).
- Test plane survival: launch with a Return key press, then one long `execute_luau` started once FLYING (the tool
  resets the camera if its type changed during a call); a server loop refilling `Health` stops bots folding it. New
  lessons: `docs/workshop/lessons.md` (last four).
- Aim guide rows on a phone: the four tick rows sit 95 sheet units apart (~35 pt); their tap areas overlap a little at
  the edges. Not raised by Alan.
- Not yet seen by Alan: the aim guide on a real phone; the restored PC words after a touch switch.

## WHAT SHIPPED / OTHER QUEUED
- `de037863f` Settings: the Shift plate no longer stays BOOST after a phone-to-PC switch
- `7f08340e6` Phone aim guide: the aim follows the plane you chase while your thumb steers
- `75ba89a08` Shots no longer draw backward past the tail when a plane is on top of yours
- (this handoff's commit) lessons, playtest note, handoff, LATEST
- Other lane, same time: Director / cut_clip commits `e895bc722`..`c6e1479b4`.

## KNOWLEDGE UPDATED
- `docs/systems/menus-and-hud.md`: TouchWords line (PC words come back); the phone aim guide paragraph (numbers, rules,
  test results, DevStick).
- `docs/systems/weapons.md`: the 20-stud floor now also in `Aircraft.converge`.
- `docs/decisions/2026-12-14-phone-aim-guide-approved.md` (new, in README); the Settings binder note's fault line
  rewritten to "found and fixed"; the aim guide plan marked approved and built.
- `docs/playtests/2026-12-14-pellet-lines-clip.md` (new, in README).
- `docs/workshop/lessons.md`: camera reset by `execute_luau`, Studio's Esc menu, Edit require cache, backward shot parts.
- `state/STATE.md`: beta line (three fixes done, menu sounds next) + aim guide "Decisions to review".
- Checker: docs OK (408 pages).

## POINTERS
- Code: `src/client/TouchControls.luau` (`fix`, `pcWords`, `Touch.steering`), `src/shared/AimHelp.luau` (`guide`,
  `guideTurns`), `src/client/FlightController.luau` (the guide block after the stick), `src/shared/Aircraft.luau`
  (`converge`), `tests/unit/AimHelp.spec.luau` (chase sim).
- Alan's clip: `C:\Users\gutie\AppData\Local\Packages\Microsoft.ScreenSketch_8wekyb3d8bbwe\TempState\Recordings\20261214-1009-20.2752937.mp4`.
