# The Hangar showroom: concepts refused, the idea found, Alan's first Plays

**When:** 2026-12-19, about 00:50 to 03:00. **Where:** First Fold, Studio (Alan's Plays; three short muted Plays of
Claude's). **What:** the Hangar's first page rebuilt as a 3D room
([decision](../decisions/2026-12-19-hangar-scene-becomes-the-workshop.md), [system page](../systems/planes-and-hangar.md)).

## What Alan said
- On three takes over the workshop's desk view he chose the second, with changes: "the hangar needs to be enclosed ...
  the doors are shut", "we shouldn't see the classroom", no Today's goals, the mechanic "holding the customize button".
- On the two closed-hangar pictures that followed: "That's not going to work ... The way it's drawn is not going to
  work. Like, at all. I like the idea of the, like, 3D hangar menu." Then what the screen needs: "an area where you see
  all your planes and their names ... when you click one, you need to see it in 3D ... the little pegboard mechanic
  holding the customize sign ... and then you also need the stats".
- On the showroom idea in words: "let's get some concept images ... because I like the idea." On the pictures: "I like
  the stats on the easel. This is pretty good." He asked for real 3D planes, the middle turning slowly, a plane you can
  grab, floating so "you could kind of see the bottom of it", its animations "like you were seeing it in the game", no
  trail, and "the mechanic ... needs to be holding it with his hands, so he can't be holding the wrench." "Work with
  Astra to build it. Let Astra handle the visual things."
- After his first Play of the built room: "this looks pretty good." Notes: "If I grab the wheel, it should turn the
  wheel. If I grab the plane, I should be able to turn the model around"; "if you let it go, it should snap back to its
  original position"; "the bigger planes are just clipping on it ... it needs to sit a lot higher"; "I would put some
  decorations on the walls", which are "arts and crafts supplies ... you'd imagine that they'd use to design the paper
  airplanes, create the paper airplanes, the skins, the trails ... little knickknacks"; the easel turned "a few
  degrees" and moved "away from the centerpiece, so it's kind of symmetrical with the mechanic."
- After the second round: "I changed the skin on one loadout, and it applied it to all of them. So obviously
  something's broken there."

## What was done
- All of his first-Play notes are built (the grabs and the float in `HangarStage`, the walls and the easel by Astra)
  and were seen working in Claude's muted Plays: the wheel turned by a drag, the plane tipped right over and lifted
  clear of the stand, back level when let go, the Presets board with six planes and "Skins & trails", the Dragon skin
  on every hung plane and moving on the floating one.
- **The skin on every loadout is the game's rule since the skins were made, not a fault of the room:** a skin is the
  player's, not a loadout's ("Wear puts it on every plane", the Customize page's own words). The old cubby shelf showed
  it the same way; the room makes it plainer. A skin per loadout would be a new rule with a save change: his decision,
  not started.

## His look at round 2 (the same day, later)
"Everything else in the hangar was fine." Two things: the skin on every loadout ("that goes on the loadout. It doesn't
go on the account": [decision](../decisions/2026-12-19-looks-belong-to-the-loadout.md), built), and the wheel: "you
have to grab it kind of like up towards the center. You can't grab the side of it ... anywhere you grab the wheel, it
should move." Cause: the drag was followed only while the pointer stayed over the wheel's unseen button. Now a drag
follows the pointer anywhere and the button covers the whole wheel; seen in Claude's muted Play (grabbed at its left
edge and pulled 200 pixels past it: it kept turning, and turned by itself again when let go). The skin rule seen
there too: a chest prize ticked onto loadouts 3 and 5, another skin worn on loadout 1 in Customize, 2 and 4 plain
([picture](../../.planning/looks-per-loadout/pegboard-own-skins.jpg),
[the pop-up](../../.planning/looks-per-loadout/wear-on-which-loadouts.jpg)).

## The owed checks (Claude's muted Plays, 2026-12-19, on Alan's "go ahead with the checks")
Alan on the built change first: "It's pretty good to me."
- **Each plane in its own skin, everywhere:** pegboard (Shark Jet, Dragon, Hazard Stripes, two plain), the Presets
  board (the Fighter alone in Hazard Stripes), the Pit stop sheet's photos
  ([picture](../../.planning/looks-per-loadout/pit-stop-own-skins.jpg)).
- **Pit stop:** at the desk on loadout 2 (Dragon), Fly this on loadout 1: the plane on the desk became the Shark Jet.
  **Found and fixed:** two loadouts with the same parts but different skins would not have swapped after a flight
  (the server took "same parts" for "already on the desk"); the rule is `ServiceRules.onDesk`, with a test, and the
  sheet's Flying tag now goes by which plane it is (`LookKey`). Not flown: that swap after a real landing.
- **The Hangar from a desk:** Customize opens on the desk's plane, Back shows the room with nothing of the match
  behind it, Back again returns the desk's camera.
- **Moving skins on the floating plane:** the Shark Jet (its spray every four seconds plays there, and on its hung
  copy) and the Dragon float whole. The other moving skins: not looked at.
- **The Hangar Tour:** steps 1 to 5 (the board, pick a plane, name it, the six stat rows, Customize) light the right
  pieces of the new room and hand over to step 6 on the Customize page; its note steps aside for Customize. Steps 6
  to 15 are on the unchanged binder page and were not walked.
- **Phone size (iPhone 16):** the room fits ([picture](../../.planning/looks-per-loadout/showroom-phone.jpg)), **but
  its writing is small there:** the name tags and the stat rows come out about 9 to 11 pixels tall against a floor of
  about 14, and Back sits against the board's left edge. **His ruling on the picture: "No, it's fine. Let's move on."** Left as it is. The Wear
  pop-up fits with no scrolling, names 27 and buttons 23 pixels a line
  ([picture](../../.planning/looks-per-loadout/wear-pop-up-phone.jpg)).
- Tests: 1,049 pass, run inside Studio (the Steam lane was mid-edit on the pack tool the outside runner uses).

Back to [playtests](README.md)
