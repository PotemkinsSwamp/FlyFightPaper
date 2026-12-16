# Phone aim guide works "really well" if you know about the thumb; loses your plane when 3 or 4 overlap (2026-12-15, Alan's phone)

## What was tried
Alan played a match on his phone (which published version is not known).

## What he found
- **The guide:** it "does work really well. That's if you know about the thumb jiggling. Intuitively, it might not work."
  People need a match tip a few times until they get it: "the game might have to understand that someone doesn't
  understand the aim guiding."
- **Groups:** "oftentimes there can be 3 to 4 planes all in the same area, and they could overlap all at once ... my aim
  would just get switched from the one I was on to a different one." It happened many times in one match. Letting the
  thumb's direction pick the plane (Claude's idea) is out: it can't tell overlapping planes apart.
- **His idea:** the guide remembers "which plane the player was hooked onto until that plane is done, until that plane is
  folded or is completely broken away". If the plane "can break away out of your field of view, then it can break away
  from the aim guide".

## What the code shows
- **Groups:** every frame the ring goes to the plane whose lead is nearest the aim, with a 3-degree head start for the
  current one (`FlightHUD`), so planes that overlap swap it. A plane behind a wall for one frame loses it too.
- **The tip** ("Rest your thumb on the stick...", `tipThumb`) counts as learned after 3 s with a thumb down and the ring
  in reach. Ordinary steering does that, so a player can be ticked off without ever seeing it.
- The jiggling, he says, is him getting the aim "a little bit in" at the end. With a still thumb the guide puts the
  nose closer to the ring than while the thumb steers.

## What changed
Both built on his go the same day ([decision](../decisions/2026-12-15-aim-guide-hooks-one-plane.md)). The tip works in Play. The hook
held its plane but would not let go, so it is switched off until that is fixed. How the guide works: [menus and HUD](../systems/menus-and-hud.md).

Back to [playtests](README.md)
