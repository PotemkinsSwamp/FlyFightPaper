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
Alan likes modes that come and go by the day; his yes and no: [ruling](../decisions/2026-12-30-daily-modes-and-the-0-5-beta-update.md). A timetable on the classroom's chalkboard. Everything but Wednesday is agreed; each is a mode shooters already have:

| Day | Mode | What happens | In shooters | New for us |
|---|---|---|---|---|
| Monday | **Paper Grab** (yes) | A plane that goes down leaves its crumpled ball in the air; the takedown only counts for whoever grabs it. Teammates can grab it back | Kill Confirmed (Call of Duty) | the ball stays; bots fly to it |
| Tuesday | **Ink Spill** (yes) | One plane drips with ink. Whoever it takes down turns inky too. The last clean plane wins | Infected (Call of Duty, Halo) | ink on planes; changing sides |
| Wednesday | **Steal the Homework** (open) | One A+ paper on top of the bell tower. Grab it and fly it to your own desk: a point for your team | Neutral flag (Halo) | the paper and its carrier; bots that carry it home |
| Thursday | **Gun Game** (yes) | Every takedown gives the next weapon | Gun Game | the row of weapons |
| Friday | **Last Plane Flying** (yes) | One life a round, short rounds | Elimination, RIVALS | rounds; watching after you go down |
| Saturday | **Giant paper warship** (yes) | Everybody together against it | boss events | a new model and its guns: the biggest piece |
| Sunday | **Players' pick** (yes) | The mode that won Saturday's vote | map votes | a vote counted over all rooms |

- **Why one homework and not two flags (Claude, not agreed):** teams are only evened out by number, so teammates sit at desks all round the room and no side of it belongs to a team. With one paper in the middle, home is your own desk, wherever you sit. Whoever carries it is slower and everybody sees them; taken down, they drop it, and after about 15 seconds it goes back up. It also teaches landing, which 26% of new players have done, and bots already know the way home.
- **In the same room, one match in three.** A list to choose from would split the few people there are. The other matches stay normal, so the game keeps its flow of choosing and buying weapons ([why that matters to him](../decisions/2026-12-29-no-planes-fighting-while-away.md)).
- **A new player's first two matches are normal.**
- **The board shows tomorrow's too,** as a picture: the last thing seen in the break is what they would miss.
- **It works with one person online,** and gives the modes he wants later a place to live without becoming the game.
- **How sure:** a bet. No published numbers were found for how many players daily modes bring back. It only reaches those who stay long enough to see the board, so the slow heal, the shared rooms and the Crash Course's way back come with it, not after it.
- **The number to watch:** back the next day, 3.5% on December 27.

## Ranks by skill (ideas, not agreed)
**Why they go by level today** ([2026-11-30](../decisions/2026-11-30-ranks-by-level.md)): the idea did come from dogfight games' military ranks. By level was chosen because a skill rank drops when you lose, leaves the weakest at the bottom, and is hard to rate fairly against bots.
**What we have:** every player already has a hidden skill number, moved by every takedown and every time down, and by who it was against ([bots](../systems/bots.md)). It only picks how strong the bots are. The ten badges and names (Creased to Phoenix) can stay as they are.

- **Level stays for unlocks, the badge goes by skill.** Two numbers, two jobs.
- **The beginner matches are the test for your first rank (Alan: yes, but very strict).** "2 of 3 to your rank", and leaving the beginner rooms is the moment the badge is folded and shown. So it gives the first visit something to finish.
- **How strict (Claude's numbers, not agreed): beginner matches can give only the three lowest ranks of the ten.** What beginners really do in one, 888 of their first five matches since version 2515, counted for 3 minutes of flying:

  | | Takedowns |
  |---|---|
  | The middle player | 3 |
  | Better than 9 in 10 | 9 |
  | Better than 99 in 100 | 15 |
  | 30 or more | nobody |

  So by the average of the beginner matches: under 4 takedowns Creased, 4 to 9 Folded, 10 or more Dart (about 1 in 12). Alan's 30 to 40 is Dart too. Every rank above is won in the normal matches, against stronger bots and people; the first ones there count for more, so a strong player climbs quickly. The top rank, Phoenix, only by beating real people.
- **A rank once reached stays for the season;** only the bar inside it goes up and down. A bad day costs a little, never the badge. A new season starts everybody a bit lower.
- **Top half of the match goes up, bottom half down a little,** by your own place, as with the tally marks.
- **The hole in it:** with few people online it is mostly a rank against bots. They get stronger as you do, so it still says something, but it isn't "I beat people".
- **For tomorrow it helps only who gets that far:** 8% of new players start a fourth match.

## The 0.5 beta update (next week, Alan)
**Before it, as soon as each is tested (Alan: "ASAP"):** slow heal, shared beginner rooms, the Crash Course's way back.
**In it (Alan: "everything should be put in"):** all seven days of the Class Schedule with Saturday's vote, duels and their small map, ranks by skill.
**Not sized yet,** and it is a lot for a week: two pieces need new models (the warship, the small map). Since every mode has its own day, one that isn't ready can join later without holding up the rest.

## To talk about next
Friends: somebody waiting for you.

Back to [HOME](../HOME.md)
