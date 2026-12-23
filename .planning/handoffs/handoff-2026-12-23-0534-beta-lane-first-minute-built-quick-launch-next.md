# HANDOFF: 2026-12-23: build 1 of 6 (the new first minute) is built and tested; quick launch is next

**Labels:** kind=product+ui · lane=beta · branch=main · issues=none · areas=src/client,src/server,docs
**Time:** 2026-12-23 05:34 -05:00

★ START HERE: keep going through the six agreed builds in this session's order; build 2 (quick launch after going down) is next. Done = played as a new player at phone and PC size, tests pass, code in the FFP Test window. This file is a checkpoint, not a stop: Alan asked for one after every build and every ~400k tokens.

> Read on demand: AGENTS.md, then this; [the decision](../../docs/decisions/2026-12-23-the-first-sixty-seconds.md); per build: [hits and upright plan](../../docs/plan/HITS-AND-UPRIGHT-PLAN.md) (2, 5, 6), [easy aim](../../docs/plan/EASY-AIM-PLAN.md) (3), [beginner wins](../../docs/plan/BEGINNER-WINS-PLAN.md) (4).

## STATE
- main `7704a5012`, on GitHub. Tests: 1,178 passed, 1 known failure (the Steam engine has no Shapecast): `rm -f D:/FlyFightSteam/build/tests.log; FFP_GAME=D:/FlyFightPaper python D:/FlyFightSteam/tools/run_tests.py`.
- FFP Test's Studio window (id 209a9a18-9218-4ce3-b29c-19131c57ec36) holds build 1, in Edit, not published. First Fold's window does not have it. Live is 2433, without it.
- Cost: no helper agents.

## NEXT ACTION + PLAN
- Build 2, then 3 easier aim, 4 welcome chest at the first takedown, 5 planes that right themselves, 6 preset guns and how-to-fly lines. Then: tell Alan what to publish (FFP Test first; he presses it) and what to try.
- Alan's go: publishing, uploads, place saves, money, ads, account or page changes. Muted test Plays are covered by his "done and tested" (not while he is playing).

## DECISIONS & WHY (to tell Alan)
- A beginner with a friend already in a players' room still gets the friend question first (his ruling of 2026-12-20).
- "Enemy planes are this way!" is allowed before the first takedown: it serves the 60 seconds.
- An invited player no longer sees the friend's note first; the chest waits on the menu board.
- The goal note says "Take a plane down" instead of "Fold a plane": a new player doesn't know our word yet.
- The tally marks' help note waits for the second match, the Gift Calendar for the next day.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories first-sixty-seconds, wins-must-feel-earned, click-check-like-a-player, commit-by-exact-path.

## CARRY NOTES / GOTCHAS
- In the phone simulator a tap lands at AbsolutePosition + 59 in x, y as it is.
- Other sessions' files, not to touch: docs/plan/MARKETING-PLAN.md, tools/art/hero.py.old, tools/face_rig.py.
- After about 20 slow players on 2433 read `python tools/read_matches.py`, then `COIN` in LightMode.luau goes to false. The ad's count is due 2026-12-25.
- Someone who never launches in their whole first match gets no chest moment then (it needs a launch).

## WHAT SHIPPED / OTHER QUEUED
- `7704a5012` A new player lands at the desk, taps once and flies.

## KNOWLEDGE UPDATED
- docs/systems/tutorial.md (first visit rewritten), docs/workshop/testing.md (the brand-new player), the decision's status, STATE.md. Checker: OK.

## POINTERS
- src/client/MenuController.luau `Menu.straight`, FirstVisit.luau, MatchTips.luau, Loading.luau `Loading.straight`.
