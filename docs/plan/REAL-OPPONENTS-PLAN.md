# Somebody real to beat, even when nobody is online (2026-12-29; being talked through, nothing built)

**Status:** ideas for Alan. Only [beginner rooms open to beginners](../decisions/2026-12-29-beginners-face-each-other.md) is agreed.
**Why:** beating a bot seems to mean nothing to players, and fighting a real person seems to make them fly again, a hint and not proof ([numbers](../playtests/2026-12-29-fun-but-nothing-to-come-back-for.md)). Alan: "we only have 6 active players, how can we get the duels to work?"

## How many people are really there (match records, December 28 to 30)
| | Before the ad | Since the ad |
|---|---|---|
| People flying at once, average | 0.8 | 4.1 (most: 14) |
| Rooms they are spread over, average | 0.7 | 3.8 |
| Two or more people flying | 18% of the time | 85% |
| Six or more | never | 26% |
| A new player arrives every (average) | 6 minutes | 1.5 minutes |

**So with the ad four people fly in nearly four rooms:** we split them ourselves. Without the ad nobody else is there most of the time, and only an answer that works for one person helps.

## 1. The lesson inside the first match
Alan's worry: with other people in the room "we don't really have much control", and "we can't show them the eraser missile".
- **Control:** whoever is in the lesson isn't in the fight yet. For about a minute nobody can hit or ram them, and they hit nobody. This exists (`p.practice` in `CombatService`, `FlightService`), and a lesson pilot can already be put into a running match room (`RoundRuntime`). When the last step is done they are in.
- **What it teaches:** the quick lesson's five steps: steer and shoot, Lift, the brake turn, boost, home.
- **The missile waits:** the Guided Eraser unlocks at **level 22** (`config/catalog.json`). A first-day player doesn't have it, so it is taught when they get it, or in the full course, which keeps its own room and stays on a button.
- **To build:** the lesson's commands work only in a lesson room today; whether others would see the balloons is unchecked. Moving targets take desk seats, balloons don't, so the flying lesson is the easy part.

## 2. Beginner rooms with other people
- A lone beginner joins the nearest beginner room with fewer than 4 people, else gets their own, and the next one comes to them. The rooms already announce how many are inside every 15 s; nothing reads that list yet.
- A person joining takes a bot's seat at once (exists).
- To solve: two arriving at the same moment, and it can only be tried live, not in Studio.

## 3. Duels
**Alan, 2026-12-29: liked, on a smaller map of its own, and not the Challenge we have** ([ruling](../decisions/2026-12-29-no-planes-fighting-while-away.md)). This replaces Claude's "inside the match you are in".
- **How small:** our room is 2,800 by 2,200 studs. A standard plane flies 116 studs a second, so crossing it takes 24 seconds; half of all takedowns happen within 105 studs. About 650 studs across (under 6 seconds) would bring two planes together about 3 seconds after the start.
- **Claude's idea for the place, not agreed: the school's supply closet.** At our desks' size (43 studs to the foot) 650 studs is a real 15-foot closet, with shelves to weave through. Far less to draw than the town, so it should run better on slow phones (not measured).
- **Claude's idea for new players, not agreed: start there.** The lesson in the closet, alone, so there is full control and the eraser can be shown; then a first duel to three against another beginner, or a bot when nobody is there; then the door opens onto the giant classroom.
- **Half of it exists:** Challenge on the scoreboard and the fold cam counts the folds between two pilots until the match ends, and works with bots.
- **What would make it a duel:** first to 3, nobody else can hurt the two, "you 2, them 1" on the screen, and a Rematch button.

## 4. Turned down: your plane keeps fighting while you're gone
Alan, 2026-12-29: "There's no other shooter game that's like that. ... We're not a tycoon game" ([ruling, and his own version of it](../decisions/2026-12-29-no-planes-fighting-while-away.md)). Don't bring it back.

## 5. More ideas
- **Dare a friend:** after a win, one button sends a friend an invite, and they land in a duel with you or your plane. Roblox's [invite prompt](https://create.roblox.com/docs/production/promotion/invite-prompts) can carry up to 200 letters, enough for whose plane it is; developers report it sometimes gets lost. It brings new people for free.
- **Recess, one fixed hour a day:** double Paper and everybody in one room. Six people spread over a day are nobody; six in one hour are a match.
- **Class against class** (on the update backlog since 2026-12-29, as clans): every player is on the red or the blue class for the week. Every takedown counts for it, also alone at 3 a.m., and Saturday the winners get a prize.

## The order Claude would take
Open again: Alan wants to talk it through before anything is planned (2026-12-29).
**The numbers to watch:** how many who finish a match fly again, and how many come back the next day.

Back to [HOME](../HOME.md)
