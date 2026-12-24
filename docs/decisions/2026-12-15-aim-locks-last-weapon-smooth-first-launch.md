# The aim locks onto the weapon fired last; the first launch is smooth and always thrown (2026-12-15)

## What Alan decided
After trying the last build ([playtest](../playtests/2026-12-15-aim-switch-and-first-launch.md)):
- **The aim guide's lock is a switch (phones).** It locks onto the weapon whose button was pressed last: tap 2 and it
  pulls onto the blue diamond; press FIRE and it goes back to the orange ring. Holding 2 to aim is gone: "if the only
  way for it to lock on is to hold it, that doesn't work", because a crayon or pencil could not be timed.
- **A match tip says so, "probably a few times":** "Tap 2 and your aim locks onto the blue diamond. FIRE switches it
  back.", in three matches, once each.
- **The launch must be smooth every time, with the throw, above all the first one:** "I wish we could just solve the
  problem". The rescue alone "looks very bad and stuttery".
- **Small planes get less Lift:** "I think we should do that" (backlog B13). Numbers OK'd the same day: Swift Fold 80 s, Racing
  Fold 72, Classic Fold 98, Courier Fold 106, Gunships unchanged.

## Claude's calls inside it (Alan can reverse)
- A tap on 2 fires at once; a held 2 fires again as each shot is ready. The wait for the diamond is taken out with the
  hold (it would swallow a timed tap).
- Auto-fire never takes the lock back: only his own press does. The lock stays through a fold.
- LAUNCH pressed before the kid is in the chair says "Get ready..." and goes by itself, after 5 s at most.
  (Replaced 2026-12-23: [it goes at once](2026-12-23-your-own-day-launch-at-once.md).)

## Why the launch went wrong
The server flew the takeoff and handed the plane to the player's device at its end. A phone still loading drew it in
lurches, and after a freeze it got the plane while its own copy was still on the runway, at desk height: a nudge down
put it into the desk. Reproduced in Studio with a 2.5 s freeze: the plane was handed over 79 studs out instead of about
235. The throw was skipped because the kid sat down 0.8 s (1 s and more on a slow link) after the desk opened, and
LAUNCH did not wait.

## Affects
[desks and service](../systems/desks-and-service.md), [menus and HUD](../systems/menus-and-hud.md),
[tutorial](../systems/tutorial.md). Replaces the held-2 rule in
[the thumb tip note](2026-12-14-thumb-tip-hold-2-launch-rescue.md); the launch rescue stays as a net.

Back to [decisions](README.md)
