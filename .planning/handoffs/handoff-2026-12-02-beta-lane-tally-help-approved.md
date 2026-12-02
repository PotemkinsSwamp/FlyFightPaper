# HANDOFF — 2026-12-02 — Tally-mark help approved in Play; chest Spin fixed (not yet tried in Play); desk carving next

**Labels:** kind=ui+product · lane=beta · branch=main · issues=none · areas=src/client/{TallyHelp,RoundEnd,PickOne}.luau, src/server/HangarService.luau, src/shared/ProfileSchema.luau, .planning/tally-marks, docs/decisions, docs/systems/{menus-and-hud,economy-and-shop}.md, docs/workshop/lessons.md
**Time:** 2026-12-02 16:32 -05:00

★ START HERE: Goal: get onto Roblox's charts and stay there (hours of play, back every day). Alan approved the tally-mark help in Play. First ask Alan to try the **Treasure Map chest's Spin** in Play (fixed this session, never seen working): done when a Spin turns the wheel about 4 s, stops under the pencil, pays, and "Pick one!" sits behind the pencil. Then the **desk carving**: a picture of the held marks scratched in rough on the pilot's left of the runway, Alan's OK, then build.

> Read on demand: AGENTS.md → this file; [decision note](../../docs/decisions/2026-12-01-aim-for-the-charts-loop.md) (tenth round and after), [tally plan](../../docs/plan/TALLY-MARKS-PLAN.md). Skills: design-theory, concept-to-blender if the carving becomes a model. Memories: help-notes-dont-move-the-screen (new), alan-does-play-checks, playtest-notes-before-handoff, overlays-catch-taps, studio-play-is-shared.

## STATE (verify before acting)
- HEAD = this handoff's commit on `main`, pushed (the hook copies to GitHub). Confirm: `git rev-parse --short HEAD`.
- Tests: not re-run (no rule code changed; the only shared change is `tipTally` added to `ProfileSchema.TIPS`). Last 836/836. Re-run on the Play server (DevMute first; Alan's go for Play): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" in Edit matches HEAD (files pushed with `tools/studio_push.py`; `TallyHelp` ModuleScript created there by hand). Preview leftovers removed (StarterGui empty, ServerStorage.PreviewClient gone). **Place NOT saved** (Alan's go). Never touch his Chum-a-Chum Studio.
- Cost this session: 1 Sonnet reviewer (126k tokens, on the first picture); about 20 Edit-mode Studio captures; no Codex, no Play runs of mine, no uploads.

## NEXT ACTION + PLAN
1. Alan's Play look at the Spin (above). If it still freezes, read `PickOne.luau` `claim()` against what `HangarService` `takePlaytime` sets.
2. **Desk carving** (picture first, design-theory checklist, one reviewer pass, Alan's OK, then build): the held marks only, scratched in at rough angles, on the desk top on the pilot's left of the runway. `TallyMarks.new(... carved)` already draws grooves (shadow edge + lit lip); the SurfaceGui orientation trap is in lessons ("A SurfaceGui on a part's Top face…").
3. A read-only review of the saving changes before go-live (`403b7bdda..HEAD`, server/shared).
- **Stop rule:** one reviewer pass per new picture; trade-offs go to Alan as a list.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control; going public.

## DECISIONS & WHY (Alan's words in the decision note)
- **Spin froze** because taking the treasure starts a new map with nothing ticked, so the screen waited for a tick that never came (each frozen Spin still paid). Now the server stamps every prize (`at`) and the screen waits for the prize itself.
- **Tally help (`TallyHelp.luau`):** the report card **never moves** (Alan: "you shouldn't do that"); the note goes in the room beside it; the arrow sits by the box over the card's title and doesn't reach the note. Note as small as its words, a drawing per line (his pick: pencil marks, Paper, alarm clock); "you lose them", not "rub out"; the "?" is written in the corner, small. It **stays up until Got it or a tap on the card** (the card's buttons still work; RoundEnd holds the card past the results until then); taps on the dim do nothing. Seen once per account (`tipTally` lesson); dev "tips again" shows it again.
- The tap-the-box note sits beside the card too (not mid-screen over it), so the card stays clickable: my call, approved with the rest.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; `design-theory` before any screen; memories above.

## CARRY NOTES / GOTCHAS
- A see-through dim may not draw in Edit captures (lessons, 2026-12-02); judge dims in Play.
- `TallyHelp.show` yields (measures words); RoundEnd calls it at the end of the results branch.
- If the player is away, the held card stays over the next round until clicked: accepted per Alan's rule.
- Phone size of the tally note: checked in an Edit preview only (fits); the Gift Calendar's phone size is still unchecked.
- STATE.md is still over 60 lines: trim at the next full rewrite.
- The pre-existing ` M src/client/ShopScreen.luau` in git status shows no diff (line endings only); left alone.

## WHAT SHIPPED / OTHER QUEUED
- `005e8028c` Treasure chest's Spin and Take no longer freeze; Pick one! sits behind the pencil
- `61ad09728` Tally-mark help: picture for Alan
- `f417cfddb` Tally-mark help built
- `a1cf5d9a5` Tally help: the report card stays put
- `a02888d5b` Tally help: smaller note with a drawing per line; stays up until Got it or a tap on the card
- `bc5fd7828` Tally help approved
- This handoff's commit (STATE, lessons, LATEST).
- Queued from before: first three minutes; plane mastery; weekly and surprise events; come-back reminders; launch plan after 2026-12-15; phone sizes of ranks; Alan's 7 saved-day products in the Creator Dashboard.

## KNOWLEDGE UPDATED
- decisions/2026-12-01-aim-for-the-charts-loop.md: tally help notes, rulings, approval. plan/TALLY-MARKS-PLAN.md: where the game explains them. systems/menus-and-hud.md: `TallyHelp` row. systems/economy-and-shop.md: `PlaytimePrize` stamp. workshop/lessons.md: dims in Edit previews. state/STATE.md: top bullet. Memory: help-notes-dont-move-the-screen. Checker: OK.

## POINTERS
- Code: `src/client/TallyHelp.luau`, `src/client/RoundEnd.luau` (`showHelp`, `wantsHelp`, the hold at the top of `update`), `src/client/PickOne.luau` `claim()`, `src/server/HangarService.luau` `takePlaytime`.
- Pictures: `.planning/tally-marks/help-mockup.jpg` (first picture), `.planning/tally-marks/2-desk-close.jpg`, `3-desk-from-room.jpg` (earlier desk pictures, "too neat").
- Previous: `handoff-2026-12-02-beta-lane-gift-calendar-approved.md`.
