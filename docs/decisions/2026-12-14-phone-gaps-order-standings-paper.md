# Phone gaps: bugs first, a Standings button, Paper in the hangar to be designed (2026-12-14)

## What Alan decided
After his phone test ([playtest](../playtests/2026-12-14-phone-aim-guide-good-and-mobile-gaps.md)):
- **Order: bugs first.** 1) the aim guide stops working with two weapon types, 2) the plane stuck in midair at a
  round's end (then crushed at the next round's start), 3) the guide jumping between planes in a group, 4) standings
  and Paper on phones, 5) a check of what phones (and the game) lack compared with PC.
- **Phones get a small "Standings" button** that opens the same report card as Tab on PC (like Roblox games'
  leaderboard button). Its placement is shown to him before it ships.
- **The hangar's Paper count: show him options first** (2-3 designs to pick from) before building.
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
