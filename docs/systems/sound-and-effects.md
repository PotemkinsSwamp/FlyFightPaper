# Sound and effects

## What the player sees
Each weapon has its own short sound (a rubber-band thwap for the pencil launcher, an electric zzz and metal ting for
the paperclip). Sounds come from where they happen in 3D, and you only hear other planes' weapons within a set
range. A paper whoosh rises only when you go faster than your plane's normal speed. Classroom chatter, fan whir,
landing, lock-on pings, an end-of-round whistle and a music track (with its own slider) fill out the rest. Effects:
tracers, impact puffs, paper-shred deaths, fan wind swirls, damage smoke.

## Where it stands (2026-11-21)
**No match sounds at the main menu (2026-12-14, Alan: "I'm in the menu, not the game"; measured, not yet heard by him).** The match's sounds out in the room (other planes' shots, shots flying past, folds, boosters: `Audio.play` with a position, `Audio.flight`, `Audio.ride`) play in a `Match` sound group inside `World`, which goes to 0 while you are not in a match and have no plane of your own (a lesson or the Range keeps its sounds); the match's start and end jingles play only in a match. Music and menu sounds are unchanged. Measured in Play: back at the menu with 12 bots fighting, 174 shot sounds in 10 s, all in the silent group; in a match the group is at full.

**Sounds no longer cut to a click (2026-12-10; measured, not yet heard by Alan).** He found one-shot weapons like the Pencil sometimes gave "a quick like 0.01 second of the sound" and sometimes the whole sound. Cause: every short sound shared one set of 24 players, a player handed a different recording loads it again before it starts, and its stop was timed from the call, so a late start was cut short or to nothing. Now a player is reused only for the recording it last played, and a sound's seconds count from when it starts (`Audio.play`). Measured in Play: the old way gave 0 to 4 loud frames of 5, a different count each time; the new way gives the same count every time.

**A hit sounds like paper (built 2026-12-24, not published; [Alan's rulings](../decisions/2026-12-24-hits-drift-and-the-mended-plane.md)).** Which paper goes by the plane you hit: a light body crisp paper, a medium one crunchy, a heavy one card. It follows the damage: a harder hit lands louder and lower,
with a short crackle (0.05 to 0.22 s) sized to it. When a [bite](damage-and-deaths.md#paper-bites) comes off, the long rip plays instead of the crackle, on the frame the piece leaves. All of it at 0.55 of the first try's loudness. Alan, 2026-12-24: "the sounds do feel good ... It feels like feedback now." The
hit mark is a small red X with a hair of white edge round the nose dot (24 px; 20 with no edge was "hard to see"); a takedown's is bigger, its edge thicker. Phones buzz, a tap for a hit and more for a bite: off with Settings > Sound > "Vibration" (touch screens only). `HitFeel.luau`; guns' loudness unchanged.

**Films:** the Director's replayed and staged fights play their gun and kill sounds through the same code as a match (`Audio.replay`, called by `CombatEffects.replay`); while a film runs, the live match under it is not heard ([Director](director.md)).

**A shot's loudness goes by the weapon's weight (Alan, 2026-12-09; his numbers kept 2026-12-10, "the UFO is good"):** light weapons play at 0.4 of their old loudness, medium at 0.8, heavy unchanged (his numbers by ear; he said "0.1" for heavy, read as 1 since the row had no 0.1), and the UFO's zap at one and a half times on top (`Audio.loud` in `src/client/Audio.luau`, `Audio.shot`; first settings: half for light left the pellet under the music, 26 against 73 by loudness times volume measured in Play, and he could not hear it. He set them by ear on four Dev menu rows, removed 2026-12-10; the weight is the weapon's `class` in `config/catalog.json`). **Every Mythical's own shot sound is to sit at the UFO zap's loudness** (Alan, 2026-12-10). All six have one now: the UFO's zap and, by his picks the same night ([decision](../decisions/2026-12-06-skin-ladder-and-next-skins.md)), the Crane, Dragon, Pixel Invader, Crystal Jet and Phantom. They work the UFO's way: the recording is named after the shot's look in `Audio.luau` (`petal`, `fire`, `pixel`, `laser`, `shard`, `wisp`) and plays in place of the weapon's own sound for the pilot and for planes nearby; it starts at its loud part, lasts a third of a second or less, and its volume is the pellet's peak loudness over its own (read in Play with `PlaybackLoudness`: pellet 131, UFO 106, Crane 95, Dragon 62, Pixel Invader 55, Crystal Jet 35, Phantom 104), times the weapon's weight, times `zap`. Proven in flight for the Phantom only (its shots played the new recording at the expected volume); the other four use the same lines and wait for his ear. **After flying them on a fast gun (2026-12-11, [his notes](../playtests/2026-12-11-mythical-shot-sounds-and-trail-pictures.md)) the Dragon's is fine and the Crane's, Crystal Jet's and Phantom's were picked again from three new candidates each ("2, 1, 2"): a soft swish, a big ice crack and a passing breath** (Pro Sound Effects "Swish Paddle Swish Soft 14" and "Ice Crackle Large Block Cracks 1", APM "Passing Breath"; peaks 27, 389 and 74 against the pellet's 139). The swish and the breath fade in and out (a definition's `soft`), so a fast gun's shots run together. **The same day, after more flying, the Crystal Jet and Phantom were picked again, "Crystal 2, Phantom 1"**, heard on Dev buttons that played each candidate as a full held burst of the Paper Pellet (removed after the pick). The Crystal Jet is a glass clink with a glass break played under it at about half (Pro Sound Effects "Glass Clinks 11" and "Glass Breaks 2"; a definition's `also` plays a second recording at the same weight and pitch), since he asked for "the combination of that glass tinging and ice shattering or glass shattering". The Phantom is the same breath played 1.35 times faster with a slower start, which takes out the bass he found "a little too deep ... extremely loud ... jarring" on the first shot. Not yet heard in a match. **On medium and heavy guns a Mythical's shot plays lower and slower** (`Audio.deep`, 0.85 and 0.7: Claude's numbers, his to set on two Dev rows; `Audio.play`'s `speed`), his ask for the Pixel Invader and the UFO, applied to all six. His words: "the paper pellet gun is obnoxiously loud because it shoots so fast ... a medium weapon should be louder than a light weapon, and a heavy weapon should be louder than a medium". The same for your own shots and other planes'. Known wrinkle: the Pencil's launch thwap (heavy) now equals the Paperclip's ting (medium, already set loud by him); the Pencil's flight sound after it is louder than both.

**Hearing a skin's gun sounds without a match (Alan, 2026-12-11):** the Dev menu's Sound page has "Hear Noob gun: <weapon>" (plays that gun as if fire were held for a second at its own rate, then names the next) and "Hear all ten Noob guns + oof" (all ten in turn, the Pencil's rocket with its boom, the oof last). `Audio.hold(sound, weapon, seconds)` does the playing and works for any skin's shot sound.

**On the bell tower (2027-01-02) the spotlights' clicks are out: a church bell rings as each winner drops, lower and louder towards 1st, with a thud; the song starts half a second after 1st. Not heard by anyone yet.** Before that: **the winners' moment has its new sound, heard by Alan in Play ("all fine", [playtest](../playtests/2026-11-21-winners-sound.md)):** quiet in the dark, an echoing switch for each spotlight, then one of four upbeat songs in the background with the emotes' own sounds over it; the party crowd is gone. Details in the Code table's `WinnersSound` row.
Older, from 2026-10-22:
The match playlist now moves on to the next song (it went silent after the first one), and the classroom children are
twice as loud so they still show under the music (Alan's note 2026-10-22; not yet heard by him).
The children are heard only while you're out flying in a match: not at the desk, in menus, the Range or lessons
(Alan 2026-10-23: they're the classroom's own sound).
Stage 7 sounds are in, including every sound note from the 2026-10-13 playtest. Waiting on Alan's ears for the
final loudness balance. Death looks wait on his eyes.

**The launch throw's sounds (Alan's own, 2026-12-03; heard in Play: "it sounded fine"):** the music fades out for the throw and
swells back after. Five sounds Alan made and cut to the picture himself, at his timing (seconds after LAUNCH,
`Moves.EVENTS` in `src/shared/LaunchThrowMoves.luau`): paper flaps on the click, the grab at 0.45 as the arm shoots
in, a bass thump at 0.85 as the hand closes, silence through the pull-back, the slam at 2.0 (a reversed door slam
with the bass thump under it, peaks together, mixed into one file), the long throw at 2.44. All at one loudness, as
in his edit (`throwDoors`, `throwGrab`, `throwThump`, `throwSlam`, `throwGo` in `src/client/Audio.luau`; played by
`src/client/LaunchThrow.luau`; files, Roblox's upload answers in `assets/audio/launch-throw/`; his originals and his
edited video in `.planning/launch-throw/sounds/alan-2026-12-03/`). **Licence:** some were made in Mirelo, where Alan has bought credits (that is what allows commercial use in
its terms); the reversed door slam is Pixabay's (free for games). The library sounds tried before (dev buttons) are
gone. [What Alan asked for](../playtests/2026-12-02-launch-throw-first-play.md).

**The boosters' own sounds (2026-12-07):** each booster's sound sits on its plane and is heard by anyone near (`Audio.ride`,
`Audio.still`; started and stopped by `src/client/BoosterMotion.luau`). Which sounds, when and how loud:
[the booster decision](../decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md). A sound whose definition has a `loop`
goes round that part of its recording until the boost stops (the balloon's and the bottles'). Alan (2026-12-07): the loops are fine; all three were too loud, and he set them by ear with the dev menu's Sound > Booster loudness (`Audio.audition` loops a booster's sound as its own pilot hears it, `Audio.level` sets how loud): balloon 0.15, propeller 0.2, bottles 0.15, now in `Audio.luau`.

## Rules
The sound brief is in [Art direction](../vision/ART_DIRECTION.md) ("Audio and effects"). Only licensed sounds from
Roblox's free audio library or the Creator Store. Music: a shuffled playlist of nine free 8-bit APM tracks in menus and matches
(ids in `Audio.luau`; [Alan's picks by ear, 2026-12-21](../decisions/2026-12-21-targets-in-the-vents-fans-give-lift-and-new-music.md)).
The tutorials carry on with the same playlist (Alan, 2026-12-21), quieter, no classroom chatter, and a rising two-note
chime for every finished step (Alan, 2026-10-18). The Hangar Range has a slower, lighter 8-bit list of its own (`rangeList`).
**Music turns down to a tenth under a moment over the menu** (a gift arriving, the unlock backpack, the whole of
"Pick one!", any chest's opening), like the dimmed board behind it, and comes back after (Alan 2026-11-13: a fifth was
still too loud; 2026-11-29: "the music needs to dim out for all animations and come back after"). The moment calls
`Audio.quiet(name, true)` and `false` when it ends; the music stays down until every moment that asked has let go
(Root attribute `MusicQuiet`; `Audio.luau` does the fade). A new moment with its own sounds does the same.
Sounds without a place play straight in SoundService (before 2026-10-18 they sat at the room's middle and faded with
distance); every sound is loaded when the game starts.
**Everything that opens something has an opening sound, by what it is made of** (Alan 2026-12-12, grown from the
small-things list's "one short opening sound on every reward screen": "we're building transitionary sounds, depending
on what it is ... everything that opens something else should have a transitionary sound"). `Audio.opened(what)`:
- **paper** (a page turned, his "sound 1"): Missions, the Treasure Map, the Gift Calendar, Customize (the binder, from
  the desk or the Hangar's button), "See how it works" on Bring a friend, the missions-paid note, the invite chest's
  note; Settings too (Claude's call: lined paper).
- **board** (a quick knock and crinkle, his "sound 3", which "sounds more like a board"): the Shop, the Hangar, the
  Training board; the Chests page too (Claude's call: it is the Hangar's shelf; Alan first said paper).
- **cart** (the Emotes page: its TV rolled in, "something heavy on a cart being rolled on a tile floor"): Alan's pick
  of three by ear, cut from 1.3 s to half a second because the page does not move as it opens ("either we need to
  animate the cart to come in or ... make the sound shorter, which I opt"; then "it's better now"). When the roll is
  done the TV clicks on by itself with the first card, Toy Pilot ("one clean transition, one clean opening";
  `EmoteShop.luau`; Alan: "it's good").
The menu pages get theirs in `Menu.show` (`MenuController.luau`, table `OPENS`); none on the way back from the Gift
Calendar to the map. Also paper: the beta welcome, the tally help note; board: the
pause clipboard. The moments with opening sounds of their own (the chests, "Pick one!", the backpack, a friend's
gift, the welcome chest, the first fold) are left as they are. Not yet given one: the Range, the "waiting for a desk"
note. All Pro Sound Effects, begun at their loud part and faded at the end, never cut off.
**The rule for every screen from now on** (Alan 2026-12-12): "if we add any more UI elements, there needs to be a
transition sound for opening it. And if it does an animation to be closed, then also closing." A close that just
vanishes has none. Today the one animated close is the Bring a friend note turning back: it plays the paper sound both
ways. Alan heard the first set: "it overall sounds okay"; **the pop-ups added after that, and the cart, not yet heard**.
**Sound is muffled while you are folded** (the small-things list, 2026-12-12): from your fold until you are back at your
desk, in a match only (never in a lesson or over the winners), everything `Audio.luau` plays, the music too, loses all
its high sound and most of its middle: the low thump of things, as if heard through a wall. All of its sounds play
through one SoundGroup ("World") with an equaliser on it (`Audio.muffle`: low +3 dB, middle -20, high -80; on over half
a second so your own crumple is heard first, fading back to clear over one second). Alan on the first try (high -40,
middle -8): "it just kind of fades out, and then you can still hear it. It's supposed to be a muffling"; on the second
(the music faded to nothing): "the music just completely disappeared. It didn't muffle ... the muffle needs to fade
back in". Alan on the third (the music muffled with the rest,
the fade back): "the muffle's good now".
The paperclip fires with two sounds at once (Alan 2026-10-19): the metal ting ("Key Dings Metal Clinking 11", louder than
the other guns) and a soft railgun zap under it ("Electric Arcing 6").

## Code
| File | What it does |
|---|---|
| `src/client/Audio.luau` | Every sound: weapons, events, 3D positioning, whoosh, ambience, music, lock beeps |
| `src/client/WinnersSound.luau` | The winners' moment's sound ([decision 2026-11-21](../decisions/2026-11-21-winners-sound-dramatic.md)): the bell's three rings (Pro Sound Effects Church Bells 3, 9113803790, through a hall's echo), then one of Alan's five 8-bit songs ([picks](../decisions/2026-12-21-targets-in-the-vents-fans-give-lift-and-new-music.md)) from half a second after 1st's light, through the results card; started by `RoundEnd` with the cutscene while the match music fades out (`WinnersMoment`); plays in Studio Edit too. A random one of the five each round, never twice in a row; in Studio the Root attribute `DevWinnersSong` (boss, gym, cheat, jump, dropping) picks the next one, once. Camera Flick has its own sounds, played by `WinnersCutscene` at the moments themselves (the throw, a hand-slap smack on the lens, the camera hitting the ground as a briefcase falling; Alan's picks by ear in Play 2026-11-21, ids in `Audio.luau`), louder than the music. The runner-up emotes have theirs too: Good Game a clap as the hands meet, Nap a comic snore on each breath and a pop as the bubble bursts, Next One a paper-bag rustle as each fold begins (the snore and the fold are Alan's picks by ear in Play, 2026-11-21). **1st's emote owns the sound**: a runner-up's sound plays only if it will be over before 1st's first effect, and never after it (`runnerSound` in `WinnersCutscene`; his rule after hearing a snore over the fallen camera) **Toy Pilot's whoosh** (Alan's pick of three by ear, 2026-11-21): Pro Sound Effects [Airy Pass By Windy Whoosh Howling And Whistling 4](https://create.roblox.com/store/asset/9125356690), `pilotWhoosh` in `src/client/Audio.luau`, quiet on purpose (0.6 where the other emote sounds are 1.4 to 2: "a subtle sound"), played at `PILOT_SOUNDS` in `src/client/WinnersCutscene.luau`; the emote's only sound. |
| `src/client/HitFeel.luau` | What landing a hit sounds and feels like: the landing, the tear, the phone's buzz |
| `src/client/CombatEffects.luau` | Tracers, impacts, hit markers, smoke |
| `src/client/PlaneDeaths.luau` | Paper ball and shred deaths |
| `src/client/FanWind.luau` | Wind swirls over fans |
| `src/client/ChalkCloud.luau` | Chalk-dust cloud |

## Tuning numbers
Volumes and ranges live in `src/client/Audio.luau`. Wind sprite pictures: `assets/fx/` (drawn by `tools/art/wind_sprites.py`).

## Related
- [Playtest 2026-10-13](../playtests/2026-10-13.md) (notes 7-13)
- [Weapons](weapons.md)
- [Milestones, Stage 7](../plan/MILESTONES.md)

Back to [HOME](../HOME.md)
