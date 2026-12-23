# 2026-12-22 No target you can't reach, a gentler pellet, and a ring that always takes you in

**Status:** his words, not built. The causes were read in the code, not yet tried in Play.

**Alan, 2026-12-22, late evening:**
1. **The ring:** "Depending on the angle you fly in your ring at, sometimes it won't pull you into the disk. It needs to pull you into the disk
   if you enter the ring in any form or fashion."
2. **The target:** "There shouldn't be a target if you cannot reach that target ... you can aim for the orange square, and ... your pellets won't hit
   because they're falling ... the targeting mechanism needs to adjust to the drop of your pellets. And if you can't make it at that range, it needs to not
   show you a targeting indicator ... I think some people might be coming in trying to shoot a plane that's too far away, and then it just doesn't
   work, and they think the game is broken."
3. **The Paper Pellet Gun:** "their arc is still too steep. It's like they're hitting a wall and then falling."

## What the code does today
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

Pages it touches: [weapons](../systems/weapons.md), [desks and service](../systems/desks-and-service.md), [bots](../systems/bots.md). Back to [decisions](README.md)
