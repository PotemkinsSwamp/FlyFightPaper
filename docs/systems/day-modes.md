# The day's modes

## What the player sees
A special mode each day beside the three normal ones: Paper Grab, Ink Spill, Steal the Homework, Gold Rush, Last Plane Flying, the cardboard blimp, and on the seventh
day Players' pick. How each plays, with its numbers: [the plan](../plan/COME-BACK-TOMORROW-PLAN.md). The screens: [their pictures](../plan/BETA-05-SCREENS.md).

## Where it stands (2026-12-31)
Being built for January 7, nothing published. The rules of all six are written and unit-tested; all are hooked into the match.
The blimp is written but not yet tried in Play, and flies as plain stand-in parts until its model is uploaded.
**Not built yet:** everything seen (balls, ink, flag, lights, golden planes), the screens, the clothesline vote on screen, the glass box, the blimp's uploaded model, its screens, and the top three's names on its side.

## Rules
- Each mode's rules are one pure module; `DayModes` flies whichever is on. Numbers stand on top of each module (`NUMBERS`).
- `MatchRules.SPECIAL` says per mode: red against blue or not, how long it can last, and how it pays. "points": the mode's own points are the match's points and
  Paper. "usual" (Gold Rush, Last Plane Flying): Paper as in every match, the mode's points only decide the places.
  "end" (the blimp): takedowns pay nothing; as it ends everybody gets the Paper their damage is worth (`BlimpRules:paper`), nothing more for winning. Who has less than
  the usual finish bonus gets that. Whoever left early keeps what they had by then.
- Clean time in Ink Spill counts only while flying, not at the desk.
- The homework can't go through the ducts: above the ceiling it is dropped.
- **What is played next** (`Ballot`): beginner rooms take turns as before, without cards. A fresh server starts with the day's mode. One person alone has all the
  time they want, their Launch starts the match; from the second person on the clock runs 15 seconds.
- **A paid pick** (product `pick_mode`, 49 Robux, not made on Roblox yet) is counted in the save (`extensions.modePicks`) until its match begins, so leaving loses
  nothing: the board then offers "Use your pick" for free.
- **A broken mode goes off without a publish:** the live setting `daysOff` ("INK,GOLD"); the schedule then puts another in its place.
- To try a day early in Studio: the attribute `DevDay` ("GRAB" and so on) on `ReplicatedStorage.FlyFightPaper`.
- In Studio the Dev menu picks the next mode ("Next: Paper Grab" and so on).

## How it works
The server steps the mode ten times a second (`RoundRuntime:step`), before the match engine. `CombatService:enemy` and `FlightService:rivals` ask it who may hurt whom,
`BotService:dayGoal` where a bot should go. The screens get `DayView`, only when something changed, with server times instead of countdowns, and marks on the planes'
models (`Inky`, `Strung`, `Homework`, `Gold`, `Outlined`).

**The things in the air are models, and the pictures are those models** ([Alan, 2026-12-31](../decisions/2026-12-31-pictures-from-the-real-models.md)): the paper ball, the
homework in six slices and three ink splashes come from `assets/models/day-modes/` (`export.py` makes the upload file) and hang in the place as `FlyFightPaper.DayParts`; while
that folder is missing, plain shapes stand in. The start cards and icons are rendered from them (`.planning/beta-05/build/real_cards.py`, `pack.py`).

**The blimp.** There is no blimp in the server's world: `BlimpBody` works out from the clock where it is, and the server and every screen use the same sums, as with the
monorail. The server tests shots and planes against an egg with boxes on it (`BlimpFlight`); a plane that flies in crashes as into a building. Its six guns fire
the planes' own shots and are told to the screens like a plane's; a roof between it and you is cover. The propellers and the leaking balloon push players' planes gently,
not bots'. Bots fly at a part, turn away about 200 studs before it and come back, unless a rival is close. How tough the plates are comes from the guns and levels of
who is in the room (`BlimpFlight.skill`); after that it goes by the damage really done. `BlimpWorld` draws it from `ReplicatedStorage.FlyFightPaper.BlimpParts`, or
from plain parts while that folder is missing; in light mode from the simple `light_` meshes, without wind and without falling pieces.

## Code
| File | What it does |
|---|---|
| `src/server/DayModes.luau` | Flies the mode: who is in, who went down, the bots' errands, what the screens are told |
| `src/shared/PaperGrabRules.luau` | Paper Grab: the balls, the string, the points. `tests/unit/PaperGrabRules.spec.luau` |
| `src/shared/InkSpillRules.luau` | Ink Spill: who is inky, two rounds, the points. `tests/unit/InkSpillRules.spec.luau` |
| `src/shared/HomeworkRules.luau` | Steal the Homework: grabbing, carrying, handing in, overtime. `tests/unit/HomeworkRules.spec.luau` |
| `src/shared/GoldRushRules.luau` | Gold Rush: the fifteen planes, steps, the bell. `tests/unit/GoldRushRules.spec.luau` |
| `src/shared/LastPlaneRules.luau` | Last Plane Flying: three rounds, the lights, the points. `tests/unit/LastPlaneRules.spec.luau` |
| `src/shared/BlimpRules.luau` | The blimp's fight: parts, weapons, its way, Paper by damage. `tests/unit/BlimpRules.spec.luau` |
| `src/shared/BlimpBody.luau` | The blimp's shape: where it is by the clock, what a shot or a plane touches, its wind. `tests/unit/BlimpBody.spec.luau` |
| `src/server/BlimpFlight.luau` | The blimp on the server: hits, crashes, its guns, its wind, how bots attack it |
| `src/client/BlimpWorld.luau` | The blimp as each screen draws it: the window, parts coming off, the balloon let go at the end |
| `src/shared/ClassSchedule.luau` | Which mode is on which day. `tests/unit/ClassSchedule.spec.luau` |
| `src/server/Ballot.luau` | What is played next: the day's mode, the vote, the paid picks, for the room and its screens |
| `src/client/DayState.luau` | The mode as the server last told it, for every screen |
| `src/client/DayAir.luau` | Paper Grab's balls and strings, the homework sheet and flag, the desks' light |
| `src/client/DayLooks.luau` | Ink on planes, golden planes, the fold into the next plane |
| `src/client/LightsOut.luau` | Last Plane Flying: the dark, the cone of light, the chalk circle |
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
