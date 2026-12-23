# 2026-12-22 No target you can't reach, a gentler pellet, and a ring that always takes you in

**Status:** all built 2026-12-22 (late), not published. He picked the pellet's curve C and ruled that the mark follows the whole arc (below); after flying that: "It works better now."

**Alan, 2026-12-22, late evening:**
1. **The ring:** "Depending on the angle you fly in your ring at, sometimes it won't pull you into the disk. It needs to pull you into the disk
   if you enter the ring in any form or fashion."
2. **The target:** "There shouldn't be a target if you cannot reach that target ... you can aim for the orange square, and ... your pellets won't hit
   because they're falling ... the targeting mechanism needs to adjust to the drop of your pellets. And if you can't make it at that range, it needs to not
   show you a targeting indicator ... I think some people might be coming in trying to shoot a plane that's too far away, and then it just doesn't
   work, and they think the game is broken."
3. **The Paper Pellet Gun:** "their arc is still too steep. It's like they're hitting a wall and then falling."

## What the code did before
- **The ring** takes a plane only within 35 degrees of the runway's line left or right, "never from the side", and at most 60 degrees up or down
  (`ServiceRules.linedUp`; `config/gameplay.json` `service.approach_max_angle_degrees`, `approach_max_pitch_degrees`).
- **The mark** shows on planes out to 1,000 studs whatever the gun (`FlightHUD`, `reach`). It allows for the drop only as far as the shot flies true;
  past that it uses the drop at that limit, so every shot at it falls short (`CombatRules.lead`). The pellet flies true for 341 studs: from there to 1,000 the mark is wrong.
- **The pellet:** 28 studs down after 341 (its path 15 degrees below the aim); then it brakes hard and falls: 65 down at 425, 135 at 484, 293 at 527,
  where its path points 82 degrees down. That is the wall he sees (`shot_fall_drag`, `shot_fall_gravity`: shared by every gun).

## What follows from his words (Claude's reading, his to correct)
- Flying **out** through your ring, as at takeoff, does not count as entering it.
- With two guns, each mark shows only within its own gun's reach; none at all when neither reaches.
- Bots shoot whenever a player's mark would show ("whatever the gun's range", 2026-11-08): they follow the new rule too.
- The pellet keeps about the reach and the damage he ruled on earlier the same day ([note](2026-12-22-paperclip-bolt-action-pellet-weaker.md)); what changes is the curve. He picks it by feel.

## What was built
- **The ring:** any angle, your own ring only; a teammate's or a shared desk still wants you lined up, or a chase past it would end in a landing
  (Claude's choice, his to reverse).
- **The mark:** gone where a shot can't get there, and the bracket and line with it. The small dots that show where far enemies are stay.
- **The pellet:** four curves to try on a Dev button (since removed), all 2 damage and 341 studs of reach. How far below the aim, in studs:

| Curve | at 341 | at 500 | at 600 |
|---|---:|---:|---:|
| The old one (live now) | 28 | 172 | never gets there |
| A, nearest the old one | 28 | 96 | 176 |
| B, middle | 18 | 62 | 126 |
| **C, flattest: his pick** | 13 | 41 | 77 |

- **Simulated, the curve is a matter of feel only:** three-Pellet planes win 57, 57, 57 and 58% on the four curves (+- 1), and a first-timer takes down
  5.8 to 6.1 planes in a first match (6.0 before the honest mark).

- **Flown in a muted Play (2026-12-22, FFP Test's window):** dived into the ring at 77 degrees and flown in 71 degrees off the runway's line: both landed (the
  old limits were 60 and 35). With Pellets and Thumbtacks, about 8,000 looks at the screen: the Pellet's mark never past 341 studs, the Thumbtack's never past 490,
  none on a plane out of reach. Bots fought as before, no script errors.

## His ruling after flying it (2026-12-22, late)
"I think we go with C, but also the targeting needs to be dynamic ... even at 500 studs, you should be able to hit a plane ... The orange targeting circle needs
to know where it's going to arrive based off the arc ... If it's just completely out of range, there's no way it could hit it, then there shouldn't be a
targeting circle. But as I played, it felt like there was a lot of times where I could hit a plane and I wasn't getting a targeting circle yet."
- **The first build stopped the mark at 341 studs,** where the pellet stops flying true. Now it solves the whole arc and shows to about 750 studs for the
  Pellet, and as far as it can hit for every gun ([how far each](../systems/weapons.md)). Where it ends is Claude's line: once a shot falls faster than it flies forward.
- **Flown in a muted Play:** three Pellets fired at the circle hit with 168 of 360 shots, some past 400 studs; the circle showed out to 766 studs. The first
  tries of the sum gave a wrong point just past the furthest a shot can go; a test caught it, and now it says "can't get there".
- **Simulated:** three Pellets still win 59% (58% before), and a first-timer still takes down about 6 planes in a first match. About 1 takedown in 7 with Pellets would be past
  341 studs and so pay the 50 of Fold at a Distance.

Pages it touches: [weapons](../systems/weapons.md), [desks and service](../systems/desks-and-service.md), [bots](../systems/bots.md). Back to [decisions](README.md)
