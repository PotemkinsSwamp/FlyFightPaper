# First three minutes plan
Charts pick 3 ([charts plan](CHARTS-RESEARCH-PLAN.md#results-what-we-change-2026-12-01-alans-picks)): Roblox counts a
player who leaves inside one minute, or inside three, against us
([how Roblox picks games](../research/ROBLOX-DISCOVERY-2026-12-01.md)). Its advice: fun fast, the essentials taught,
goals on screen, a moment of joy, a starter gift. **Status: second note, waiting on Alan's OK. Nothing built.**
The first note's four changes were not OK'd (Alan 2026-12-02: research first). This one follows his direction (straight
into the game, teaching while playing, hints you can ignore, a choice after the first match) and the
[research](../research/FIRST-MINUTES-RESEARCH-2026-12-02.md) (F1-F6 below are its findings).

## What a new player meets today (read from the code; the tutorial question never shows in Studio, so not seen together)
**0-60 s.** The loading screen, then the main menu. Two things open at the same moment: the Gift Calendar (day 1,
200 Paper, Claim) and "Welcome, pilot! Want a quick tutorial? ... about 5 minutes" (Yes, teach me! / No thanks).

**60-180 s, "No thanks".** Play, a short wait for the town, the desk ("Your desk: change your loadout here, then
LAUNCH"), take off into a round already running with bots. Tips come one at a time ("Fold enemy planes for points").
The first fold says "Folded one! Every fold is points." Nothing on screen says what to aim for next, and the first
reward (level 2, the Point Popper unlock) waits for the round's end: up to 8 minutes away.
- **If the room they landed in is a regular players' room**, Play says "Finding a room for your experience level" and
  moves them: a second loading screen, then **the main menu again, the tutorial question again**, and Play again.

**60-180 s, "Yes".** A second loading screen (the private lesson room), Flight School (8 steps, about 2 minutes, no
enemies, no rewards), its end card, "Go to a match": a third loading screen, then the main menu, then Play. The first
real match starts around minute 4 to 6.

## The new first visit (one plan; each piece can be dropped)
1. **Straight into a match.** A first join skips the menu and the tutorial question: the loading screen, then their
   desk in a running match, LAUNCH lit with the lessons' glow and today's desk tip. (F1, F4, F5. This replaces your
   2026-10-19 rule "ask, like most games".)
2. **A beginners' room from the door.** Roblox's custom matchmaking sends a new player to a beginners' room as they
   join, so no room move and no second loading screen (F6). Back-up if it misfires: a move lands them at their desk,
   not the menu, and never asks anything twice.
3. **Hints you can ignore.** A match tip (today's sticky note) plus the lessons' crayon arrow pointing at the thing;
   when the thing is off screen, the arrow sits at the screen's edge pointing the way. Nothing freezes or waits: a hint
   goes when it's done or after about 8 seconds. Only the things you can't find by trying (F1):
   - no enemy seen for about 10 seconds: the arrow points to the nearest one (fun fast);
   - Lift low: the arrow points to the nearest fan (today's Lift tip, which already points at the Lift bar);
   - Lift low with no fan near, or badly torn: the arrow points to your desk's ring (land to refill and repair).
   Today's other tips stay as they are. Each hint shows until the player has done the thing once.
4. **One goal on screen in the first match**, the main goal only: "Fold a plane", then "Finish the match", with a tick
   as each is done (F2: goals that serve the main goal keep players; side goals lose them).
5. **A lively first fold:** the first fold ever gets a bigger burst of paper shreds, a "FIRST FOLD!" stamp slapped on
   and the points jumping up (F3: movement on screen kept people playing; sound alone didn't).
6. **The end of the first match is the moment of joy** (F5): the report card as today (level 2 and its unlock), then
   the Gift Calendar's day 1 (moved here from the first menu: nothing beside the main goal before this, F2), then a
   **"What next?" card**: Keep playing / Learn more (the Training board) / Main menu (hangar, shop, the rest). Ignore
   it and it goes when the next round starts.

## Your calls
- OK on the plan, or drop pieces. Number to pick: 1 hint time (8 s) and the enemy wait (10 s).
- The first fold: a Paper gift too, and how much (or none).
- "What next?": are those three the right choices (by "explore", did you mean the main menu, or free flying)?
- Pictures before building: the edge arrow, the stamp, the "What next?" card (from the lessons' end card), the goal
  note (from the match tip). Uploads only after your OK on a preview.
- Your one step: the custom matchmaking setting is in the Creator Dashboard (your login); I'll write the clicks.

## How we'll know
Roblox's own "first play bounce" figures (under 60 s; 61-180 s) and our funnel (1 Joined, 2 Classroom loaded,
3 Pressed Play, 4 Took off, 5 First fold, 6 First match finished;
[measurement](../systems/economy-and-shop.md#measurement)). **Bad news: there is no "before" number.** The game is
private, so the funnel only fills after launch; the launch week is the baseline. After that, Roblox's Experiments can
split new players in two to test one change at a time. Undo a change if its step's drop gets worse. Room moves are in
the join log (`LoadLog`). With piece 1, step 3 (Pressed Play) passes by itself on a first join: read 2 to 4 instead.
The first test to run with Experiments: straight in (this plan) against asked first (today).

## Building it (after Alan's OK)
Pieces 1 and 2 first (code, tests; matchmaking only testable in the published game), then 3 and 4 (pictures, then
code), then 5 and 6. One Play check per piece (your go). Docs: [tutorial](../systems/tutorial.md) and
[menus and HUD](../systems/menus-and-hud.md) pages, plus a decision note for the changed 2026-10-19 rule.

## Related
[Tutorial](../systems/tutorial.md) · [Daily gift plan](DAILY-GIFT-PLAN.md) · [Playtime rewards](PLAYTIME-REWARDS-PLAN.md) ·
[Player psychology research](../research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md)
