# Fold cam: no victory roll, "Tap to refold" up to 10 s, and a card with the weapon, skin and trail

**Decided:** 2026-12-03 (Alan, on the first [video](../../.planning/first-minutes/fold-cam.mp4))
**Status:** the roll is out (2026-12-03, in the repo; not yet copied into the Studio place or seen in Play); the longer
fold cam and the card are not built: a how-it-works note and 2-3 looks of the card come first ([tutorial](../systems/tutorial.md))

## Decision
- **No victory roll** ("dont add the twist"). The fold cam only has to be cinematic for now. Fold cam emotes (a move the
  folder's plane does) may come later.
- **It lasts longer, by your choice** (Alan's idea, picked from three ways): nobody waits longer than today's 4 s. From
  4 s a line shows, worded **"Tap to refold"** (tap, click or Space); do nothing and you keep watching the plane that
  folded you, up to 10 s, then you go to your desk by yourself. Bots still come back at 4 s.
- **The fold cam's card shows what folded you and what that pilot wears:** the weapon, the skin and the trail, **each
  with its Buy button on the card** (picked over "tap to open it in the shop at the desk" and "weapon only"). It replaces
  today's "Folded by X's weapon" card at the desk ([menus and HUD](../systems/menus-and-hud.md)): the sale moves into the
  fold cam.

## Why
Alan: watching longer "lets the players look at other players skins, weapons, and trails", and those on the name card
"can possibly funnel into sales". A fixed longer wait would slow every death for everyone; a tap keeps today's pace for
players who want back in.

## Open (for the how-it-works note, before any code)
- Buy buttons next to a "tap anywhere to refold" are a mis-tap risk (raised to Alan, who chose buttons on the card): the
  note must say how the two are kept apart (Space and a tap off the card refold; a Paper buy asks once; Robux has
  Roblox's own prompt).
- The card is a new sales piece: 2-3 looks first, its own look and movement, prices beside other games' (Alan's rules,
  2026-11 and 2026-12).
- What a free or already-owned weapon, skin or trail shows; what a bot's random trail shows; phones.
- The server's wait becomes "up to 10 s, or when asked from 4 s": a new number and mechanic, Alan's go on the note.
- After the fly-by the camera needs a follow view for the extra seconds.
