# What makes a game "edit" exciting: research (2026-12-15)

Alan (2026-12-15), on a quick effects pass over the Team fight clip: "that's not it ... surely there's research you
can do about what works and what doesn't ... edits ... clips from video games, edited in a certain way to produce a
certain excitement in the viewer. And you didn't plan any of that. You kind of just threw some things at a wall."
This page is that research. What we do with it is on the [Director page](../systems/director.md#the-edit-pass).
Each finding names its source. **Measured** = a study with numbers; **editor** = a working editor's written advice;
**community** = forum or tutorial habits. Read 2026-12-15. Sound and music have their own, much longer, rulebook in
Alan's edit tool (`D:\FanEdit\research\sound-rulebook.md`); only what an edit pass needs is repeated here.
Earlier notes on filming: [marketing research](MARKETING-RESEARCH-2026-12-14.md#making-dogfight-clips-exciting-filming-and-editing).

## The short answer
- **An edit is driven by the song.** The music is chosen first, its beats are marked, and the action is made to land
  on them. The excitement comes from the picture seeming to react to the music, not from the effects.
- **Sync the action, not the cut.** A kill on the beat reads as sync even with no cut at all, which suits our
  one-camera clips.
- **Contrast is the engine:** fast then slow, loud then a breath, small hits then a big one. All-loud is as dull as
  all-quiet.
- **Effects are punctuation, scaled to the moment.** The measured studies say medium beats extreme, and an effect
  tied to how big the moment is beats the same effect on everything.
- **My first pass broke most of this:** the music was laid under a finished clip, one identical punch on eight
  moments, a full-screen flash, a colour split from a dark "phonk" look on a bright crayon game, and a speed-up
  with ghosted double pictures.

## What was found

### The song leads
- Pick the section of the song first, usually the build and the drop (the moment the full beat crashes in); put the
  best shot on the first beat of the drop and use the build for setup (sound rulebook 2.2, 3.1; **editor**).
- Mark the beats, then place each hit ON its marker and trim backwards from it; cutting forward from the clip's
  start is how hits end up late ([Mark Studios](https://www.markstudios.com/blog/how-to-make-a-gaming-montage), **editor**).
- Sound that lands up to about 45 ms early or 125 ms late still reads as in sync (ITU-R BT.1359, **measured**, via
  the rulebook 2.1): late is safer than early, and there is a few frames of room to move a kill onto a beat.
- Stay with one part of the music inside a section (the drums, say); jumping between parts "makes it feel like
  nothing is synced" ([pingu](https://www.youtube.com/watch?v=KRrQzRZ9UBM), **editor**).
- The game's own sounds are part of the drum track: nudge a shot or kill sound a few frames so it sits on the beat;
  viewers do not notice the nudge, they notice the sync
  ([Derek Lieu, sound effects](https://www.derek-lieu.com/blog/2020/1/10/why-your-game-trailer-needs-sound-effects-on),
  [sound-design trailers](https://www.derek-lieu.com/blog/2021/2/1/sound-design-driven-game-trailers), **editor**:
  he cuts game trailers for a living).
- A stop-down, the music dropping away for a breath before the biggest hit, makes the hit feel bigger at the same
  loudness ([Lieu, advanced](https://www.derek-lieu.com/blog/2021/3/7/elevating-your-editing-advanced); rulebook 2.5).
- An edit should finish with the song: reach a real ending, not a fade
  ([Se7enSins critique](https://www.se7ensins.com/forums/threads/my-first-proper-edit-what-can-i-improve-on.1462904/), **community**).

### Sync the action, not the cut
- "I generally prefer to cut to actions rather than put my cuts on the beat": literal cuts on every beat become a
  predictable pattern ([Lieu, intermediate](https://www.derek-lieu.com/blog/2021/1/10/elevating-your-trailer-editing-intermediate)).
- What to sync, in order of weight: kills and big screen movement first; then smaller moves; then details nobody
  notices one by one but which add up (pingu, above).
- Too much sync makes the viewer watch the editing instead of the game; leave some of it loose (pingu).

### Velocity: the speed of the footage follows the beat
- The core move of the style: the footage rushes between beats and hangs on each hit, so "every hit feels like the
  footage is reacting to the music". It is the change of speed that reads, not slow or fast alone
  ([aelibs](https://aelibs.com/ideas/), **editor**).
- Numbers that guides agree on: rush at 1.5 to 3 times speed; brake in 0.2 to 0.3 s; hold the moment at about a
  quarter speed for about two beats with its key frame exactly on the beat; a mild 0.5 to 0.7 "reads as a stutter";
  only the one to three best moments get a ramp ([Vidova](https://vidova.ai/blog/how-to-make-a-velocity-edit);
  aelibs: 300% into 20%, held 8 to 12 frames; [Hypixel guide](https://hypixel.net/threads/tool-guide-essential-guide-to-a-bedwars-montage.3969460/): 50% and 400%, **community**).
- Momentum is kept across the whole edit: a fast stretch running into a nearly still one is "a red flag for 90% of
  editors" (Se7enSins critique). Never show the dull parts (running, waiting) at normal speed: rush them or cut them.
- Fast sections need motion blur or they strobe; slow sections need real in-between frames or they stutter (aelibs).
  Editors get both from paid plug-ins (Twixtor for frames, RSMB for blur); the free route is below.
- Invented in-between frames warp where a fast subject crosses a busy background, and blur is what hides it
  ([lolligerjoj](https://lolligerjoj.wordpress.com/2017/06/05/ghost-audition-memos-iii-minimizing-twixtor-bullshit-in-practice/), **editor**).
  Our planes cross a busy town, so invented frames are a risk; our slow motion is filmed slow in the game, with
  real frames, so only the rushed parts would need them.

### Impact: how a hit gets weight
- A hit feels heavy when several small things fire on the same frame: a freeze of a few frames (hit-stop), the
  struck thing flashing white for about 2 frames, a short shake, sparks, a layered sound
  ([wefav](https://wefav.com/notes/game-feel/); [7crane](https://7cr.co/blog/2020/01/25/worktalk.html); Vlambeer's
  "Art of Screenshake" talk, 2013, **editor**).
- Hit-stop: 2 to 6 frames (30 to 100 ms) for a light hit, 8 to 15 frames for a heavy one, never on every bullet of a
  fast gun; games without it read as "soft and powerless"
  ([study of 40 action games](https://ar5iv.labs.arxiv.org/html/2208.06155v3), **measured**;
  [game-juice principles](https://github.com/m4bwav/game-juice/blob/main/skills/juice-principles/references/principles.md)).
- Shake: add "trauma" per hit and shake by trauma squared, so small hits barely move and big ones do; smooth noise,
  about 15 Hz, fading in well under half a second; in 3D turn the camera (1.5 to 2 degrees), do not slide it
  (Squirrel Eiserloh, GDC 2016, via wefav).
- Flash the struck object, "never the screen"; nothing large flashes more than three times a second (WCAG 2.3.1,
  the photosensitivity rule; wefav, game-juice). Most accents last 2 to 8 frames (aelibs).
- **Medium beats extreme, measured:** an action game tested on 3,018 players with no, medium, high and extreme
  effects: medium and high beat both none and extreme on enjoyment and play time (Kao 2020); a 2024 follow-up with
  1,699 players found effects tied to how well the player did raised interest, and plain amplification lowered it
  (both via wefav). So: a small pop for a small kill, the big treatment for the pencil, the biggest for the ending.

### Pacing and variety
- Energy has to change: "a trailer which is all low energy is boring, but all high energy is boring too"; small
  punches and big ones, and room to breathe
  ([Lieu, variety](https://www.derek-lieu.com/blog/2019/3/27/variety-is-the-spice-of-trailers)).
- The same idea shown twice needs a twist the second time (same page). Our seven kills are five gun kills and two
  pencil kills: the second pencil has to be bigger than the first, not a repeat.
- Open on action, not on the build-up (practitioner advice on the marketing research page).
- Clarity first: "style should never be used at the expense of clarity, because then it becomes noise"; a shot
  communicates better "if it has less to say"; and heavy style can make viewers think the effect is part of the game
  ([Lieu, music-video style](https://www.derek-lieu.com/blog/2019/11/26/trailer-music-video-style-editing),
  [capture](https://www.derek-lieu.com/blog/2020/4/13/how-to-select-good-game-capture)).

### Look
- One grade from start to finish; accents come and go (aelibs). Colour should fit the song's mood, and should not
  over-contrast, use strong dark corners, or push one colour over everything (Se7enSins critique).
- The dark, cold grade with white flashes and red-blue colour splits belongs to one style (phonk car and anime
  edits, aelibs). It works by making a dark picture flash; ours is a bright crayon classroom, so that kit fights the
  game's look. The accents should come from our own materials (paper, crayon, scraps).
- 70 to 80% of changes should be plain; at most 2 or 3 transition styles in one edit; "if you cannot see the
  subject's ... action during an effect, the effect is too long" (aelibs).

## Open tools (none installed; a download needs Alan's go)
| Tool | What it does | Notes |
|---|---|---|
| [rife-ncnn-vulkan](https://github.com/nihui/rife-ncnn-vulkan/) | Invents in-between frames (RIFE), the free stand-in for Twixtor | MIT, one portable Windows program, any modern graphics card, run from the command line |
| [blur](https://github.com/f0e/blur), [smoothie-rs](https://github.com/couleur-tweak-tips/smoothie-rs), [interpolini](https://github.com/Z1xus/interpolini) | Motion blur for game clips: raise the frame rate, then blend frames back down (the free stand-in for RSMB) | GPL; all have command-line versions; what montage makers use |
| [madmom](https://github.com/CPJKU/madmom) | Finds beats and bar starts in a song | Python; we already measure hits with ffmpeg and numpy, which was enough for the trailer |
| [editing-gameplay-montages](https://github.com/gustavomenani/editing-gameplay-montages) | A whole montage pipeline as code: kills found, beats measured, RIFE slow motion, shake/glow/shockwave on kills, and a check that refuses an edit whose hits are off the beat | MIT, built for shooter clips; worth copying its two ideas (the edit as a timeline file, a sync check before delivery), not the tool |
| ffmpeg (installed) | Speed changes, frame blending, its own slower frame inventor (`minterpolate`) | Try first; RIFE only if its pictures ghost |

## What we can do that an editor cannot
An editor works with footage that already exists. We stage the fight, so:
- kills can be **flown** onto the beat (move the kill times in the plan) instead of stretched onto it;
- slow motion is filmed slow, with real frames (the Director's `slow`);
- the camera's own shake, push-in and turn can be real 3D moves, in the take.

## Sources
The links above, read 2026-12-15, plus Alan's sound rulebook (`D:\FanEdit\research\sound-rulebook.md`, sections 2.1
to 2.5, 3.1, with its own source list). Not read: the paid plug-ins' manuals; video tutorials beyond the two quoted.
