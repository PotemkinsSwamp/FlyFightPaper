# The day's modes

## What the player sees
A special mode each day beside the three normal ones: Paper Grab, Ink Spill, Homework Turn-In, Gold Rush, Last Plane Flying, the cardboard blimp, and on the seventh
day Players' pick. How each plays, with its numbers: [the plan](../plan/COME-BACK-TOMORROW-PLAN.md). The screens: [their pictures](../plan/BETA-05-SCREENS.md).

## Where it stands (2027-01-02)
**Rebuilt after Alan played them** ([his notes, one by one](../playtests/2027-01-01-alans-game-modes.md)); played in the hidden PC copy, not yet in Studio or FFP Test:
- **Paper Grab:** the balls swing like on a rope (`DayAir.swing`), and hang there only once you fly. Two bots a team go for every ball, also to save their own side's.
- **Ink Spill:** one plane starts inky. Rounds of 3:30. Points: 10 for every 10 seconds clean, 100 for inking somebody, 50 for taking an inky one down, 400 for being clean at
  the bell; clean through both rounds is always first. Half of each point is paid as Paper. In the hangar at most 6 seconds after the repair.
  An inky plane has one Point Popper and nothing else, 85% of its health and 92% of its speed, until it is clean again (`InkSpillRules.inkLoadout`).
- **Homework Turn-In:** carrying takes 7% of your own speed, no cap. Landing with it drops it outside. No landing at the free desks, no rings there. Points say what
  they are for. "Wrong way!" with an arrow after 2 seconds of flying away from your fort with it.
  The free desks are forts in their team's colour (`HomeworkFort`, plain parts after [the picture](../../.planning/modes-fix/fort/fort.png)): towers, a brick wall, barred hangars, and a
  giant pencil that a homework handed in climbs as a flag. A castle with BRING IT HERE or ENEMY FORT stands over each.
- **Gold Rush:** who rams and goes down keeps the plane they had. A card shows the next plane: the real model, its guns, its name.
  The golden plane turns better (129 degrees a second, was 65) and has a **gold boost** on the fire button in place of a booster: 2.7 times its speed for under a second, every 4 seconds,
  no gauge (`FlightService:dash`). It wears the bottle rockets, all gold, their spray too ([his word](../decisions/2027-01-02-winners-on-the-bell-tower.md)).
- **Last Plane Flying:** two rounds. The light closes in from 10 seconds on, in four steps with 15 seconds and more of rest, and ends round one of the two fans. From inside the
  dark stands round you as a wall. Bots stay in the light and run when hurt. Whoever is out has one button, "Glass box". The box is four times as big, with a floor you see. The
  last plane is celebrated for 6 seconds (`LastShot`).
  As the light starts to move (10 seconds) the desks close and whoever stands on one flies. Four plasters hang inside the light: each gives a hurt plane 35% of its health and comes back
  8 seconds later somewhere else. A heart stands over them while you are hurt. None in overtime.
- **The blimp** ([his notes](../playtests/2027-01-02-alans-blimp.md)): everything on it can be shot from the first second and falls only by its own damage. Three ways to the end: the
  balloon beaten through the holes (double damage), both propellers gone (it sinks for 25 seconds, then bursts), or neither by 5:40: then **the blimp wins**, it does not burst, and nobody gets the winners' scene
  (built 2027-01-02, `BlimpWins`, his five beats: the room darkens and its motors get louder in the last 30 seconds; all its guns fire and every flying plane comes down, which counts as nobody's crash;
  a low camera by the desks at the east end as it comes through falling paper; "THE BLIMP WINS!"; the report card over the same view, paid by damage as always). Dev button: "The blimp wins (in 40 s)". Its guns have large sounds of their own. Bots alone bring it down in about 4 minutes. Its guns
  shoot from the start; a shot misses whoever has turned 14 studs away. Health comes from the room's pilots and guns (`Blimp.skill`, measured with eleven bots). `BlimpBar` shows the part you hit.
- **Guided eraser:** four corners in place of the ring; in a crowd it goes back to the plane it had locked last, for 20 seconds.
- **FREE HANGAR** hangs over a free desk's empty hangar in a player's first 5 matches, like YOUR HANGAR; the floating "Pad open" note is gone.

His choices of 2027-01-02, all built: [the modes after the playtest](../decisions/2027-01-02-the-modes-after-the-playtest.md).

**Open:** the blimp's win as Alan sees it (played in the hidden copy on PC and phone shape and in low mode; its motors not heard by anybody yet). The Homework Turn-In card is uploaded and in the game; saved in FFP Test (version 425), not published; the tower refit, the new menu and the blimp's win are synced there, not saved. **Not provable in the hidden copy:** characters in the glass box (it has none).

### Before that (2027-01-01)
Built for January 7. In FFP Test since 2027-01-01, 16:42; not in the public game. All six modes, their screens, the vote on the clothesline and the page to choose a mode are in, with
the real models and pictures. Played in Studio with bots: all six modes, the vote, the page to choose a mode and "What's new", most of it in phone view; low mode runs in all six
(123 to 216 frames a second on Alan's PC). Gold Rush with normal bots: plane 15 after about 12 minutes, as planned.
**Open:** the blimp's top three names on its side and its own sounds; the 49 Robux product; two real people in one match; low mode on a real phone.
Low mode's thin line round cut-out wall pictures: **gone (2027-01-01)**. The shared picture of everything on the walls had empty gaps, which drew as a dark
edge; the mended one is uploaded (86766919498490, the `posters` picture in `config/light-town.json`) and seen clean in Play.

**Played by a test pilot, all six (2027-01-01):** one plane flown from its desk with the real steering and trigger, against normal bots, doing each mode's job: Paper Grab 39-24
(strings of 4 balls), Homework 7 hand-ins for the team, Ink Spill both rounds on both sides, Gold Rush steps up and back and the ram that wins, Last Plane, the blimp from entry
to burst. Gold Rush's bell and Last Plane's lights were shortened. Two faults found and fixed: a golden head-on with a bot counted for nobody (`GoldRushRules.noses`), and carrying
the homework piled up "+1 +2 +2" over the picture (now ten at a time, `Runtime:scorePopup`). Not tested: two real people, a real phone.
Flown into the blimp (2027-01-01): it folds you, its guns hit you, its propellers' wind pushes you. The long frame as you sit down is the server seating eleven pilots at once, in every mode
(in Studio it shares your PC), not Homework's.

## Rules
- Each mode's rules are one pure module; `DayModes` flies whichever is on. Numbers stand on top of each module (`NUMBERS`).
- `MatchRules.SPECIAL` says per mode: red against blue or not, how long it can last, and how it pays. "points": the mode's own points are the match's points and
  Paper. "usual" (Gold Rush, Last Plane Flying): Paper as in every match, the mode's points only decide the places.
  "end" (the blimp): takedowns pay nothing; as it ends everybody gets the Paper their damage is worth (`BlimpRules:paper`), nothing more for winning. Who has less than
  the usual finish bonus gets that. Whoever left early keeps what they had by then.
- Clean time in Ink Spill counts only while flying, not at the desk.
- The report card and the winners show the mode's own points in every mode (also where takedowns pay on top), as the places go by them (`Match:dayPoints`).
- Gold Rush: a golden bot has no weapons, so it rams. After the bell the bots start one by one, 12 to 36 seconds later (`DayModes:rams`), so people get the first try.
  As the mode ends everybody's own plane comes back (`DayModes:clear`).
- The homework can't go through the ducts: above the ceiling it is dropped.
- **What is played next** (`Ballot`): beginner rooms take turns as before, without cards. A fresh server starts with the day's mode. The vote's clock runs 15 seconds
  for one person as for many; the match begins 30 seconds into the break, or as soon as everybody pressed Launch (Alan, 2027-01-01). Somebody still in their hangar stays there.
- **A paid pick** (product `pick_mode`, 49 Robux, not made on Roblox yet) is counted in the save (`extensions.modePicks`) until its match begins, so leaving loses
  nothing: the board then offers "Use your pick" for free.
- **A broken mode goes off without a publish:** the live setting `daysOff` ("INK,GOLD"); the schedule then puts another in its place.
- **Studio and FFP Test play as if the week had begun:** on a Friday Friday's mode is up, also before January 7. To try another day: the attribute `DevDay` ("GRAB" and so on) on
  `ReplicatedStorage.FlyFightPaper`.
- The Dev menu's "Next: Paper Grab" and so on act as if that mode had been picked in the vote: the match ends as always, the note says what comes, and it begins by itself.

## How it works
The server steps the mode ten times a second (`RoundRuntime:step`), before the match engine. `CombatService:enemy` and `FlightService:rivals` ask it who may hurt whom,
`BotService:dayGoal` where a bot should go. The screens get `DayView`, only when something changed, with server times instead of countdowns, and marks on the planes'
models (`Inky`, `Strung`, `Homework`, `Gold`, `Outlined`).

**The things in the air are models, and the pictures are those models** ([Alan, 2026-12-31](../decisions/2026-12-31-pictures-from-the-real-models.md)), uploaded 2027-01-01: the paper ball, the
homework in six slices, three ink splashes and the blimp come from `assets/models/day-modes/` and `assets/models/blimp/` and hang in the place as `FlyFightPaper.Assets.DayParts` and
`BlimpParts`, put there by `assets/models/day-modes/place.luau` (run in Edit). While a folder is missing, plain shapes stand in. Slow phones draw the blimp's normal parts
(2,800 triangles), and the empty skin at its end is the balloon pressed flat: the upload left the blimp's ten hidden parts out. The start cards and icons are rendered from the models
(`.planning/beta-05/build/real_cards.py`, `pack.py`; places in `UIAssets.day`).

## Code
| File | What it does |
|---|---|
| `src/server/DayModes.luau` | Flies the mode: who is in, who went down, the bots' errands, what the screens are told |
| `src/shared/PaperGrabRules.luau` | Paper Grab: the balls, the string, the points. `tests/unit/PaperGrabRules.spec.luau` |
| `src/shared/InkSpillRules.luau` | Ink Spill: who is inky, two rounds, the points. `tests/unit/InkSpillRules.spec.luau` |
| `src/shared/HomeworkRules.luau` | Homework Turn-In: grabbing, carrying, handing in, overtime. `tests/unit/HomeworkRules.spec.luau` |
| `src/shared/GoldRushRules.luau` | Gold Rush: the fifteen planes, steps, the bell. `tests/unit/GoldRushRules.spec.luau` |
| `src/shared/LastPlaneRules.luau` | Last Plane Flying: two rounds, the light in steps, the points. `tests/unit/LastPlaneRules.spec.luau` |
| `src/shared/BlimpRules.luau` | The blimp's fight: parts, weapons, its way, Paper by damage. `tests/unit/BlimpRules.spec.luau` |
| `src/shared/BlimpBody.luau` | The blimp's shape: where it is by the clock, what a shot or a plane touches, its wind. `tests/unit/BlimpBody.spec.luau` |
| `src/server/BlimpFlight.luau` | The blimp on the server: hits, crashes, its guns, its wind, how bots attack it |
| `src/client/BlimpWorld.luau` | The blimp as each screen draws it: the window, torn holes, loose plates, parts coming off, the balloon let go at the end |
| `src/client/BlimpWins.luau` | The blimp's win: the last 30 seconds' dark and motors, and the scene |
| `src/client/BlimpBar.luau` | What you are hitting on the blimp and how much is left |
| `src/shared/ClassSchedule.luau` | Which mode is on which day. `tests/unit/ClassSchedule.spec.luau` |
| `src/server/Ballot.luau` | What is played next: the day's mode, the vote, the paid picks, for the room and its screens |
| `src/client/DayState.luau` | The mode as the server last told it, for every screen |
| `src/client/DayAir.luau` | Paper Grab's balls and strings, the homework sheet and flag, the desks' light, Last Plane's plasters |
| `src/client/HomeworkFort.luau` | Homework Turn-In: the free desks made into forts, the flag up the pencil, the mark over them |
| `src/client/DayLooks.luau` | Ink on planes, golden planes, the fold into the next plane |
| `src/client/LightsOut.luau` | Last Plane Flying: the night (weaker inside the light), the wall of dark round it, the pillar of light, the chalk circle where it stands next |
| `src/client/LastShot.luau` | Last Plane Flying: the last plane celebrated on every screen |
| `src/client/NextPlane.luau` | Gold Rush: the card with your next plane |
| `src/server/WaitingBox.luau`, `src/client/GlassBox.luau` | The glass box above the classroom for whoever is out of a round of Last Plane Flying |
| `src/client/WatchPilot.luau` | "Watch" from the box: behind a pilot who still flies |
| `src/client/DayStrip.luau` | Each mode's score on the pencil strip and the short note under it |
| `src/client/ModeCard.luau` | The card at a mode's start |
| `src/client/DayArt.luau` | The 0.5 screens' small pictures by name |
| `src/client/VoteLine.luau`, `src/client/ChooseMode.luau` | The clothesline vote; the board where a pick is bought |
| `src/client/ClassBoard.luau` | The Class Schedule from the main menu |
| `src/client/WhatsNew.luau` | "Things have changed!" and "What's new", once, for who played before |
| `src/shared/ModeVote.luau` | The clothesline vote and the line of paid picks. `tests/unit/ModeVote.spec.luau` |

Back to [HOME](../HOME.md)
