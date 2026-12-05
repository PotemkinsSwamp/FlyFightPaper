# Progress every day plan

**Status:** draft for Alan's OK (2026-12-05). No code until he OKs it. His rules: "there has to always be progress, it
has to feel like there's progress every day they play"; weapon mastery yes; earned looks only where everyone sees them
(the shots: how they look and sound), since nobody sees an earned look on your own gun; one Common skin given at the
start; otherwise looks come as chests given at a rate that doesn't undermine buying; more Common and Rare skins and
about 4 more Mythicals later ([backlog](RELEASE-BACKLOG.md) H10). Built on the [Voxel Wars notes](../research/VOXEL-WARS-SHOP-2026-12-05.md)
(many small tracks that every fold moves) and the pacing test (`tools/pacing.py`, backlog D9). Back to [HOME](../HOME.md).

## What the player sees
1. **Weapon mastery.** Each weapon has its own level, 1 to 10, from the folds it lands. The report card says
   "Crayon: 3 folds to level 4"; the weapon's Hangar card shows its level and the next prize. Every mastery level pays a
   little Paper. Levels 3, 6 and 10 change **how its shots look and sound**, seen by everyone: a coloured shot, then a
   trail behind it, then a finished look and sound at level 10. The shot keeps its size, speed and drop, so a player
   still reads the weapon from what it fires (Alan's rule: weapons need no explaining).
2. **Something on every player level.** Each level-up pays a little Paper; every 5th level gives a chest, rising
   (Paper, Sticker, Blue Ribbon, Golden Star at 50).
3. **A free Common skin at the start.** After the first match, pick one of three Commons (a gift that comes first and
   is clearly from us; choosing makes it yours).
4. **Chests as the way to earn looks.** No exact look is earned beyond the starting one. Chests come from the daily
   gift, weekly cards, the playtime treasure's wheel and the new level chests, at a rate the pacing test checks.
   Choosing an exact skin, trail or emote is the shop's job (its Paper and Robux prices: still Alan's call).

## The numbers (first guesses, to be set by the pacing test)
- Mastery folds per level, adding up: 10, 25, 45, 70, 100, 140, 190, 250, 320, 400 (400 folds to level 10, about 65
  matches with that weapon, about 10 days of an average hour if it is one of two guns). 100 Paper a mastery level.
- Player level-up: 50 Paper a level; chests at levels 5, 15, 25, 35, 45 Paper, 10, 20, 30, 40 Sticker, 25 Blue Ribbon
  in place of Paper, 50 Golden Star.
- Earning: the Voxel-Wars-like set from 2026-12-05 (about 3,800 Paper an average hour; match ~330 Paper; playtime
  treasure kept at 2,000), not yet approved.
- The test's bar: for an average player (1 hour a day), never more than a day without something new (a level, a
  mastery level or a part); a sparing player (30 minutes) no more than 3.

## Why it should work
Players speed up near a goal they can see (goal-gradient, P10, medium), so each track shows how close the next step is.
A first gift that comes before any ask and is worth having works (P4, medium); a choice among three makes it theirs
(P6, medium-strong). Several small tracks mean one always moves (Voxel Wars, seen; not a study).

## How we'll know
Not counted today: matches per player per day and day-2 / day-7 returns (Roblox's retention charts after publishing);
mastery levels reached per weapon. Undo or retune if average players' daily matches fall after it ships.

## Building it (after Alan's OK)
Mastery and level rewards are server rules with unit tests (ProfileService, EconomyRules); the shot looks are new
art per weapon (3 each, 10 weapons) and need their own preview and OK; the starting skin pick reuses the skin cards.

## Related
[Release backlog](RELEASE-BACKLOG.md) D4 (rank-up rewards), D9 (pacing test), H9 (Mythicals), H10 (more skins);
[economy and shop](../systems/economy-and-shop.md).
