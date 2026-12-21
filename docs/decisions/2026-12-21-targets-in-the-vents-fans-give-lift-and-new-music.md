# Two hidden targets go into the vents, the vents' fans give Lift, and the music changes to the Steam game's 8-bit songs

**Decided by:** Alan, 2026-12-21, late. **Not built yet.**

> "I want to move one of the targets that are in the city into the vents in like a not so noticeable spot. A reason for
> that, eventually there will be an achievement that gives you something, and it'll be for getting all the targets in one
> match, and so someone has to find them. And so I want two of them in the vents. And also, I think the fans in the vents
> should give you lift. And then after that, I want to look at the music for the game. I don't like it. I've just never
> said anything till now, really. I like the music in the Unity version. I actually kind of really like the 8-bit music
> that our Unity Steam game version has."

## What is there today (checked the same night)
- **Targets:** ten (`world.paper_targets` in `config/gameplay.json`), all on the town's roofs, **none in the vents**. So two of
  the town's move up, and ten stays ten. Each player has their own set; `Rules.paperTargetPose` stands a sign on its
  bottom edge; the server checks the shot (`CombatService`, "paperTarget").
- **Fans:** the room's upward fans give 15 s of Lift for every second inside (`flight.fan_lift_per_second`,
  `FlightService` around line 670). The vents' fans only push (up to 30% faster with the air, 15% slower against:
  `DuctRules.wind`), and their blades still cut a plane that touches one (`fanHit`).
- **Music:** eight songs in `Audio.luau`'s playlist. The Steam game plays 8-bit ones instead, in files named after the same
  Roblox ids (`D:/FlyFightSteam/sounds/<id>.ogg`; which song is which: `sounds/SOURCES.md`, lines 207 to 248). Nearly all are
  from "15 Melodic RPG Chiptunes" (Aureolus_Omicron) and "Happy Chiptunes" (Holizna), both CC0: free to use, no credit
  line needed.

## Limits
- The achievement for finding all ten in one match is for later ("eventually"): not part of this.
- Uploading songs needs his go.

Back to [decisions](README.md)
