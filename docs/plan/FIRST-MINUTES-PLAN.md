# First three minutes plan
Charts pick 3 ([charts plan](CHARTS-RESEARCH-PLAN.md#results-what-we-change-2026-12-01-alans-picks)): Roblox counts a
player who leaves inside one minute, or inside three, against us
([how Roblox picks games](../research/ROBLOX-DISCOVERY-2026-12-01.md)). Its advice: fun fast, the essentials taught,
goals on screen, a moment of joy, a starter gift. **Status: approved (Alan 2026-12-02, [decision](../decisions/2026-12-02-first-visit-guided.md)); the throw is built and approved in Play with Alan's own sounds (2026-12-03, [notes](../playtests/2026-12-02-launch-throw-first-play.md)); pieces 1-3 built and OK'd 2026-12-03 (piece 2 only testable published: [tutorial](../systems/tutorial.md)); the throw's double-plane fault fixed (Alan: "its good"). Pieces 4-5 built and OK'd 2026-12-03 from Play pictures (Alan: "Looks good"; [tutorial](../systems/tutorial.md)). 6b the fold cam built 2026-12-03 and filmed ([tutorial](../systems/tutorial.md)); Alan's notes on the video the same day: no roll (done), longer by "Tap to refold" up to 10 s, and a card with the weapon, skin and trail to buy ([decision](../decisions/2026-12-03-fold-cam-no-roll-tap-to-refold-and-the-card.md)): built the same night to his layout and filmed ([tutorial](../systems/tutorial.md)); waiting on his look. The rest not built.**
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
   join, so no room move and no second loading screen (F6). **Changed 2026-12-03 (Alan,
   [decision](../decisions/2026-12-03-beginners-rooms-and-friends-first.md)):** Roblox's matchmaking can't open a
   beginners' room, so every public room is one and anyone else moves during their first loading screen; friends first. Back-up if it misfires: a move lands them at their desk,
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
6. **Lively moments** (F3; and what the new hits do with the first thing you do). **Alan 2026-12-02: all three yes,
   as below.**
   - **The throw.** Today LAUNCH sends the plane off the desk with no throw. Instead, the back of the desk hangar opens
     (so it makes sense how the plane gets out), your kid leans down, reaches in, grabs the plane, lifts it and throws
     it down the runway. **Dramatic, not soft** (Alan 2026-12-02, after showing a hit game's throw): the camera watches
     the grab from inside the hangar, is carried over the kid's shoulder for a big wind-up, rides the plane out, then
     zooms into the chase view and you fly. A click or tap skips it at
     any point (you launch at once), and Settings has a switch to turn it off (my pick: both). It has to look really
     good on every avatar body, so the way it's made is tested first (below; [log](../workshop/launch-throw.md)). Built on Fable 5.2 (Alan).
   - **The fold cam** (Alan's idea). When you're folded, the camera swings to the plane that got you: it does a short
     flourish (a loop or a victory roll), its name and rank badge beside it, about 2 seconds, inside today's 4-second
     wait before your desk. Only on your screen. No mark on that plane (Alan); folding it back already pays revenge
     points (25, `economy.json`).
   - **The first fold.** A bigger burst of paper shreds, half a second of slow motion, a "FIRST FOLD!" stamp slapped
     on, the points flying to your score. Later folds keep a smaller version of the burst.
7. **The end of the first match is the moment of joy** (F5): the report card as today (level 2 and its unlock), then
   the Gift Calendar's day 1 (moved here from the first menu: nothing beside the main goal before this, F2), then a
   **"What next?" card**: Keep playing / Learn more (the Training board) / Main menu (hangar, shop, the rest). Ignore
   it and it goes when the next round starts.

## How the throw gets made (test first; Alan: our emote way may not be good enough)
Our emotes came from Gemini reference videos traced or generated and fitted by script
([emote making](../workshop/emote-making.md)): several rounds each, and real avatars broke what looked right on the test
kid. A throw also has to meet the plane exactly in the hand. So a bake-off before building: the same reach-grab-throw
made three ways, each recorded on three different avatar bodies, side by side for Alan to pick:
- **Roblox's own AI**: Studio's animation generator, from a written description (Roblox's tool, in our Studio link).
- **From a reference video**: a Gemini video of the move (Alan runs it, as before) turned into an animation by a
  video-to-motion tool (Roblox's own video-to-animation first, if it's still offered: it launched in 2022 and is unchecked).
- **Hand-made with reach-for-the-target joints** in Blender or Studio's Animation Editor (the hand is placed on the
  plane and the arm follows), the way game animators do object pickups.
Plus Roblox's Adaptive Animation, so one clip fits odd avatar bodies. Third-party paid AI tools: not used (no spending).

## Your calls
- OK on pieces 1-5 and 7 as written, or drop pieces. Numbers: the hint time (8 s) and the enemy wait (10 s).
- Piece 3: Fighter as the first plane (yes). The first fold: **a 100 Paper gift** (yes, 2026-12-03).
- "What next?": **Keep playing / Learn more / Main menu** (yes, 2026-12-03; free flying is Keep playing).
- The throw: the bake-off first (cost below), and your go on the hangar's opening back (a change to an approved look:
  a preview first).
- Pictures before building: the edge arrow, the stamp, the "What next?" card, the goal note; the throw and fold cam
  as short videos. Uploads (animations, pictures) after your OK on a preview.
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
