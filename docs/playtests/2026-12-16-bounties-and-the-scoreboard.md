# 2026-12-16: Most Wanted and bounty Paper, and the scoreboard

**What was played:** First Fold in Studio, with the code of `25ecb6032` synced in, on his PC: Most Wanted, bounties, the standings.

## What Alan said
1. **Paper you get in a match should land in the little Paper note** that pops up and counts up to your new total. It does for the first fold; for Most Wanted and
   for a bounty it doesn't: "that's a problem".
2. **He couldn't find where to challenge somebody or set a bounty.**
3. **PC scoreboard: "quite larger",** and opening it should free the mouse, so you can click people and open their cards. Today "you would have to go back to the
   hanger" to click anything on it.
4. **The scoreboard shouldn't be the report card.** "Half of the report card is useless stuff", and it makes the names "really small and hard to read". The report
   card stays for the end of the match; the scoreboard gets a design of its own.
5. **Backlog:** animations for the refold, the repair and the refuelling in the hangar ("I think there should already be").
6. **At a low frame rate the mouse sometimes slips out of the window** while flying. "This might just be a studio thing."
7. **He won't check every bonus by hand.** Seeing one pop up with the Dev button, plus tests in code that the right action pays it, is enough.
8. **He needs a button to see a gloat and a good game done to him,** "as naturally as possible".

## What the code says (read the same night, nothing changed yet)
- 1: the counting note is built only for the first fold (`FirstFold`). Most Wanted and a bounty only write a line, "+100 PAPER, MOST WANTED" (`ScorePopups`). A bounty
  is paid on the spot. Most Wanted's 100 is paid only with the end-of-match Paper (`MatchService` `wantedPaper`), so it must be paid at once for the note to be true.
- 2 and 3: the cards open by clicking a name on the standings, and in flight the mouse is locked to the aim, so nothing there can be clicked on a PC.
- 5: the refold has its animation since 2026-12-13 (`RefoldShow`). Repair and refill only show the words "Taping..." and "Refilling...".
- 6: the game does ask for the lock again on every frame (`FlightController`). Not known whether the real Roblox player slips too.
- 7: **all twelve have a test that plays the action and checks the pay:** RAMMED, CLUTCH, TURNED THE TABLES, BODYGUARD, BEYOND THE BIN, CLASS DISMISSED, WALLED OFF,
  FINAL BELL, AVENGED, CLEAN FOLD, TEACHER'S PET and Most Wanted (`Match.spec`, `Service.spec`). For most of them the test hands the rule its facts
  (health left, who hit first); only some run through the real combat code as well.

## What was done about it (2026-12-16, after the notes)
- 1 is built and seen in Studio: Most Wanted is paid at once, and both kinds land in the counting note ([how](../systems/modes-and-scoring.md)).
- 8 is built: Dev > Marks and bonuses > **Lose a challenge: it gloats** / **good game**. Not tried by Alan yet.
- 2, 3 and 4: [the look is picked](../decisions/2026-12-16-scoreboard-of-its-own.md), built the same day and checked in Studio (PC and phone size), not tried by Alan yet.
- 6 (**wrong, see [the cause found 2026-12-21](2026-12-21-the-mouse-leaves-the-game.md)**), measured 2026-12-16 in Studio while flying: **our game never lets go of the mouse**, not once at 56 frames a second or slowed to 8, right and left clicks included. The lock
  is the only tool Roblox gives a game, so a slip comes from Studio or Roblox itself and nothing of ours was changed. Not known: whether the real Roblox player slips too (it takes
  his screen to see).

Back to [playtests](README.md)
