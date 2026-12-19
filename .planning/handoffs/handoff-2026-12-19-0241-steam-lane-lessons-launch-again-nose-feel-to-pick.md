# HANDOFF — 2026-12-19 — Steam: lessons launch again; Alan picks how tightly the nose follows the cursor

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/tools/make_pack.py, D:/FlyFightSteam/tests/play, docs/plan
**Time:** 2026-12-19 02:41 -05:00

★ START HERE: Alan tries the three nose feels (N in the Range or in the air, or Dev > Match > "Nose") and names one: 1 as on Roblox, 2 quicker, 3 quickest. Then
that pair of numbers becomes the only one and the button goes. Done when he says the nose feels right. If a lesson still won't launch for him, ask what he did just before it.
The goal behind it: an exact working copy of the game in Unity, minus the Roblox-only things.

> Read on demand: [the handoff before this](handoff-2026-12-19-0220-steam-lane-lessons-wont-launch-and-nose-lags.md) (shop decisions, what is waiting on him),
> [what doesn't come over from Roblox](../../docs/plan/STEAM-PLAN.md#what-still-doesnt-come-over-from-roblox), `D:/FlyFightSteam/README.md`.

## STATE (verify before acting)
- FlyFightSteam `main` at `56e7cf9`, this PC only, clean: `git -C D:/FlyFightSteam status -sb`. Scripts only; `build/next` needs no new build.
- Checked: ten roads into a lesson (`powershell -File tests\play\lessons.ps1`), rule tests 1042 passed (`$env:EXE='next'; python tools\run_tests.py`), starts 3 of 3.
- Not run after this change: the button crawl (`tests/play/crawl.py`) and the shop runs; neither screen was touched.
- Alan's button copy has all of it.
- Cost: no helper agents, no Codex, no money. Context about 45% full at handoff.

## NEXT ACTION + PLAN
1. His pick of 1, 2 or 3. The numbers are in `tools/make_pack.py` under "The nose's three feels" (how fast the last of a gap closes, and the turning spring).
2. Open to his call: the word pass (about ten notes say "Tap" or "rejoin"), the achievements list, his ears on the sounds.

**Not now, his words 2026-12-19:** "I don't want to do anything with the controller or anything yet." And no newer beta work into Steam "until the beta version is set, and
then the update 1 version is updated".

HOLDS, his go each: Windows' protections (his hands only), money, accounts, the Roblox game and place, Codex's checkouts, publishing, downloads other than sound files,
a window on his screen, any change to the fog's look.

## DECISIONS & WHY (this session)
- Why lessons stuck: from a match's end to the next one's start the desks take no orders; a lesson begun then inherited the lock. The lock is put aside during a lesson and
  comes back with the waiting round. On Roblox a lesson has its own server, so the live game doesn't have this fault.
- The nose is NOT slower than on Roblox: the recorded Roblox turns still match within half a degree. A 19 degree flick takes about 0.6 s, the end creeping. 2 takes 0.35 s,
  3 takes 0.25 s; the fastest turn is the same in all three. Bots keep the Roblox feel, so 2 and 3 help the player a little.
- Feel numbers are his: they sit behind a dev button, and 1 stays the default until he picks.

## CONSTRAINTS / PRINCIPLES
- They/them; plain words; bad news first; hidden test windows; play-test as a player after every change.

## CARRY NOTES / GOTCHAS
- Not measured: whether the crosshair itself moves faster per hand movement than on Roblox (it needs his real mouse). If the nose still trails on 3, ask about that.
- Client test code that moves the mouse must do it in `RunService.PreAnimation`, or the move is cleared before the plane reads it.
- `Rules` tables are read-only in the Steam pack: pass a number along, don't store it there.
- Next script number in `build/h`: 391. Next picture: 9039.
- AAR: the first fix (the button's word) looked finished; pressing on showed the server still refused. A road is tested only when the plane flies.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam `56e7cf9`. FlyFightPaper: `d2684dd0f` (the handoff before this) and this handoff's commit.

## KNOWLEDGE UPDATED
- In the Steam project: README (the lesson test), docs/CHECKED.md (both findings). Docs checker: run with this commit.

## POINTERS
- `D:/FlyFightSteam/tests/play/lessons.luau`, `lessons.ps1`.
