# Beginner wins plan: a new player takes planes down in their first minute

**Status:** agreed with Alan 2026-12-22 ([decision](../decisions/2026-12-22-beginner-wins-feel-earned.md)). Step 1 is live (version 2428, 21:10);
3 and 4 are built and tested (2026-12-22, 21:50), **not published**; 5 is not built; 2 is dropped.
**His words:** "we need to give the new player a win ... they need to be able to down the planes and just like get like 5, 10, just
like farm them out in the beginner matches ... at least 3 and then up to 5 of where they're just winning ... the bots slightly
grow in difficulty, possibly ... so that the rooms don't feel so empty, we have to allow real players."

## What the live records say
117 people's first match ever, version 2414, public since about 05:00; read at 20:50 the same day. 112 of them flew.

| | |
|---|---|
| Never took a plane down | 86 of 112 |
| The middle player | 206 shots, 6 hits, 14 damage. A starter-size bot has about 120 health |
| First takedown, for the 26 who got one | after 2 min 11 s in the middle case |
| Time in the match | half were gone by 2 min; 42 of 112 were still there at 3 min |
| How they went down | 235 times: **215 crashes**, 16 shot down. In 81 of the crashes a bot had been shooting them |
| Alone with bots, or with a friend | 98 alone stayed 1 min 46 s in the middle case; the 14 with someone, 6 min 55 s |
| Another brand-new player was in another room at the same time | 83 of 117 |

- **Bots in these rooms are rookies already,** the easiest there is. Easier needs a step below.
- **A takedown goes with staying, a hint only:** of those still there at 3 minutes, 12 of the 15 with a takedown stayed 2 more, and
  16 of the 27 without. Friends who come together would stay longer anyway.
- **Almost nobody reaches a second match** (8 records), so the first two minutes matter more than matches 3 to 5.

## The plan
1. **The walls fix first.** Live ([decision](../decisions/2026-12-22-beginner-rooms-forgive-walls.md)).
2. **Dropped: one easy plane waiting at takeoff.** Alan: "that makes it too easy for them. It just needs to be naturally easy, where in
   a way that they don't suspect that it's just being given to them." This holds for every step: bots still turn, chase and shoot.
3. **Bots that grow with your takedowns,** in beginner rooms only. Alan: "if we do 5, how do we do 3?" **Per player, not per room:**
   the bots are the same planes for everyone, and what changes is how each one meets *you*, by your own takedowns:

   | Your takedowns | Your hits on bots count | A bot you chase | A bot shooting at you |
   |---|---|---|---|
   | 0 to 4 | four times | turns gently, rarely dodges | misses more, hits softer |
   | 5 to 14 | double | turns more | a little under a rookie |
   | 15 and up | as they are | today's rookie | today's rookie |

   So two beginners side by side each get their own difficulty, and neither can tell. (Weaker bots for the whole room would have been
   too easy for one of them.) At today's aim four times is about 4 takedowns in a full match; bots that turn more gently should bring
   it into his 5 to 10. A sum, not a test. These takedowns do not move the pilot rating, or the bots after graduating would come too strong.
   **The shares behind the words (Claude's, `config/gameplay.json` `bots.beginner`):**

   | Your takedowns | A bot you chase keeps | It dodges your shots | Its aim at you wanders | Its hits on you |
   |---|---|---|---|---|
   | 0 to 4 | 60% of its turning | 1 time in 4 | 1.5 times as far | half |
   | 5 to 14 | 80% | 6 times in 10 | 1.25 times as far | three quarters |

   A bot turning from a wall keeps all its turning. **What it gives** (`py -3.11 tools/balance_sim.py beginner`, 120 matches a row; a new player
   who shoots as the 103 first-timers of version 2414 did, 7.6% hitting, and crashes once a minute): **6.0 takedowns in a first match (half get 5
   to 7), from 1.2.** From 5 takedowns on: 3.5 a match, so about 4 matches to 15. The middle first-timer hits half as often
   (3.8%): about 3.7 in a first match, from 0.6. Turning gentler still gives no more; "three times" instead of "double" would give 4.5. A simulation, in open air: people decide.
   **To try it (Studio and FFP Test):** in a match, Dev > Match > **Beginner bots**: easiest (you have 0 takedowns), middle (5), normal (15), then
   off; it changes at once, in the air too, counts on with each takedown, and makes the room a beginner room (forgiving walls) meanwhile.
4. **Built. Out of beginner rooms** after 3 matches with 15 takedowns, or after 5 whatever happens (until 2428: after 2). A finished match counts even
   when it was too quiet for the old rule (2 minutes flying and 3 real fights), which a weak beginner might never meet. Somebody who left with 2 matches comes
   back for the rest.
5. **Changed 2026-12-29: beginners [face each other](../decisions/2026-12-29-beginners-face-each-other.md), not one team.** Before that: up to 4 beginners in a room, on one team against the easy bots. On one team nobody can farm a newer player. This
   replaces "only friends share a beginner's room" ([2026-12-20](../decisions/2026-12-20-matchmaking-mix.md)). The biggest job
   here, so last, and it needs a live test.
6. **Quick launch after going down** (Alan 2026-12-22, being talked through, not built): two buttons, Launch or hangar ([hits and upright plan](HITS-AND-UPRIGHT-PLAN.md#3-quick-launch-after-going-down)).

## A first reward that comes sooner (agreed 2026-12-23, on the backlog, not built)
**Built 2026-12-23, not published** ([how it works](../systems/tutorial.md)).

**From:** a player's comment, "add some interesting rewards". Alan: "I feel like we already have interesting rewards."

| First matches ever, version 2414 on (167 players) | |
|---|---|
| The middle player leaves after | 2 min 5 s |
| Still there at 4 minutes, the Treasure Map's first stop (15 Paper) | 55 |
| Finished the match, where the welcome chest waits | 28 |
| Went down at least once; the middle first time | 133; 57 s in |
| Took a plane down; went down again after it | 37; 31 |

- **Agreed (Alan: "Yes, first takedown"): the welcome chest moves from the end of the first match to the first takedown.** The next time they are down, the plane carries the chest in as it does today; they open it, and the skin goes on their plane before they launch again.
  No takedown: the end of the match, as today. Nothing new to draw, and no bigger a gift: it only comes sooner.
- **Why it should work:** a gift nobody expected, worth having, before we ask for anything (P4 on our [research page](../research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md), medium, not tested in games). Tied to a takedown it is earned, as Alan's rule for this page asks.
- **It leans on steps 3 and 4 above** and on [easier aim](EASY-AIM-PLAN.md): only 37 of 167 get a takedown today. Turned down: the first time they go down (133 of 167), which pays for being beaten.
- **One thing at a time on that screen:** the chest first, then the presets pop-up, then the one-tap question, each on its own time down.
- **The number:** first-timers who open it (counted today as "opened the welcome chest"), and of those, who is still there 2 minutes later. If opening it doesn't go with staying, it goes back to the match's end.

## How we'd know
Counted today (`python tools/read_matches.py --since DAY`, "first match ever"): first-timers with a takedown (23% now) and still
there at 3 minutes (38% now). If takedowns rise and staying does not, the missing win was not why they left: stop there.
Our [player research](../research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md) has nothing on easy first wins: a good bet, not a rule.

Back to [HOME](../HOME.md)
