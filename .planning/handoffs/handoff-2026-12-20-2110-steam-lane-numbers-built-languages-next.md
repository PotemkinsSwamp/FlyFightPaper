# HANDOFF — 2026-12-20 — Steam: the game's numbers are kept in our bank; the four languages next

**Labels:** kind=product · lane=steam · branch=main · issues= · areas=D:/FlyFightSteam/engine/services.luau, engine/teller.luau, bank/numbers.py
**Time:** 2026-12-20 21:10 -05:00

★ START HERE: **the four languages** (Spanish, Portuguese (Brazil), Simplified Chinese, Russian; Alan 2026-12-20,
[decision](../../docs/decisions/2026-12-20-steam-numbers-and-languages-next-achievements-wait.md)). First the fonts for Chinese and Russian
(his go is given: free Google Fonts, safe-download rules), a sample line in each shown to him; then translated words on every screen and a
language choice in Settings. Done when each of the five languages shows on every screen, checked on pictures. Goal behind it: a full working
copy of the game in Unity, minus Roblox-only things.

> A checkpoint at the 40% mark: the same session carries on. Everything not repeated here stands as written in
> [the 20:40 handoff](handoff-2026-12-20-2040-steam-lane-online-steps-done-numbers-and-languages-next.md) (holds, decisions, gotchas, the languages plan).

## STATE (verify before acting)
- FlyFightSteam `main` at the README commit after `b314b1b`, clean. Pack 313 scripts; build 358 in Alan's copy (no C# change since).
- Rule tests 1,097 passed, 0 failed (`python tools\run_tests.py` in D:\FlyFightSteam). Squad `friends` case passes, and its bank then held 43 records
  of the game's numbers: 15 from the home games through the teller, 28 from the room (`python bank\numbers.py build\bank-test1 <day>`).
- Cost: no money, nothing downloaded. One web search (Steam's language shares).

## NEXT ACTION + PLAN
1. Languages, as planned in the 20:40 handoff.
2. After that: the release items are Alan's hands (accounts, rented machine, Easy Anti-Cheat, the privacy note with the lawyer item).

## DECISIONS & WHY (this stretch)
- **Numbers are kept as Roblox's calls would send them**: `{ e, u, a, t }`, written in batches (half a minute, and when a server closes) to the
  bank's "Numbers" store, keyed by day. A home game may only report its own player, at most 500 records a batch and one batch in 20 s:
  it runs on the player's PC.

## CONSTRAINTS / PRINCIPLES
- As in the 20:40 handoff.

## CARRY NOTES / GOTCHAS
- Keys are dated in UTC: in the evening (US) the day is already tomorrow's.
- Next script in `build/h`: 579. Next build: 359. Next own picture: 9096.

## WHAT SHIPPED / OTHER QUEUED
- FlyFightSteam: `b314b1b` the game's numbers · README line for `bank/numbers.py`.
- FlyFightPaper: `40afbe3ec` the 20:40 handoff · plan row: numbers built · this checkpoint.

## KNOWLEDGE UPDATED
- Steam plan "Missing" table: the numbers row says built. Checker: docs OK, 515 pages.

## POINTERS
- `engine/services.luau` (the AnalyticsService part), `engine/teller.luau` (`numbers`, `W.sendNumbers`), `bank/numbers.py`.
