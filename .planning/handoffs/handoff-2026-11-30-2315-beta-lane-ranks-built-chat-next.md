# HANDOFF — 2026-11-30 — Ranks built and played in Studio; all ten badges uploaded; rank words in chat next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/shared/Ranks.luau, src/client/NameLine.luau, src/client, src/server, assets/ui/ranks, docs/systems/ranks.md, docs/decisions/2026-11-30-ranks-by-level.md
**Time:** 2026-11-30 23:15 -05:00

★ START HERE: Goal: ranks you can see, everywhere a name shows (Alan). First: rank words in Roblox's chat ("[Dart] itsfinn: gg", the word in its badge's colour; Alan's pick) through TextChatService. Done when a chat line in Studio Play shows the sender's rank, a bot or friend's too where chat shows them, and Alan has seen it. Then Alan's ranks playtest.

> Read on demand: AGENTS.md → this file → [ranks page](../../docs/systems/ranks.md) (what's built, code table) and the [ranks decision](../../docs/decisions/2026-11-30-ranks-by-level.md) (every ruling). `design-theory` before showing a screen. Memories: alan-does-play-checks, mute-studio-tests, studio-not-drawing, studio-play-grabs-mouse, scripts-through-the-write-tool, codex-code-jobs-broken-new-pc.

## STATE (verify before acting)
- HEAD `a0cbd32ba` + this handoff's commit on `main`, pushed by the commit hook (GitHub copy via `github-snapshot`; `main` has no upstream, normal). Confirm: `git rev-parse --short HEAD`.
- Tests: 822 passed, 0 failed in Play on the Server, 2026-11-30 (3 new rank tests). Re-run: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` in Play (Server).
- Studio: FlyFightPaper open in Edit (Alan's Chum-a-Chum Studio too: never touch it); Rojo is serving (port 34872, Studio linked); DevMute cleared; device simulator off; nudge stopped. Place NOT saved (Alan's go; needed before he publishes).
- Cost this session: 1 Codex picture job (34,252 Codex tokens, Alan's plan); 1 Sonnet reviewer (112k); 2 muted Play runs; ~2 h 55 min; my context ~43% at handoff.

## NEXT ACTION + PLAN
1. **Rank words in chat** (Alan's pick): `TextChatService.OnIncomingMessage` prefix with the rank name in its badge colour; a player's rank from their Level attribute; check in Play, show Alan.
2. **Alan's playtest** of ranks (list in STATE "Waiting on Alan"). Not yet seen in Play by me: the Folded-by card (Alan's account owns everything, so it never shows for him), "RANK UP!" (`workspace`/Root `DevLevelUp` = 15 shows it), the eraser lock strip, phone sizes. Fix what he finds.
3. Then come-back reminders (how-it-works note for Alan's OK first). Still open from friends: an invite to a brand-new account never tried live.
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control.
- **Review stop rule:** one independent review per new screen; when only trade-offs remain, show Alan with that list.

## DECISIONS & WHY (this session)
- Swift/Hawk: Codex redrew only the star (7 points, none at the bottom, so no two-triangle look); reviewer: safe; Alan "looks fine to me" = upload go.
- Alan: bots "spread, like real players" (rookies 1-14, veterans 10-34, aces 30-50, 1 ace in 4 with 1-2 stars); "the ranks need to be everywhere there is a name"; report card keeps "Next rank: X in N levels" (menu card keeps the next unlock); chat gets rank words.
- Mine (STATE "Decisions to review"): own cards "Level 12 [badge]" (no rank name, as in the preview he approved); "you" lines carry no badge; long kill-feed lines shrink to fit (slips 530 wide); stars squeeze past three; the gold-star sticker from the report card is the prestige star (no upload).
- One helper draws every named line (`NameLine`): words measured, then laid out with badges; the label's own words hide. Bots' ranks live on the flight pilot (`p.level`); players' from their `Level`/`Prestige` attributes (`Ranks.pilot`).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories above; the decision's "Why" (P10, P17, P20).

## CARRY NOTES / GOTCHAS
- To join a match from a script: `RoundAction:FireServer("join")`, never `Loading.town` from the Studio link (a second copy, stuck loading screen: lessons).
- The engine's public rows are frozen: clone before adding fields (lessons). Unit tests' stand-in flight has no `records`/`rank`: keep server rank code on `Ranks.pilot`.
- Python heredocs turned `"\\1"` into a raw 0x01 byte again: scripts with backslashes go through the Write tool (existing lesson, repeated).
- STATE.md is 63 lines (over the 60 rule before this session too): trim at the next rewrite.
- Codex still can't save on this PC: pictures copied from `~/.codex/generated_images/<session id>/`.

## WHAT SHIPPED / OTHER QUEUED
- `2f7f488e9` Rank badges: Swift and Hawk redrawn with a 7-point star (Codex), cream edge added, real-size preview
- `1b1457d1f` Rank badges: Swift and Hawk uploaded, all ten ids saved
- `ce1afae38` Ranks in the game: badge before names over planes, kill feed, report card, winners' plates; rank-up note; bots ranked by skill; prestige stars
- `bad851fc5` Ranks everywhere a name shows: teacher's note, winner banner, Folded-by card, lock strip; kill feed gaps; roster fix (frozen rows)
- `0c47db05d` Rank badges: no gap between a name and its 's
- `a0cbd32ba` Ranks decision: Alan's rulings
- This handoff's commit: lessons, STATE, ranks page, handoff + LATEST.
- Upload ids: swift 110327279699187, hawk 109176123240687 (all ten in `assets/ui/ranks/uploads/` and `UIAssets.ranks`).
- Queued: steps 1-3; group button when Alan has a group.

## KNOWLEDGE UPDATED
- docs/systems/ranks.md (new, linked from HOME): what the player sees, where it stands, rules, code table.
- docs/decisions/2026-11-30-ranks-by-level.md: Swift/Hawk done; Alan's four rulings.
- docs/workshop/lessons.md: four lessons under "Scripted Play tests" (client module copy, frozen rows, Edit module cache, AutomaticSize shrink).
- state/STATE.md: ranks line, decisions to review, waiting on Alan. Checker: OK.

## POINTERS
- `.planning/ranks/`: `preview-swift-hawk-7pt.png` (Alan saw it), `sheet7.png` + `prompt7.txt` (the redraw), `cutv7/`, `rimv7/`.
- Previous: `handoff-2026-11-30-2215-beta-lane-badges-uploaded-swift-hawk-next.md`.
