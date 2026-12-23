# HANDOFF — 2026-12-22 — why new players leave, how small games grow, and the $2,000; next: did the walls fix help?

**Labels:** kind=docs · lane=growth-lane · branch=main · issues=none · areas=docs/research, docs/decisions
**Time:** 2026-12-22 22:15 -05:00

★ START HERE: Tell Alan whether the forgiving walls (live since 21:10, version 2428) made new players stay. Read the live records for first matches ever on 2428 or later and set them beside the 119 before it: **36% still there at 3 minutes, 3 minutes in a match on average.** Done when about 100 have come in, the hours of his paid Earnaldo testers are set apart or named as mixed in, and he has the answer in two sentences. At 21:52 there were 4: too few.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → [how small games grow](../../docs/research/GROWING-THE-GAME-2026-12-22.md). Memories: compare-with-the-same-kind-of-game, check-where-he-played, no-measuring-chores-for-alan, prices-need-other-games-first.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main; the commit hook pushes ("github: pushed"). Several sessions share this checkout: commit by exact path.
- **Public game:** 2428 live. Check: `python tools/place_versions.py`. Other sessions and Alan publish while you talk: check right before saying what is live.
- **Page, read about 20:30:** 318 visits, 4 likes and 3 dislikes (Alan: the likes are his and his friends'), 4 favorites, ages 16+.
- **The ad, read about 20:35:** $10.57 spent, 23,118 views, 461 clicks (2%), 111 plays, still "Learning"; plays can lag 48 hours. **4 of the 100 engaged players** at 17:00.
- No code touched, no Studio use, no test run needed. `python tools/check_docs.py`: see KNOWLEDGE UPDATED.
- Cost last session: no helper agents; one chat on Opus 5.6, about 2 hours, past 40% full (long tool lists and web pages).

## NEXT ACTION + PLAN
1. **The step above:** `python tools/read_matches.py --since 2026-12-22`, then split by `version` (its own "first match ever" lines mix both).
2. **2026-12-25, the ad's count** (Creator Hub > Manage audience): the rule is on the [ads page](../../docs/research/ROBLOX-ADS-2026-12-22.md). Earnaldo's paid players may push it up, so read it beside step 1.
3. **Money, only as the 3-minute number allows:** the [$2,000 proposal](../../docs/research/GROWING-THE-GAME-2026-12-22.md#the-2000-in-order-a-proposal). Alan has seen it and has not ruled on it. Creators belong to the marketing lane.
4. **Waiting on his go, offered tonight and not answered** (bring up only when it fits):
   - **Group posts:** the forum is on (Feedback, General Discussions, Help and Support), but members can't post. Configure Community > Roles > Member > Community: Create posts and Create comments on, Save. An account change, so his click or his yes. A first post was offered.
   - **One-tap question** in a first match, the second time a player goes down: "What's bugging you?", five buttons, about 100 Paper for everyone, the answer kept in the match record. His wish is feedback from players; nobody has used the Feedback button since launch.
   - **Watching five new adults play,** $20 each.
5. The game work itself (beginner bots, ring, aim mark, pellet) is the beta lane's: [its handoff](handoff-2026-12-22-2200-beta-lane-beginner-bots-built-ring-mark-pellet-next.md).

**Holds, his explicit go for each:** any spending, ad or campaign change, account, group or page change, message or post, publish, place saves, anything with Earnaldo.

## DECISIONS & WHY (this session)
- **Crashes stay as they are** ([his words](../../docs/decisions/2026-12-22-crashes-stay-as-they-are.md)): Claude read the crash simulators as our comparison; they are another kind of game. Compare with arcade dogfight games, not simulators of any kind.
- **Earnaldo without its script.** He started a paid tester campaign this evening (after 21:00; start time and number of sessions asked, not answered) and left the tracker out. Told to him: Roblox's policy covers using such a service at all, so some risk to his account stays; his call. The script file in his Downloads holds his campaign key: never copy or post it.
- **No prize draws** for gift cards or Robux through the game or group: Roblox's rules ban it (on the research page).
- **The ad stays on:** Claude first said pause it, then found the walls were live; now it is the measuring stick.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md (hard limits, docs, commits), his global CLAUDE.md (plain words, bad news first), the memories above.

## CARRY NOTES / GOTCHAS
- **He is worried and asks for honest odds.** What was said: 1 or 2 online is what this traffic gives (about 360 new players a day staying 3 minutes is about 1 at a time); how fast they leave is the real problem; if walls and wins don't move the 3-minute number, talk about controls or the idea itself.
- **The strongest clue not yet used:** newcomers alone with bots stayed 1 min 46 s in the middle case, those with someone 6 min 55 s ([beginner plan](../../docs/plan/BEGINNER-WINS-PLAN.md)); friends who come together would stay longer anyway. Its step 5 (strangers together) goes at it.
- In the 15 s after going down a new player quits 29% of the time, against 4% in any other 15 s (110 first matches, version 2414).
- 83 of those 110 were on a phone or tablet.
- Dogfight games to learn from, online that evening: Tiny Skies 1,199, Plane Duels 744, Wings Fight 396 (4,049 on 1 December), Afterburn 376. Skyfront (2,410) is a flight sim.
- Roblox's forum search answers "too many requests" after a few calls; single threads read fine at `devforum.roblox.com/raw/ID`.

## WHAT SHIPPED / OTHER QUEUED
- `b547fd914` Research: how small Roblox games grow, plane games' live player counts, and a proposal for the $2,000
- Then this handoff's commit: the crash decision and the page's correction.
- Queued: the plan above.

## KNOWLEDGE UPDATED
- New: the growth research page, the crash decision. Updated: decisions README, HOME, STATE (one line). Memories: compare-with-the-same-kind-of-game (new), check-where-he-played (what is live changes mid-chat). `tools/check_docs.py`: OK.

## POINTERS
- [First strangers](../../docs/playtests/2026-12-22-the-first-strangers.md) · [Beginner wins plan](../../docs/plan/BEGINNER-WINS-PLAN.md) · [Marketing plan](../../docs/plan/MARKETING-PLAN.md) · [How Roblox picks games](../../docs/research/ROBLOX-DISCOVERY-2026-12-01.md)
