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
- **No waiting line and no room of their own:** a queue needs a crowd. A duel happens inside the match you are in.
- **Half of it exists:** Challenge on the scoreboard and the fold cam counts the folds between two pilots until the match ends, and works with bots.
- **What would make it a duel:** first to 3, nobody else can hurt the two, "you 2, them 1" on the screen, and a Rematch button.

## 4. The answer to the empty room: your plane keeps fighting while you're gone
**The idea (Claude's):** empty seats are filled by real players' own planes, flown by the computer: their build, their skin, their name on it.
1. You leave. Your plane stays in the game and fights in other people's matches.
2. Somebody beats it, or it beats them.
3. You come back: "While you were gone your plane fought 14 times and won 6. Here's your Paper." And: "Jake beat your plane."
4. One button: **Get him back.** You duel Jake if he is on, else Jake's plane.

**Why this one first:** it works with one person online, gives a win and a loss somebody's name, gives a reason to look in tomorrow, and makes building a better plane matter while you sleep.
**It fits earlier rulings:** nothing is stolen or lost ([2026-12-01](../decisions/2026-12-01-aim-for-the-charts-loop.md)).
**It touches one:** bots are a fixed cast of made-up pilots without a tag ([cast](../decisions/2026-11-24-bots-are-a-fixed-cast.md), [no tag](../decisions/2026-12-09-no-bot-tag-voice-chat-on.md)). These would say what they are, "Jake's plane", never that Jake is there: the vision rules out invented people.
**What exists:** the bots, who can wear any body and wings; each player's saved planes and looks. **What's missing:** a shared list of players' planes, the results sent back, skins and trails on chosen bots, and a swap for the three guns bots may not carry (Paperclip, Eraser, Pencil).
**How sure:** a bet. Racing games do it (Forza's Drivatars; [Real Racing 3](https://www.pocketgamer.com/real-racing-3/real-racing-3s-asynchronous-multiplayer-turns-ghosts-into-ai-competitors), which also tells you when somebody beat you); no dogfight game was found doing it. In 9 lab studies people had clearly more from an opponent they believed human than from a computer ([2026](https://arxiv.org/abs/2607.24749)); whether "a real person's plane, flown by the computer" counts as human is unknown.
**Before building:** Roblox's rules on showing the name of somebody who isn't there; a cap on what a plane earns while away.

## 5. More ideas
- **Dare a friend:** after a win, one button sends a friend an invite, and they land in a duel with you or your plane. Roblox's [invite prompt](https://create.roblox.com/docs/production/promotion/invite-prompts) can carry up to 200 letters, enough for whose plane it is; developers report it sometimes gets lost. It brings new people for free.
- **Recess, one fixed hour a day:** double Paper and everybody in one room. Six people spread over a day are nobody; six in one hour are a match.
- **Class against class:** every player is on the red or the blue class for the week. Every takedown counts for it, also alone at 3 a.m., and Saturday the winners get a prize.

## The order Claude would take
Beginner rooms, then the planes that keep fighting (4), then the duel with its rematch (3) and the dare. The lesson (1) goes beside them.
**The numbers to watch:** how many who finish a match fly again, and how many come back the next day.

Back to [HOME](../HOME.md)
