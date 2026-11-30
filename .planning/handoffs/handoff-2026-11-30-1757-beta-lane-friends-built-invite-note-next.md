# HANDOFF — 2026-11-30 — Skins load ahead (Alan OK); bring friends built and tested; the invite note on the main menu is next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client/Hangar.luau, src/client/InviteFriends.luau, src/client/GiftMoment.luau, src/client/RoundEnd.luau, src/client/MenuController.luau, src/server/RoundRuntime.luau, src/server/ProfileService.luau, src/server/ProfileRuntime.luau, src/server/Matchmaking*.luau, src/shared/ProfileSchema.luau, config/economy.json, docs/decisions, docs/systems
**Time:** 2026-11-30 17:57 -05:00

★ START HERE: Goal: players can invite friends from the main menu and the desk. Build Alan's pick: on the main menu, a pinned note in place of the bottom-left crayon drawing ("Bring a friend! A chest for each friend who plays", an Invite strip, 5 small chests that fill in as friends are thanked); at the desk, an Invite strip under Missions. Both call `InviteFriends.invite()` (hidden when `InviteFriends.canInvite()` is false). Done when Alan approves the screenshots (PC 1280×720+ and phone size) after the design-theory checklist.

> Read on demand: AGENTS.md → this file; then [decision](../../docs/decisions/2026-11-30-bring-friends.md), [economy page "Bring friends"](../../docs/systems/economy-and-shop.md), `src/client/MenuBoard.luau` (layout: Drawing2 at 165,610 450×380; phone layout hides the photo), `src/client/DeskHangar.luau` (left column: Switch 400, Rewards 490, Missions 580; 300×96 at x 226). Skills: design-theory before showing. Memories: alan-does-play-checks, match-the-approved-concept, load-first-reuse-art, paper-fits-its-content, text-fits-its-box, codex-code-jobs-broken-new-pc.

## STATE (verify before acting)
- HEAD = this handoff's commit on `main`, pushed by the hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 816 passed, 0 failed, 55 suites (2026-11-30, Claude's muted Play). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` (the result's `failures` list names any).
- Studio: Edit, DevMute cleared, Rojo live sync working (all 15 changed files compiled in Edit). Not published since the friends work; publishing is safe (Alan does it).
- Save format is now **19** (`profile.friends`); migration tested.
- Cost this session: 1 Explore agent (Sonnet, ~160k tokens, code map); 1 Codex job (~34k tokens, failed: no tools on this PC, changed nothing); 3 muted Studio Plays (~4 min skins check, 2 short test runs); ~3 h wall clock; primary context ~50% at handoff.

## NEXT ACTION + PLAN
1. **Invite note + desk strip** (above). Reuse loaded art (sticky notes, strips, `ChestArtwork.picture` for the 5 chests; filled = `profile.friends.thanked` from the profile view, sent as `friends={thanked,group}`). No new picture uploads unless one small piece replaces a load. Show Alan before/after.
2. **Group button** (built, switched off): appears only when `config/economy.json` `friends.group_id` ≠ 0 (`InviteFriends.hasGroup`). Place it next to the invite note when Alan has a group; nothing to do until then.
3. **Live check** once the game is reachable by a second account: invite → friend joins → first match → Paper chest arrives "X invited you!" and opens at Thanks → inviter gets "Thanks for inviting X!" chest. Friends' bonus line on the report card with a real friend in the match.
4. Then the other release picks: ranks you can see, come-back reminders (each a how-it-works note for Alan's OK first).
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look (the menu note is approved as an idea, its finished look still needs his OK); Studio Play while he works (ask if he's there; he wasn't playing today, the Play was mine); mouse nudge only while a picture is taken; no screen control.

## DECISIONS & WHY (this session)
- Skins: all 1,771 packs already existed (SerializationService check), so the 30 s was the click fetching everything; `Hangar.warmSkins` builds each skin's photo out of sight after the join, 3 s drawn + 5 s pause, matches included. Alan: "I think it's fine".
- Bring friends (Alan): +10% Paper per Roblox friend in the match up to 5 (Paper only); invitee Paper chest after first match; inviter chests up to Blue Ribbon at 5 (steps in between are my guess, in STATE "Decisions to review"); invited friend goes straight to their friend, then is asked about the tutorial; group built but off (no group: Alan doesn't want the game on his personal account; Roblox can move a game to a group, his call later). Invite message: default.
- The invite chest opens at Thanks in the gift moment, so "receive and open" (Alan's condition for paying the inviter) happens in one tap.
- Friends' bonus = 10% of the match's 1x Paper, added to the final bonus so a 2x boost doubles it; friend pairs are asked as players arrive (IsFriendsWith waits on the web).
- Where a player is: each room writes its players to MemoryStore `PPD_DEV_player_rooms` on every advertise; `MatchmakingAdapter:find` reads it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories: plan-before-building-features, match-the-approved-concept, offer-pieces-catch-the-eye, design-theory skill, player-psychology skill (rules P4, P10, P18 behind the note).

## CARRY NOTES / GOTCHAS
- Codex can't run commands or save files on this PC (lessons.md); it also reached for computer-use while failing. Do code jobs in-session.
- `be105c4d7` swept in one pre-existing uncommitted doc edit (economy page: the XP-curve sentence now points to Rules). Harmless; `docs/research/PRICING-RESEARCH-2026-10-18.md` is still uncommitted from an earlier session (not mine; left alone).
- Match result rows are frozen in tests: keep per-row extras in side tables (`friendCounts`), never on the row.
- Roblox's referral reward banner (Creator Hub) and a custom invite notification are Alan's account steps, optional, need the game live ≥1 day.
- Older carries stand (Asset-type console spam predates; Team Create bursts; Norton certificate).

## WHAT SHIPPED / OTHER QUEUED
- `a9947c595` Skins load ahead in the background after the join, dragon and crane first
- `b943433cd` Skins load ahead: Alan's OK
- `be105c4d7` Bring friends, first pass (not yet tested in Studio)
- `4a64c1dfd` Bring friends: Alan picks the pinned invite note for the main menu
- `bd2af5036` Bring friends: tests pass (816), friends numbers kept off the locked match rows
- This handoff's commit: STATE, lessons line, testing count, handoff + LATEST.
- Queued: invite note + desk strip; live invite check; ranks; reminders; group when Alan has one; the older look-checks in STATE "Waiting on Alan".

## KNOWLEDGE UPDATED
- docs/decisions/2026-11-30-bring-friends.md (new, + README line; placement pick added); 2026-11-30-skins-load-ahead.md status (Alan's OK).
- docs/systems/economy-and-shop.md: "Bring friends" section + `InviteFriends.luau` in Code; performance.md and menus-and-hud.md: skins load ahead; docs/plan/LOAD-PLAN.md log entry.
- docs/workshop/lessons.md: skin packs live only in the place; Codex still broken (2026-11-30). testing.md: 816 / 55.
- state/STATE.md: new top bullet, decisions to review. Memory: codex-code-jobs-broken-new-pc. Checker: OK.

## POINTERS
- Previous: `handoff-2026-11-30-1701-beta-lane-loading-done-skins-load-ahead-next.md`.
- Tests: `tests/unit/FriendsSave.spec.luau`. Roblox docs: production/promotion/invite-prompts, referral-system, projects/game-ownership-transfer.
