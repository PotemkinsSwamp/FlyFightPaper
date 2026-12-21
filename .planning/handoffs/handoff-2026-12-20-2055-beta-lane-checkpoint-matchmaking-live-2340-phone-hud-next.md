# HANDOFF — 2026-12-20 — Beta lane checkpoint: the matchmaking mix is live (2340), Creator Hub matchmaking on; phone HUD next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/server/Matchmaking.luau, src/server/MatchmakingAdapter.luau, src/client/BeginnerMatch.luau, src/client/Bootstrap.client.luau, src/server/Leaderboards.luau, src/shared/ProfileSchema.luau, config, docs/decisions
**Time:** 2026-12-20 20:55 -05:00

★ START HERE: Goal: the beta is ready for strangers. Opening action: fix the phone HUD Alan saw on live 2340 ([playtest](../../docs/playtests/2026-12-20-live-2340-first-look.md)): the Boost, Lift and Health bars cover the player's view on a phone, worst once a Boost shows. Done when, at phone size in Play, the bars sit clear of the view (smaller or moved) with everything still readable (design-theory checklist), and Alan has seen before/after. (This checkpoint's own session carries on with it.)

> Read on demand: AGENTS.md → this file → the [matchmaking decision](../../docs/decisions/2026-12-20-matchmaking-mix.md) (built, my calls, Creator Hub settings) → the phone HUD code. Memories: fix-the-annoyance-only, text-fits-its-box, paper-fits-its-content, click-check-like-a-player, look-before-explaining.

## STATE (verify before acting)
- HEAD `1e35e1f59` (main; the Steam lane commits here too), pushed through the GitHub hook. Confirm: `git log --oneline -5`.
- Tests 1,097 passed, 0 failed. Re-run: in `D:/FlyFightSteam` delete `build/tests.log`, then `FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- **Live is 2340** (Alan's publish 20:27; save still 26: never roll back). `python tools/place_versions.py`. Studio: First Fold in Edit, DevMute off, no Dev switches on, streaming on.
- Creator Hub: "Fly Fight mix" applied to the place; `MatchLevel` deletion template (9 of 100); player attribute `Level`.
- Cost this session: no helper agents, no Codex/Astra; 4 muted Plays; 1 web search; 5 test runs; context about 45%.

## NEXT ACTION + PLAN
1. Phone HUD (above). Look first at phone size, then fix only the covering (fix-the-annoyance-only).
2. Live test with a second person: a lone beginner gets their own room; a beginner with a friend gets the message; a beginner friend joins a friend's beginner room; a graduate leaving their room lands in a public room (whether Roblox's scoring picks that one is unknown). Moves only work live.
3. Then: the old skin-count rows `0:*`..`6:*` + `backfill` delete (his go); 12-plane frame rate; going public (his go).

**Holds, his explicit go each:** uploads, publish, place saves by hand, any account setting or page change, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, the screen beyond check Plays, new mechanics or numbers he hasn't asked for, making the game public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## DECISIONS & WHY (this session)
- Alan: only friends share a beginner's room, never strangers (asked; his words in the decision). A lone beginner's device sends its online friends in this game (`GetFriendsOnlineAsync` is device-only); the server checks each with `IsFriendsWith` before using `where`.
- My calls (in the decision, his to reverse): a beginner Roblox places beside a friend is asked too; the question comes only before the first counted match; after that match counts, the next round or Play takes them back to the friend; Experience max difference 20 levels; Play History 0; config applied at once (too few players for Roblox's A/B experiment).
- `MatchLevel` (plain store, level per account) exists because Creator Hub's attribute page offers only plain stores; it appeared after one row (Alan's level 25) was written from Studio.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; commit by exact path; design-theory checklist on screenshots; plan-before-building-features; bots-only-fill-empty-seats.

## CARRY NOTES / GOTCHAS
- Creator Hub matchmaking page: adding a custom signal resets every weight, and a weight typed last may not save; reopen and read the values back.
- `ref` ids on Creator Hub shift after a dialog: the "save" ref clicked "Add custom signal" once. Take fresh refs.
- STATE.md is ~64 KB, far over its 60-line rule; only the beta bullet was updated. A rewrite is its own job.
- Teleports and reserved servers don't run in Studio (`mock`); `devBeginnerOffer` (Dev > Time capsule > Friend message) drives the real answer path.

## WHAT SHIPPED / OTHER QUEUED
- `ea82c0aa2` Matchmaking mix: public rooms are players' rooms; a lone beginner gets a room of their own; a beginner with a friend is asked; graduate after 2 matches
- `207079257` The friend message: a beginner with a friend here is asked to play one beginner match first (Play beginner match / Join friend)
- `1552cf6a3` Each player's level goes to a plain store for Roblox's matchmaking; the Creator Hub settings written for Alan's go
- `ac5bcb140` Only friends share a beginner's room: a lone beginner joins a friend already in one, with no question
- `40ebf82a6` Creator Hub matchmaking set up: MatchLevel deletion template, the Level attribute, Fly Fight mix with Alan's weights
- this checkpoint's commit (playtest note, handoff, LATEST)
- (Steam lane commits in between are that lane's.)

## KNOWLEDGE UPDATED
- docs/systems/tutorial.md (Rooms: the matchmaking mix; BeginnerMatch row), docs/systems/bots.md (graduation 2), docs/systems/saving.md (MatchLevel, nine templates), decision page (built, my calls, Creator Hub settings as made), playtest note (live 2340 first look), STATE beta bullet. Checker: docs OK.

## POINTERS
- `.planning/friend-message-play.png` (the message in Play); Roblox docs create.roblox.com/docs/matchmaking (attributes-and-signals, customize-matchmaking).
