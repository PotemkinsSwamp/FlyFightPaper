# First three minutes plan
Charts pick 3 ([charts plan](CHARTS-RESEARCH-PLAN.md#results-what-we-change-2026-12-01-alans-picks)): Roblox counts a
player who leaves inside one minute, or inside three, against us
([how Roblox picks games](../research/ROBLOX-DISCOVERY-2026-12-01.md)). Its advice: fun fast, the essentials taught,
goals on screen, a moment of joy, a starter gift. **Status: on hold, nothing built.** Alan (2026-12-02) didn't OK the four changes below: he wants research first,
leans to putting a new player straight into the game with the teaching done while playing, and asks why a new player
can't start in a beginners' room instead of being moved. [Research](../research/FIRST-MINUTES-RESEARCH-2026-12-02.md)
done; the changes get rewritten from it after he reads it.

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

## The changes proposed (four; each needs your OK)
1. **A room move lands you at your desk, not the menu.** After any move (beginners' room, or out of the lesson room)
   the player arrives straight at their desk, ready to launch, and is never asked the tutorial question twice. Saves
   one menu, one question and one Play press, inside the first three minutes. *Why:* Roblox's "fun fast"; repeating a
   question already answered reads as broken. *How sure:* plain fix, no study needed.
2. **One thing at a time on the first menu.** The Gift Calendar first (one tap: 200 Paper, the "starter gift" Roblox
   asks for), then the tutorial question once it closes. Today both open together. *Why:* a gift works best given
   first, before any ask, and when it's clearly from us (P4, medium). *How sure:* the order itself is my opinion.
3. **A first-flight note with three ticks**, only in a new player's first match: Take off, Fold a plane, Finish the
   match. It sits where match tips sit (their sticky-note look), ticks fill in as they go, gone after the third.
   *Why:* Roblox's "goals on screen"; people push harder as the end gets near (P10, medium). *How sure:* medium.
4. **The first fold ever is a big moment:** a "FIRST FOLD!" stamp and a small Paper gift (100 Paper, your number to
   pick), once per account. *Why:* Roblox's "moment of joy"; an unexpected gift that's worth having (P4, medium).
   *How sure:* medium; the joy part is opinion.

Not proposed: shortening Flight School or moving it into the normal room (you approved it; moving it is big work).
The playtime map's first stop (4 minutes) sits just past the window; leave it unless the numbers say otherwise.

## Your calls
- OK on each of the four (any can be dropped). Change 4's number. Change 3's look gets a picture first (your go).
- Change 2 keeps your 2026-12-02 rule (the gift pops up on joining); it only waits for nothing else to be open.

## How we'll know
Roblox's own "first play bounce" figures (under 60 s; 61-180 s) and our funnel (1 Joined, 2 Classroom loaded,
3 Pressed Play, 4 Took off, 5 First fold, 6 First match finished;
[measurement](../systems/economy-and-shop.md#measurement)). **Bad news: there is no "before" number.** The game is
private, so the funnel only fills after launch; the launch week is the baseline. After that, Roblox's Experiments can
split new players in two to test one change at a time. Undo a change if its step's drop gets worse. Room moves are in
the join log (`LoadLog`), so we can count how often change 1 matters.

## Building it (after Alan's OK)
1 and 2: small code changes (room-move data, menu order) plus tests; one Play check (your go). 3 and 4: picture
first (design-theory), then code and tests. No uploads beyond the stamp and note pieces (preview first).

## Related
[Tutorial](../systems/tutorial.md) · [Daily gift plan](DAILY-GIFT-PLAN.md) · [Playtime rewards](PLAYTIME-REWARDS-PLAN.md) ·
[Player psychology research](../research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md)
