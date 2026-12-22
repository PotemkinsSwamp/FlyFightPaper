# Two hidden targets go into the vents, the vents' fans give Lift, and the music changes to the Steam game's 8-bit songs

**Decided by:** Alan, 2026-12-21, late. **The targets and the Lift are built (2026-12-21, tested in
Studio; live since version 2388, 2026-12-21, 04:36). The music: songs already on Roblox, his picks by ear (below).**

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

- **His picks for menus and matches, by ear (built 2026-12-21, not published):** Coin Bonus, Retro Gamer, the second half of High
  Score (from 0:49, after its second of silence), Bossa Me, Bouncy Way, Battle Hero, Time Attack, Emerald Speed, and Escape the Donjon (sent for the winners: "it's light, it doesn't feel like
  winner but is high bpm"; turned down by a third, it is recorded louder than the rest). All APM. They measure
  about 1 dB louder than the old eight, so the music's volume went from 0.2 to 0.175 to sit under the guns as before. Seen in Play:
  all nine play in turn, High Score starts at 49.4 s.
- **Not picked:** Jolly Adventure, Pocketful of Peanuts, Old Console Quest, Castle Level, Panic Stage.
- **The winners' circle, by ear (built 2026-12-21, not published):** "we need more for the winners circle but the winner circle music
  needs to have pizaz and oomph". Five, a random one each round, never the same twice running; the four songs of 2026-11-21 are
  gone. The moment plays 19 seconds, so each starts where it hits: Final Boss 0:39, At the Gym 0:38, Cheat Code from its first
  note, Jump and Run 1:03, All Dropping 8 Bit Beats 1:41. Not picked: Rainbow Road, Out Runner, I'm a Copy Cat.
- **The tutorials** play the match and menu songs too ("tutorials can just reuse the match and menu music"), quieter than in the
  menu, so the step chimes stand out; the song that plays just carries on into the lesson. The two lesson songs of
  2026-10-18 are gone. Built, seen in Play.
- **The Hangar Range** gets its own: "a little more lighthearted and slower BPM, but still 8-bit". His picks by ear (built, seen in
  Play): Fun and Games 9045965605, High-Class Hip 9045964747, My Feisty Friend 9045965223, all APM, album "8 Bit Days". "Make sure they
  match the volume of the current song in the range": measured over the whole songs they are 4 to 5 dB louder than Daisy Fresh, the
  Range's song until now, so each is turned down to it. Not picked: Whimsical Walk, 8 Bit Days, Be the Change, Playfully
  Determined, Crazy Daisy.
- Songs by single artists (DistroKid) were left out: some copy famous games, and one could be taken down later.

## Limits
- The achievement for finding all ten in one match is for later ("eventually"): not part of this.
- Nothing is uploaded; the Steam game keeps its own songs (Roblox's library is for Roblox only).

Back to [decisions](README.md)
