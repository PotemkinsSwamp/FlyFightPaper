# Rounds never stop: winners' moment, a safe vote lap, next round where you are

**Decided:** 2026-10-17 (Alan)  
**Status:** the winners' moment is in force; the vote lap is replaced by [the break in your Hangar](2026-12-26-the-break-in-your-hangar.md) (2026-12-26, built, in FFP Test 196, not in the public game)

## Decision
When a round ends, nobody is sent to a results menu. Instead:
1. **"Pencils down!"**: the round end is announced in-game; planes glide on a safe autopilot (no crashing, no damage).
2. **Winners' moment (about 8 s):** the camera shows the desks; the top 3 (or the winning team's best 3) jump up on
   their desks and emote. The round's results show on a paper scoreboard beside them (nobody is flying, so it is
   safe to read).
3. **Vote lap (about 20 s):** everyone flies freely with no damage; walls bounce you off instead of crashing you.
   Three big paper rings appear mid-room, one per mode (later: per map), each with its picture and live vote count.
   Fly through one to vote. Backup: press 1/2/3 or click the small card at the top. The chalkboard keeps the top
   scores up during the lap.
4. **The next round starts where everyone is**, with no relaunch; planes change colour if the mode changes.
- XP, level and the next unlock show on the main menu board and in the hangar, reachable mid-match through Menu
  without leaving the game.

## Revised after Alan tried the first pass (2026-10-17)
- **The winners' moment is a cutscene**, not the live room: planes go on autopilot and the camera glides from
  wherever you are (your plane, or the hangar) into the **middle three desks of the row nearest the chalkboard**.
  In the cutscene the students at those desks are replaced by the round's top 3 (whole round in free-for-all; the
  winning team's top 3 in team modes). They stand up from their chairs, jump onto the desks and emote for about 10
  seconds while the results card shows, then the camera glides back to where you were. No loading screen, no hard
  cut: it must look like the same room. Emotes may later become things players buy.
- **Results card, more detail:** per pilot folds, assists and crashes beside points; your own Paper and XP from the
  round with your level bar filling; in team rounds names in red or blue and both team totals at the top.
- **Vote rings:** on the window wall, much larger, and not paper rings: something that stands out, and it must be
  obvious where to fly the moment the vote starts (Alan couldn't find the first-pass rings).
- **Dev panel:** a Studio button that ends the match now, to test the round end.

## Revised again after Alan saw the cutscene (2026-10-17, evening)
- **Camera dead centre, straight on:** 1st place on the middle desk, 2nd and 3rd either side, all three desks front
  and centre (not at an angle with 3rd nearest the camera). It should feel like the camera zooms into the desks.
- **Nothing in the way:** it is a cutscene, not the live room. The town and the ceiling decorations move away or
  vanish on your screen so they never block the shot; only the three desks and their hangars (runway, arch) stay.
  No desk landing rings ("fly-in paper circles"), no planes or name tags in the shot.
- **Smoother animation:** standing up and jumping onto the desk look rigid; find a way to get real control over
  the avatars' animation.
- **Vote lap at least 30 seconds** (you may need to cross the whole room): set to 30.
- **Vote rings don't match the look** of the game yet; they need to fit the classroom-craft style.
- **Alan's picks:** vote rings become **hula hoops** (bright plastic gym hoops, one colour per mode, soft glow; Creator
  Store first). Animations: Alan leans to **made and uploaded** animations. Roblox's own route is: animate on an R15
  rig (Blender or Studio's Animation Editor), import the FBX in the Animation Editor, publish to get an animation id,
  play it through the Animator (the same kind of asset as Marketplace emotes, so buyable emotes later fit). Each
  upload needs Alan's go; still to check: whether Open Cloud can upload animations without clicking through Studio.

## Why
Alan: other games (TF2) keep you playing between rounds, and dead time makes players leave. Shooting vote targets
was dropped because it needs aim, ammo and maybe a trip to the desk; flying through a ring is the skill everyone has.
The winners' moment gives the top players a show-off moment that a non-stop game would otherwise lose.

## Affects
- [Modes and scoring](../systems/modes-and-scoring.md) · [Menus and HUD](../systems/menus-and-hud.md) ·
  replaces the results sheet and vote screen in [Stage 9](../plan/MILESTONES.md)

All decisions: [decisions](README.md)
