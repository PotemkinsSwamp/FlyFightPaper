# Fold effects in ThreeMaps

[Stuffing Burst reference](../concepts/stuffing-burst.png) | [Live checks](../../../docs/playtests/2026-12-17-stuffing-burst.md) | [Ownership and camera choice](../../../docs/decisions/2026-12-17-fold-effects.md)

## Try it

In ThreeMaps, ordinary opponents start with Stuffing Burst. Dev > Bots > Bot folds switches all Studio bots between Stuffing Burst and Classic, including future spawns. This leaves human choices unchanged. A normal enemy fold uses the attacker's setting. For a quick check, use Dev > Match > Fold cam (a bot folds you).

From the desk use Dev > Match > Test Stuffing Burst. This launches a plane and uses the existing server hit path. When the test is solo with bots disabled, one temporary opponent called Button appears and leaves after 16 seconds. The test button forces the attacking bot's effect for this one hit. Try a normal solo crash too. For an outgoing test use Dev > Bots > Spawn bots and Dev > Match > Fold a bot.

In the main menu, open the Free Stage 35 card in Flight Pass to equip the effect or go back to Classic. The trial defaults to the effect once earned. The new Looks binder is still a separate concept.

## Implementation

- [install.py](install.py) adapts the offline build after the Plush and orbit steps. The server uses credited ownership and sends the result in the death event as well as on the defeated model. The normal paper hit is suppressed only for the final impact of a custom fold.
- [StuffingBurst.luau](StuffingBurst.luau) compresses the plane before releasing the approved tufts and Loose Threads buttons, stitched patches, wedge stars and striped cylinder cords. All pieces are solid geometry. Gravity, air resistance and arena sweeps animate the groups. The camera follows their average position until cleanup at 2.53 seconds. Only the contact samples hit the scenery. The loose pieces have no gameplay collisions. The pop and flutter reuse existing sounds. Distant or concurrent effects use fewer pieces. Unused props are pooled with a cap per kind.
- [FlightPass.luau](../FlightPass.luau) stores the selection with the profile extensions. The [pass checks](../PassChecks.luau) run in a fresh ThreeMaps server before entering a match or enabling the unlocked account.
- The Fold Cam waits for client completion, with a 3.2-second failsafe. Classic keeps its usual delay. Do not advance the camera using only elapsed server time. Recheck multiple simultaneous folds and walls on a phone before release.
