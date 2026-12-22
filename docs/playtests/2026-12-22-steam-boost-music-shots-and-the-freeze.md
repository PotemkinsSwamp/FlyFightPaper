# 2026-12-22, just after midnight: the Steam game with Update 1, first play

Alan, on his own copy of the Steam game (build 374), his PC "being stretched thin right now" by other work.

| What he said | What it was | What changed (build 383) |
|---|---|---|
| "the aim's fine right now" (no different in feel from before) | The closer nose of [2026-12-19](../decisions/2026-12-19-steam-nose-follows-closer.md) stays | Nothing |
| The boost "feels like it lags to take effect ... a second later you're moving faster", and "it should kind of make the world kind of warp around you for a second. Like the instant you hit it and it kind of slowly fade as you're losing momentum" | The plane was fast after a tenth of a second; the picture was late: the view widened over more than half a second | The view jumps wide in a tenth of a second. The edges of the picture pull outward and smear at the press, fade, and a little stays while the plane is fast. Independent of the Motion blur setting; a third of it with Reduced shake. The speed starts at the press, not when the server has answered |
| "I can't hear the music", few other sounds | A mute switch for tests, saved in the place Update 1 came in | Switches for tests are dropped when the place is made. Music plays in the menu and in flight |
| Crystal Jet: "the projectiles are so small that you can't actually see them coming from your gun ... I wonder how many others are like that" | All of them, plain guns too. The upscaler (STP) builds the picture from the last few frames and averaged away what stands in one place for one frame. And a streak only began where the shot was first drawn, 25 to 40 studs from the gun | Shots, streaks and short sparks are drawn after the upscaling, at the window's own size. Streaks grow from the gun. The skins with shots of their own (Crystal Jet, Dragon, Crane, Phantom, UFO, Pixel) have a streak in their colours |
| "the transition to the next map froze" | Our own drawing held the last picture while it put the new room up: up to 2.9 s in the middle of the film between the rooms | The room is handed over in small steps and put up while the film runs; the film comes back in once it stands |
| Buying "did work, and it did equip" | | |

Measured on the same PC at 90 to 100% load: the picture never stands still in a change of rooms any more (it did for up to 2.9 s), and the
scripts' longest pause is about 0.5 s (it was 1 s). On so busy a PC the film between the rooms lasts some seconds longer instead.

**The Roblox game** starts its streaks the same way (`CombatEffects`, `shot.origin`): not touched, a small thing to look at there.

## The next play, the same night (build 383)
"Everything that you fixed seems good. Big problem. None of the hangar desk stuff is interactable. The treasure chest, the mechanic, the
mission board, none of that stuff is interactable."

**What it was:** those buttons lie on things in the room, not on the screen, and our stand-in for Roblox only looked for buttons on the
screen. They had never worked on Steam. **Now (build 385):** when nothing on the screen takes the mouse, it looks at the first thing in the
room under the pointer. The goals board, the clipboard, the treasure chest, the mark over it, the mechanic and his sign all light up under
the pointer and open their sheet; while a sheet is open nothing behind it answers. His light no longer shines through the sign's words.

## And the next (build 385)
"Everything is interactable. One thing too much, apparently."
- **The clipboard with the plane's stats** is "not supposed to be interactable because it brings up the same menu as the mechanic". It only
  shows them now (build 386). On Roblox it still opens the Pit stop sheet, since [the click check](2026-12-20-alan-on-his-phone.md): asked him.
- **A split down the goals board** when the pointer is on it: the light shone through the far half of the papers. It is painted under them now.
- The clipboard's Health and Lift are the plane's at its best, not what is left of them: "I guess that works better". Kept.

Back to [playtests](README.md)
