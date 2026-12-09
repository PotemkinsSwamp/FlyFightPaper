# Moving hulls in First Fold

The expanded review adds Pirate and Phantom after Rocket. Alan found that Dev > Looks skipped the review skins. Checked the named list in Studio, selected all eight review models and returned to an installed skin. The eleven-way motion check passed. Review choices last only for the loaded Play session.

Original Studio solo check on December 9, awaiting Alan's judgment. Launch normally. In the temporary review, ] goes forward and [ goes back. Stop Play to remove those shortcuts.

| Order | What to look for |
|---|---|
| Race Car | Hold Space. The spoiler rises and stays up until release. The shine speeds up with flight. |
| Shark Jet | Watch the tail swim and lean through turns. |
| Origami Crane | Watch the two folded wings, then turn to see the neck and tail follow. |
| Bumblebee | Four quick wing beats in offset pairs, stronger on acceleration. |
| Crystal Jet | Six shards drift separately and lag turns. The core light pulses. |
| Mech | Side vents lift, the bands slide and steam escapes. |
| UFO | Hold Space to lift the nose and hover with a slow rise, fall and slight rocking. Release to settle into cruise. The lights keep their sequence. |
| Pixel Invader | Rear blocks alternate in steps, with a periodic blink on the wings. |
| Rocket | The nozzle flickers and brightens with acceleration. |

Checked all nine in the player view. Sampled the Shark tail and Crane wing over time. Sampled the Race Car spoiler in the hangar and in flight, including two readings during a held brake and one after release. The last six are local model reviews. They still need fitting, catalog integration and hangar checks. Full-room performance and a second player's view remain unchecked. No trail tuning changed.

Alan could barely see the UFO hover in cruise. The stronger motion now follows the held brake. In solo flight the hull moved through 0.96 studs vertically while braking, with a peak offset of about 27 pixels from the flight centre in an 824-pixel-high chase view. The extra motion faded on release. This changes only the drawn hull.

Repeated the nine-way switch in one solo session after changing the review to release inactive models. Run `check_tour.lua` on the Studio client at the desk after loading the tour described in `.planning/skins/trails/mythical-review/live/README.md`. It checks the fitted hulls and samples a changing surface or light on each review model.
