# HANDOFF — 2026-11-30 — Bring friends: Alan ruled the edge cases; build them, then the invite note

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=docs/decisions/2026-11-30-bring-friends.md
**Time:** 2026-11-30 18:22 -05:00

★ START HERE: Goal: the friends features behave the way Alan ruled after thinking through the edge cases, and players can see them. First: make the friends' 10% count live (each Paper event during a match gets +10% per friend in the match at that moment; the end-of-match bonus gets it for friends still there), and make the invite gift wait for a real first match (the "qualified" test). Done when tests cover both (two friends in a match, one leaves halfway → their 10% stops; an idle first match gives no gift, a real one does) and pass in Play.

> Read on demand: AGENTS.md → this file → the previous handoff `handoff-2026-11-30-1757-beta-lane-friends-built-invite-note-next.md` (state, holds, the invite note plan, carries) → the decision's "Edge cases" section. Code: `src/server/RoundRuntime.luau` (`earnings`: per-event Paper; `queueSettlement`: today's whole-match friends' bonus and the invite gift trigger), `MatchService` (`present`, `qualified`), `tests/unit/FriendsSave.spec.luau`, `RoundRuntime.spec.luau`.

## STATE (verify before acting)
- HEAD = this handoff's commit on `main`, pushed. Tests 816/816 at `bd2af5036` (re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`).
- Code today: friends' bonus is whole-match (friends present at the end, 10% of the 1x total, added to the final bonus); the invite gift comes after any first match with the player present. Both change per the rulings.
- Cost since the last handoff: no agents; ~25 min of talk; context ~55% at handoff.

## NEXT ACTION + PLAN
1. **Live friends' 10%** (above). Bonus Paper can't ride the 1x/2x multiplier (`validMultiplier` allows only 1 or 2): accrue it per player as events are accepted and pay it with the final bonus (a leaver gets theirs too); boosts still double it. The report card line shows the friends who counted.
2. **Real first match**: the invite gift needs `qualified`; tell the player when a match didn't count ("Fly and fight a whole match to get your gift").
3. **Welcome note for an invited player** on first arrival: who invited them, play one real match for a Paper chest. New screen piece: design-theory, Alan's look first.
4. **Invite note on the main menu + desk strip** (previous handoff's step 1).
5. Live check with two real accounts that are friends (bonus, invite gift, thank-you chest), then ranks, reminders.
- **HOLDS:** as in the previous handoff (uploads, place saves, publish, new mechanics/numbers, approved looks, Studio Play while Alan works, mouse nudge only for pictures, no screen control).

## DECISIONS & WHY (this session, after the first handoff)
- Live 10%: fair to the player whose friend leaves, and it matches how Paper is already paid (per event).
- Friendships made mid-session don't count until a rejoin: stops adding strangers for points.
- No time limit on invites (Roblox's link never expires); fake accounts allowed (Alan: "let them"); cap of 5 stays.
- All in the decision note's "Edge cases" section.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories: plan-before-building-features, codex-code-jobs-broken-new-pc, alan-does-play-checks, mute-studio-tests.

## CARRY NOTES / GOTCHAS
- Match result rows are frozen in tests: keep per-row extras in side tables. Codex can't do code jobs on this PC. Studio Play left running is likely mine, not Alan's: ask, don't assume.

## WHAT SHIPPED / OTHER QUEUED
- Shipped since the last handoff: this commit (decision note "Edge cases", this handoff, LATEST).
- Queued: steps 1-5 above; group button when Alan has a group.

## KNOWLEDGE UPDATED
- docs/decisions/2026-11-30-bring-friends.md: "Edge cases" section. Checker: OK.

## POINTERS
- Previous: `handoff-2026-11-30-1757-beta-lane-friends-built-invite-note-next.md`.
