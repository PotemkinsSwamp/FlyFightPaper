# HANDOFF — 2026-12-19 — Beta lane: the Training lessons are fixed; next, the shorter end line loaded and every desk and match screen checked at 1366 x 768

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/TutorialLessons.luau, src/client/Tutorial.luau, src/client/FirstVisit.luau, src/client/DeskHangar.luau, docs/plan, docs/playtests, docs/workshop, docs/systems
**Time:** 2026-12-19 15:30 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Alan's order, his words: **"use the shorter end line, then do
the 1366 x 768 screens"**, then "do those things next session". Opening action: load the already written end line into
First Fold (Rojo is waiting on Accept, below) and look at the Hangar Tour's end card once; then the desk and match
screens at 1366 x 768. Done when every one of those screens has been looked at in Play at that size, what doesn't fit is
fixed and seen fixed, and he has the pictures.

> Read on demand: AGENTS.md → this file → `docs/workshop/testing.md` (driving Studio) → `docs/plan/BETA-ROADMAP.md`
> items 25 to 29. Skill: `design-theory` (its screenshot checklist). Memories: text-fits-its-box, paper-fits-its-content,
> visual-qa-before-showing, mute-studio-tests, load-first-reuse-art, commit-by-exact-path.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `e24a82f7c`; pushed by the hook. `git log --oneline -4`.
- Tests: **1,049 passed, 0 failed, 67 suites**, run inside a Studio Play after the lesson fixes. The end line changed
  after that run (words only). [How to run](../../docs/workshop/testing.md).
- **Studio First Fold was closed and reopened** between my last Play and 15:28. The window holds version 2225, in Edit,
  sound on (no `DevMute`), phone simulator not set by me. Rojo's window shows one waiting change, `TutorialLessons`,
  with Accept and Abort; **nothing edited in `src/` reaches this window until it is accepted.** My click on Accept was
  refused by the permission check, so it was left there.
- **The cloud place changed at 15:09 today, not by me** (Roblox's own "Updated" time; the last save I had on record was
  2109). I can't tell whether it was a save or a publish. It holds the lesson fixes, the save number 24, the 12 longer
  hangars with their boards, **and my two preview folders** (`ServerStorage.ClaudePreview`, `ClaudeShowroomPreview`).
  If it was a publish, the servers need a restart.
- `ThreeMaps-FlightTest` is open in Play: another lane's, left alone.
- Cost: one small web-page helper (about 32,000 tokens), five muted Plays, no uploads, no saves, no Codex. Primary
  context 40% at the last check, more since; the model was switched to Opus 5.5 at the end.

## NEXT ACTION + PLAN
1. **The end line** (Accept in Rojo, then one look at the card). Text: "Your match planes are in the main menu's Hangar.
   New parts open up as you level. The Range is yours now!" It should sit at full size above Close.
2. **Desk and match screens at 1366 x 768** (Studio's device simulator, `average_windows`). Nothing was looked at yet.
   Check: words inside their paper, nothing overlapping or off the edge, buttons reachable.
3. Then, my suggestion, his to change: the checks the showroom session left (roadmap 26), his own looks (27), the
   12-plane frame rate (20), then his save, publish and the live test (28).
- **Stop rule:** the lessons are closed unless he raises something; Combat School's steps 3 to 15 and phone sizes are
  named as unchecked, not owed. One pass over the screens, one re-look at what changed.

**Holds, his explicit go each:** uploads, place saves, publish, the live testers' list, the shop and prices, taking the
screen beyond check Plays, new mechanics or numbers he hasn't asked for. Never press a Robux button. Codex only for
pictures and big visual work unless he asks.

**Open with Alan, no rush:** whose name is on the game (below); whether he saved or published at 15:09.

## DECISIONS & WHY
- **The list before going public is on the roadmap, items 25 to 29** (checked against the code today). He picked the
  lessons first, then this end line and the laptop size.
- **In a lesson Space is only the note's "Got it"** (`DeskHangar`): it also threw the plane off the desk, under Flight
  School's last note. Enter, A and a click still fly. Outside lessons Space flies as before.
- **The mechanic is lit, not framed, in Flight School's last step:** Alan refused a square round him (2026-12-18), so the
  lesson asks for the first visit's light (`LessonMechanic` → `MechanicCall`).
- **"The four small shared hangars" is dropped:** a line in a handoff of the 18th nothing explains; he doesn't know it.
- **A group's name on the game is cheapest before it is public:** Roblox takes a moved game offline until it is released
  again, with 30 days before another move; its pages don't say what happens to saves, products or the 100-player count.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; words and papers fit (look at enlarged crops); check my own changes in Play muted and clear `DevMute` after;
  add files to a commit by exact path (the Steam lane commits here too).

## CARRY NOTES / GOTCHAS
- A reopened Studio has a new id: list the studios first. Rojo then needs Connect and Accept.
- With the simulator on, the tool's mouse clicks may not land: walk to the screen at PC size, then switch the size from
  the Client (`docs/workshop/lessons.md`, "Phone checks in Play").
- Clicks used today at 2177 x 812: Gift Calendar's X 1631,54; chest note's OK 1088,426; Training 1088,641. They move at
  any other size.
- A lesson's landing is flown with `DevAim`, never by moving the plane ([testing](../../docs/workshop/testing.md)).
- Seen, left alone: the lesson note covers the mechanic's Customize sign in the tour's first four steps; the chest note
  takes the first click on Training; the goals board shows today's goals during a lesson.
- `state/STATE.md` is far over its 60-line rule. `MEMORY.md` is just over its size limit, so its last line is cut off.

## WHAT SHIPPED / OTHER QUEUED
- `e24a82f7c` Training lessons fixed for the new desk and showroom; the list of what is left before going public
- this handoff's commit: the shorter end line, STATE, roadmap, testing note, LATEST
- (`0f90742c6` is the Steam lane's.)
- Queued: the plan above.

## KNOWLEDGE UPDATED
- Systems: tutorial ("Where it stands", today's line). Playtest: Training lessons check (new, indexed).
- Roadmap: items 25 to 29, the group-move facts, the daily reminder is on. Testing: flying a lesson's landing; a
  reopened Studio window.
- STATE: top bullet. Memory: none needed. Checker: docs OK (484 pages).

## POINTERS
- Code: `Tutorial.luau` (note and end card sizes: `textCap`, `cardCap`, `CARD`), `TutorialLessons.luau`
  (`Lessons.hangar.doneText`), `DeskHangar.luau` (the launch keys), `FirstVisit.luau` (`MechanicCall`), `ScreenFit.luau`.
- [The lessons note](../../docs/playtests/2026-12-19-training-lessons-check.md) ·
  [screen fit plan](../../docs/plan/SCREEN-FIT-PLAN.md) · [roadmap](../../docs/plan/BETA-ROADMAP.md)

## AAR
- Planned: the what's-left list, then build in his order. Actual: the list, the lessons (five faults, all seen fixed),
  and his next two picks only started: one line written, no screen looked at.
- Why: Studio had been reopened, so the first minutes went to finding the window and Rojo; then he stopped the session.
- Same next time: play the real clicks before trusting the code (two of the five faults showed only in Play).
  Differently: put only items I can explain on a list for him; "four small shared hangars" was copied unread.
- Cost check: fair.
