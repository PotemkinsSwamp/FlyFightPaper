# Beginner wins plan: a new player takes planes down in their first minute

**Status:** a proposal, 2026-12-22, for Alan to talk through. Nothing here is built.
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

## Proposal
1. **The walls fix first.** Built ([decision](../decisions/2026-12-22-beginner-rooms-forgive-walls.md)), waiting for the publish.
2. **A sure first win.** At the first takeoffs one plane is already ahead, in view: it flies straight, has a quarter of the
   health and does not shoot. (Combat Training's Pal does this today: `BotService:placePal`.)
3. **Bots that grow with your takedowns,** in beginner rooms only (several beginners: the newest one decides):

   | Takedowns so far | Health | Flying | Shooting |
   |---|---|---|---|
   | 0 to 4 | a quarter | slow, gentle turns, no dodging | rarely, never the last hit |
   | 5 to 14 | half | easy turns | like a rookie, weaker |
   | 15 and up | full | today's rookie | today's rookie |

   At today's aim a quarter of the health is about 4 takedowns in a full match; slower, straighter bots should bring it into his 5 to
   10. A sum, not a test. These takedowns do not move the pilot rating, or the bots after graduating would come too strong.
4. **Out of beginner rooms** after 3 matches with 15 takedowns, or after 5 whatever happens (today: after 2).
5. **Real people: up to 4 beginners in a room, on one team against the easy bots.** On one team nobody can farm a newer player. This
   would replace "only friends share a beginner's room" ([2026-12-20](../decisions/2026-12-20-matchmaking-mix.md)). The biggest job
   here, so last, and it needs a live test.

## How we'd know
Counted today (`python tools/read_matches.py --since DAY`, "first match ever"): first-timers with a takedown (23% now) and still
there at 3 minutes (38% now). If takedowns rise and staying does not, the missing win was not why they left: stop there.
Our [player research](../research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md) has nothing on easy first wins: a good bet, not a rule.

Back to [HOME](../HOME.md)
