# The phone aim guide hooks one plane and remembers it; a thumb tip that shows until it is learned (2026-12-15)

## What Alan decided
After his phone match ([playtest](../playtests/2026-12-15-aim-guide-groups-and-tip.md)), "go ahead and build both":
- **The hook (phones only).** With a thumb on the stick, the guide hooks the plane nearest the aim, inside its reach. The
  ring stays on it however many others cross or overlap it, until it is folded, out of the guide's range, out of sight or
  off screen for 1 s, the thumb is up for 1 s, or the stick is pushed hard away for a quarter second. Then the plane
  nearest the aim, skipping the one just pushed away for 1 s.
- **The tip.** "Rest your thumb on the stick. It pulls your aim onto the orange ring." shows after 4 s chasing with no
  thumb down, or 3 hard pushes away from one plane in 10 s; at most once a match. It counts as learned only when the
  player has seen it and then used the guide for 3 s, in 3 matches.
- **Out:** the thumb's direction picking the plane. It can't tell 3 or 4 overlapping planes apart.

## Claude's call inside it (Alan can reverse)
**A way to a neighbour.** In the chase test a hard push never reached the plane next to the hooked one: a quarter second at
full stick swings the aim about 27 degrees, right past it, and the guide then pulled back to the old plane. So the hook
also moves when the thumb keeps the aim on one other plane (within 4 degrees) for a quarter second while the hooked one is
6 degrees or more away. Closer than that counts as overlapping and never swaps. All four numbers are `touch_hook_swap_*` in
`config/gameplay.json`.

## Why
Before, the ring went to the plane nearest the aim on every frame, so a pack swapped it many times a match. In the chase
test (four planes weaving through each other, a minute): marker changes 53 to 0 for a steady thumb and 84 to under 1 for a
shaky one; shots landing on the plane chased 64% to 85% and 19% to 42%. The sticky pick of 2026-12-14 remembered the old
plane after the pilot had pushed away, so it fought the thumb; a push away now forgets it.

The last bit of aiming Alan does by "jiggling": a resting thumb lets the guide put the nose right on the ring; while the
thumb steers, the two pull against each other and the nose sits about 1.6 degrees off (same test). Nothing changed there.

## Affects
[menus and HUD](../systems/menus-and-hud.md), [tutorial](../systems/tutorial.md); `AimHelp.pick`, `FlightHUD`,
`FlightController`, `MatchTips`.

Back to [decisions](README.md)
