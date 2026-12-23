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

## Where it stands (2026-12-23): both are on
The likely reason below was the reason. A push away is judged from the aim circle now (`touch_guide_leave_deg`), and in Studio Play (iPhone 16 size, four copies weaving,
a scripted thumb) going to another plane at least 8 degrees away worked 10 times in 13, about 1.2 s each; two of the misses were crashes into a wall.

## 2026-12-15: the hook was switched off
**Switched off by Claude the same night** (`touch_hook_on` false in `config/gameplay.json`), after the first check in the real
game. With it off, phones pick the marked plane as before. Built, tested both ways, loaded in First Fold.

**What the Play check showed** (First Fold, phone layout, four copies of a bot's plane weaving 220 studs ahead, a scripted thumb):
- **Staying works:** 45 s and 30 s on the chosen plane with three others crossing it.
- **Leaving doesn't:** a full push toward another plane 8 degrees or more away got there 2 times in 10 (8 s each). The chase test
  outside Studio had said 1.8 s on average, so that test is too kind.
- **The tip works:** shown after 4 s with the ring in reach and no thumb, marked learned once (not all three) after the thumb
  rested, not shown again that match.

**The likely reason, to test first next time:** the guide decides "the thumb is pushing away" from where the **nose** is against the ring
(`FlightController`, `want` and `cos`). With the nose sitting on the ring that direction is nearly random, so on most frames the push counts as
trying, the guide pulls back, and the quarter-second hard push never adds up. Judging the push from the **aim circle**, which is what
the thumb moves, should fix it. The chase test needs the jitter of a real ring before it can be trusted.

## Claude's calls inside it (Alan can reverse)
- **A way to a neighbour.** A quarter second at full stick swings the aim about 27 degrees, right past the plane next door. So the hook
  also moves when the thumb pushes firmly off the hooked plane and then keeps the aim on one other plane for a quarter second
  (`touch_hook_swap_*`). On = at that plane or its lead: only the marked plane has a ring drawn, so nobody can aim at another one's.
  Planes closer than 5 degrees count as overlapping and never swap.

## Why
Before, the ring goes to the plane nearest the aim on every frame, so a pack swaps it many times a match. The sticky pick of
2026-12-14 remembered the old plane after the pilot had pushed away, so it fought the thumb.

The last bit of aiming Alan does by "jiggling": with a resting thumb the nose sat 2.3 degrees off the ring in the real game while the planes weaved hard,
3.7 while steering. (Told him "right on the ring" first, from the test outside Studio; that was too good.) Shots land within 3 degrees.

## Affects
[menus and HUD](../systems/menus-and-hud.md), [tutorial](../systems/tutorial.md); `AimHelp.pick`, `FlightHUD`,
`FlightController`, `MatchTips`.

Back to [decisions](README.md)
