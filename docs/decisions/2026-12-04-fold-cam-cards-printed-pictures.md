# Fold cam cards: a printed picture that stands for the skin or trail, words on two small plates, Buy under the card

**Decided:** 2026-12-04 (Alan, on the fold cam's second version and three tries at its cards; his
[sketch](../../.planning/first-minutes/fold-cards/alan-sketch.png))
**Status:** Buy under the weapon's card is built and in the Studio place (seen in Claude's Play, not by Alan). The
printed cards' 41 pictures are made and **OK'd by Alan** ("those all look good", 2026-12-04;
[all together](../../.planning/first-minutes/fold-cards/all-cards.jpg)); all three sheets of prints are uploaded and the cards are built into the box (`src/client/FoldCam.luau`, in the Studio
place, not seen in Play). Comic Book's first cut was hard to read (Alan); its print now carries the skin's own POW and ZAP
bursts, OK'd by him ([tutorial](../systems/tutorial.md), "The fold cam").

## Decision
- **The skin's and the trail's card is a sheet of paper printed with a picture that stands for the look**, torn edges
  like the game's other paper. It is an accent, not a show of the real thing.
- **The words sit on two small paper plates on top of it**, one saying what it is ("Trail"), one with its name ("Water
  Spray"). They take little room, so most of the picture shows.
- **Buy sits under the card** (the weapon's today; a skin's and trail's when direct sale exists).
- **The picture must look like the real skin or trail**, with the thing that makes it itself: Water Spray needs the
  shark's jaws. Of the first Codex set "some of them were okay, some of them were not ... a lot of them just kind of
  didn't look like what the trails actually look like".
- **No live 3D picture on these cards.** "If you're watching the player ... you can see their trail and their skin.
  So there's no purpose in showing it real time."

## How the pictures get made (Alan, same night)
- **Skins:** "unfolding the skin and just chopping out a rectangle of it": a rectangle cut from the skin's own flat
  texture, put on the game's torn paper shape. No redrawing.
- **Trails:** Codex draws each from **reference pictures plus words**. The reference comes from a **dev set-up, not a
  match**: the plane floating still with its trail streaming behind, nothing to hit, seen **from behind and above,
  about 40 to 45 degrees down**, zoomed to get the most of the trail (the view that shows it condensed, and the only
  one that shows Water Spray's jaws and teeth). The brief also says in words what each trail is made of.
- **As made (2026-12-04):** the references are stills from the Blender trail preview (`tools/art/trail_preview.py` with
  `TRAIL_CARD=<folder>`: the same pieces and numbers as the game, no Play needed), checked against photographs of the
  real trails. Layered skins (Galaxy, Holographic, Thunderstorm) use their own layers stacked as the game stacks them;
  whole-shape skins use a rectangle of their colour sheet. Script and briefs: `.planning/first-minutes/fold-cards/`.

## Why
The fold cam already shows the real plane, skin and trail; the card only has to name them and look the part. Live 3D
pictures and photographs of the game cost a lot of work for nothing the player needs here.

## What was tried and dropped (2026-12-03 to 04)
- Cards printed from the skins' flat sheet files and from Codex-drawn trail papers, with one big name plate
  ([mock-up](../../.planning/first-minutes/fold-cards/preview.jpg), [trail page](../../.planning/first-minutes/fold-cards/trail-cards.jpg)):
  the right idea, pictures not close enough, plate too big.
- Photographs of the game for the prints (skins from above, trails from the side): "definetly not the best
  perspective". For trails Alan's angle is from behind and above, about 45 degrees down, close up.
- Live 3D on the card ([capture](../../.planning/first-minutes/fold-cards/live-3d-cards.png)): built, seen, taken out.

## Since
- Plate colour: **charcoal** (Alan 2026-12-04, picked over kraft brown and walnut on all 41 cards: white words read on it
  over every print), words bigger than the first set. No rarity colour.
- **The gun card becomes the buy moment (Alan 2026-12-13, his pick A of three):** the desk fold card (FoldOffer) shows only
  when there is no fold cam, so it almost never shows ("that means the fold card will never show"). So when the gun that
  folded you is a paid part you don't own, its card in the fold cam box grows and gets a loud layered sticker ("Folded by
  this!", the chest badge's style), with a little wobble, and its small Buy strip becomes **Buy now**, opening the buy
  note (PartBuyNote) directly instead of the Hangar. The desk fold card stays as the no-fold-cam backup (Dev > Match >
  Fold card shows it). **His look: B** of Codex's three on a real fold cam screenshot
  ([three looks](../../.planning/fold-buy/three-looks.jpg)): the card grows and tilts in front of its neighbours, the
  sticker slapped across its top-left corner, a wide Buy now along its whole bottom. Built from it the same day
  ([beside the picture](../../.planning/fold-buy/b-concept-vs-built.jpg)), with the sticker's "!" and the card a little
  higher so Buy now stays clear of the name line (both faults of Codex's picture). His look in Play: "it looks
  good"; asked for the slam he had pictured (built to his beats: the card swells and slams down with a knock, the
  sticker slams on, Buy now pops in last), for it to grow evenly over both neighbours (it leaned left), and for Buy now
  not to be stretched (now its paper's own shape, 4 to 1).
- **Skin and trail cards get two buttons (Alan 2026-12-13):** their single Buy took you to the Hangar with no way back
  to the fold cam ("a friction point for a buyer's moment"). Now each card that isn't yours gets **Find in Hangar**
  (today's Hangar trip, where the chests are) and **Buy now** (Robux: Roblox's own purchase box over the fold cam),
  "so you can click cancel on any one of those and then go to the other one". Counted from the start (seen, each
  button tapped, bought). Built 2026-12-13: yellow Find in Hangar and green Buy now side by side along the card's
  bottom. My call, his to reverse: a look not sold for Robux (a trail that comes with its skin, a beta capsule skin)
  shows Find in Hangar only, where the Hangar explains how to get it; Buy now says no price (Roblox's box shows it).
- **Looking at a buy keeps the fold cam (Alan 2026-12-13):** "if you pull up the Roblox one, you have to wait to click
  the buy", so while the mouse is on a button, or the buy note or Roblox's box is up, the fold cam stays, until "a
  couple seconds after we think their interest is over" (2 s; at most 60 s past the usual wait, a safety cap of mine).
  A bought trail's unlock paper counts too, until Done (same night: he bought a trail, pressed Done, and the fold cam
  had already gone, "so I had no time to look at the skin or weapon").
- **The timer resets; skins get the unlock paper; the Hangar comes back (Alan 2026-12-13, later):** 2 s after was "too
  quick": once the looking ends, the fold cam's whole 10 s start again, and a tap off the buttons still refolds at once.
  A bought skin shows its unlock paper as a trail does ("they're both shown the same way"; a skin's own trail shows no
  second paper). Find in Hangar no longer ends the fold cam: the Hangar opens over it and Back comes back to it, "so you
  can still look at those other things". My one-minute cap on the hold is gone (it brought his desk while he bought in
  the Hangar); only a Roblox box the game never hears close stops counting after a minute. Alan tried it all in Play the same night: "it's good".
- **The sticker's words rotate (Alan 2026-12-13):** "Folded by this!" is "obvious ... not punchy ... doesn't garner a
  buying moment". His pick of three: **Want it? / Payback time! / Check it out!**: one a fold cam, at random (corrected
  the same night: "only one phrase per cam ... it doesn't cycle IN the cam"); never the last showing's, my call.
  "Want it?" is drawn bigger (48 against about 40) so it fills the sticker as the long ones do. Taste, not research;
  the weapon card's seen-to-tapped share tells. Built 2026-12-13.
- **The desk fold card is out (Alan 2026-12-13):** "we're not doing that anymore"; its code and dev button are deleted
  so it can never show by accident. A fold with no fold cam shows no card.
