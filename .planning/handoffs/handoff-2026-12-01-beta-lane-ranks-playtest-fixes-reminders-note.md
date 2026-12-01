# HANDOFF — 2026-12-01 — Chat rank words done; new players' first minutes counted; rank-up note and winners' smudge fixed, waiting on Alan's look

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client/Bootstrap.client.luau, src/shared/Ranks.luau, src/client/UnlockMoment.luau, src/client/WinnersCutscene.luau, src/client/DevTools.luau, src/server/RoundRuntime.luau, src/server/FlightService.luau, docs/plan/COMEBACK-REMINDERS-PLAN.md
**Time:** 2026-12-01 00:20 -05:00

★ START HERE: Goal: ranks finished and seen by Alan, then come-back reminders. First: ask Alan how the two fixes look after a Play restart: the "RANK UP!" note in a match (press **Dev: rank up**; the card should be solid with no grey box while it opens) and the winners' scene with no faint smudge ("replay any lesson"). Done when he says both look right. Then the rest of his ranks playtest, then his OK on the [come-back reminders note](../../docs/plan/COMEBACK-REMINDERS-PLAN.md).

> Read on demand: AGENTS.md → this file; the [ranks page](../../docs/systems/ranks.md), the [first-look playtest](../../docs/playtests/2026-11-30-ranks-first-look.md), the reminders plan. `design-theory` before showing a screen; `player-psychology` for reminders. Memories: alan-does-play-checks, ask-what-his-problem-is, look-before-explaining, mute-studio-tests, studio-play-grabs-mouse, fix-the-annoyance-only.

## STATE (verify before acting)
- HEAD = this handoff's commit on `main` (last code commit `6ec111484`), pushed by the commit hook (GitHub copy via `github-snapshot`). Confirm: `git rev-parse --short HEAD`.
- Tests: 823 passed, 0 failed in Play on the Server, 2026-11-30, before the note and winners fixes (UI only since). Re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` in Play (Server).
- Studio: FlyFightPaper open, Alan in his own Play at handoff; Rojo serving (port 34872). DevMute cleared. Place NOT saved (his go; needed before he publishes). Alan's Chum-a-Chum Studio is open too: never touch it.
- Cost this session: no subagents, no Codex, no uploads; 1 muted test Play run (~3 min, Alan's go) plus ~3 min driving Alan's Play (his go) for pictures; context ~45% at handoff.

## NEXT ACTION + PLAN
1. Alan's look at the two fixes (above). If the note still shows a box, look at it in his Play first (pictures), don't guess.
2. Rest of Alan's ranks playtest (STATE "Waiting on Alan": badges over planes, kill feed, report card, winners' plates, Folded-by card via the level-account switch, lock strip). Fix what he finds.
3. Come-back reminders: his OK on the note (opt-in box after the first match; the next-day gift note; one per time away; gift note only at first). After the OK, his one step: make the notification text in Creator Dashboard and give the id. Then build it (server list in MemoryStore, the rule as one tested function, Roblox's opt-in prompt).
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control.
- **Review stop rule:** one independent review per new screen; when only trade-offs remain, show Alan with that list.

## DECISIONS & WHY (this session)
- Chat rank colours (mine, STATE "Decisions to review"): each badge's main colour, dark greens/purples lifted to read on the dark chat box; Thunderbird gold, Phoenix orange. Roblox will make platform-integrated chat compulsory in May 2027, which drops custom chat prefixes: the chat words stop then (badges elsewhere don't).
- First minutes: Roblox's onboarding funnel, 7 steps (Joined, Classroom loaded, Pressed Play, Took off, First fold, First match finished, Second match finished); only first-time milestones count (matches gate); never in the tutorial room; plus a `TutorialStarted` count. Step numbers never change meaning. Studio fires them (Studio profiles start fresh) but Roblox records only the published game.
- Level-up note: CanvasGroup replaced by a plain frame (in a match its card drew see-through); the lower half grows down; the dark fold shade removed (Alan: grey box). The tilt kept.
- Winners' smudge: the 99%-see-through kept-loaded pictures (`KeepDrawn`, `KeepDrawnPlay`) show in the dark room; hidden while the scene runs. Watch: menus/HUD still sharp right after the scene (the engine may drop a picture nothing draws).
- **Dev: rank up** shows the note only, saves nothing (Alan asked). Skins load ahead was already built and OK'd: STATE's stale "next" line fixed; only his phone check after a publish is left.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above. A few-word complaint or a circled picture: ask what he sees before naming a cause (two wrong guesses this session: chat box, spotlight cone).

## CARRY NOTES / GOTCHAS
- TextChatService.ChatVersion still reads LegacyChatService in Edit, but Play runs the new chat: leave it (lessons).
- Don't use CanvasGroup for game UI; any new dark/black scene hides `KeepDrawn`/`KeepDrawnPlay` (lessons).
- STATE.md is ~67 lines (over the 60 rule): trim at the next rewrite.
- Codex still can't save on this PC (lessons). Untracked `.claude/skills/player-psychology/` and many `.planning/` media files are not this session's: leave them.

## WHAT SHIPPED / OTHER QUEUED
- `e41656c81` Rank words in Roblox's chat: [Dart] before the name, in the badge's colour
- `98fe5f3bd` Rank words in chat seen in Play (Alan: good); lesson on the chat setting
- `150ad3f1e` Dev: rank up button shows each RANK UP! note for Alan's playtest
- `e4cd1f9dd` Come-back reminders: how-it-works note for Alan
- `d1b5f90a3` STATE: skins load ahead is built and OK'd, only the phone check is left
- `b9efb54d4` Count a new player's first minutes: Roblox onboarding funnel (7 steps) and a TutorialStarted count
- `f88d5cfb3` STATE: first minutes counted, reminders note waiting
- `42db703c5` Level-up note: plain frame instead of a CanvasGroup
- `573013ed2` Alan's picks: sink the spotlight cones' bottoms (superseded: wrong cause; the plan line now says so)
- `203ce8945` Winners' scene: hide the faint kept-loaded menu pictures while the room is dark
- `6ec111484` Level-up note: no grey shade while it opens; ranks first-look playtest note and two lessons
- This handoff's commit.
- Queued: time the first minutes on a phone; the game page for the beta; group button when Alan has a group; an invite to a brand-new account never tried live.

## KNOWLEDGE UPDATED
- docs/systems/ranks.md: chat words seen, note fix, Dev: rank up, code row for Bootstrap.
- docs/systems/economy-and-shop.md (Measurement): what's counted today (first minutes, TutorialStarted, MatchFinished).
- docs/plan/COMEBACK-REMINDERS-PLAN.md (new, linked from HOME); docs/plan/WINNERS-CIRCLE-PLAN.md: smudge cause and fix.
- docs/playtests/2026-11-30-ranks-first-look.md (new, indexed); docs/workshop/lessons.md: chat setting, CanvasGroup, kept-drawn pictures in the dark.
- state/STATE.md: first minutes, reminders waiting, fixes waiting on Alan. Checker: OK (300 pages).

## POINTERS
- Previous: `handoff-2026-11-30-2315-beta-lane-ranks-built-chat-next.md`.
- Roblox docs used: experience notifications, experience events (update announcements), platform-integrated chat.
