# Phone aim guide: built on Alan's OK (2026-12-14)

## What Alan decided
- "yes" to the [plan](../plan/PHONE-AIM-GUIDE-PLAN.md)'s numbers: on phones, while the thumb steers toward the plane
  being chased, the aim follows its lead ring (70% of its movement) and drifts onto it (at most 15 degrees a second),
  within 10 degrees and 800 studs, eased in over 0.3 s, letting go for half a second when the pilot pushes away;
  a Settings switch "Aim guide", on by default.

- After his phone test the same day (published build): "it barely helps", too easy to shake; it must keep you locked
  on more but still take effort. He OK'd stronger numbers: follow 90% (top 80 degrees a second), pull top 35, starts
  within 15 degrees, full strength within 7; a hard push away still lets go. Then "save and publish".

- After that build on his phone: "doesn't work at all". Measured with a moving test thumb
  ([playtest](../playtests/2026-12-14-aim-guide-real-thumb-and-strong-bots.md)): the guide puts the aim circle on the
  ring more, but the shots go where the nose points and the nose trails the circle, so few more shots land. Offered
  wider shot help, the guide steering the nose, both, or no change: **he picked "Guide steers the nose"** (the guide
  also turns the plane's nose toward the lead ring, not only the aim circle). Next: a how-it-works note with its
  numbers for his OK, then build, then shots-land measured guide on and off.

## Why
Phone players could not stay on a weaving plane: the thumb has to chase every wiggle. Shooters on pads and phones solve
it with a follow and a gentle pull that work only while the player is already steering toward the target.

## Calls I made (to review)
- "Pushes away" means a hard push (75% of the stick): with every push away counted, the simulated thumb, a little late
  on a weaving plane, kept the guide off most of the time and gained nothing.
- The follow has a top speed of 40 degrees a second, so follow and pull together stay under half the thumb's 110.

## Affects
[menus and HUD](../systems/menus-and-hud.md) (the aim help), `src/shared/AimHelp.luau`, `src/client/FlightController.luau`,
`src/client/TouchControls.luau`, `src/client/SettingsScreen.luau`, `config/gameplay.json`.

Back to [decisions](README.md)
