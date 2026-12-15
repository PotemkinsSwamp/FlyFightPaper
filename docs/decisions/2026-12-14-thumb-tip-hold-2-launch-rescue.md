# Thumb tip, a held 2 waits for its diamond, and the launch rescue (2026-12-14)

## What Alan decided
After his phone test ([playtest](../playtests/2026-12-14-aim-guide-needs-thumb-desk-dive.md)), "yes build all three":
- **Thumb tip (phones):** after 4 s chasing a plane with its orange ring in the aim guide's reach (25 degrees, 800
  studs) and no thumb on the stick, a match hint with an arrow at the stick's corner: "Rest your thumb on the stick. It
  pulls your aim onto the orange ring." At most once a match; gone for good after 3 s of the same chase with a thumb
  down (`tipThumb`). The guide still needs the thumb (his rule: "if you're actively trying").
- **A held 2 waits for its diamond (phones; replaced 2026-12-15 by [the switch](2026-12-15-aim-locks-last-weapon-smooth-first-launch.md)):** a one-shot-at-a-time weapon on 2 (crayon, pencil, thumbtack...) fires
  when its blue diamond turns red or yellow (the shots land), FIRE's auto-fire rule, then again as each shot is ready
  while it stays on. Let go first and it doesn't fire. Sprays (pellets, rubber bands) and lock-ons fire at once.
  Settings > Auto-fire off turns it off too (Claude's call: the same switch as FIRE's).
- **Launch rescue:** in the 3-second bubble after a takeoff the room costs nothing, and a plane stuck against it for
  0.5 s (`launch_rescue_stuck_seconds`) is put back where its takeoff ends, still flying. Each rescue writes a server
  warning (where it was, how far from the handover, the player's ping) to find the real cause.

- **The faster gun on FIRE (phones; asked and OK'd later the same evening, "yes build it that way"):** the big FIRE
  button fires the weapon type with more shots a second (pellets 10, thumbtack 3, crayon 0.5); the orange ring,
  auto-fire and the guide's orange go with it; 2 gets the other with the blue diamond. Settings > Controls switch, on
  by default; off = the front gun on FIRE. PC and bots unchanged. Claude's calls: the switch reads "Fast gun on FIRE"
  ("Faster gun on FIRE" ran past the page on a phone); a burst gun counts its shots over the burst's whole time.

## Why
The guide worked all along but nobody would guess the thumb; the first shot of a slow weapon was spent before the guide
could help; the desk fold was unfair and its cause is unknown (the code shows none; a phone still loading may carry on
from a stale spot when the server hands it the plane).

## Affects
[menus and HUD](../systems/menus-and-hud.md), [tutorial](../systems/tutorial.md), [desks and service](../systems/desks-and-service.md),
`src/client/CombatController.luau`, `src/client/MatchTips.luau`, `src/server/FlightService.luau`, `config/gameplay.json`.

Back to [decisions](README.md)
