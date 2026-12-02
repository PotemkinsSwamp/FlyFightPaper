# HANDOFF — 2026-12-02 — Chest Spin and tally-mark help both approved in Play; desk carving next

**Labels:** kind=ui+product · lane=beta · branch=main · issues=none · areas=src/client/{TallyHelp,RoundEnd,PickOne}.luau, src/server/HangarService.luau, src/shared/ProfileSchema.luau, .planning/tally-marks, docs/decisions, docs/systems/{menus-and-hud,economy-and-shop}.md, docs/workshop/lessons.md
**Time:** 2026-12-02 16:54 -05:00

★ START HERE: Goal: get onto Roblox's charts and stay there (hours of play, back every day). The Treasure Map chest's Spin and the tally-mark help are both approved in Play. Next: the **desk carving**: a picture of the marks the player holds, scratched in rough at uneven angles into the desk top on the pilot's left of the runway; done when Alan OKs the picture. Then build it, then the saving review.

> Replaces `handoff-2026-12-02-beta-lane-tally-help-approved.md` (written before Alan tried the Spin; that file stays as the record). Read on demand: AGENTS.md → this file; [decision note](../../docs/decisions/2026-12-01-aim-for-the-charts-loop.md) (ninth round "Desk tally marks", tenth round and after), [tally plan](../../docs/plan/TALLY-MARKS-PLAN.md). Skills: design-theory; concept-to-blender if the carving becomes a model. Memories: help-notes-dont-move-the-screen (new), alan-does-play-checks, playtest-notes-before-handoff, studio-play-is-shared, look-before-explaining.

## STATE (verify before acting)
- HEAD = this handoff's commit on `main`, pushed (the hook copies to GitHub). Confirm: `git rev-parse --short HEAD`.
- Tests: not re-run (no rule code changed; the only shared change is `tipTally` added to `ProfileSchema.TIPS`). Last 836/836. Re-run on the Play server (DevMute first; Alan's go for Play): `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)" in Edit matches HEAD (files pushed with `tools/studio_push.py`; `TallyHelp` ModuleScript created there by hand). Preview leftovers removed. **Place NOT saved** (Alan's go). Never touch his Chum-a-Chum Studio.
- Cost this session: 1 Sonnet reviewer (126k tokens, on the first picture); about 20 Edit-mode Studio captures; no Codex, no Play runs of mine (Alan played), no uploads.

## NEXT ACTION + PLAN
1. **Desk carving picture** (design-theory checklist, one reviewer pass, Alan's OK): only the marks held, scratched in rough, on the desk top, pilot's left of the runway. `TallyMarks.new(... carved)` already draws grooves (shadow edge + lit lip); the earlier pictures were "too neat" (`.planning/tally-marks/2-desk-close.jpg`, `3-desk-from-room.jpg`). The SurfaceGui orientation trap is in lessons ("A SurfaceGui on a part's Top face…").
2. Build it after his OK; his Play look.
3. A read-only review of the saving changes before go-live (`403b7bdda..HEAD`, server/shared).
- **Stop rule:** one reviewer pass per new picture; trade-offs go to Alan as a list.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control; going public.

## DECISIONS & WHY (Alan's words in the decision note)
- **Spin froze** because taking the treasure starts a new map with nothing ticked, so the screen waited for a tick that never came (each frozen Spin still paid). Now the server stamps every prize (`at`) and the screen waits for the prize itself. Works in Play.
- **Tally help (`TallyHelp.luau`):** the report card **never moves** (Alan: "you shouldn't do that"); the note goes in the room beside it; the arrow sits by the box over the card's title and doesn't reach the note. Note as small as its words, a drawing per line (his pick: pencil marks, Paper, alarm clock); "you lose them", not "rub out"; the "?" is written in the box's corner, small. It **stays up until Got it or a tap on the card** (the card's buttons still work; RoundEnd holds the card past the results until then); taps on the dim do nothing. Seen once per account (`tipTally` lesson); dev "tips again" shows it again.
- The tap-the-box note also sits beside the card (not mid-screen over it), so the card stays clickable: my call, approved with the rest.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; `design-theory` before any screen or picture; memories above.

## CARRY NOTES / GOTCHAS
- A see-through dim may not draw in Edit captures (lessons, 2026-12-02); judge dims in Play.
- `TallyHelp.show` yields (measures words); RoundEnd calls it at the end of the results branch.
- If the player is away, the held card stays over the next round until clicked: accepted per Alan's rule.
- Phone size of the tally note: checked in an Edit preview only (fits); the Gift Calendar's phone size is still unchecked.
- STATE.md is still over 60 lines: trim at the next full rewrite.
- The ` M src/client/ShopScreen.luau` in git status shows no diff (line endings only); left alone.

## WHAT SHIPPED / OTHER QUEUED
- `005e8028c` Treasure chest's Spin and Take no longer freeze; Pick one! sits behind the pencil
- `61ad09728` Tally-mark help: picture for Alan
- `f417cfddb` Tally-mark help built
- `a1cf5d9a5` Tally help: the report card stays put
- `a02888d5b` Tally help: smaller note with a drawing per line; stays up until Got it or a tap on the card
- `bc5fd7828` Tally help approved
- `09081db61` Handoff (before the Spin was tried)
- This handoff's commit (Spin approval in STATE and the decision note, LATEST).
- Queued from before: first three minutes; plane mastery; weekly and surprise events; come-back reminders; launch plan after 2026-12-15; phone sizes of ranks; Alan's 7 saved-day products in the Creator Dashboard.

## KNOWLEDGE UPDATED
- decisions/2026-12-01-aim-for-the-charts-loop.md: tally help notes, rulings, approval; Spin works. plan/TALLY-MARKS-PLAN.md: where the game explains them. systems/menus-and-hud.md: `TallyHelp` row. systems/economy-and-shop.md: `PlaytimePrize` stamp. workshop/lessons.md: dims in Edit previews. state/STATE.md: top bullet. Memory: help-notes-dont-move-the-screen. Checker: OK.

## POINTERS
- Code: `src/shared/TallyMarks.luau` (carved strokes), `src/client/TallyHelp.luau`, `src/client/RoundEnd.luau`, `src/client/PickOne.luau` `claim()`.
- Desk: [desks and service](../../docs/systems/desks-and-service.md); pictures `.planning/tally-marks/`.
- Previous: `handoff-2026-12-02-beta-lane-tally-help-approved.md`.
