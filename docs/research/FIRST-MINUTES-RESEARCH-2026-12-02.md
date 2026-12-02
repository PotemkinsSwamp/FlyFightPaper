# First minutes research 2026-12-02

What keeps a brand-new player past the first minute and the first three, for the
[first three minutes plan](../plan/FIRST-MINUTES-PLAN.md) (Alan 2026-12-02: research first). How games teach in general
is on [tutorial research](TUTORIAL-RESEARCH-2026-10-18.md); not repeated here. Strength words as on
[player psychology research](PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md): **strong**, **medium**, **weak**, **Roblox's
rule** (Roblox says so itself), **opinion**.

## The short answer
- **Nobody publishes what makes players leave in the first 60 seconds.** No study measured that exact moment; the
  closest measured thing is play time. Roblox publishes advice but no numbers. So every point below is a good bet,
  and our own numbers after launch are the real test.
- **Up-front tutorials don't help games you can learn by trying** (strong, F1). **Teaching at the moment it's needed
  helps** (medium, F1; Roblox's advice too, F5).
- **Side things that don't serve the main goal push more players away than they keep** (medium, F2, F3).
- **Moving, lively feedback keeps people playing; sound alone didn't** (medium, F3).
- **Roblox can put a new player straight into a beginners' room as they join**, with no room move (Roblox's rule, F6).

## Findings
- **F1. Tutorials only paid off in a complex game** (strong for its setting: an A/B test of 8 tutorial designs on over
  45,000 players of three browser games, CHI 2012, Andersen et al.). Tutorials raised play time by up to 29% in the
  complex game (Foldit) and did nothing measurable in the two simpler ones. Their words: tutorials "may not be
  justified for games with mechanics that can be discovered through experimentation." Their findings also say
  "context-sensitivity can improve engagement" (teaching when the thing comes up), "tutorial freedom did not affect
  player behavior" and on-demand help both "harmed and helped". *For us:* steering and shooting can be found by
  trying; Lift, fans and landing at the desk to refill probably can't. (Only the summary and section titles were
  readable; the per-game numbers weren't.)
- **F2. Side goals drove players off** (medium: A/B tests of two browser games, FDG 2011, Andersen et al.). Optional
  side challenges made a few experts play longer and many players play less; in one game the group who quit sooner was
  four times the group who stayed longer. Side goals that **support the main goal** helped without losing anyone.
- **F3. Animations kept people playing; music and sound effects didn't; optional rewards made them play less**
  (medium: A/B tests, CHI 2011, Andersen et al.).
- **F4. Loading steps lose the most players** (weak: a sponsored industry article's case study; after fixing them,
  "1-day retention increased by 10%"). Vendor numbers with no method shown.
- **F5. Roblox's own advice** (Roblox's rule, [onboarding](https://create.roblox.com/docs/production/game-design/onboarding)):
  "New players typically decide their interest in a game within minutes"; teach the essentials, get to the fun
  quickly; keep goals "in highly visible places"; end onboarding with "an intentionally designed moment of joy"; low
  early level steps; test starting gifts and tutorial versions with Experiments. Its
  [funnel example](https://create.roblox.com/docs/production/analytics/funnel-events): a game lost 70% of new players
  at its first real step; the fix offered was pointers in the world, or making that step the first thing you do.
  Roblox counts "first play bounce" (under 60 s, 61-180 s) only for players who came from Home's Recommended for You
  ([discovery](https://create.roblox.com/docs/production/promotion/discovery)), and lists it as "Most important".
- **F6. Beginners' rooms at the door** (Roblox's rule,
  [custom matchmaking](https://create.roblox.com/docs/matchmaking/customize-matchmaking)): a game can give each player
  a saved value ("beginner" or "regular", read from a data store) and each server a matching label
  (`MatchmakingService:SetServerAttribute`), and Roblox scores servers so the joining player lands where the labels
  match, before they ever load in. It's a weighted score, not a hard rule: Roblox's default already weights friends
  above everything else together, and a beginner label can be weighted the same way. Limits: 5 player and 5 server
  values, 2 custom signals per game. Not documented: what happens when no beginners' room has space (we expect a new
  server, unchecked), and it can only be tried in the published game, not Studio.

## What it points to (opinion, built on the findings; Alan decides)
1. A first join goes straight into a match: no tutorial question, no menu (F1, F4, F5).
2. Teach the few things you can't find by trying (Lift, fans, landing to refill) inside that match, the moment they
   come up, with the lessons' pointers (F1, F5). Flight School stays on the Training board.
3. Beginners' rooms chosen at the door with custom matchmaking, so no room move (F6).
4. Nothing beside the main goal in the first match (gift calendar, shop, offers wait); one goal on screen that is the
   main goal (fold planes); a lively first fold; the end of the first match as the moment of joy (F2, F3, F5).

## Sources
- https://grail.cs.washington.edu/projects/game-abtesting/chi2012/ (F1)
- https://grail.cs.washington.edu/projects/game-abtesting/fdg2011 (F2)
- https://grail.cs.washington.edu/projects/game-abtesting/chi2011/ (F3)
- https://gamedeveloper.com/business/how-to-optimize-the-tutorial-for-your-game (F4, sponsored)
- https://create.roblox.com/docs/production/game-design/onboarding (F5)
- https://create.roblox.com/docs/production/analytics/funnel-events (F5)
- https://create.roblox.com/docs/production/promotion/discovery (F5)
- https://create.roblox.com/docs/matchmaking/customize-matchmaking, https://create.roblox.com/docs/matchmaking/attributes-and-signals, https://create.roblox.com/docs/matchmaking/scoring (F6)

Back to [HOME](../HOME.md)
