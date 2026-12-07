# The three boosters in Play: the white streak goes, effects last the whole hold

**Date:** 2026-12-07 · **Who:** Alan, playing in Studio (his own Play, sound on) · **Build:** `3bc002487` in Studio's Edit
(the balloon's air jet, the propeller's wind streaks, a sound each, the new names); pictures and film:
`.planning/boosters/balloon/in-game/`, `propeller/in-game/`, `bottles/in-game/`, `jet-and-streaks-in-play.mp4`

## His notes
| # | What he said | What was done |
|---|---|---|
| 1 | "the jet stream that goes behind when you boost, we need to edit that away because it blocks you from being able to see the booster ... it's just an opaque white line, so it doesn't even look like a stream" | That line was the old white streak every fast plane drew (`BoostTrail` in `CombatEffects`, older than the new boosters; I had left it in). Removed the same day; a flight in Play shows none ([decision](../decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)). |
| 2 | "it should look more like an airstream ... it could do something with your camera to make it feel like you're moving faster. Like maybe like airstream around ... A little more creative than just an opaque white line" | Not built. Beats written back to him for a yes first; the camera already widens and draws a few speed lines when a plane is faster than its build (`ChaseCamera`). |
| 3 | "the bottle rocket ... it bursts, but the boost keeps going, which gives the impression that the boost is no longer working ... the animation and the sound needs to keep going as long as the boost is held. It shouldn't be a burst" | Reverses the gush's beat 3 (nothing while held), which he had OK'd from a preview. Not built yet: beats for a spray that lasts the hold written back to him. He "didn't notice if the other two did this": the propeller already runs the whole hold; the balloon's jet and sound stop when it goes limp at 15% of the tank, 0.6 s before the boost ends, so that is put to him too. |
| 4 | "In the future, we could add more boosters, or we could change the boosters so that if we make them really powerful, they only work in bursts and not holds ... But for now ... you need to be able to hold them the whole way" | The burst-only idea is in [ideas](../plan/IDEAS.md). The rule for now is in the decision note: a booster's effect and sound last as long as the boost works. |
| 5 | Nothing said on the propeller's streaks, the three sounds' loudness, the caps under skins or the names | Taken as played, not as approved. |

Not checked by anyone: frame rate with 12 planes.

Back to [playtests](README.md)
