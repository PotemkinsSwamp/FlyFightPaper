# HANDOFF — 2027-01-01 — The duel's ending is rebuilt, the emote strip is in

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client,src/shared,config,docs
**Time:** 2027-01-01 19:23 -05:00

★ START HERE: get Alan's word on the new ending and the bots in Studio's Play, then, on his go, save and publish to FFP Test (389 there, without any of tonight's work); done when he has played it there.

> Read on demand: CLAUDE.md, this, [duels](../../docs/systems/duels.md), [bots](../../docs/systems/bots.md).

## STATE
- HEAD e14b5843b on main, pushed. Code synced into the FFP Test Studio window, place not saved.
- Tests: 1,462 pass, 1 fails (Shapecast, known). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`
- Public game 2520, untouched.
- Cost: no agents; one session.

## NEXT ACTION + PLAN
1. Alan looks (list in "Carry notes"); fix what he names.
2. His go: save, publish to FFP Test. He plays duels and Paper Grab there by Wednesday January 6.
3. Then the power-ups talk (his word: only after this). January 7, 4 pm New York: 0.5 starts.

HOLDS (his explicit go, each): publish, saves by hand, uploads, a Play while he is at the PC, products and prices, the public game.

## DECISIONS & WHY
- [The ending hits and lasts as long as the emote](../../docs/decisions/2027-01-01-the-duel-ending-hits.md): 18 s is only the server's limit; the scene hands over when the emotes are done.
- When the front winner's emote fills the lens before the partner is done, the front one waits. Looks odd in code, keeps both seen.
- The emote strip writes the same choice as the Emotes page, half a second after the last tap, so quick taps are one save.
- Bottom row of the between-rounds screen is 0.85 on tablets: three papers did not fit beside each other.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memory: studio-play-is-shared, one-studio-per-cloud-place, emotes-on-odd-avatar-bodies.

## CARRY NOTES / GOTCHAS
- Not seen or heard by anybody: the title and names slamming in on the roof, all its sounds, hands bent onto props, the strip's change saved by a real server, bots under fire in the town.
- Test copy for screens: the fake screen size in the script must match the window, or sizes lie (an hour-old "overlap" was that).
- Still open: doubled letters when typing a code on a phone, the misspelling with a C, keep the Marksman.
- Everything else carried: the previous handoffs of the beta lane.

## WHAT SHIPPED / OTHER QUEUED
- e14b5843b The duel's ending hits: knocks, scraps and a slammed card, every emote plays to its end, emote change between rounds.

## KNOWLEDGE UPDATED
- docs/systems/duels.md, emote pages A+ and Fold It Up, a decision, Alan's playtest page. Checker OK.

## POINTERS
- `src/client/DuelRoof.luau` (EMOTES, PARTNERS), `src/client/DuelScreens.luau` (emotes, slam).
