# The hangar workshop in Play: walls closed in, look-around scrapped, the Pit stop button gone, buttons still missing

## What was tried
Alan, 2026-12-18 night, in Studio (First Fold, his wide window, then a phone view): Astra's workshop rebuilt in the
real game, over three Plays between changes. He looked from the room, parked, tried to flick the plane, looked around.

## What he found
1. **From the room you could see behind the walls, and they passed the hangar's edge.** "The walls need to go all the
   way up and enclose, so it looks natural, so you're not seeing behind the walls or anything", and "they go over the
   edge of the hanger, which I don't like."
2. **A view that follows the pointer is a headache.** "It's hard to grab the plane, click it, or fly it ... now buttons
   are moving around ... It kind of makes me feel nauseous." After hold-and-drag was tried: "Whenever I try to flick
   the plane, it moves the camera on mobile ... I say we scrap the looking around. It's kind of unnecessary right now.
   Especially because everything fits in front ... We might bring it back later."
3. **The two sides mirrored each other.** "Move the today's goal board kind of closer in and then maybe put the little
   toolbox in the front ... Instead of having it mirrored, we kind of reverse it."
4. **His goals flickered** on the cork board; the right board and the mechanic did not.
5. **"Get rid of the pit stop button. Because we have the mechanic guy now."**
6. **The back of the hangar is a blank wall, but it is two flaps:** "its back flips open ... It's like a door
   essentially ... they must be flaps", so it needs "a connection point".
7. **Clickable things need to say so.** On a PC: "if your mouse hovers over something, it kind of highlights it
   slightly." On a phone: "a highlight sheen ... maybe like every like 10 seconds ... a gliding sheen that happens
   over it. Basically just call their attention to it."
8. **The tutorial is "extremely out of date"**, the first-visit notes must point at the mechanic, and "for your first
   few games" tips should appear "if we can tell that the user or the player is confused".
9. **Buttons are missing or in the way at the desk.** "The friends button is overlapping with the match timer. Don't
   like that. It can move to the bottom right or to the bottom left now." In the hangar it is a button: the same tape
   (smiley face and percentage) and "under it in like a blue tape, say invite friends"; it is only the plain strip
   when you are out of the hangar. "We're missing the rewards, and we're missing the invite friends ... invite
   friends can go at the bottom right. Rewards can go at the bottom left."
10. **Desktop checks were made on his wide window, not an average one:** "it makes me wonder how many UI elements or
    anything like that are actually like poorly made."
11. His mouse left the game for his second monitor while parked. (The pointer is free at the desk by design; it locks
    in flight. Not looked into further.)

## What the code shows
- The flicker: `HangarWalls` redrew the owner's goal slips whenever `ProfileView` arrived (a new table each time, about
  once a second), 9 new slips in 8 seconds measured in his running Play. Others' boards compared words, so they held.
- With the view fixed, the camera Astra picked in the real game (77 degrees, 22.8 back) shows both boards, the tote
  and the mechanic without turning; measured in Play: 77.0 degrees, 22.8 back, 59 frames a second with 12 furnished
  hangars (Codex's own Play was running in another window, so the rate is rough).

## What changed
- Built the same night: the walls meet the roof and fold out to the sleeve at both ends, 11 studs inside the rim; the
  goals board nearer, the tote at the far end; the desk camera; looking around removed; the Pit stop button removed
  (the mechanic, Y on a controller); the flicker fixed; the pointer highlight; the first-visit note and the landing
  lesson point at the mechanic; the back's two flaps (Astra) swinging with the doors in the throw.
- Agreed, not built: the tutorial audit, the first visit's new order (fly first, the mechanic after the first fight),
  four tips for a lost player, the phone sheen, the friends tag as an Invite friends button bottom right, Rewards
  bottom left, a check of every screen at an average window size. Rulings:
  [the hangar decision](../decisions/2026-12-18-hangar-you-can-look-around.md).
- Not yet seen in a Play by anyone: everything after the Pit stop button's removal.

Back to [playtests](README.md)
