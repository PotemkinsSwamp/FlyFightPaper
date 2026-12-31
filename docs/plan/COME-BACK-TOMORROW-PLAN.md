# Why come back tomorrow? (2026-12-30; being talked through, nothing agreed or built)

Alan: "Before we put things in order, we need to talk about how to get people to want to come back the next day. Right now, the only thing I have is daily rewards, but rewards don't necessarily always keep people coming back."

## What the numbers say
| Day | New players | Back the next day (Roblox's count) |
|---|---|---|
| December 23 | 252 | 1.6% |
| December 24 (paid testers in) | 586 | 9.7% |
| December 25 | 617 | 1.9% |
| December 26 | 241 | 1.7% |
| December 27 | 227 | 3.5% |

New players on versions 2515 and 2516, from our match records (867 people):
- **The middle one spends 3 minutes in matches.** 4% spend more than 9.
- **Who starts their** 2nd match: 42%. 3rd: 15%. 4th: 8%. 5th: 4%.

**So tomorrow is lost today.** In 275 games compared by an analytics firm in 2016, those with first visits over 9 minutes had 31% back the next day, the shorter ones 20% ([deltaDNA](https://www.gamedeveloper.com/business/how-first-session-length-impacts-game-performance)). They go together; the author says himself it may run the other way round. Mostly not shooters.

## What the daily gift can't do
It says "your prize is waiting". It never says the game will be any different tomorrow. Missions, the calendar, the playtime map and the reminder are all prizes too.

## Reasons shooters give that aren't prizes (Claude's sorting, an opinion)
| Reason | In shooters | Here today |
|---|---|---|
| Tomorrow is different | Limited-time modes, weekly playlists | nothing |
| Somebody is there | friends, squads, rivals | 92% are alone with bots in their first match |
| I'm getting better | ranks that are won | ranks by level only |
| I'm in the middle of something | the next gun | the next unlock, which few see |

## The Class Schedule: a special mode each day
Alan likes modes that come and go by the day; his yes and no: [ruling](../decisions/2026-12-30-daily-modes-and-the-0-5-beta-update.md). A timetable on the classroom's chalkboard. All seven are agreed (Wednesday once its test is good); each is a mode shooters already have:

| Day | Mode | What happens | In shooters | New for us |
|---|---|---|---|---|
| Monday | **Paper Grab** (yes) | A plane that goes down leaves its crumpled ball in the air; the takedown only counts for whoever grabs it. Teammates can grab it back | Kill Confirmed (Call of Duty) | the ball stays; bots fly to it |
| Tuesday | **Ink Spill** (yes) | Three planes drip with ink. Whoever they take down turns inky too. Most points after two rounds wins | Infected (Call of Duty, Halo) | ink on planes; changing sides |
| Wednesday | **Steal the Homework** (yes) | One A+ paper in the middle of the room. Grab it and fly it to your team's free desk, red on one side, blue on the other | Neutral flag (Halo) | the paper, the coloured desks, its own points; bots that carry and guard |
| Thursday | **Gun Game with planes** (yes) | Every takedown folds you into the next plane with other weapons; the last one has none and must ram | Gun Game, Arms Race | the row of planes, the change in flight |
| Friday | **Last Plane Flying** (yes) | One life a round, short rounds | Elimination, RIVALS | rounds; watching after you go down |
| Saturday | **Cardboard blimp** (yes, being worked out) | A giant armored blimp over the town; everybody for themselves, most damage wins | boss events | the blimp, its guns, bots that attack it: the biggest piece |
| Sunday | **Players' pick** (yes) | On the clothesline three of the six special modes hang instead of one (*Claude's; before that one vote on Saturday over all rooms*) | map votes | nothing but the cards |

- **Paper Grab, how it plays (settled, "Yes, that works"; the times and looks are Claude's; [the yes](../decisions/2026-12-30-daily-modes-and-the-0-5-beta-update.md)).** Two teams, 6 minutes. **One ball grabbed is one point for your team, at once and for good; when the time is up, the team with more points wins.** Nothing is brought anywhere, and no number of balls ends the match early (30 were too few for Alan, 75 too confusing). Where it comes from: Call of Duty's [Kill Confirmed](https://www.callofduty.com/guides/blackops6/modes/call-of-duty-guides-black-ops-6-multiplayer-mode-guide-kill-confirmed).
  - **The ball.** Whoever is taken down crumples as always, but the ball stays in the air where it happened. An enemy who flies through it scores for their team; a teammate who does saves it and nobody scores. Untouched for 15 seconds it drops to the floor. Somebody who crashes alone leaves none.
  - **The attacker nearly always gets it** (Alan, and the records agree): in 1,607 takedowns in team matches of the normal rooms the attacker was 104 studs away in the middle, a second of flight, and went down before getting there in fewer than 1 of 100. Alone that is team deathmatch with an extra step, and nobody can be counted on to play the objective.
  - **So the balls stay with you (Claude's idea; Alan likes it).** Every ball you grab hangs on a string behind your plane, like a kite's tail, up to five; further ones count, but the string stays at five. The string is no score, only what you would drop: it leaves your plane when you go down, and your team keeps its points. **Whoever takes you down makes them all burst out,** and every one can be grabbed again for a point. Nobody has to play an objective: the best attacker becomes the best target, simply by shooting. Five balls behind a plane are a prize for the whole other team, and a team that is behind can catch up. Halo's [Headhunter](https://www.halopedia.org/Headhunter_(game_variant)) also lets you carry what the fallen drop, up to ten.
  - **How many balls:** played through on 64 real team matches (85 of 100 balls caught, always by the attacker; a rough sum): the winning team gets 27 in the middle and 60 in the best tenth, without the string 15 and 29. A plane with three or more behind it bursts about four times a match.
  - **Not too many at once:** 27 takedowns in 6 minutes in the middle, both teams together, one every 13 seconds, so mostly one ball in the air, and up to six for a moment when a full string bursts. They scatter over about 150 studs, so one plane can't take them all in one pass.
  - **Easy to catch:** a plane needs 105 studs to turn, so 30 studs from the middle of the ball is close enough. Your own screen decides whether you caught it and the server checks, as with ramming; that is the answer to Alan's worry about lag. A ball inside a street or at a wall moves up to the nearest open air.
  - **The ball is the one a folded plane leaves today (Alan, 2026-12-30),** in the plane's own colour, small, only that it stays; a little ghostly, and planes fly through it. Nothing new is modelled.
  - **How it looks:** your enemy's ball has a red ring and an arrow, your teammate's a blue ring and a plus, so nobody has to go by colour alone. From close by only, so the screen stays calm.
  - **Points:** takedown 50, grabbing 100, saving 75.
  - **Bots:** the nearest one of each team goes for the ball, the others go on fighting.
- **Ink Spill, how it plays (settled, "Yeah, that works"; the numbers and looks are Claude's; [the yes](../decisions/2026-12-30-daily-modes-and-the-0-5-beta-update.md)).** 12 planes, two rounds of 3 minutes. Where it comes from: Call of Duty's [Infected](https://blog.activision.com/call-of-duty/2019-12/Mode-Recon-Infected).
  - **Three planes start inky,** the other nine are clean. Clean planes can't hurt each other. Whoever an inky plane takes down, or whoever crashes, comes back inky and hunts with them. Everybody keeps their own plane and weapons, and nobody ever sits out.
  - **A clean plane may shoot back:** an inky one that goes down is away for a moment and comes back, still inky.
  - **How you win: most points after both rounds.** 10 points for every 10 seconds you stay clean, 100 for being clean at the bell or the last one to go inky, 75 for every plane you ink, 25 for taking down an inky one.
  - **The second round starts with three others,** so nobody begins inky twice.
  - **Two rounds, not three (Alan):** 6 minutes, like a normal match; three would be about 10. Three rounds of 2 minutes would end before only one clean plane is left. If people stay to the end, a third round can come later.
  - **Why three planes and 3 minutes** (simulated with the takedowns and crashes of 146 free-for-alls of the normal rooms, 3,000 rounds each): with three inky planes at the start only one clean one is left after 164 seconds in the middle; with one plane it would take 271, and a quarter of the rounds would run past 7 minutes. So at the bell about one clean plane is still flying.
  - **Is it fair?** In 4,000 simulated matches the winner had been clean to the end of a round in 59 of 100, and had begun inky once in 46 of 100 (50 would be even). So hunting well can win too.
  - **The last minute:** when three or fewer are clean, everybody sees them outlined, and the last one gets a big "LAST CLEAN PLANE".
  - **How it looks:** dark blue ink splashes over the plane and drips off behind it; your skin still shows. Splashes and drips, so nobody has to go by colour alone.
  - **What is new:** the ink, changing sides in the middle of a round, and bots that hunt clean planes and run from inky ones.
- **Steal the Homework** ([Alan's version](../decisions/2026-12-30-daily-modes-and-the-0-5-beta-update.md)). The free desks stand 1,160 studs from the middle, one on each side, so both teams fly equally far.
  - **Health: Alan's speed rule solves it.** *Claude's numbers for it:* with the banner nobody flies as if faster than a standard plane (116), and the banner takes 15% off that. No Boost.

    | Body | Own speed | With the banner | The way home | Health | Damage a second it takes to stop it |
    |---|---|---|---|---|---|
    | Slim | 135 | 99 | 12 s | 98 | 8 |
    | Standard | 116 | 99 | 12 s | 132 | 11 |
    | Heavy | 75 | 64 | 18 s | 228 | 13 |

    The heavy plane has 73% more health than the standard one and is in the air half as long again, so it comes out only a little ahead. The slim one is the weakest carrier, but gets to the homework first. Bodies only; guns and other parts not counted. To feel in play.
  - **Shots from far away aren't rare** (Claude said so from beginners' numbers and was wrong): players with 5 matches or more get 26 to 29% of their takedowns from over 200 studs, 9% from over 300. What helps the carrier: flying low between the buildings, guards, and that the homework stays where they fell.
  - **"Nobody would get one around":** a fallen carrier doesn't lose the way already flown. The homework lies there, a teammate takes it on, an enemy turns it round. Untouched for 15 seconds it goes back to the middle.
  - **How you win (settled, Alan: "Yes, like that"): the team that handed in more homework after 6 minutes.** Level at the bell: the next one handed in wins, for 2 minutes at most, then the team with more points. The points below only decide your own place and Paper.
  - **Points (settled the same day; Claude's numbers on Alan's rules, to check in the test):**

    | For | Points |
    |---|---|
    | Handing it in | 300 |
    | Carrying | 10 a second, about 150 for the whole way |
    | Staying near your carrier | 4 a second |
    | A takedown while near your carrier, or of somebody who just hit them | 150 |
    | Taking down the enemy's carrier | 150 |
    | Any other takedown | 40, as outside the zone in Airspace Control |

    Carrying and guarding pay only while the homework gets closer to the desk than it has been, or two friends would fly circles with it. The BODYGUARD bonus already knows who saved whom.
  - **The outline is gold** (Alan's yes): red is already a team's colour and Most Wanted's.
  - **The carrier can shoot** (yes, the same day).
  - **To settle:** enemies waiting at the desk; no way through the ducts with it.
  - **The test before it goes out (Alan: bots close to players, a good mix).** How our bots compare with people in the normal rooms since version 2441:

    | | Takedowns a minute | Crashes a minute |
    |---|---|---|
    | Rookie bot | 0.33 | 0.03 |
    | Regular bot | 0.81 | 0.03 |
    | Veteran and ace bots | 1.7 | 0 to 0.03 |
    | People, up to 9 matches (531) | 1.12 | 1.01 |
    | People, 10 matches or more (40) | 1.60 | 0.48 |

    **They fight like people, but hardly ever crash.** A 12 to 18 second way home would end in a wall for about 1 person in 5, at the same rate, and for almost no bot. So for the test the bots crash as often as people do, or it says the mode works when it doesn't.
    - *Two mixes of 12 (Claude's):* today's players (4 rookies, 5 regulars, 3 veterans) and good players (2 regulars, 6 veterans, 4 aces). Light, standard and heavy planes spread evenly. About 20 matches each.
    - *What is counted, and what would be good (Claude's guesses):* hand-ins a match, 4 to 8; about 1 grab in 3 gets home; no body brings it home more than a third more often than another; a bot that only hunts takedowns doesn't finish in the top 3.
    - The bots need new rules for the mode, written like the ones they have: grab, carry, guard, hunt the carrier. Then a match with real people in FFP Test.
- **Catching something in the air, for Steal the Homework and Paper Grab (read in the code, 2026-12-30):** the game already does it with the speed bolts (`FlightService`, `speed_pickups`). The server decides, ten times a second, and looks at the whole path flown since its last look, so a fast plane can't skip one.
  - **Lag:** the middle player's connection takes 74 ms, the worst tenth 181 ms or more. At 116 studs a second that is 9 and 21 studs. The bolts' catch zones are mostly 60 studs and more across, a plane is 8 long, so a near miss on the screen still counts. The same size here.
  - **Two at once:** the first the server sees gets it.
  - **The wait doesn't show:** the banner takes half a second to string out, and that starts when the server says yes.
  - **The things hang still in the air** where a plane went down, moved to the nearest free spot if that is inside a wall. Nothing falls or rolls, so every screen sees them in the same place.
  - **The banner is drawn by each screen for itself,** like the trails. It touches nothing and can't be shot, so it can't lag; the server only knows who has it and slows that plane.
  - Seeing it work with real lag needs a test with several people online.
- **In the same room, by vote between matches ([the clothesline](#the-clothesline-vote-alan)); before 2026-12-30 it was one match in three.** Two of the free cards are always normal modes, so the game keeps its flow of choosing and buying weapons ([why that matters to him](../decisions/2026-12-29-no-planes-fighting-while-away.md)).
- **A new player's first two matches are normal.**
- **The board shows tomorrow's too,** as a picture: the last thing seen in the break is what they would miss.
- **It works with one person online,** and gives the modes he wants later a place to live without becoming the game.
- **How sure:** a bet. No published numbers were found for how many players daily modes bring back. It only reaches those who stay long enough to see the board, so the slow heal, the shared rooms and the Crash Course's way back come with it, not after it.
- **The number to watch:** back the next day, 3.5% on December 27.

- **Last Plane Flying.** Agreed: the lights going out, the moving circle, the box above it, three rounds, and the rest below (Alan: "Yes, settled"; [ruling](../decisions/2026-12-30-daily-modes-and-the-0-5-beta-update.md)). The numbers are to feel in play.
  - **90 seconds is too short** (Alan asked). In 193 free-for-alls of the normal rooms since version 2441, half the planes had been down once after 108 seconds, nine after 176, eleven after 259; in a third of the matches eleven never were. With one life it takes longer still, because fewer and fewer planes are left to meet.
  - **So the room gets smaller: lights out.** Shooters do this with a closing circle (Fortnite, PUBG). Here the classroom's lights go out from the walls inward, and in the dark you lose health.

    | Time in the round | What happens |
    |---|---|
    | 0:00 | everybody flies, one life |
    | 1:00 | the lights start going out, from the walls to the middle; everybody still flying gets an outline |
    | 2:00 | overtime: one lit spot is left, about 450 studs across; nobody heals, and any hit takes a plane down |
    | 2:30 | the last light goes out: everybody loses health, the same share of their own, until one is left |

    Two at the very same moment: the one with more takedowns in the round.
  - **Three rounds, always, about 7 minutes with the pauses** ("first to 3" could take 25 rounds with 12 planes). **Points, so that the last plane flying always comes first (Alan's rule, Claude's numbers):**

    | For | Points |
    |---|---|
    | The last plane flying | 100 |
    | Every plane that went down before you | 1 (at most 11 a round) |
    | A takedown | 2 |

    The game's usual points (100 a takedown, streaks, first of the match) don't count here. Worst cases: three rounds won without a takedown, 333, against second place with all ten others taken down three times, 90. Two rounds won and last in the third, 222, against one round won with all eleven and two second places, 193. It holds from 80 points up. In 100,000 made-up matches nobody with two rounds lost, and nobody without a round beat three different winners; with the 5 points Claude had first, 22% of those with two rounds would have lost. About one match in five is decided after two rounds; the third is still flown for the other places.
  - **Careful with fast planes:** a full turn takes 101 to 107 studs across in every body (121 with a phone's stick), so 450 leaves room for several planes; crossing it takes a standard plane about 4 seconds. The edge comes in at about 26 studs a second, a third of the slowest plane's speed. Two seconds in the dark are free, so a wide turn costs nothing; after that health goes down slowly.
  - **Where the light goes is shown early:** a chalk circle on the floor and an arrow for whoever is outside, a few seconds before it moves. The end is somewhere else each round, never where a building fills it.
  - **The box is a real place, above everything a plane can reach.** People have to see each other in it, so it can't exist on one screen only, as Claude had first. The classroom's ceiling is at 620 studs, the air ducts above it end at 768; the box floats above those. So no plane can hit it, and the ceiling hides it from them. Whoever is in it doesn't get the ceiling and the ducts drawn, and looks down through a glass floor.
  - **From up there a plane is tiny,** about 10 pixels on a PC screen. So every plane still flying gets its outline and name, and a **Watch** button shows a pilot from close behind, one after the other; one more press and you are back in the box.
  - **In the box you stand and walk as your own character** (the first time in the game: walking and a phone's stick for it are new). **Nothing is thrown (Alan, 2026-12-30);** you watch through the glass floor or press Watch. The pilots can't see the box.
  - **Talking:** the people in the box hear each other; the pilots don't hear them, so nobody can tell a friend where the last enemy is.
  - **To try early:** a floor that moves with people standing on it. It goes slowly (up to 26 studs a second) but they mustn't slide.
  - **From one round to the next, about 10 seconds:** the last plane left flies on in slow motion for a second, all the lights snap back on, its name in the middle. Its pilot drops into the box with the others, the points come up there, the room resets below, 3-2-1, and all launch from their desks together. The long winners' scene only after the third round.
  - **To settle in play:** how the dark looks on a phone (the edge must be easy to see). Whoever joins late starts in the box.

- **Gold Rush: Gun Game with whole planes** ([Alan's rulings](../decisions/2026-12-30-daily-modes-and-the-0-5-beta-update.md); **settled**, "Yes, settled", with Claude's builds and numbers). Everybody for themselves, everybody goes through the same planes in the same order.
  - **How long real ones are:** [Black Ops Cold War](https://compete.playstation.com/en-us/articles/gun-game-tips-tricks-guide-how-to-play-call-of-duty-black-ops-cold-war) 20 weapons, one takedown each, a knife last; [Counter-Strike 2](https://profilerr.net/how-to-play-arms-race-in-cs2/) 33 takedowns, a golden knife last, and no time limit.
  - **No timer.** At the pace of the best plane in 126 full free-for-alls of the normal rooms, 14 takedowns take 12 minutes in the middle, 8 in the best quarter, 17 and more in the slowest quarter; plus the ram at the end, minus what the full repair saves.
  - **The school bell after 15 minutes** (Alan: yes). Everybody turns gold where they are, and the first ram ends the match. **The ram is worth three planes** (Claude's number): then whoever got furthest wins, and at the same plane the one who rammed. In the 43 of those 126 matches that would still be going, the second stands 2.5 takedowns behind the first, the third 5, the middle of the room 7.5, the last 11. So about two others can still catch the leader, and nobody from the bottom can. All golden planes have the same health, and today equal health takes both down: so at the bell the nose that hits counts, and head-on both get the three planes.
  - **Whoever joins late** starts at the step of the plane that is furthest back.
  - **The change:** with the takedown the plane folds itself into the next one in the air, about half a second. Place and direction stay, health is full again. Your skin and your trail stay on. Your level doesn't count that day.
  - **The fifteen.** All 6 bodies, 6 noses, 6 wings, 6 tails, 10 weapons and 3 boosters are in it, and every plane keeps to the weight rule, so anybody can build it later. Speed and health are worked out with the game's own rule, parts without upgrades.

    | | Plane, and how it plays | Body, nose, wings, tail | Weapons, booster | Speed (boost) | Health |
    |---|---|---|---|---|---|
    | 1 | **All-rounder:** the plane everybody knows | Classic, Classic, Classic, Classic | 2 Pellet Guns | 102 | 120 |
    | 2 | **Hit and run:** dash in, pop, get out | Swift, Needle, Swept, Classic | Point Popper, Pellet Gun; Balloon | 132 (178) | 84 |
    | 3 | **Fortress:** can't chase; a clip while they are far, a pop when they come | Cardboard Gunship, Blunt, Classic, Tape | Paperclip, Point Popper | 46 | 250 |
    | 4 | **Dancer:** turns inside everybody, dies at once | Classic, Compact, Feather, Guide Fin | 2 Rubber Bands | 120 | 52 |
    | 5 | **Chaser:** catches whoever runs | Racing, Long Point, Swept, Ridge | 2 Staple Guns; Propeller | 150 (195) | 77 |
    | 6 | **Bomber:** the crayon for the big hit, tacks while it reloads | Toilet Roll, Blunt, Cardstock, Classic | Stubby Crayon, Thumbtack Shooter | 53 | 214 |
    | 7 | **Trickster:** slow them with spit, then pop | Swift, Needle, Delta, Split | Spitball Straw, Point Popper; Balloon | 129 (174) | 45 |
    | 8 | **Duelist:** click by click, close in | Courier, Compact, Delta, Wide | 2 Thumbtack Shooters | 102 | 112 |
    | 9 | **Shredder:** big and still turning, hold the trigger | Cardboard Gunship, Long Point, Delta, Wide | 3 Rubber Bands | 70 | 176 |
    | 10 | **Sniper:** keep away, one exact shot | Classic, Classic, Classic, Ridge | 2 Paperclips | 108 | 130 |
    | 11 | **Hunter:** lock on and let it chase them | Courier, Tape, Broad, Tape | Guided Eraser, Rubber Bands | 75 | 163 |
    | 12 | **Rocket:** the fastest thing in the room | Racing, Long Point, Swept, Split | Thumbtack Shooter; Twin Bottle Rockets | 143 (215) | 47 |
    | 13 | **Double crayon:** two big shots, no second chance | Toilet Roll, Blunt, Broad, Classic | 2 Stubby Crayons | 53 | 190 |
    | 14 | **One shot:** one pencil, one takedown | Classic, Compact, Swept, Ridge | Pencil Launcher | 119 | 136 |
    | 15 | **The golden ram** | Cardboard Gunship, Long Point, Swept, Ridge | none; Twin Bottle Rockets | 87 (131) | 219 |

  - **The crayon needed a partner that contrasts with it** (Alan). On planes of real players that carry a crayon beside pellets, the pellets did 89% of the damage (50 planes). One crayon and one tack shooter do about the same, 20 and 18 a second. The other mixes stay as they were: a version with one kind of weapon on eleven planes was refused, "they all become the same". Paperclip and popper, which Alan likes, went to the Fortress, because it waits for others anyway.
  - **The golden plane needs no rule of its own before the bell.** Today a ram takes down the plane with less health ([ramming](../systems/damage-and-deaths.md)), and with 219 it has more than any of the others but the Fortress. So everybody shoots it to bring it under their own health, and it has to strike before that. The toughest parts would make it 270, but only 66 fast with the boost, and it would never catch anybody; with speed parts it does 131 for 5 seconds, against 102 to 120 for the usual planes.
  - **Whoever is rammed goes back one plane,** as with the knife in the games above (Claude's reading of Alan's "a ramming does make you go down", to confirm). About 8 in 100 takedowns are rams today, some by accident. Taken down any other way you keep your step.
  - **On the screen (Alan, 2026-12-30): only the top score with its name, and yours.** The score is the number of the plane you are on, so it says that too. No row of planes, no "next plane". Whoever is gold is shown to everybody.
  - **To test with bots first:** how long each step holds people up. The slow ones (3, 6, 13) may be too hard to get a takedown with. Bots have to learn the Paperclip, the Eraser and the Pencil; today none carries them.
- **The cardboard blimp** ([Alan's rulings](../decisions/2026-12-30-daily-modes-and-the-0-5-beta-update.md); the course of the fight "sounds good", the numbers are Claude's). About 400 studs long and 120 thick, 50 planes in a row, flying slowly over the town: its middle at about 450 studs, never under 340. The groups of towers end at about 270, the ceiling is at 620; its way goes round the hanging planets.

    | Time | What happens |
    |---|---|
    | 0:00 | A normal free-for-all. The school bell rings, the blimp comes in through the window |
    | 0:40 | **Armor and weapons.** Cardboard plates cover it, and three weapons on each side turn and shoot at whoever comes near. The planes' own models, shots and sounds. Every weapon can be shot off, and a side without weapons is safe |
    | 2:20 | **Motor.** The two propellers at the back are bare. Their wind pushes planes about. As they break it sinks to just above the roofs; it stays up there, the planes can dive between the buildings below for cover |
    | 4:00 | **The balloon.** The last plates fall and the big balloon inside is bare. It leaks: jets of air push planes away and make the blimp lurch about. Damage counts double |
    | 5:40 | It is a balloon: it bursts, whizzes round the room like one let go, and drops as an empty skin over the bell tower |

  - **Shooting the inside does more.** A plate takes the damage until it comes off. Through the hole you hit the balloon, and that counts double, from the first plate on.
  - **Six weapons, three on each side,** each for its own distance (Alan's order; the numbers are Claude's, to feel in play). Eight planes near it lose about 1 health a second each this way; other planes cost them about 1.8 today.

    | Weapon | Shoots at you | Damage | How exact |
    |---|---|---|---|
    | Pencil Launcher | close, under 150 studs | 40, one every 5 seconds (a plane's own: 260) | slow, can be dodged |
    | Staple Burst Gun | 100 to 300 studs | 3 a staple (4.7) | usual |
    | Precision Paperclip | 250 to 600 studs | 12 (24) | poor: about one in seven hits |
  - **One mount for all of them:** a cardboard foot, a roll of masking tape that turns left and right, a wooden fork, and a blue holder that tilts up and down. The weapon is the plane's model scaled up and set into the holder, so only the mount has to be built, once, and used six times. It turns at a speed a plane can outfly up close.
  - **Their size:** a plane's own weapon is a few studs long and could be neither seen nor hit on a 500-stud blimp. So "somewhat larger" has to be 50 to 60 studs, about seven planes long.
  - **It always lasts the whole round.** The plates show how much damage this room does a minute, and the motor and the balloon get the health for about 100 seconds of that. So it fits a room of beginners and a room of aces, and nothing has to be guessed. The plates themselves start from the players' skill numbers.
  - **What makes it a contest:** a point for each damage done to it; a bonus for whoever did the most to each plate, propeller and the balloon, so there are a dozen small wins on the way; the top three stand on the blimp's side where everybody sees them; taking a rival down pays little but keeps them away for a few seconds; the double damage at the end lets somebody behind still win. Nobody loses points (standing rule).
  - **Falling apart:** every plate, weapon and propeller that comes off falls into the town where everybody sees it, and the frame underneath shows more and more.
  - **Paper by damage, up to 1,000 a match (Alan).** What people earn now: whoever stays for a normal match gets 240 in the middle, 348 in the best quarter, 466 in the best tenth, the most ever 1,647 (200 matches since version 2441); a beginner match 144. So 1,000 is about four normal matches. Damage gives points, points give Paper as always; set so that a usual player ends near today's 240 and only somebody who does about four times as much gets the 1,000. The winner simply earned the most; no extra prize.
  - **The frame rate.** Phones are at 35 frames a second in the middle and 13 in the worst tenth. No test flight first (Alan). Instead two versions from the start: the full one has no more triangles than one skinned plane (the Dragon has about 8,000), with the cardboard the buildings use; light mode gets a very simple one with few parts, no wind drawn and pieces that vanish instead of falling. Every screen moves its own copy by the clock, as with the monorail. After the first Saturday the records say what it cost.
    - **Is it all the engine?** Not all of it. Roblox's engine is closed, but what we give it to draw is ours: cheaper trails took a room of three heavy planes from 55 to 119 frames on Alan's PC, light mode took slow devices from 28 to 39 where others went from 27 to 30. The slowest eighth of the phones, at about 10 frames, stays out of reach ([measurements](../systems/performance.md)).
  - **Concept pictures (Codex, 2026-12-30, drawn over a real frame of the game):** the first two ([whole](../../.planning/blimp/1-whole.jpg), [coming apart](../../.planning/blimp/2-coming-apart.jpg)) had five weapons a side, a glue bottle and many small parts. Then [simpler](../../.planning/blimp/3-simpler.jpg): Alan likes everything about that blimp but how the weapons sat on it. **Approved: [the mount](../../.planning/blimp/4-weapon-mount.jpg) and [the same blimp with it](../../.planning/blimp/5-with-mounts.jpg)**, about 500 studs long; the model is built from these two.
  - **Its parts:** about 45 in all: 8 plates, 6 weapons on mounts of 4 parts each (foot and balcony, tape roll, fork, holder), 2 propellers, the balloon, the frame, the shell, the fins. The town has 18,457 pieces. The weapons use models every phone has loaded anyway. The far side is hidden behind the balloon.
  - **What is new:** the blimp (Blender), its parts that come off, its shooting, bots that attack it.

## Ranks by skill (ideas, not agreed)
**Why they go by level today** ([2026-11-30](../decisions/2026-11-30-ranks-by-level.md)): the idea did come from dogfight games' military ranks. By level was chosen because a skill rank drops when you lose, leaves the weakest at the bottom, and is hard to rate fairly against bots.
**What we have:** every player already has a hidden skill number, moved by every takedown and every time down, and by who it was against ([bots](../systems/bots.md)). It only picks how strong the bots are. The ten badges and names (Creased to Phoenix) can stay as they are.

- **The rank gets a number (Alan, 2026-12-31): "this number means they're the best",** for the chalkboard's Rank column. *Claude's proposal, not agreed:* **points, as in chess.**
  Everybody starts a season at 1,000. Beat somebody with more points than you and you gain a lot, beat somebody weaker and you gain a little; losing takes the same way. Every 100 points
  is a rank: 1,000 Creased, 1,100 Folded ... 1,800 Thunderbird, 1,900 Phoenix. A duel moves it most (20 for a win between equals, 30 if they had 200 more, 10 if they had 200 fewer;
  half of that two a side), a match less, by whom you took down and who took you down. Bots count as what they are worth (rookie 1,000 to ace 1,600), and from 1,800 on only real people give points.
  A percentage ("better than 92% of players") doesn't rank the best: all five on the board would say 99%, and it moves when others play. It can stand on your own profile.
  The hidden number of today already works like this; it said little about beginners, so it is checked against the match records first.
- **Level stays for unlocks, the badge goes by skill.** Two numbers, two jobs.
- **The beginner matches are the test for your first rank (Alan: yes, but very strict).** "2 of 3 to your rank", and leaving the beginner rooms is the moment the badge is folded and shown. So it gives the first visit something to finish.
- **How strict (Alan, 2026-12-30): beginner matches can give only the four lowest ranks of the ten.** What beginners really do in one, 888 of their first five matches since version 2515, counted for 3 minutes of flying:

  | | Takedowns |
  |---|---|
  | The middle player | 3 |
  | Better than 9 in 10 | 9 |
  | Better than 99 in 100 | 15 |
  | 30 or more | nobody |

  By the average takedowns a match over all your beginner matches:

  | Average | First rank |
  |---|---|
  | under 4 | Creased |
  | 4 to 9 | Folded |
  | 10 to 20 (about 1 match in 12 has 10 or more) | Dart |
  | more than 20 (1 match in 888) | Glider |

  There are 3 beginner matches, or up to 5 for whoever has fewer than 15 takedowns by then (`BeginnerRules.graduated`). The hits of a beginner count four times until 5 takedowns and double until 15, so the numbers look better than the player is; that is why the line is high.
  Every rank above is won in the normal matches, against stronger bots and people; the first ones there count for more, so a strong player climbs quickly. *Not agreed yet:* the top rank, Phoenix, only by beating real people.
- **One rank for matches and duels (Alan, 2026-12-30),** its movement shown after both, much smaller after a match ([duels](REAL-OPPONENTS-PLAN.md)).
- **The rank is the skill measure that sets your bots' level, in finer steps (Alan, 2026-12-30).** Points from places are "not a good measurement. It can be one of the measurements, but it's mainly what we use to determine the bot level." Today that measure has four steps, rookie to ace; it gets ten, one for each rank.
  - *How (Claude's, not agreed):* one measure for both, the [player profile from the duels](REAL-OPPONENTS-PLAN.md): damage and takedowns by how strong the others were, the share of shots that hit with that weapon, crashes and bumps, and your place as a small part. The bar shows where you stand between two ranks. It needs that better profile first: today's number says almost nothing about a beginner.
- **A rank once reached stays for the season;** only the bar inside it goes up and down. A bad day costs a little, never the badge.
- **Thunderbird and Phoenix, the two top ranks, only against real people (Alan;** Claude had only Phoenix). From Eagle on, bots don't fill the bar any more.
- **A season is 6 weeks (Alan).** The first is a beta season: it runs until Update 1, which brings the season pass, and "might not really all count that much". **A new season puts everybody back to the bottom rank (Alan, 2026-12-30; not Claude's two ranks lower).** Level, unlocks and everything else stay: "Only prestiging wipes things. The new season just changes the rank back." The highest rank you ever had stays on your profile (Alan). *Claude's, not agreed:* the hidden measure that sets your bots is not reset, only the badge; while the badge is below it you climb faster, so a strong player doesn't get beginners' bots and isn't stuck at the bottom for weeks.
- **Who plays already** has a badge by level today, and it changes: **they start at the bottom like everybody in a new season (Alan, 2026-12-30: "Yes, at the bottom").** Level and prestige stars stay as they are.
- **The hole in it: the bots.** Of 85 people who finished a normal match (records without the paid testers), 45 came first. With places like that everybody climbs a rank every 7 matches or so, and a place says little about how good you are. So the bots in a match have to be as strong as your rank says, by the [same player profile as in duels](REAL-OPPONENTS-PLAN.md), until you win about as often as you should. Without that, ranks by skill shouldn't go out.
- **Elsewhere:** in RIVALS a win or loss moves you more or less by the other's rank; what protects a rank is a shield for one match, so ours is kinder ([guide](https://allthings.how/roblox-rivals-ranked-mode-and-ranks-explained/), not an official page).
- **For tomorrow it helps only who gets that far:** 8% of new players start a fourth match.

## The 0.5 beta update (next week, Alan)
**Before it, as soon as each is tested (Alan: "ASAP"):** slow heal, shared beginner rooms, the Crash Course's way back. The Crash Course moves into the small Fan Circle map for it (Alan, 2026-12-30).
**In it (Alan: "everything should be put in"):** all seven days of the Class Schedule, duels and their small map, ranks by skill. With it comes a new page video (Alan, 2026-12-30).
**All of it in one week? Not reliably (Claude, 2026-12-30).** Alan's order puts the five steps for [slow phones](SLOW-PHONES-PLAN.md) first, then the three fixes; only then come duels, six modes, the ranks and the bots behind them, each with a frame check and Alan's look. Homework needs bots that learn it and its own test, the blimp a new model.

**The start: Thursday, January 7** (Alan, 2026-12-30, later: "we'll probably do the event tomorrow, and it'll start the 7th. And then from there, we'll start the things"; before that the 4th and the 9th). The event page and the group post are up since December 30. Each mode comes out on its own day. The screens: [pictures of all of them](BETA-05-SCREENS.md).

*The days (Claude's; Alan, 2026-12-30: "Yes, that order"): the order stays, it only begins on a Thursday. The name of the day on the Class Schedule moves along; after the first week the blimp can go back to a Saturday.*

| Day | What has to be ready the day before | What starts |
|---|---|---|
| until Wed 6 | the three fixes; Alan plays duels and Paper Grab in FFP Test, on his phone too | |
| **Thu 7** | duels, the clothesline vote, Paper Grab, [the free try](#codes-the-extra-line-and-the-free-try-of-a-2x-pass-alan) (codes come earlier) | **0.5 starts: duels and Paper Grab,** the extra line under the name |
| Fri 8 | Ink Spill | Ink Spill |
| Sat 9 | Homework, with its bot test | Steal the Homework |
| Sun 10 | Gold Rush | Gold Rush |
| Mon 11 | Last Plane Flying | Last Plane Flying |
| Tue 12 | the blimp | the blimp |
| Wed 13 | | Players' pick |

- **Three days more than before; all seven by the 7th is still not likely (Claude).** Homework (new rules for the bots, and its test) and the blimp (a new model) are the most likely to be late.
- A mode that isn't ready changes places with one that is, or an earlier one plays again. The Class Schedule in the game shows only what is really coming.
- The [slow phones plan](SLOW-PHONES-PLAN.md) came first and is built (December 30), so it no longer competes for the days.
- Ranks by skill come when the bots match the players, during that week or after; the event page doesn't promise them.

**A gift until the start** (now the 7th; Alan: "we should give something until the 4th", but not double Paper, "that's a lot"). *Claude's proposal, not agreed:* **2x XP for everybody until the update starts.** Levels and unlocks come sooner and no Paper is given away. A bought or won 2x XP boost must not run out for nothing meanwhile: it adds on top, or its clock stands still. The other way: a 2x XP boost of 30 minutes to keep, one each day until the 4th, for joining.

### The clothesline vote (Alan)
Between two matches four cards hang on the line in the hangar ([picture](../../.planning/beta-05/08-clothesline-vote.jpg)); it is the vote made for Update 1, brought into the beta (built only in that trial: `future/science-lab/DeskBallot.luau` on the branch `codex/science-lab`). It replaces the modes taking turns ([the break](../decisions/2026-12-26-the-break-in-your-hangar.md)). Alan, 2026-12-30:
- **Two cards are drawn at random** from free-for-all, team dogfight and Airspace Control. **One is the day's mode. The fourth says "Choose for yourself" and costs Robux.**
- **15 seconds.**

*The details (Claude's; Alan, 2026-12-30: "Yes, those rules"):*
- You can use the hangar and press Launch while it hangs. With one real player in the room Launch starts the match at once, with the card that player tapped.
- Nobody voted: the day's mode, or one of the two normal ones if the day's mode was just played. A draw: by chance among the tied ones.
- Bots don't vote. Beginner rooms have no line: a new player's first two matches are normal, without a choice to make.

### Pick the next mode for Robux (Alan)
His idea, 2026-12-30: whoever pays Robux chooses the mode of the next match, any mode on any day, "first come, first serve". *How it works (Claude's details, shown to Alan with the price):*
- **Where (Alan, 2026-12-30, not on the Class Schedule):** the fourth card on the clothesline opens [the list of modes](../../.planning/beta-05/09-choose-the-mode.jpg). The Class Schedule on the menu shows the days, without prices. After a pick everybody in the room sees ["Next: Gold Rush, picked by Mia"](../../.planning/beta-05/07-mode-picked.jpg) instead of the vote.
- **Too late for this match (Alan, 2026-12-30):** whoever pays but misses the 15 seconds is told that [the match after this one](../../.planning/beta-05/07b-picked-too-late.jpg) is what they picked.
- **First come, first served:** a second pick waits for the match after. Before paying you see what is already waiting, so nobody pays for "next" and gets "third".
- **Nothing paid is lost:** if you leave or the server closes before your match starts, the pick stays yours, like a kept boost.
- **Only modes that have had their first day.** In the first week Tuesday's page can sell Monday's mode, not Friday's: each first day stays a reason to come back.
- **Not in beginner rooms,** and not for duels. It gives no advantage in the fight, only the choice.
- **"Today only" goes from the menu,** it wouldn't be true any more; the card says TODAY.
- **The price: 49 Robux to begin with (Alan, 2026-12-30: "Yes, 49").** Claude's opinion, not a finding. No game was found that says what it asks for this (eleven game wikis refused to be read). The most common prices of such one-time products on Roblox are [99, 49 and 199](https://rolearn.dev/guidance/roblox-gamepass-pricing-strategy-guide/) (one site's count of 180,604).
- **What to count:** picks sold, and how many others leave the room when a picked mode starts, against a voted one.

### Codes, the extra line and the free try of a 2x pass (Alan)
Alan, 2026-12-30, on [the vault's finds](../research/ADAM-VAULT-2026-12-30.md): the extra line comes out with the duels (codes too at first; see below); and the game should learn to tell a free try of a pass from a purchase "instead of just turning it off".

**Who builds it (Alan, the same evening):** the codes and the pass fix go to the main session. **When: now, not with the January 7 update** (Alan, later that evening).

**Codes come out before January 7 (Alan, 2026-12-30, later):** they have to work "as soon as" the first creator's video comes out, and that one may be ready any day. So codes are the first thing to build. That creator is asked to post only after we say the code works.

**Codes are built (2026-12-30), not published:** [how they work](../systems/economy-and-shop.md#creator-codes).

**Codes. What a code gives (Alan):** **600 Paper, a Sticker chest and a 2x XP boost of 15 minutes.** "Which is a lot, but you know." For scale: a match pays about 330 Paper; a Sticker chest costs 3,000 Paper or 135 Robux in the Shop.
**Where (Alan):** "We need a code section in the shop."

*How it works (Claude's proposal, not agreed):*
- The section is its own tab in the Shop, "Codes": one box to type in, one button, and the three gifts drawn beside it. Each code once per player. It works on PC, phone and controller.
- The chest and the boost are the ones the daily gift already gives, so they wait like those: the chest unopened, the boost until the player starts it.
- **[One creator's code per player, ever](../decisions/2026-12-30-one-creator-code-per-player.md)** (Alan, 2026-12-30): however far a code is passed on, a player gets one chest. Nobody can stop the passing on.
- **A code lasts 3 weeks from the first time a player uses it** (Alan). Each code has its own 3 weeks (Claude's reading). A try by Alan, a tester or the creator must not start the clock (Claude's).
- **One code per creator,** so we see how many players each video brought: a name of theirs, then FFP (Alan). The codes themselves are in the private creators' folder.
- **A right code is never refused for how it is typed (Alan):** the box shows everything in capitals while you type, and small or capital letters don't matter. Spaces are ignored too (Claude's), so a name typed as two words works.
- The list lives in the live settings, like the creators' list: a code can be added, ended or changed without a new version. No code goes into this repo (it would name the creator).
- The server decides, never the player's device: it checks the code, that it hasn't ended and that this player hasn't used it, and allows a few tries a minute.
- Answers in plain words: "Code used! Your gifts are here", "You've already gotten your creator code gift", "This code has ended", "No such code".
- **What to count:** each code used, and whether it was a new player.
- The box is a new screen: a picture for Alan first.
- **Its worth, for the videos: "over 180 Robux"** (Alan wanted the whole gift's worth said): chest 135, boost 10, and 600 Paper about 40 at the small pack's rate (1,500 for 99). If a price in the Shop changes, this changes too.

**The extra line** (Roblox's Promotional Text): "Duels", put in on January 7, once the update is live. Creator Hub > Game details.

**The free try of a 2x pass.** *Built 2026-12-30, unit-tested, in no published version yet; the real try in Studio below is still to do. How it works now: [economy page](../systems/economy-and-shop.md#free-try-of-a-2x-pass).* Before that, `CommerceService:checkPasses` asked `UserOwnsGamePassAsync`, which also says yes during a free try, and then saves the 2x for good. The setting is off for every pass until somebody turns it on ([Roblox](https://create.roblox.com/docs/production/monetization/passes#free-trials)). *The fix (Claude's):*
- Ask `GetPassOwnershipAsync` instead. `Owned`: as today, for good. Only `Active`: 2x until the try ends, **never written into the save**. An error gives nothing, as today.
- No event tells the game that a try is over, so it asks again when `EndTime` is reached, on every join, and before a match pays out.
- While trying: a 2x boost the player already has stands still and isn't used up; nothing treats the pass as owned (no boosts turned into Paper, a friend can still gift a boost, the Shop still sells the pass). The Paper and XP earned stay the player's.
- **Check before it goes on:** unit tests for bought, trying, ended, bought during the try, and an error; then a real try in Studio (a try lasts an hour there), leave, come back, and the save must not hold a permanent 2x.
- Only when the fixed version is live does the switch go on (Creator Hub > Monetization > Shop > Free Trials), on Alan's go. Roblox counts tries and purchases there.

**The event page.** What Roblox says ([events](https://create.roblox.com/docs/production/promotion/experience-events), [in the game](https://create.roblox.com/docs/reference/engine/classes/SocialService)), read 2026-12-30:
- It has a title, a subtitle, a description, a picture, a start and an end; players press Notify Me and get a message when it starts. It shows on the game's page, and on the group's if a group admin makes it.
- **Featuring** is Roblox's marketing team choosing events to show outside Roblox, in the app stores and on Roblox's own channels, for free. It has to be sent in at least 7 days before the start; Roblox gives no reason for the 7 days (read again 2026-12-30). **Will it take ours? Very unlikely (Claude's opinion).** It picks by growth in daily players, playtime, retention and money; ours is 3.5% back the next day. No smallest size is written down. The [announcement](https://devforum.roblox.com/t/introducing-off-platform-featuring-for-creator-events/4142230) (December 2025) speaks of a trial with 3 to 5 events, and nobody in its replies says they were picked. It costs one switch and a tagline, so switch it on, but plan nothing around it; if we have to change the event afterwards, we do. The event is worth it for its Notify Me. For a start on January 7 at 4 pm it has to be in before 4 pm on December 31. The switch "Submit for Featuring" is on the form itself; afterwards nothing should be changed. The page itself can go up any day. The list of trending events wants 1,000 people who pressed the button.
- A game can ask its players itself (`PromptRsvpToEventAsync`).
- Not found: whether the start can be moved once it is up. For featuring Roblox asks not to change it. So the date has to be one we keep.
- *Claude's:* the page promises only "duels" and "new modes all week", no names of modes, no ranks. While it is up, a small card in the menu with Notify Me.

- **Both are live since December 30, evening (Alan: "The event looks good ... put it in now").** [The event](https://www.roblox.com/events/2826606361400443445): public, category New content, sent in for featuring with the tagline "Paper plane dogfights in a giant classroom: new 1v1 and 2v2 duels, first to 3, and new game modes all week." Roblox says changing it after sending it in can hurt the featuring. The group post is an announcement in CatNap Games Studio (11 members), without the notification to all members. Times: **Thursday, January 7, 4 pm in New York** (after school there, 9 pm in London) **to Thursday, January 14, 4 pm**; Roblox says the best events run 7 to 30 days. Picture: the game's own first one.
  - **Event.** Title: "0.5 BETA UPDATE: DUELS". Subtitle: "New game modes all week". Description: "Duels are here! One on one or two on two, first to 3 rounds. Bring a friend. After that, new game modes all week long. Press Notify Me so you don't miss the start."
  - **Group.** Title: "0.5 beta update: January 7". Text: "Our first small big update starts Thursday, January 7, at 4 pm New York time. Duels: one on one or two on two, first to 3 rounds. New game modes all week. Go to the event on the game's page and press Notify Me, so you get a message when it starts. Thanks for playing the beta!"
  - The game belongs to Alan's own account, not to the group; whether its event also shows on the group's page isn't known.

**For players who come back (Alan):** the group post and the event explain what's new; in the game a little box, "things have changed, read the update notes". A game can't open a web page, so the box opens the notes in the game (Claude's), shown once.

**Frame rate, for every mode (Claude's, 2026-12-30, after Alan asked):** what runs on the server (bots, profiles, points) costs a phone almost nothing; what has to be drawn does. So each mode gets a plainer version for slow phones from the start, switches off completely when it isn't its day, and is measured in FFP Test against a normal match before it goes out. The dearest are the blimp, then the ink, the balls behind planes, and the box lobby.

## To talk about next
Friends: somebody waiting for you.

Back to [HOME](../HOME.md)
