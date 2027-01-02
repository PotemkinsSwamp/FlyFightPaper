# Bots

## What the player sees
Computer pilots fill empty seats so a match always has up to 12 planes. They fly with the same controls and limits as you, can't see behind them, and come in skill levels (rookie, regular, veteran) with separate personalities and quirks. They never wear an "AI" label. New players face rookies until they graduate.

## Where it stands (2027-01-01)
**Bots defend themselves like people (built 2027-01-01, not published; [decision](../decisions/2027-01-01-bots-defend-themselves.md)).** Alan, after beating the hardest ones easily:
"If you start shooting them, they start running away in a straight line." True, for every skill: with you close behind, a bot flew straight on for two seconds ("extend"), and after one
dodge it cruised on for two to five. Real matches agreed: once hit, the best bots folded after 3.5 s, rookies after 6.8, and people won about 64% of their fights against every skill.
- **Shot at, a bot keeps manoeuvring until the shots have stopped** for `shaken_seconds` (1.5 to 2.8), with `hesitate_seconds` between two moves (rookies 3 to 5.5, regulars 1.5 to 3, aces none),
  swinging from side to side where it has to get somewhere (`weave`). Nobody flies a ruler line under fire.
- **It stamps on the brake in its turn** when you are close behind, so you fly past into its guns (`overshoot`: rookies 5%, regulars 20%, veterans 65%, aces always), with the same brake drift as yours.
  The moment you are in its sights again, the guns come first (`turned`).
- **It turns on whoever shoots it** (`fight_back`): rookies 12%, regulars 22%, veterans 90%, aces always; the same in a duel.
- **Before a ram it guesses:** how big your plane is and how damaged it looks, wrong by up to half (rookies) or a tenth (aces) (`misjudge`, `BotService:guess`). Until now it knew what your
  kind of plane holds to the point. And a bot that likes ramming goes for it now and then, not every time a plane looks hurt (`wantsRam`).
- **Against a beginner nothing of this is new** except that bots swing a little: `BeginnerRules` keeps its one dodge and then flying on.

**They follow each player ([decision](../decisions/2027-01-01-bots-follow-each-player.md); built, not published).** A bot is a list of skills with a number each, on one ladder from 0 to 5 (1 rookie, 2 regular, 3 veteran, 4 ace; the
two ends are `bots.beyond`). Everything slides between, moves and habits too (`DuelRules.skill`, `BotService:does`). After each match and duel your fights with bots move your hidden rating until you win the share in `bots.rating.wins`
(`PilotRating.botChange`: 48 points a fight for a new player, easing to 24; 200 points a level, 150 at most a match). Walls and places move nothing. Offline, the same stand-in against rising levels:
| stand-in | fights won |
|---|---|
| a weak new player | level 0: 71% of 132, level 1: 56% of 144 |
| a new player | level 0: 76% of 148, level 1: 68% of 143 |
| a regular one | 1.5: 69% of 200, 2: 58% of 300, 2.5: 43% of 300 |
| a good one | 2.5: 72% of 300, 3: 50% of 400, 3.5: 38% of 300 |
| the best | 4: 45% of 600, 4.5: 41% of 400, 5: 37% of 600 (a duel, starting at 4: 43% of 150) |

**They crash like people, less often (Alan 2027-01-01: "yes, build the crashing next"; built, not published).** In 600 real matches new players hit a wall 0.74 times a minute of flying, rookie bots 0.02: the plainest sign
that a bot was one. Now a bot sees some walls late (`late_at_walls`, one of its skills: rookies 30% of the walls that come up in a fight, regulars 16%, veterans 7%, aces 3%; `BotService:overlooks`), pulls up in the last 0.3
seconds, and makes it or not. Calmly flying less (times 0.4), in a duel less (times 0.3: a crash hands you the round), in beginner rooms never (walls only bounce people there). Flown in the real town on the hidden PC copy, 12 bots
of one level, 65 to 155 minutes of flying each: 0.26 crashes a minute at level 1, 0.13 at 2, 0.06 at 3, 0.05 at 4; with the late walls off 0.02, as live. All over the town's buildings, not one spot. In a duel a rookie bot
loses about 7 of 100 rounds to a wall. Hit by you in the 15 seconds before, a crashed bot is your takedown, as always; any other crash moves nobody's rating.

**How hard they are ([decision](../decisions/2027-01-01-bots-on-a-curve.md)).** Fights won by a player against a bot of their own level, of the fights that ended:

| The player | live before (real people, 600 matches) | first try that evening | now | duels won now |
|---|---|---|---|---|
| new (rating under 1100), rookie bot | 64% of 2,768 | 29% of 233 | 67% of 373 | 84% of 90 |
| regular (1100-1300), regular bot | 62% of 314 | 26% of 288 | 59% of 600 | 69% of 200 |
| good (1300-1500), veteran bot | 66% of 104 | 50% of 300 | 47% of 600 | 52% of 200 |
| best (1500+), ace bot | 70% of 96 | 65% of 300 | 45% of 600 | 45% of 200 |

All but the first column are offline fights: the real bot brain and flight rules, one plane each, Pellets, a small map with towers, 3 minutes at most. The player is a stand-in, one a level, its aim
(and for the lowest and highest its damage) set until it won as often against the old bots as real people of that level did (64, 60, 67 and 65%) and hit about as often. 600 fights are right to about 4 points. Weak spots: few real fights
by the best players, and a stand-in cannot do what people think of. Straight flying while shot at, old to new: rookie 29 to 15% of the time, regular 27 to 11, veteran 20 to 10, ace 14 to 14 (half of it flying at you).
Not seen in the town yet, nor flown by Alan. The true test is the match records after the update.

**Bots decide by their health whether to ram (built 2026-12-25 on Alan's yes, live since version 2509 (2026-12-25); [decision](../decisions/2026-12-25-bots-ram-by-their-health.md)).** Before, only 1 rookie in 5 minded a
player's plane coming at it, whatever its health. Now, once it sees you and has had its `reaction_seconds` (`BotService:dodges`,
`Tactics.breakOff`; numbers `ram_even_share`, `break_off_seconds`, `personalities.*.nerve`):
- **What it knows of your health is what anybody sees** (Alan 2027-01-01; `BotTactics.looks`): whole above half, in scraps below, smoking under a quarter. Never the number. The same for
  ramming and for picking on hurt planes.
- **It has less health** (over 15% less): it always turns away, and earlier (1.3 s before you would touch). It is the one that would fold.
- **About even:** its character decides. Bold holds its line half the time, careful 1 in 20, the others 1 in 5: an even ram folds both.
- **It has more:** it mostly holds its line (bold 3 in 4, careful about half).
How often they met, old rule then new, flying straight at a bot that is chasing you (`.planning/ram-probe/standing.py`, about 50 tries each):

| | weaker bot | about even | stronger bot |
|---|---|---|---|
| Rookies | 34 of 51, **0 of 51** | 35 of 51, **5 of 51** | 32 of 51, **24 of 50** |
| Best bots | 10 of 45, **0 of 45** | 10 of 45, **12 of 45** | 20 of 45, **28 of 45** |

Ramming one on purpose works about as often as before (rookies 47 of 152, then 51 of 151; best bots 28 of 132, then 36 of 132). A first
try with more nerve made the best bots take the player down with them at even health (5 of 40, then 16 of 40), so the nerve was lowered. Two bots still always swerve
from each other, and the rammer quirk (`ram_health_ratio`) is as it was.
**Ramming a bot is hard, and why is not settled (2026-12-22).** Alan: "these are rookie bots and they're dodging literally every
single time ... a person would not be this good at it". Every bot of any skill did know where every plane would be 1.5 s on, behind
it and through walls, and swerved at once. With the new ramming on ([damage and deaths](damage-and-deaths.md)), it now swerves
from a player's plane only if it sees it, after its own `reaction_seconds` and no sooner than `dodge_ahead_seconds` (how often: the rule above). **Measured, that is not the main reason:** rammers with a person's quarter-second
reaction, at rookies, hit 23 of 83 tries with it, 15 of 79 with the old dodge and 18 of 76 when bots never dodged. Nor is it thin
planes: 8 studs of slack takes 25% to 32%. They miss wide, because a bot flies as fast as the player and keeps turning. Bots flying
straight and at 65% speed: 40 of 73 (`.planning/ram-probe/dodge.py`; its rammers are scripted, not people). **To practise:** Dev > Bots >
**Bots fly straight** (Studio and FFP Test). **Cardboard bots** (Dev > Bots, both; Alan 2026-12-22) refills the lobby at once with
Cardboard Gunships without skins, whatever their skill: the biggest, slowest targets.
**Film bots** (Root attribute `DevFilm`, Studio and FFP Test; built and filmed with 2026-12-27 for the page video): one in three is a pilot, the rest are runners. With
`DevBotBuilds` set (and `DevBotTier`, which it needs), the pilots are the planes whose build name starts with "pilot", so each can carry the gun a script asks for.
A runner never fights; with a pilot behind it, it runs low through the town, boosting, at 95% speed (86% without boost looked "way too slow" on film). The pilot flies the very line the runner flew, about 60 to 110 studs behind, warns
it with a short burst, and shoots to kill after 8 to 10 seconds (`filmStep`, `filmChase`, `FILM` in `BotService.luau`).

**In a beginner room bots meet each player by that player's own takedowns (built 2026-12-22, not published; [plan, the numbers
and what they give](../plan/BEGINNER-WINS-PLAN.md)):** the first 4, then up to 14, then as they are. `BeginnerRules.row` picks the
row (`config/gameplay.json` `bots.beginner`); it is asked for a hit's damage, a bot's turning (by the nearest player with it in
front of them, `BotService:chasedBy`), its dodges and its aim. Nothing else changes, and other rooms not at all. What the extra damage
would leak into (missions, the records, the size of a hit's burst) hears the ordinary number; a match any of it was made easier for does not move
the pilot rating.
**Bots hardly ever manage a repair (seen 2026-12-22, not looked into):** 0.02 a minute live, every skill. A likely cause: in the last 80 studs
before the ring `BotService:decide` no longer counts the plane as lined up and sends it back out into the room.
**Bots see what a player's camera shows (built 2026-12-22, no switch; Alan, flying it: "it doesn't seem like they just know where you're at";
[decision](../decisions/2026-12-22-bots-see-what-a-player-sees.md)):** every use a bot makes of another plane's place asks
`BotService:sees` first (the picture of `ChaseView`, walls checked from the camera), or comes from what a player is told too (the red
hit mark, the lock warning). That took away what they knew too much: swerving from planes behind them and through walls (all
bots, old and new ramming), rookies and regulars following a target they could not see, knowing where the plane they run from
is, and which vent an unseen plane went up. A lost plane is carried on along its last course. `tests/unit/BotView.spec.luau`
flies the whole brain twice with an unseen plane in two different places: nothing the bot does may differ (the old brain failed
25 of its 26). Measured in Studio: the bots' eyes against the game's own camera behind the same 11 bots, 2 studs and 1.6 degrees
apart in the middle, under 4 and 4 in nine of ten; 0.07 ms more server time a step; bots hunt as much as before (42% against
43% of the time). In the simulator (`tools/balance_sim.py`, bots only): 56 folds a match, from 61 (real matches: 56), and 1.8
bots flying into each other, from 1.2.
**Bots fight back (2026-12-12, [decision](../decisions/2026-12-12-bots-fight-back.md)):** a bot that is shot at rolls
once per attacker (`fight_back`: Ace 90%, Veteran 75%, Regular 40%, Rookie 15%) to turn on it: the attacker becomes its
target for one hunt (`pursuit_seconds`), and if it is behind, the bot comes round toward it with one of its reversing
moves. It knows where from the shots only (each new shot tells it again, like a player's red marker) and cannot fire
until it has turned and sees the plane. Fighting back comes before holding the zone. A bot that does not fight dodges
as before; it runs only when hurt (below). The choice is `BotTactics.onShot`. Alan, flying against them the same day: "the bots definitely seem
difficult now ... a lot more realistic. I think they're where they're supposed to be at now".
**In the town (2026-11-25, [plan, steps and numbers](../plan/BOTS-IN-TOWN-PLAN.md)):** bots fly routes low over the
town (60 and 95 studs) and through 20 holes the server finds at start; shot at **with under 40% of its health left**
(`run_below_health`, since 2026-12-12), a bot may make a 10-15 s **street run**
low and away from its attacker, through a low hole ahead (`town_dive_chance`, 80/70/50/30%), and it may follow its
target through a hole (`hole_follow_chance`, 90/70/45/20%); cruising picks low points 70% of the time
(`patrol_low_chance`) and a bot that loses a low target searches low; a scrape or getting nowhere for 2 s climbs it to
open air to plan again; each bot has its own route habits. Bots are low over the town about a quarter of the time; real
town crashes about 1.3 a match (most bot-match "crashes" are rams, the rammer quirk). Alan approved it from a
before/after video (2026-11-25). Dev menu > Bots: **Bots in the match** (Studio, 2026-12-16): all, 1, 2, 3, 5 or none, at once and in every match after;
**High-level bots** fills the lobby with Regulars, Veterans and Aces; **ace bots** (Old, Studio) every bot a veteran or an ace.
**Skill follows the players** (2026-12-08, [decision](../decisions/2026-12-08-bots-at-players-skill.md),
`PilotRating`): every player has a hidden pilot rating from every fold and death, scored against
the other plane's rating (and the finishing place, against people only). Every account starts at 1000 (since 2026-12-14: old saves' first guess from lifetime folds
per death made a record against rookies an ace's; saves no match had moved went back to 1000, schema 22, built and
waiting for the tests, a place save and Alan's publish). The server keeps the room's average bot level (`BotService:room`, from the `PilotRating`
attribute RoundRuntime puts on each Player); each bot draws its level around it (half a level up or down) as it takes a seat and again
each time it comes back after a fold (`BotService:redeal`, with that tier's builds). A room with a beginner gets no
veterans or aces; Aces play in real rooms. Dev > Bots > **Your bot level** (Studio) plays at level 1, 2.5, 4 or 5 and
shows the room's mix. Replaces the fixed 85/15 mixes and the one-veteran cap below.
Bots fly at their plane's full top speed, like a player ([decision](../decisions/2026-11-07-bots-fly-full-speed.md)); skill
changes how hard they turn and pitch (`turn_factor`) and how they brake.
They have a player's limits and view: 70 degrees up or down and what the calm camera shows ([decision](../decisions/2026-12-24-calm-camera-for-everybody.md); 11 bots watched for 70 s in Studio: steepest 71, 3 went down).
**The presets' new guns of 2026-12-23 are for people only:** bots keep 2 Staples on the Striker and 2 Rubber Bands on the Scout (`GUNS` in `BotBuilds.luau`), so beginner rooms get no harder.
**Planes** ([decision](../decisions/2026-11-08-unlock-ladder-and-bot-builds.md)): rookies fly the level-1 presets (Fighter,
Striker, Scout), regulars every preset but the Marksman (adds Bomber, Carrier), veterans six builds made the way a
player builds: Pellet Tank (Toilet Roll, speed parts, five Pellets) and Cardboard Tank (six Pellets), the strongest
tanks once Staples weighed 2 (replaced the Staple Tank 2026-11-08); Popper Dart (fast, moderate body, Popper and two
Pellets), and on a
medium plane (Alan 2026-11-08: the Spitball slows planes a medium plane can't catch) Spitball Hunter (Spitball plus Rubber
Bands) and Spitball Popper (Spitball plus Point Popper), Tack Skirmisher (two Thumbtacks, two Pellets). No bot carries a Paperclip, Eraser or Pencil.
**Skill tiers:** rookie, regular, veteran (`experienced`) and **Ace** (2026-11-08, Studio-only until plan step 6 decides
real lobbies): Aces turn at full rate, aim within about half a degree, react in 0.15-0.25 s, hunt longer, and fly the
veterans' builds.
**Tricks** ([decision](../decisions/2026-11-08-unlock-ladder-and-bot-builds.md), `BotTactics`): every bot flies its
build's trick and skill sets how well (`trick_reliability`, `trick_error`). Popper dart: closes (boosting while far),
brakes, blasts 1.5 s, boosts out past the target and comes round again (the Popper Dart got an Elastic Booster for it).
Spitball first: only the spitball until two are stuck on the target (at most 3 s), then the other gun. Everything else:
a close turn fight (the old Crayon Tank's stand-off made it easy prey, Alan 2026-11-08).
**Brake**: each approach brakes at about 80 studs (an Ace almost exactly, a veteran 80-100, lower tiers sloppier and
sometimes not at all); eased to 60% speed, 15% tighter turns, Lift burns twice as fast; not below a quarter of its Lift.
**Kill-stealing and switching**: bots notice damaged planes in view (`steal_notice`) and go for the fold; damaged
planes are better picks (`steal_bonus`). Judged once per target (`switch_judgment`): a good switch finishes the plane
about to fold and never hops from one damaged plane to another; a poor one hops to whichever looks weaker. Only damaged
planes within 500 studs.
**Firing** (Alan 2026-11-08, 2026-12-22): like a player, a bot shoots whenever that gun's aim mark would show on its target
(`BotService:gunAim`, `CombatRules.lead`: [weapons](weapons.md)), so never at a plane no shot of its gun could hit. Each gun aims at its
own lead, like the player's per-gun markers (until 2026-11-08 a bot's second gun used the first gun's lead and missed),
and the guns meet at that lead's distance like a player's (until 2026-11-08 at a fixed 150 studs, so wing guns flew past
either side of planes further out and an Ace's better aim was wasted there). Not yet flown in a match (needs Alan's go).
In Studio, the workspace attribute `DevBotTier` (e.g. `experienced`, `ace`) gives every bot that skill, for measuring matches;
`ace_mix` gives one Ace per three veterans.
Passed Alan's vertical-slice gate (2026-10-11: "the bots pass, it is fun"). Every bot plays the Airspace zone, more often the better it is. Bots still to be checked in every mode; rookie graduation check open.
The ceiling ducts are for players (Alan 2026-11-08): bots never take them on their own (until then veterans fled and
wandered into them, and one Ace spent 35-40% of every match there). A veteran or Ace chasing a plane that goes up a
vent may follow it (`duct_follow_chance` 60% / 90%, one roll per target), along one of that vent's runs: up the vent,
room to room, out another vent, skipping the fan ducts and the round pipe (`DuctRules.botRuns`), only with over half
their Lift and enough to finish. Inside they never dodge. Bots with two or more spitballs stuck fly to a fan to dry off.

Bot looks (2026-10-18): each bot wears an outfit a real Roblox player saved, from a list of dressed-up ones
(`avatar_display.bot_look_outfits`, 157 of them, found once by `tools/find_bot_looks.luau`: layered clothing or 4+ accessories and
at least one creator-made item). Searching live is out: Roblox allows 300 avatar lookups a minute. Random accounts were
10x slower to search than saved outfits (most are quitters in Roblox's free starter looks, which made bots look
alike). Old catalog outfit if lookups fail.

The bots are a fixed cast (2026-11-24, [decision](../decisions/2026-11-24-bots-are-a-fixed-cast.md)): twelve names, one
per desk, each saved beside its own outfit (`avatar_display.bot_cast` in `config/gameplay.json`). A server's first bots
take the names in the list's order; a bot that fills in later takes a cast name nobody in the match has
(`newIdentity` in `BotRosterRules`), so no other name is ever made. A cast name always wears its own outfit
(`Service:look`, three tries at Roblox's lookup). Skill, plane build and plane skin are still dealt per match, not tied
to the name. Only Studio's "Mix N" test bots still take an outfit from the list of 157.

## Rules
*Moved word for word from the old rulebook (GAME_SPEC.md, version 1.0). Starting tuning, not tested balance.*

Rookie/Regular/Experienced are internal profiles. No public bot badges, separate roster, fake account profile,
purchase chat, or online-human count. Normal custom scoreboard says Pilots/Eliminations. Developer-only view
can show controller/tier/state. Use coherent fictional names. Avatars: a random real player's current look (Alan 2026-10-18, see
[bot looks](../decisions/2026-10-18-emotes-and-bot-looks.md)), never their name.
No requirement to hide technical reality from platform inspection or falsely advertise all-human competition.

Shared command controller; states for launch, travel, target, pursue/aim/fire, evade, fan-seek, return/service,
objective, and stuck recovery. Classroom generator supplies a connected three-dimensional waypoint graph with
heavy-plane clearance. Local avoidance handles swept lookahead; do not repurpose a ground walking script
without free-flight adaptation. Profiles change reaction time, aim error and planning, never hidden stats.
Use smooth correlated aim error and varied route/personality selection, not per-frame random twitching.

*(Replaced 2026-12-08: skill now follows the room's pilot ratings, see above.)* Initial novice mix 85% Rookie/15% Regular, no Experienced. Regular fill 85% Regular/15% Experienced with maximum
one Experienced per team or per FFA. Sample sensibly for small populations. No adaptive difficulty by payer,
age, purchase prompt, current rank, or a desired forced loss. Occasional bot wins are possible; measure
systematic dominance, do not remove real scores or force crashes when bots lead.

A qualifying rookie participation requires 120 active seconds and three real combat/objective events. Out of
beginner rooms: `BeginnerRules.graduated`, 3 matches with 15 takedowns or 5 matches, and there a finished match counts even without
those events (Alan 2026-12-22, [decision](../decisions/2026-12-22-beginner-wins-feel-earned.md)). Only one qualification per match; substantial participation persists even if
player exits before final results. AFK/menu presence does not qualify. XP boosts/levels are irrelevant to
this counter. Early graduation is disabled in the seed; optional later evidence-based change is not necessary
for first candidate. Persist graduation server-side; old clients cannot claim rookie state.

A human who joins never waits for a bot to die or land: a bot leaves at once (dead, then parked, then one nobody
is fighting, then any; [decision](../decisions/2026-10-17-real-players-join-instantly.md)). Somebody who came in between two matches and got no
desk as the next one starts is queued like any other and asked again every step (`RoundRuntime:queueJoin`, 2026-12-24; before, a room full of
bots left them without a plane for that whole match). A player with a
friend in the room stays there, whatever either one's level (Alan 2026-12-03,
[decision](../decisions/2026-12-03-beginners-rooms-and-friends-first.md)). Since the matchmaking mix (2026-12-20) every
public room is a players' room and a beginner plays in a room of their own (see [tutorial](tutorial.md), "Rooms").

Production matching must isolate rookies from established players. Initial implementation: each combat server
hosts one eligibility class, with a small server-side routing adapter for compatible server/queue selection.
Trusted profile state determines eligibility. Do not trust client-requested class or arbitrary teleport data.
Use platform-supported reserved/compatible server routing after verifying APIs. Studio uses a mock routing
adapter for deterministic tests. Real routing verification is a release gate when a private published
experience is unavailable; do not silently mix veterans into the novice arena to avoid that work.

Human-first, at most twelve active actors, tier-appropriate fill when a spot is vacant. Two humans can start
FFA and four can start teams without waiting for twelve humans; solo can play a normal bot-supported match.
Queue a human in safe menu until a bot dies/reaches an appropriate safe despawn or round boundary. Preserve
damage/reward credit; never delete a nearly killed bot and replace it with an untouched human in midair.
Graduated solo users get regular fill, not weakest beginner opposition. Never award production rewards for
invulnerable debug bots or target-board practice.

## Code
| File | What it does |
|---|---|
| `src/server/BotService.luau` | Bot brain: vision (`sees`: the one view test), targets, states, zone play. Test: `tests/unit/BotView.spec.luau` |
| `src/shared/ChaseView.luau` | What the chase camera shows from behind a plane: the numbers the player's camera and the bots' eyes share |
| `src/shared/AirRoutes.luau` | Flight routes through the room and pathfinding (also the tutorial guide line); on the server also the town map (`buildTown`: low points over the town and points at every hole, built after start, a few ms a frame) |
| `src/shared/AirMapRules.luau` | Pure route logic: the fastest route over the points (A* with a heap) and holes in a building from a grid of ray hits. Test: `tests/unit/AirMapRules.spec.luau` |
| `src/shared/BotBuilds.luau` | Bot planes per skill tier |
| `src/shared/BotTactics.luau` | Each build's trick, where a bot brakes or holds off, when it steals a damaged plane |
| `src/shared/BotRosterRules.luau` | How many bots, which skill, and which cast name each takes |
| `src/shared/BeginnerRules.luau` | Beginner rooms: when a player is done with them, and how bots meet each player there. Test: `tests/unit/Beginner.spec.luau` |
| `src/shared/PilotRating.luau` | The pilot rating: each counted match's change, rating to bot level, a bot's level from the room's, the share of fights each level should win. Test: `tests/unit/PilotRating.spec.luau` |
| `src/server/AvatarService.luau` | Seated avatars at desks, in `workspace.DeskKids`, never inside the room's model (none for lesson planes: Pals and practice targets, Alan 2026-10-22), bot looks (`Service.look`) |
| `src/shared/AvatarLook.luau` | Takes the body's 3D clothing (jackets, sweaters, shirts, pants, shorts, skirts) off every avatar our game builds, players and bots, so emotes can be seen; hair, shoes, hats and the body stay ([decision](../decisions/2026-11-25-3d-clothing-comes-off.md)). Test: `tests/unit/AvatarLook.spec.luau` |
| `src/server/Matchmaking.luau, src/server/MatchmakingAdapter.luau` | Players' (public) or beginner's (reserved) rooms, transfers |

## Tuning numbers
`config/gameplay.json` `world.town_routes` (the town map's heights, spacing and floor push) and `bots` (mixes, personalities, quirks, eraser skill, objective share; the town: `town_comment`; tricks: `tricks_comment`); `config/server.json` `routing`.

## Related
- [Bots use the town](../decisions/2026-11-25-bots-use-the-town.md) and its [plan](../plan/BOTS-IN-TOWN-PLAN.md) (2026-11-25, being built)
- [What bots do first](../decisions/2026-10-07-bot-scope.md)
- [Balanced bot builds](../decisions/2026-10-07-balanced-bot-builds.md)
- [Human-like quirks](../decisions/2026-10-07-human-like-bot-quirks.md)
- [Playtest 2026-10-11](../playtests/2026-10-11.md)
- [Playtest 2026-10-13](../playtests/2026-10-13.md)
- [Playtest 2026-10-14](../playtests/2026-10-14.md)
- [Milestones](../plan/MILESTONES.md)

Back to [HOME](../HOME.md)
