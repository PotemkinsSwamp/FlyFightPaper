# HANDOFF — 2026-12-19 — Beta lane: every desk and match screen fits 1366 x 768, six real faults fixed; next, the leftover checks

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/Hangar.luau, src/client/FoldCam.luau, src/client/RoundEnd.luau, src/client/FlightHUD.luau, src/client (nine more), docs/playtests, docs/systems, docs/workshop, docs/plan, .planning/laptop-size
**Time:** 2026-12-19 16:05 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Alan's order (2026-12-19): roadmap items **26, 27, 28**, "start
with your leftover checks", then "do leftover checks after handoff". Opening action: the three leftover checks of item 26
in First Fold, played: (a) the other moving skins on the showroom's floating plane, (b) a pit stop swap between two
loadouts with the same parts after a real landing, (c) a Range build wearing its skin. Done when each has been seen
working in Play, or fixed and seen fixed, and he is told in plain words.

> Read on demand: AGENTS.md → this file → `docs/workshop/testing.md` (driving Studio) → `docs/plan/BETA-ROADMAP.md`
> items 20 and 26 to 28 → `docs/playtests/2026-12-19-hangar-showroom-first-plays.md` (what that session checked and
> left). Memories: play-runs-to-check-are-authorized, mute-studio-tests, visual-qa-before-showing, commit-by-exact-path,
> prove-with-the-real-thing.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `a27878c72` (the Steam lane's) and `105796826` (mine); pushed by the hook.
  `git log --oneline -4`.
- Tests: **1,049 passed, 0 failed, 67 suites**, run in a Studio Play after every change but the last, the banner title's
  box (three lines of layout in `RoundEnd.luau`; that look was tried live, and the file compiles in Studio).
  [How to run](../../docs/workshop/testing.md).
- **First Fold** is open in Edit, opened from version 2225; sound on (`DevMute` cleared), device simulator off. Rojo is
  connected and was accepted, so edits in `src/` reach the window by themselves.
- **The cloud place changed again at 16:02 on 2026-12-19, not by me** (Roblox's own "Updated" time; it also changed at
  15:09). Every fix below was in the window by then. **Save or publish: unknown**; I asked and he answered only the order.
  The two preview folders (`ServerStorage.ClaudePreview`, `ClaudeShowroomPreview`) are still in the window, so they are
  in that version too.
- Cost: no agents, no Codex, no uploads, no saves by me; five muted Plays, about half an hour. Primary context 40% at the
  one check, more since.

## NEXT ACTION + PLAN
1. **The three leftover checks** (START HERE).
2. **Frame rate with 12 planes** (item 20; target a steady 60 on his PC). Needs a quiet PC: check for other jobs first.
3. **Item 27, his looks:** the first-buy Paper pack cards, the first visit's new order, the four tips, the backpack on a
   new level. A short what-to-look-at list for him; they are his to judge.
4. **Item 28:** preview folders out, his save and publish, servers restarted (the save's number is 24), then his real
   save, two real players, the questionnaire, the page, public.
- **Stop rule:** one pass per check, one re-look at what changed. The 1366 x 768 work is closed unless he raises something.

**Holds, his explicit go each:** uploads, place saves, publish, the live testers' list, the shop and prices, taking the
screen beyond check Plays, new mechanics or numbers he hasn't asked for. Never press a Robux button. Codex only for
pictures and big visual work unless he asks.

**Open with Alan:** was 15:09 or 16:02 a publish? (If 15:09 was and 16:02 was only a save, the live game still has the
Customize fault.) Whose name is on the game.

## DECISIONS & WHY
- **The server's hold on the desk keeps its no-limit rule** (Alan 2026-12-13: holding while somebody looks at a buy has no
  cap). The fold cam fault was fixed on the player's side only: a hidden button no longer counts as "mouse on it", and
  the round's end closes the cards unless a buy or a menu is open.
- **The Hangar's Back drops only on small screens;** at 1080p it stays where it was drawn.
- **The kill feed grows by the room each mode leaves** (Airspace's strip is the widest), never past 0.82.
- **Vote cards got wider, not the words smaller on the same paper:** the art can't be stretched taller.
- The desk's line is now "Your plane is folded and waiting." (it left "desk." alone on a second line).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; words and papers fit, looked at on enlarged crops; check Plays muted, `DevMute` cleared after; commits by
  exact path (the Steam lane commits here too).

## CARRY NOTES / GOTCHAS
- **Check a load by words only the new version has.** I told him the end line was loaded when it wasn't: my search matched
  a sentence both versions share.
- Not seen at 1366 x 768: the first visit, "What next?", "Pick one!", gifts, gloat and voice notices, a missile lock, a
  booster, the Range's own menu. Match tips waiting under a notice is in the code, not seen.
- Seen, left alone: pause in the Range says "Your plane keeps flying and can be hit", untrue there; long names are small
  on the two team report cards.
- Dev shortcuts used: player attribute `DevScreen` ("home", "hangar", "missions", "playtime"); `RoundAction` `devFoldMe`,
  `endMatch` "win", `devMode` (ends the round at once, then that mode after the vote); `Root.DevLevelNote`, `DevUnlock`.
- `state/STATE.md` is far over its 60-line rule; `MEMORY.md` is just over its size limit, its last line cut off.

## WHAT SHIPPED / OTHER QUEUED
- `105796826` Desk and match screens fit a 1366 x 768 laptop; Customize opens again after Back; the fold cam closes when the round ends
- this handoff's commit: STATE, roadmap order, LATEST
- (`a27878c72` is the Steam lane's.)
- Queued: the plan above.

## KNOWLEDGE UPDATED
- Playtest note (new, indexed): [laptop-size screens](../../docs/playtests/2026-12-19-laptop-size-screens.md), with pictures in `.planning/laptop-size/`.
- Systems: menus and HUD, planes and hangar ("Where it stands"). Lessons: hidden buttons and `MouseLeave`; open each page
  twice after a redesign. Testing: computer sizes in Play; proving a change is loaded. Roadmap 26 and his order. STATE.
- Checker: docs OK (485 pages).

## POINTERS
- Code: `Hangar.luau` (`putAway`, Back's height in `render`), `FoldCam.luau` (`interested`, the round's end), `RoundEnd.luau`
  (vote cards, banner), `FlightHUD.luau` (feed scale, zone strip), `ScreenCheck.luau` (the fit checker).

## AAR
- Planned: one line loaded, then the screens looked at and fixed. Actual: that, plus six faults at any size.
- Why more: opening each page twice and ending a round mid-fold showed what single looks had missed; the worst one came
  in with the showroom and passed two sessions' checks.
- Same next time: run the fit checker, then look. Differently: hand off when a task closes at 40%, before starting the next
  (he stopped me when I went straight on).
- Cost check: fair; about 60 captures were the bulk of it.
