# HANDOFF: 2026-12-27: the creators' unlock waits in the public game's Studio for Alan's Publish

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/server, src/client, tests, docs
**Time:** 2026-12-27 17:42 -05:00

★ START HERE: Alan publishes the public game; then, with his yes, put the three creators' numbers in the live setting `creators`. Done = the new version is live and a creator's next join gives the gift (a preview is due about 2026-12-30).

> Read on demand: AGENTS.md; `docs/decisions/2026-12-27-creators-get-everything-unlocked.md`; `docs/plan/CLIP-SCRIPTS.md` section 6.

## STATE
- Public game's Studio (`051d6eb6-93f1-47e8-99e9-fcd304947eed`, Edit): the seven creator files copied in and checked by fingerprint against the repo; not saved, not published. Live version still **2515**. Four files there stay older on purpose (filming only): RoundEnd, AvatarService, BotService, RoundRuntime.
- FFP Test's Studio (`510d1509-c05a-4828-a5ea-124a3d8f55ea`): all of it in, unmuted, its real Bootstrap back. Play checks done: gift at the open menu and at joining, PC and iPhone 13 size, two chests.
- Tests: 1,273 passed, 1 known failure; `BotView.spec` "film bots" also fails on some runs (filming only, the gap is just over 200 studs).
- Page video: rough 6 (45 s) is final ("Ok thats good"), not uploaded; upload copy `.planning/clips-out/fly-fight-paper-page-video-2.mp4`. The 53 s one was still under review on 2026-12-27 in the evening; 1 of 3 tries left until 2027-01-21.
- Cost: no agents.

## NEXT ACTION + PLAN
1. After his Publish: read the live version, then the live setting (numbers in `private/creators/roblox-accounts.md`), only with his yes. 2. The video's verdict: approved or refused, then ask him for the last upload. 3. As in the 15:40 checkpoint: 2515's records, the 20 old plane-part items off sale, `ms.ours` on his iPhone 12.
- Alan's go, each: publishing, the live settings, the last upload try, removing the video in review, any recording, bot matches, a Play while he is at the PC.

## DECISIONS & WHY
- Alan: a creator's chest prize is always shown as new ("no duplicate thing"). The chances are everyone's; the repeat's Paper is still paid, because the odds page promises it.
- The odds page ("Owned") and the shop ("You own it") stay true for creators; told him, he can change it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md. No creator names or numbers on GitHub. Never "Publish As" on the public game.

## CARRY NOTES / GOTCHAS
- Clicks through Studio's MCP: x and y are the button's `AbsolutePosition`, not the picture's pixels; on the simulated iPhone 13 add 47 to x.
- Comparing Studio with the repo: turn CRLF into LF on both sides first, or files with mixed line ends look changed.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`.

## WHAT SHIPPED / OTHER QUEUED
- `8baa5a230` video final; `00f8fb9f5` creators checked; `6a368763d` prizes shown as new. Queued: as in the 15:40 checkpoint.

## KNOWLEDGE UPDATED
- The decision page; clip scripts; docs check run by the commit.

## POINTERS
- [The checkpoint before](handoff-2026-12-27-1633-beta-lane-video-45s-creators-unlock.md), [15:40](handoff-2026-12-27-1540-beta-lane-page-video-weapons-rough.md).
