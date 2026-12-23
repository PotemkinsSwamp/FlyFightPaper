# Beginner rooms are more forgiving: a wall hurts and turns you away before it folds you

**Decided:** 2026-12-22 (Alan: "beginner rooms bounce you, but not to the extent where you just don't fold ... it should
still do damage, and it should just like kind of bounce you")
**Status:** built 2026-12-22, checked in Claude's Play run; Alan, the same day: "bounce feels right". Live since version 2428 (2026-12-22, 21:10).

## Decision
1. **In a beginner's room** a player who hits something more head-on than 25 degrees loses part of their health and is
   turned away from it. A quarter of full health at that angle, up to half dead-on (Claude's numbers): two straight hits
   fold a full-health plane, and so does any hit with less health left than it costs. Every other room is unchanged.
2. **Still the end, there too:** Lift gone and on the floor, and the front of the moving train. Bots crash as ever.
3. **Out of the beginner rooms** (after 2 counted matches) a note says "Walls fold you now. Turn early.", once a match
   until 5 matches are played.
4. **The first flight ever** says "Move the mouse to steer." On a phone: "Push the stick to steer.", with an arrow at the
   stick, which waits there faintly until a thumb lands (it used to be invisible until then).
5. **The match record keeps what each crash hit,** and how many walls each player hit and survived.

## Why
23 of the first 29 strangers crashed in their first match and most left seconds later
([what the records and the room say](../playtests/2026-12-22-the-first-strangers.md)). Claude first proposed a flat
quarter of health for any hit, so a plane could take three. Alan wanted folding to stay real: more forgiving, not harmless.
Beginner rooms only, because there a player flies with bots (and friends who are beginners too), so it is unfair to nobody.

## To judge it
`python tools/read_matches.py --since <publish day>`: "first match ever" shows how many left before its end (90% before
this), crashes a minute of flying (0.82 before) and walls survived; "WHAT THEY CRASHED INTO" names the things.
In Studio: Dev > Match > **Beginner walls: on**.

Back to [decisions](README.md)
