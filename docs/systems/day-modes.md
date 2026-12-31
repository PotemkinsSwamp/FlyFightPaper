# The day's modes

## What the player sees
A special mode each day beside the three normal ones: Paper Grab, Ink Spill, Steal the Homework, Gold Rush, Last Plane Flying, the cardboard blimp, and on the seventh
day Players' pick. How each plays, with its numbers: [the plan](../plan/COME-BACK-TOMORROW-PLAN.md). The screens: [their pictures](../plan/BETA-05-SCREENS.md).

## Where it stands (2026-12-31)
Being built for January 7, nothing published. The rules of all six are written and unit-tested; five are hooked into the match (not the blimp).
**Not built yet:** everything seen (balls, ink, flag, lights, golden planes), the screens, the clothesline vote on screen, the glass box, the blimp's model and flight.

## Rules
- Each mode's rules are one pure module; `DayModes` flies whichever is on. Numbers stand on top of each module (`NUMBERS`).
- `MatchRules.SPECIAL` says per mode: red against blue or not, how long it can last, and how it pays. "points": the mode's own points are the match's points and
  Paper. "usual" (Gold Rush, Last Plane Flying): Paper as in every match, the mode's points only decide the places.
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
