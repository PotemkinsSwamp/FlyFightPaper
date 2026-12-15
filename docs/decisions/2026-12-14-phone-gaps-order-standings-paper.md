# Phone gaps: bugs first, a Standings button, Paper in the hangar to be designed (2026-12-14)

## What Alan decided
After his phone test ([playtest](../playtests/2026-12-14-phone-aim-guide-good-and-mobile-gaps.md)):
- **Order: bugs first.** 1) the aim guide stops working with two weapon types, 2) the plane stuck in midair at a
  round's end (then crushed at the next round's start), 3) the guide jumping between planes in a group, 4) standings
  and Paper on phones, 5) a check of what phones (and the game) lack compared with PC.
- **Phones get a small "Standings" button** that opens the same report card as Tab on PC (like Roblox games'
  leaderboard button). Its placement is shown to him before it ships.
  **Changed later the same day:** no new button. Tapping the score strip already opens the standings on phones
  (`FlightHUD`, "Standings"). Phones learn it **both** ways (his pick): a one-time match tip ("Tap the score at the top
  to see the standings.", arrow at the score; `MatchTips`, saved key `tipStandings` in `ProfileSchema.TIPS`) and a
  small paper that always says "Tap for standings" under the score on phones.
- **The hangar's Paper count: show him options first** (2-3 designs to pick from) before building. **Picked (same
  day): A, the top-right corner** of the Customize screen, across from its title, using the main menu profile card's
  own Paper tile (paper-stack picture and number). Spots he chose from: `.planning/hangar-paper/paper-count-spots.jpg`.
- **Built 2026-12-15:** the standings paper, its tip and the Paper count ([menus and HUD](../systems/menus-and-hud.md),
  [planes and hangar](../systems/planes-and-hangar.md)); pictures `.planning/standings-paper/`.
  **Alan, same day, on the standings paper:** "a really poor asset ... I would not use that asset" (the notebook slip).
  Three sharp papers from our own art sent to him (`for-alan-3-paper-options.jpg`: A the Gift Calendar's cream torn
  plate `torn6`, Claude's pick; B the blue and C the green menu strip); **his pick: B, blue** ("Do the blue for the standings"), and
  a tap on the clock or on the paper both open it. The Paper count: slightly bigger, no pin and no tape, "just put
  another piece of paper under it and apply layering effects". Both built and checked the same day.
- **What phones lack against PC (checked 2026-12-14):** only the standings hint above and the hangar's Paper count
  (missing on PC too). Every other PC key has a phone button (launch, fresh plane, menu, boost, brake, weapon 2,
  voting, the Range, skipping the tutorial).
- **Buying each extra gun separately: parked** as an idea for later (each gun already adds weight that slows the
  plane, and the bots are the balance test).
- The aim guide itself: "good enough now", "just needs a little bit of refining".

## Why
Phone players could not see how a match stands or what they can afford; the guide now helps, but breaks with two
weapon types and is confused by groups of planes.

## Affects
[menus and HUD](../systems/menus-and-hud.md) (standings, the guide), the hangar
([planes and hangar](../systems/planes-and-hangar.md)), `src/client/FlightController.luau`, `src/client/FlightHUD.luau`.

Back to [decisions](README.md)
