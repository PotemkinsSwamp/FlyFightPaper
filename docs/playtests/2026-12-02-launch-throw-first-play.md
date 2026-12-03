# 2026-12-02: launch throw, first Play: it runs; the hangar vanished, the head went in, far too fast

## What was run
Alan pressed LAUNCH at his desk in Studio Play right after the throw went into the game and sent a recording
(`Roblox-2026-12-03T03_51_48.442Z.mp4`, 6 s, his own PC). His avatar that day: a plain body, cap and sunglasses.

## What it showed
- **It runs in Play from start to finish:** the stand-in kid sat and posed as in the Edit stills, the hand met the
  plane, the thrown copy flew onto the real plane's path and the chase view took over with no jump.
- **"The hangar disappears ... that shouldn't happen."** The door pieces weren't uploaded yet, so the hangar hid.
- **The head shouldn't go into the hangar:** "you only see the arm reach in ... they could move slightly forward ...
  slightly peeking inside of the hangar and not their head's not reaching into the hangar. Grab it, lean back, pull
  it up, just like they're doing in the rest of it, and then throw it."
- **"It happens way too fast ... completely unnatural. It's supposed to be dramatic and fast paced, but not that quick."**
- **More drama wanted:** "We need sound effects and animation, and visual effects. I'm just not sure what yet."
- Seen on the recording: the desk menu stayed up for the throw's first frames.

## What changed
- Door pieces uploaded on Alan's yes (one free model, Approved): the hangar stays and its back opens.
- The reach: the kid slides forward a little and turns the right shoulder in and down; the chest hardly leans. The
  head's front stays at the opening (2 studs past it at most on the three bodies checked; it was well inside).
- Pace: every beat but the throw itself plays about 1.6 times slower: 2.8 s from the click to the release (was 1.75).
  The launch is sent late enough that the takeoff ends about a second after the release, so fast planes wait a moment.
- The desk menu goes on the same frame as the click.
- Drama: ten options put to Alan. **His picks** (same night): the music gone during the throw, fast ("we just don't
  want the music to be around when the animation happens"); a paper flap as the doors open; a grab sound, "not soft
  ... almost sounds like a whip"; a whoosh on the pull-back and the big whoosh of the throw; "dramatic pauses as
  well, like slams" (the pull-back should "hit like a dramatic pause and slam and then throw"); papers and dust blown
  off the desk; the free hand pointing down the runway; the follow-through kept in the picture. Not picked: the white
  streak with a camera kick, the crayon word.
- **Built from those picks (not yet seen or heard by Alan):** the music fades out in a quarter of a second and comes
  back after; five sounds at their moments, first picks from sounds already in the game, re-pitched (`throwDoors`,
  `throwGrab`, `throwPull`, `throwSlam`, `throwGo` in `Audio.luau`); a beat held on the grab, and the pull-back stops
  dead by the ear with a knock on the lens and a punch-in, then hangs for 0.7 s before the throw (2.9 s from the click
  to the release now); 14 loose sheets and a dust puff blown down the desk at the release; the lens stays behind the
  kid through the throw and for a quarter of a second after, watching the arm come over, then gives chase. The free
  hand already pointed down the runway in the wind-up.

## Second Play (same night): the sounds miss
Alan: the grab "is not an actual whip sound. It's the sound of a grab, a dramatic grab"; "the whoosh sound is too
strong"; "not enough slamming, enough dramatism"; "the music doesn't fade back in ... it feels like the music just
turns on and off". Changed: the music fades out in 0.4 s and swells back over 2 s; a second guess at the sounds
(quieter whooshes, a hand-slap grab, a heavier slam). Then, as guessing had failed twice, **three candidates for each
of the five sounds behind dev buttons** (F8, second column from the right: Dev: throw doors / grab / pull / slam /
throw; each click plays the next candidate alone and says its name, and the next LAUNCH uses it; all Pro Sound
Effects from Roblox's licensed library, levelled by the button itself).
**His picks, round 1:** doors 2 (Paper Movement Grabs Flips); the grab = the pull-back's third (Wood Whoosh Slicing
Air 4); the throw 1 (Whoosh Heavy Punches 1); "none" for the pull-back and for the slam; "try looking for free open
source non roblox SFX too". The three picks are in `Audio.luau`; five new library candidates each for the pull-back
and the slam are on the buttons; outside sounds wait for his yes to each download and upload.

**2026-12-03, his own sounds, approved.** Alan made five sounds himself (Mirelo; a reversed door slam from Pixabay)
and cut them to a silent clip of the throw; their timing was read off his edit and they went in as they were
([what plays when](../systems/sound-and-effects.md)). In Play: **"it's good. Let's move on from this"**: the launch
throw is done. His note on the route: Mirelo "was a pain and took a long time i wouldnt go this route again".
Later the same day: the sounds "sounded fine"; with Settings > Launch throw Off there was no throw, as meant.
The licence is settled: Alan bought Mirelo credits, and not all five came from Mirelo.

Back to [playtests](README.md)
