# Room liveliness: the seated kids are never still

**Decided:** 2026-12-08 (Alan)  
**Status:** **pass 1 built 2026-12-09** on Alan's go (`src/client/RoomLife.luau`, all in code, no clips): the always-on
layer, the fidgets, looking around and watching their own plane. **Alan in his own Play, 2026-12-09: "looks good"**
([playtest](../playtests/2026-12-09-bot-skill-and-room-life.md)). The hand tap is on the leg (the sitting pose hangs the
hands at the sides; the desk comes with doodling). The frame-rate cost was not measured cleanly (his game was running
beside the test copy). **Pass 2, 2026-12-09 (Alan's go):** the fist pump and the slump are built and seen once in my own Play, not yet
by Alan. **Doodling and drawing on the desk do not fit the room as written** (measured in Play): the desk edge is
about 65 studs in front of a kid's shoulder and a typical arm is 46, so the hand only lands with a 45-degree lean,
and each kid's launch ramp fills the desk right in front of them. Their code is in `RoomLife.luau` but switched
off (no row in `FIDGETS`); waiting on Alan's pick of where the kid draws instead. Before the beta ([before-the-beta decision](2026-12-07-before-the-beta-engagement.md)).

## Decision
- **Every seated kid, players' and bots' alike, and your own, is always moving.** Alan: "They should never be sitting
  lifeless... between each move, some subtle liveliness in them." A move every few seconds with stillness between
  still looks like a doll.
- **Two layers:**
  1. **Always on, under everything:** breathing (chest and shoulders), small weight shifts in the seat, the head
     drifting and tilting, and fidgets (tapping fingers, swinging a foot, rolling a shoulder, scratching the head,
     chin on a hand). Each kid has its own speed and timing, so no two move together. Made in code: no uploads, any
     avatar body.
  2. **Bigger moves on top**, each easing in and back out into layer 1, never into a frozen pose (layer 1 keeps going
     during them):
     - **Looks around:** the head turns to one side, holds, glances at the neighbour, comes back.
     - **Doodles on the desk:** leans in, small scribble for 2-3 s, sits back (the approved Doodler emote's scribble).
     - **Draws a picture:** a longer scribble on a sheet of paper with a crayon, marker or pencil in hand. The drawing
       itself needn't show (Alan: "it can just be like a blank piece of paper ... just like moving it around").
     - **Watches their own plane:** the head follows the kid's plane through the air (Alan: yes).
     - **Reacts:** a small fist pump when their plane folds someone, a slump when it is folded (Alan: yes).
- Slow and relaxed: kids in class, never jerky. Runs on each player's own screen; faraway kids may rest. Must hold 60
  FPS in a 12-plane match.

## Still to settle when it is built
- How often a kid starts a bigger move (an opinion; tune by eye in Studio).
- The new clips (drawing a picture, the two reactions): the movement shown to Alan first; uploads need his go.
- Alan's check: a Dev button that turns the whole room's liveliness on at once, flying past the desks in Studio.

## Related
[Backlog H8](../plan/RELEASE-BACKLOG.md) · [Doodler](../workshop/emotes/doodler.md) · [Desks and service](../systems/desks-and-service.md)
