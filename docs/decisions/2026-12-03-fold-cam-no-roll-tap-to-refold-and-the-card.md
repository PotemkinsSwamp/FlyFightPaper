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

## Second round, the same night (Alan, on the how-it-works note)
- **Timing, "Yes, as written":** the earliest refold is today's 4 s; a tap, click or Space before that is remembered; at
  10 s (`combat.fold_cam_seconds`) you go to your desk by yourself; bots, practice and lessons keep the plain 4 s. If the
  plane you are watching is folded you go to your desk 1.5 s later.
- **The box, his layout:** one box at the bottom. Top row, left to right: their **skin**, the **weapon** that downed
  you, their **trail**. Under that their **name with the rank under it**. Under the box: **"Tap to refold"**. (He was
  offered a side strip, a bottom slip and tags on the plane; this is his own.)
- **Skins and trails cannot be bought directly today** (only from treasure chests; `buyLook` answers "Find that look in
  treasure chests"). Alan: buying one directly is meant to exist, "for a highly marked up price, because you're buying
  it directly instead of getting it by chance", but the prices are not set: **backlog**. Until then the skin and trail
  tiles show the look with no price or button; the weapon keeps its Buy, as the desk card had.
- Refold and Buy are kept apart: refold is Space or a tap anywhere off a button; a Paper buy asks once and Robux opens
  Roblox's own prompt; the box stays up at the desk so a purchase is not cut off.

## Backlog from this
- Direct sale of a skin or a trail at a marked-up price (the data holds old per-rarity prices: skins 149 / 299 / 599 /
  999 R$ and 2,800 / 5,600 / 30,000 / 60,000 Paper, trails 49 / 99 R$; Rivals sells skins directly at 299 / 449 / 599 R$
  and a random case at 249). Prices beside other games' first; then the tiles get their Buy.
- Fold cam emotes (a move the folder's plane does), if wanted later.
- Count how many fold cams end in a tap on the box and in a buy (not counted today).

## Open at the first note (answered above)
- Buy buttons next to a "tap anywhere to refold" are a mis-tap risk (raised to Alan, who chose buttons on the card): the
  note must say how the two are kept apart (Space and a tap off the card refold; a Paper buy asks once; Robux has
  Roblox's own prompt).
- The card is a new sales piece: 2-3 looks first, its own look and movement, prices beside other games' (Alan's rules,
  2026-11 and 2026-12).
- What a free or already-owned weapon, skin or trail shows; what a bot's random trail shows; phones.
- The server's wait becomes "up to 10 s, or when asked from 4 s": a new number and mechanic, Alan's go on the note.
- After the fly-by the camera needs a follow view for the extra seconds.
