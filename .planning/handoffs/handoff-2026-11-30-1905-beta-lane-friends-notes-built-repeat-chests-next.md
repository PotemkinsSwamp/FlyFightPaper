# HANDOFF — 2026-11-30 — Bring friends: rulings built, welcome + invite notes built; repeating chests and "how it works" next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/server/RoundRuntime.luau, src/server/ProfileRuntime.luau, src/client/InviteWelcome.luau, src/client/MenuBoard.luau, src/client/DeskHangar.luau, src/client/RoundEnd.luau, src/client/Tutorial.luau, src/client/MenuController.luau, tests/unit/RoundRuntime.spec.luau, docs
**Time:** 2026-11-30 19:05 -05:00

★ START HERE: Goal: the friends features match Alan's latest rulings and players can understand them. First: make the inviter chests repeat after 5 (friend 6 pays Paper again, forever; each friend once) and show the current round on the invite note's 5 chests. Done when a unit test covers friends 1-12 and the tests pass in Play. Then plan the "See how it works" button and screen and show Alan its look in words (plain, not aimed at kids) before building.

> Read on demand: AGENTS.md → this file → [decision](../../docs/decisions/2026-11-30-bring-friends.md) (last section: Alan's rulings tonight) → [economy page "Bring friends"](../../docs/systems/economy-and-shop.md). Code: `ProfileService` `inviteReward` (the `#f.rewarded<#friends.inviter_chests` cap), `MenuBoard` (invite note, `thanked` chests), `tests/unit/FriendsSave.spec.luau` ("the inviter's chests climb..." test expects the stop at 5: change it). Memories: not-just-for-kids, plan-before-building-features, alan-does-play-checks, mute-studio-tests, visual-qa-before-showing.

## STATE (verify before acting)
- HEAD `f58b08a19` + this handoff's commit on `main`, pushed by the commit hook (GitHub copy via `github-snapshot`). Confirm: `git rev-parse --short HEAD`, `git log -1 github-snapshot`.
- Tests: 818/818 (55 suites) in Play at `088f18345`; later commits changed only client screens and `RoundRuntime:firstJoin`/`inviteChest` (seen running in Play, no errors). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio: Edit, DevMute and DevPhone cleared, Rojo live sync working. Not published since the friends work (Alan publishes).
- Cost this session: 2 independent visual reviewers (Opus, ~131k and ~137k tokens); everything else by me; ~2 h; my context ~50% at handoff.

## NEXT ACTION + PLAN
1. **Repeating inviter chests** (Alan: "repeat forever"). Server: `inviteReward` pays `inviter_chests[(#rewarded % 5) + 1]`, each friend once, no cap; mind the `rewarded` list's size in the save (cap the stored list or keep a count + recent ids). Invite note: the 5 chests show the current round (`thanked % 5`, a full round showing all 5 until the next friend). Test friends 1-12. The GiftMoment "Thanks for inviting X!" count line may need the round.
2. **"See how it works"** button on the invite note → a screen in the paper style explaining: invite → friend plays one full match → they open their gift → you get yours; what each friend pays (the round of 5), that it repeats, and the friends' +10% in a match. Its look goes to Alan first (2-3 options in words; plain wording and ordinary game layout, not childish: memory not-just-for-kids). Then build, Play check PC + phone, one independent review, show Alan.
3. **Live check with two real friend accounts** (bonus, invite gift, thank-you chest, welcome note, pinned chest, report card "N friends +P" line and the "Fly and fight a whole match for your gift!" note, none yet seen on a real report card).
4. Then ranks you can see, come-back reminders (how-it-works note for Alan's OK first each).
- **HOLDS (Alan's explicit go each):** uploads (preview first); place saves; publish (he does it); any new mechanic or number; any change to an approved look; Studio Play while he works; mouse nudge only while a picture is taken; no screen control (he brings Studio up if it's minimised).
- **Review stop rule:** one independent review per new screen; when what's left is trade-offs, show Alan with that list first.

## DECISIONS & WHY (this session)
- Friends' 10% is accrued per event at 1x (`friendPaper`) and paid with the final bonus (`validMultiplier` only allows 1 or 2); a 2x boost at the end doubles it; a leaver gets theirs through the offline reward queue.
- Report card shows "N friends +P" (the Paper added), not "+N0%": with live counting the % would be wrong.
- Welcome note shows once, where the friend is (or after Play routes the player there); the pinned chest shows wherever the gift waits. Server sets `Welcome` before `OfferTutorial`, and `Tutorial` waits for `Welcome` to clear, so the note comes first.
- Tape, not string, shuts the chest (no string art); tag "From Sam / One match opens it" ("1" reads as I in our hand); desk strip sky blue; menu strip says "Invite"; Studio shows the invite pieces though it can't send invites.
- Alan's answer to the pictures: "Okay" + the changes above; his explicit look OK for the final set comes with the next round of pictures.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories: not-just-for-kids (new), plan-before-building-features, codex-code-jobs-broken-new-pc, visual-qa-before-showing, text-fits-its-box, paper-fits-its-content.

## CARRY NOTES / GOTCHAS
- Studio checks: set player attributes `Welcome`, `InviteFace` (a user id), `InviteChest` (a name) on the client in Play; `DevPhone` on `ReplicatedStorage.FlyFightPaper` for phone layout. Client code changes need a Play restart.
- The menu board's `update` runs every ~3 s from the profile: client-side test edits to the invite chests get overwritten.
- Earned white Paper chest vs grey "not yet" is a small difference (trade-off Alan has seen listed).
- Studio may be minimised: check with `tools/keep_screen_awake.ps1 check` before pictures; Alan brings it up.

## WHAT SHIPPED / OTHER QUEUED
- `088f18345` Bring friends: friends' 10% counts live (stops when a friend leaves); invite gift needs a real first match, report card says so
- `8781a6339` Bring friends: welcome note for an invited player, Alan's pick B (first pass, not yet seen in Play)
- `be8777c87` Welcome note: seen in Play at PC and phone size; pinned chest gets a pin, tag under it, phone sizes
- `c6fd1fc54` Bring friends: invite note on the main menu and Invite strip at the desk; welcome note fixes from review
- `f58b08a19` Bring friends: review fixes (grey not-yet chests, phone line back, phone chest beside the note, even room); STATE and docs
- This handoff's commit: decision note (tonight's rulings), lessons, STATE, handoff + LATEST.
- Queued: steps 1-4 above; group button when Alan has a group.

## KNOWLEDGE UPDATED
- docs/decisions/2026-11-30-bring-friends.md: welcome note pick B; Alan's night rulings (repeat forever, how-it-works screen, not just for kids); the old "cap of 5" marked replaced.
- docs/systems/economy-and-shop.md "Bring friends": live 10%, real first match, welcome note, invite buttons; `InviteWelcome.luau` in the Code table.
- docs/workshop/lessons.md: "1" reads as I; popups need phone sizes + sliced sticky note. Memory: not-just-for-kids. STATE rewritten bullet. Checker: OK.

## POINTERS
- Pictures Alan saw: `.planning/friends-welcome-and-invite-notes.jpg`.
- Previous: `handoff-2026-11-30-1822-beta-lane-friends-edge-cases-ruled.md`.
