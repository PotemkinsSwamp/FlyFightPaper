# Tally marks plan

**Status:** approved 2026-12-01 (top half, the 15 minutes, the friends' stacking allowed); being built. The idea is his
([decision](../decisions/2026-12-01-aim-for-the-charts-loop.md), fifth round): a pencil mark per properly played match
(two for a top 3; now the top half), 1% Paper each up to 20%, where it stays; leaving more than 15 minutes rubs them out; shown on the desk
or hangar, not the plane or the name; prestige may raise it later. No code until he OKs.

## What the player sees
1. **A properly played match draws a pencil mark; finishing in the top half of the match's scoreboard draws two.**
   The top half is by your own score among everyone in the match, so a good player on a losing team still gets it
   (Alan, 2026-12-01: top 3 "is punishing people really hard if they're not good"; top half, 2/3 or 3/4, whichever
   makes more sense). Top half: a real reason to try hard on every match, while a weaker player still gets a mark every
   match and never loses one. With 3/4 the second mark comes almost every match and stops being a push. "Properly
   played" is the check the match-finish bonus already uses, never shown: at least 2 minutes active and 3 real fight
   moments.
2. **Each mark is +1% Paper from matches,** up to 20 marks (+20%): four bundles of five, the fifth stroke crossing the
   four. At 20 it stays at 20; more matches add nothing more until prestige raises it (a later review).
3. **The report card shows it every match, in the top-right box that showed your place** (Alan 2026-12-02,
   [decision](../decisions/2026-12-01-aim-for-the-charts-loop.md)): all 20 marks drawn faint, the ones you have filled
   in, with "+7% Paper"; the new mark fills in and it reads "+8%". A match pays with the marks you had when it started.
4. **Nothing in a match takes a mark away:** not a loss, not being folded, not a match that failed the check (it just
   draws none). Alan: losing them to one bad match "kind of sucks".
5. **Leaving the game for more than 15 minutes rubs them all out;** back within 15 minutes and they're still there (the
   same 15 minutes as the [playtime map](PLAYTIME-REWARDS-PLAN.md)). Under the marks: "Away 15 minutes rubs them out."
   *Why not keep them all day* (Alan's question): Roblox counts a player once a day for days played, and Home counts
   playtime only to 60 minutes a day, so a second visit the same day adds little; what staying feeds is the
   players-online count (Top Playing Now, the number on our tile). Marks that last all day would make leaving free and
   take away the reason to stay. The daily gift is what brings players back each day.
6. **Where the marks live:** the report card's top-right box (built 2026-12-02), and carved into the player's
   [desk](../systems/desks-and-service.md) on the pilot's left of the runway, only the marks held, scratched in at rough
   angles (Alan 2026-12-02: not on the hangar; the first picture was too neat). Built 2026-12-02 (`DeskTally`): his pick, cut
   into the wood, two bundles a row like the report card's box; approved in Play. **Bots carry marks too** so they look
   like real players (Alan 2026-12-02): a third of match bots sit down with none, the rest 1 to 19 (about half 5 or
   fewer, 1 in 7 at 15 or more), then they earn like players; desk only, nothing paid (`config/economy.json` `tally`). How the game explains them: on the report card (decision note, tenth round; built 2026-12-02 as `TallyHelp`).

## The numbers
- A match pays about 430 Paper before the jar ([pacing](../systems/economy-and-shop.md)), so a mark is about 4 Paper a
  match; 20 marks about 86 more a match, about 600 more an hour.
- It adds to the friends' bonus (+10% a friend, up to +50%): up to +70% together. A 2x Paper boost doubles it, as it
  does the friends' bonus. Paper only, not XP; not the daily gift or the map.
- **Time to 20 marks:** matches are the same length for everyone; only the second mark changes it. An average player
  is in the top half about every other match: about 14 matches, **about 2 hours**. Always in the top half: 10 matches,
  about 1½ hours; never: 20 matches, about 2¾ hours. The bonus is fullest for the player who stays.
- **Stacked with friends: allowed** (Alan, 2026-12-01). +70% needs 5 friends playing together for about 2 hours ("if
  anybody does that, they deserve it"), and Roblox ranks games where friends play together, so friends grouping up for
  the bonus helps us ([bring friends](../decisions/2026-11-30-bring-friends.md)).

## Why it should work
- *The moment:* the report card, choosing between one more match and leaving. *The feeling:* "I've built this up; leaving
  throws it away."
- A streak holds players by what they would lose (P2, medium for games): the marks grow, so leaving costs more the
  longer you stay. Show what's put in (P9, medium): the marks are the player's record of the session.
- Built on what exists: a match bonus line on the report card and the friends' bonus code (`EconomyRules`). Not a
  second streak: the fold streak lasts one life; this one carries across matches.
- Opinion, not research: that it lengthens sessions in a shooter. Hence the number below.

## How we'll know
Matches per session and session length (not counted today: the build's first step, so there's a before); marks held
when players leave. Rethink if sessions don't lengthen, or if most players leave with fewer than 5 marks.

## Building it (after Alan's OK)
- Server: marks and the time the player left saved with the profile; the bonus as one function next to the friends'
  bonus, with unit tests; numbers in `config/economy.json`.
- Client: the report-card line; the desk drawing (picture first).
- Cost: about half a session plus the picture; no uploads unless the drawing needs a new piece (preview first).

## Related
[Playtime rewards](PLAYTIME-REWARDS-PLAN.md) · [Daily gift](DAILY-GIFT-PLAN.md) ·
[Charts research](CHARTS-RESEARCH-PLAN.md) · [Economy and shop](../systems/economy-and-shop.md)
