# Two hidden targets go into the vents, the vents' fans give Lift, and the music changes to the Steam game's 8-bit songs

**Decided by:** Alan, 2026-12-21, late. **The targets and the Lift are built (2026-12-21, tested in
Studio, not published). The music: songs already on Roblox, his picks by ear (below).**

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

## What was built (2026-12-21)
- **The broccoli that stood at the town's east and the spider from its north moved up.** Both stand in the corner of a room,
  beside a duct's mouth, so only one way of flying in shows them; from the other way you fly past with the sign behind you.
  Broccoli: room K, seen coming out of the narrow pipe. Spider: room N, seen coming from room F. Still ten in all.
- **Lift: 15 s for every second in the vents' moving air**, the room fans' own number, whichever way you fly through it, the
  blower's air too. A full pass fills the bar. The blades still cut. The messages say "Lift rising".
- **Tested in one Play:** flown up a vent to each, both shot, both fell, 50 points each (0, 50, 100); Lift went from 75 to 95,
  full, in the long duct with the fan. 1,104 tests pass.

## The music: 8-bit songs already on Roblox, not uploads (Alan, 2026-12-21)
> "I'd like to try to find alternatives that are on the Roblox version that are like the songs that are in the Unity game.
> [...] not necessarily childlike, but they kind of give that reminiscence of childhood. And to me, 8-bit music kind of does do
> that. So we need like kind of lighthearted, also at the same time sometimes action music that's 8-bit."

- Fourteen sent to him as links, all APM (the library our songs already come from), all load in Studio; nobody has listened yet:
  - **Lighthearted:** Jolly Adventure 1837768333, Coin Bonus 1837768444, Retro Gamer 1837768352, High Score 1837768356,
    Pocketful of Peanuts 1837768536, Bossa Me 1837768517, Bouncy Way 1836039989, Old Console Quest 1836040026.
  - **Action:** Final Boss 1837768323, Battle Hero 1837768494, Time Attack 1837768486, Emerald Speed 1837768450,
    Castle Level 1837768398, Panic Stage 1836039765.
- More if these miss: APM's album "RETRO GAMING" (18 songs, but far more bass: dance music) and "8 Bit Beats" (hip-hop). The album
  "CHIPTUNE" also has a second mix and a 60-second cut of most songs, the size the winners' moment needs.
- Songs by single artists (DistroKid) were left out: some copy famous games, and one could be taken down later.

## Limits
- The achievement for finding all ten in one match is for later ("eventually"): not part of this.
- Nothing is uploaded; the Steam game keeps its own songs (Roblox's library is for Roblox only).

Back to [decisions](README.md)
