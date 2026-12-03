# First three minutes plan
Charts pick 3 ([charts plan](CHARTS-RESEARCH-PLAN.md#results-what-we-change-2026-12-01-alans-picks)): Roblox counts a
player who leaves inside one minute, or inside three, against us
([how Roblox picks games](../research/ROBLOX-DISCOVERY-2026-12-01.md)). Its advice: fun fast, the essentials taught,
goals on screen, a moment of joy, a starter gift. **Status: third note, waiting on Alan's OK. Nothing built.**
The first note's four changes were not OK'd (Alan 2026-12-02: research first). This one follows his direction (the menu
first with arrows to Play, presets and LAUNCH; teaching while flying with hints you can ignore; lively moments like
the new hits' first actions; a choice after the first match) and the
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
1. **The menu, with an arrow at Play.** No tutorial question (replaces your 2026-10-19 rule "ask, like most games"),
   no Gift Calendar yet (piece 7). The lessons' crayon arrow and glow on Play, one line: "Press Play to fly!". (Play
   still waits for the town to load; the arrow can't skip that.)
2. **A beginners' room from the door.** Roblox's custom matchmaking sends a new player to a beginners' room as they
   join, so no room move and no second loading screen (F6). Back-up if it misfires: a move lands them at their desk,
   not the menu, and never asks anything twice.
3. **At the desk, three arrows:** at "Switch to presets"; then at one preset ("Pick a plane. Fighter is a good first
   one": my pick, the all-rounder with two Pellet guns and a Thumbtack; Fighter, Striker and Scout are open at level 1);
   then at LAUNCH. Pressing LAUNCH at any point skips the rest.
4. **While flying, hints you can ignore.** A match tip (today's sticky note) plus the crayon arrow pointing at the
   thing; off screen, the arrow sits at the screen's edge pointing the way. Nothing freezes or waits: a hint goes when
   it's done or after about 8 seconds. Only the things you can't find by trying (F1):
   - no enemy seen for about 10 seconds: the arrow points to the nearest one;
   - Lift low: the arrow points to the nearest fan, "Fly through the fan for Lift";
   - Lift low with no fan near, or badly torn: the arrow points to your desk, "Land at your desk to refill and repair".
   Today's other tips stay as they are. Each hint shows until the player has done the thing once.
5. **One goal on screen in the first match**, the main goal only: "Fold a plane", then "Finish the match", with a tick
   as each is done (F2: goals that serve the main goal keep players; side goals lose them).
6. **Lively moments** (F3; and what the new hits do with the first thing you do, Alan). Three ideas; pick which get a
   3D preview first:
   - **The throw.** LAUNCH today sends the plane off the desk with no throw. Instead your kid at the desk winds back
     and throws the plane down the runway; the camera rides behind it as it leaves the hand, a whoosh, then you fly.
     About 1.5 seconds; the first launch full, later ones quicker. The first thing every player does, and the most
     paper-plane thing there is. Builds on the Camera Flick emote's hand grip and throw.
   - **The fold cam** (Alan's idea). When you're folded, the camera swings to the plane that got you: it does a short
     flourish (a loop or a victory roll), its name and rank badge beside it, about 2 seconds, inside today's 4-second
     wait before your desk. Only on your screen. That plane then wears a small "got you" mark; folding it back gives
     a "Revenge!" stamp: a goal straight away.
   - **The first fold.** A bigger burst of paper shreds, half a second of slow motion, a "FIRST FOLD!" stamp slapped
     on, the points flying to your score. Later folds keep a smaller version of the burst.
7. **The end of the first match is the moment of joy** (F5): the report card as today (level 2 and its unlock), then
   the Gift Calendar's day 1 (moved here from the first menu: nothing beside the main goal before this, F2), then a
   **"What next?" card**: Keep playing / Learn more (the Training board) / Main menu (hangar, shop, the rest). Ignore
   it and it goes when the next round starts.

## Your calls
- OK on the plan, or drop pieces. Numbers: the hint time (8 s) and the enemy wait (10 s).
- Piece 3: Fighter as the first plane? Piece 6: which moments get a 3D preview first (all three, or some).
- The first fold: a Paper gift too, and how much (or none).
- "What next?": are those three the right choices (by "explore", did you mean the main menu, or free flying)?
- Pictures before building: the edge arrow, the stamp, the "What next?" card (from the lessons' end card), the goal
  note (from the match tip); the throw and fold cam as short videos. Uploads (the throw's animation) after your OK.
- Your one step: the custom matchmaking setting is in the Creator Dashboard (your login); I'll write the clicks.

## How we'll know
Roblox's own "first play bounce" figures (under 60 s; 61-180 s) and our funnel (1 Joined, 2 Classroom loaded,
3 Pressed Play, 4 Took off, 5 First fold, 6 First match finished;
[measurement](../systems/economy-and-shop.md#measurement)). **Bad news: there is no "before" number.** The game is
private, so the funnel only fills after launch; the launch week is the baseline. After that, Roblox's Experiments can
split new players in two to test one change at a time. Undo a change if its step's drop gets worse. Room moves are in
the join log (`LoadLog`). The first test to run with Experiments: this first visit against today's (asked first).

## Building it (after Alan's OK)
Pieces 1-3 first (code, tests; matchmaking only testable in the published game), then 4 and 5 (pictures, then code),
then 6 (3D previews and videos first) and 7. One Play check per piece (your go). Docs: [tutorial](../systems/tutorial.md)
and [menus and HUD](../systems/menus-and-hud.md) pages, plus a decision note for the changed 2026-10-19 rule.

## Related
[Tutorial](../systems/tutorial.md) · [Daily gift plan](DAILY-GIFT-PLAN.md) · [Playtime rewards](PLAYTIME-REWARDS-PLAN.md) ·
[Player psychology research](../research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md)
