# A+

A 1st-place emote that covers the camera. Made by the [emote pipeline](../emote-pipeline.md), in its own side session; the idea is on the
[plan](../../plan/WINNERS-CIRCLE-PLAN.md).

**The idea:** Holds up their report card and slaps it on the lens, where it becomes the real report card.

## Where it stands
**Uploaded and wired in, 2026-11-24; next is Alan's own look in Play** (see "Uploads"). Alan's OK on the third
recording: "its good upload it". It plays only behind Studio's Dev button "end: a+": who gets which emote is his
open decision. A team match has not been recorded yet.

## Shot card
**OK'd by Alan, 2026-11-22**, with his picks: "I like the idea. I think it should show only the front. I think it
should be lands and then gloats." On the card itself: "it should look very similar to the actual report card ... it's
not a big change from the report card he's holding and the report card that you see at the end. Of course, the text on
it should be kind of blurry and hard to read because ... we don't want to regenerate every time the actual report
card." On the landing: "it should look exactly like he's the one who put the report card up there. Like it should line
up perfectly."

**The feeling:** smug show-off, "read it and weep". Slow and showy, chest out, chin up; then one sharp slap.

**The clock it lives in** (from `Cutscene.play`): the camera holds on the three winners 10.4 s after 1st's light, then
leaves; the real report card comes up as it leaves and gets its 10 s (`CARD`). A+ does not change when the camera
leaves, so the card keeps all 10 s.

**Sizes** are shares of the picture's height. The picture at the winners is at least 3.45 kid heights tall, so a card
0.35 kid heights tall (waist to chin) is about a tenth of it. The real card (one-player rounds) fills 83% of the
screen's height, on the right side (about 64% to 99% across), square.

| Time (s after 1st's light) | The kid | The card | What the camera sees | Sound |
|---|---|---|---|---|
| 0 to 2.0 | Holds the card at the waist with both hands, head down, reading it; one slow nod at 1.5 | Its plain paper back to us | All three winners, steady | Quiet (2nd's and 3rd's sounds end before the flap) |
| 2.0 to 2.4 | Snaps it up over the head, both arms straight, chest out | High over the head, a tenth of the picture tall, its front to us | Same | **Paper flap**, short |
| 2.4 to 5.0 | Holds it up; turns slowly from the waist to show it to one runner-up, then the other, then back to us; feet stay put | Same | Same | None |
| 5.0 to 6.3 | Brings it down to the chest in both hands and shows it, chin up, looking straight at the camera, one slow nod (Alan's pick 2026-11-22; before: the right hand alone held it beside the face, left fist on the hip) | A tenth tall, at the chest under the chin, front to us | Same | None |
| 6.3 to 7.4 | Wind-up: the right hand draws it back past the shoulder, the left lets go, body twists away | Out past the shoulder, then behind it | Same | None |
| 7.4 | The slap: the arm whips forward, flat palm at the camera; the card leaves the hand | Leaves the hand | Same | None (no whoosh) |
| 7.4 to 7.8 | Follow-through, palm out | Flies at the lens front first, turning square as it comes; grows slowly, then fast: a tenth, about 15% halfway, 83% at the end | Same | None |
| 7.8 | Palm still out | **Slaps flat on the lens exactly where the real card sits**, square, no skid | The camera jolts (Book Kicker's); the three name plates go | **The slap**: a flat paper smack, the loudest |
| 7.8 to 10.4 | Brushes the palms together once, then folds the arms, weight on one leg, chin up: gloating | Still on the lens | 1st in the middle, gloating beside the card; the runner-up on the right is hidden behind it | None |
| 10.4 | (out of view as the camera leaves) | **The real card takes over** in the same frame, same place, same size; its Double button, jar and mission slip pop in as they always do | The glide home, as always | None (the card's own) |

**The card the kid holds** (Alan: front only, very like the real card, its writing hard to read, never rebuilt from the
results): the real card's picture (`UIArt.results.reportCard`) with the same printed parts in the same places and
fonts: "PAPER FLIGHT 101", "REPORT CARD", the column heads, "Teacher's note:", "Your pocket money:", the red ring in the
top box and on the top row's grade. Everything filled in (names, numbers, grades, the note, the place) is faint ink
scribble in the same rows, the same every time (Book Kicker's `scribbled` handwriting), so it cannot be read. Its back
is plain paper.

**How it becomes the real one:**
- **Lines up perfectly:** the flying card ends exactly over the real card's rectangle, worked out on that frame from
  where the real card sits on that screen (PC, wide window or phone), square, no skid.
- **Same look:** same picture, same printed words in the same places; lit by nothing in the room, so the dark room does
  not darken it.
- **When:** at 10.4 s, when the camera leaves as always, the real card shows and the copy goes in the same frame: the
  scribbles turn into the real names and numbers, nothing else changes. Its 10 s start then, untouched. (Counting the
  copy, a card is on screen 2.6 s longer than usual.)
- **Team rounds** (two cards, Red left, Blue right): it becomes the card of 1st's team; the other comes up at the
  take-over as usual. My default.
- **Not known until seen:** whether the printed words on a 3D sheet are sharp enough that the swap does not blink.

**The body:** none of the 12 Roblox emotes the game already uses (Godlike, Celebrate, Jumping Cheer, Greatest and the
runner-ups' dances) holds something up or throws; a body cut from the Gemini video, as Book Kicker and Bubblegum. The
card is fixed to the hand(s) on every body.

**Reused:** Book Kicker's camera jolt, its hiding of the name plates, its flight-to-the-lens sums and its scribbles;
Camera Flick's flight time (about 0.4 s). Art already loaded: the report card picture, its red ring, the card's own
fonts. No new picture; uploads only the clip and two sounds.

**New (covered by Alan's OK):** the look-alike card in the kid's hand; the take-over at the camera's leaving. **From the
primary session later:** the emote hook, a way to find where the real card sits, and the name plates hidden from the
landing.

**Design check** (design-theory; on words now, on a screenshot at step 4): the look-alike keeps every printed part of
the real card, so nothing jumps at the swap; the real card is not changed.

## Reference video (step 3)
**The prompt** (`.planning/emotes/a-plus-gemini-prompt.txt`, untracked): an 11 s shot at 360p, the mannequin on a
shoulder-high stack of six books, the card's times as in the table, the card stuck on the lens's right third from
7.8 s, the two sounds asked for at their moments (the slap the loudest), no music. Price: about $0.26 (11 s x 1,931
video tokens a second at $12 a million, the words almost free).

**The video** (Alan: "go make the video"; about $0.26: 611 text tokens in, 21,241 video tokens out):
`.planning/emotes/a-plus-gemini-api-1.mp4`, 11 s, 640x360, with sound. What my stills show (two a second, ten a second
over the throw):
- **As asked:** reading it at the chest 0 to 1.5 s; snaps it up overhead with both arms at 2.0 to 2.5; the throw at
  7.3 to 7.7 (the arm swings in from the side, the card goes flat and flies at the camera); at 7.9 it is stuck flat and
  square on the right third, and stays; palms rubbed together 8.1 to 8.4; arms folded, weight on one leg, still to the
  end.
- **Not as asked:** the card is held in the kid's left hand (the picture's right) from 3.5 s, with the other fist up at
  4 to 4.5 and on the hip from 5; the turn shows only one side (side-on at 3.0 s), not both; the reading shows the
  card's printed front, not its back; the stack is about knee-high, not shoulder-high (asked for by size, missed again,
  as with Bubblegum).
- **Sound** (by loudness, not heard by me): a quiet paper flap at 2.3 to 2.4 s, on the snap overhead; a faint swish at
  7.4 to 7.5 on the throw; the smack at 8.0 s, about 18 dB over the flap, 0.1 s after the card lands in the picture.
  Nothing else, no music.

**Alan on the first video:** "there's a lot missing there. You should have extended the time. It probably tried to
smush all the time in ... extend the time and try to get it to do the things that it missed."

**Second prompt** (same file, rewritten): 15 s; every beat about 1.4 times longer (the slap's release at 10.6, the
card on the lens at 11.1); the blank back to the camera while reading, said outright; the card in the kid's own right
hand (the picture's left) until the throw; the turn to the picture's left, hold, to the right, hold, back; the stack in
metres (1.3 m of books under a 1.6 m figure).

**The second video** (Alan: "go make the video"; about $0.35: 750 text tokens in, 28,965 video tokens out; Gemini so
far for A+ about $0.61): `.planning/emotes/a-plus-gemini-api-2.mp4`, 15 s, 640x360, 24 frames a second, with sound.
What my stills show (two a second, close crops at six moments):
- **Fixed:** the slow pace, nothing crammed; the card in the kid's right hand (the picture's left) beside the head
  from 7.5 s, the other hand on the hip; the wind-up at 10.0, the release at 10.5, the card tumbling across to the
  picture's right and stuck flat there from about 11.4, square, to the end; palms together at 11.5; arms folded,
  still, 12 to 15.
- **Still missed:** the reading shows the printed front again; the turn goes only to the picture's left (side-on, arms
  out, 4.5 to 5.5 s) and back, never to the right; the stack is still about knee-high; the card on the lens looks a
  little smaller than a third of the picture.
- **Sound** (by loudness, not heard by me): the flap at 3.2 to 3.4 s, on the snap overhead; a swish on the throw at
  10.8; the smack at 11.3, with a short tail to 11.4. Nothing else, no music.

**Alan on the second video:** "the first one was better. This one is I don't know about this one." Both videos were
made at 360p (640x360), the lowest size; he asked that references never be made bigger. My offer: build from the
first video, its moves spread over the game's 10.4 s, with its misses fixed in the build. **Alan: "yes build from the
first one".** Gemini spent on A+: about $0.61.

## Build (step 4)
- **The body: a cut by numbers, not Roblox's emotes** (none of the game's holds something up or throws).
  `CUTS.APlus` in `tools/emote_cuts/a-plus.lua` (every number in its comment), on Toy Pilot's standing pose, both feet
  planted; 11 s, played once, held on its last pose. Seconds after 1st's light: reading at the chest, head down, a nod
  at 1.5; 2.0 to 2.4 the snap, the hands up in front of the face and on over the head; the waist turns 35 degrees to
  the kid's left (3.0 to 3.4) and to their right (4.2 to 4.5), back by 5.0; 5.0 to 6.3 the card down to the chest in both hands and shown
  there, a nod at 5.9; the wind-up 6.3 to 7.2 (chest twisted 28 degrees away; "Second pass" has the switch and the
  fold as rebuilt), the whip to 7.55 with the release at 7.4; palms meet at 7.9, one brush to 8.4; arms folded, weight
  on the right leg, chin up, from 9.1. The video's misses fixed here: the card stays in the right hand, it is shown to
  both sides, the reading shows its back.
- **The clip:** now the upload (see "Uploads"); while it was built, a draft baked into the open place's `Assets` as
  `APlusClip`, saved as `assets/animations/emotes/a-plus.rbxm`. Marks: Snap 2.0, Release 7.4. To bake again after a close without
  a save: `_G.EMOTE_CLIPS = { "cut:APlus" }` in Edit, then
  `python tools/emote_preview.py STUDIO_ID x --lua=emote_clips.lua "--bake=APlus:APlusClip:assets/animations/emotes/a-plus.rbxm"`.
- **The module** (`src/client/emotes/APlus.luau`; Studio's Dev attribute `DevFirstEmote` = "APlus"):
  - **The card:** a part 0.35 winner heights tall, the real card's shape (680 by 900), plain paper colour on the back.
    Its face is the real card's page (`PlayerGui.RoundEnd`, `Results.Page1`, or `Page2` when that one has the visible
    gold star), copied once when the winners' moment starts. Its pictures and printed words stay; every filled-in
    word (names, numbers, grades, the term, the place, the note, the pocket money, the level) is hidden under a faint
    zig-zag of ink, as long as the word was and in its colour. Unseen in the dark until 1st's light.
  - **In the hand:** in both hands until 6.3 (how: "Second pass"), facing the kid while reading (top leaning 25
    degrees away), turned to face the camera over the snap (2.0 to 2.35), then turning with the chest; standing on
    the right hand (its bottom edge on the hand) from 6.75. In the one hand, where its plane cuts the head it moves
    out sideways or up by the overlap, so it never goes through a head of any size.
  - **The slap:** at Release it leaves the hand and flies 0.4 s to the lens in the camera's own frame (a straight
    path, so it grows slowly, then fast), turning square on the way. It lands at 7.8 on the real card's rectangle,
    worked out every frame from the real page's place, size and turn on this screen, at the depth where the card's
    own size fills it. On the lens it is lit by nothing, as the screen card is. The camera jolts (Book Kicker's
    `jolted`, from 7.8). Name plates and the Menu tag go from the landing until the swap (`covered`).
  - **The swap:** the scene's own leave time is kept (10.4 s after 1st's light), so the report card keeps its 10 s.
    The frame after the real page shows, the copy goes: the two are drawn together for one frame, never neither.
- **Measured on the test kid in Edit** (`emote_preview.py --run`, no pictures): the feet move at most 0.008 heights;
  the fastest part is the hand in the whip, 0.156 heights in a thirtieth of a second (7.43 s); a hand or forearm at
  most 0.023 heights into the body's boxes (at the brush).
- **The module run in Edit with stand-ins** (its text, a plain kid, a made-up camera 40 studs off; no Play, no
  camera): no error; the card on the hand until 7.4; at 7.79 it covers about a third of the screen, at 7.8 exactly
  the real card's spot (with no results card in Edit, the spot of a 1920 by 1080 sheet fitted to the 2046 by 801
  window: 1216 to 1720 across, 30 to 697 down, 2.5 studs from the lens); `covered` from the landing; the flap asked
  for once.
- **On 14 of the bots' outfits in Edit** (the draft played with `Animator:StepAnimations`, the module's card in the
  hand, to the release): it plays on every one. The card goes at most 0.024 of the body's height into the head's box
  (box corners against a round head). A hand or forearm goes into the body at most 0.059 more than the body's own
  start, on two bodies with big heads, when the waist turns to the right with the arms up (the left forearm against
  the side of the turned head's box); elsewhere at most 0.04. Reading, the card's top is 0.06 to 0.15 heights over
  the chin on most bodies: the lower face is behind the card for the first 2 s. **An Edit check is not Play.**
- **Not known until it is seen in Play:** how the copy reads in the hand at the scene's distance; whether the swap
  shows on screen (the copy is drawn on a 3D sheet, the real card on the screen); whether the gloat reads as smug;
  arms overhead on hats and hair.

## First recording (step 6, the primary session's, 2026-11-22)
- **Muted Play recording** (`.planning/emotes/aplus-soclose-first-run-raw.mp4`, 2032 x 800, 1st's light at 13.93 s;
  with my sounds laid in: `aplus-soclose-first-run-sound.mp4`): no script error. Seen in its stills: the back at the
  chest, the snap, both turns, the card beside the head, the flight, the landing on the right, the scribbles, name
  plates and Menu tag away, the real card after.
- **The fault:** on the lens the copy was about 8% bigger than the real card and about 50 px higher (its top off the
  screen), so at the swap the card shrank and dropped. Also seen in my crops: the scribbled names were still readable
  under their zig-zags (a word's crayon look is three child copies of it, which kept their letters).
- **Fixed in the module, checked by numbers in Edit, not yet seen:** the real card's spot is now worked out from the
  page's place on its sheet and the sheet's place on the screen (the hidden card's own Absolute values are not
  trusted), and Roblox's camera turns those pixels into directions (`ViewportPointToRay`) instead of my own sums with
  the field of view. On a stand-in of the results screen's frames in Edit the sum gives Roblox's own layout to the
  tenth of a pixel, for the one-player spot and a team spot; the dry run lands the card exactly on the expected spot
  (1216 to 1720 across, 30 to 697 down on the 2046 x 801 window). The child copies of a scribbled word are emptied
  with it.
- **For Alan to judge, not bugs:** the landed card covers 3rd for the last 2.6 s; the card's back hides the kid's
  chest and chin for the first 2 s; with A+ on 1st, So Close's sigh is cut by A+'s first sound at 2.2 s.
- **Alan on the first recording** (2026-11-22; he watched the recording from before the landing fix): "it was ok but
  needs a lot of work". His notes: "when they hold up the report card ... they are not holding it symmetrically with
  both hands placed on either side, its being held heavy on their left then they transfer it to their right hand and
  it looks completley unnatural, the throw is fine but the arm cross is unnatural as well." He did not comment on the
  three points above, the sounds or the landing.

## Hand-over (2026-11-22)
Alan is moving this emote to a new session on Fable to fix what went wrong. Where it stands: built, recorded once,
the landing fixed afterwards (commit 45b87665, not yet recorded). What to fix, from his notes, with my reading of the
causes:
1. **Hold it with both hands, symmetric, one on each side edge.** Cause: the module puts the card's bottom edge on the
   right hand and its middle only `GRIP_LEFT` (0.06 heights) to the kid's left of it, while the cut's two-handed poses
   put the hands 0.12 (reading) to 0.24 (overhead) heights apart around the body's middle: the card hangs off the right
   hand, with the left hand somewhere under it. A fix: in the cut, both hands at the card's two side edges (a card
   width apart, 0.265 heights), level, centred on the body; in the module, the card's middle at the midpoint of the two
   hands and its sideways direction along the line between them.
2. **The hand-over to the right hand (5.0 to 5.6 s) looks unnatural.** Not yet designed: a new plan in words for
   Alan's OK before building (for example keep both hands until the wind-up, or let go with one hand in a clear move).
   The card's beside-the-head beat and the one-handed throw both hang on it.
3. **The folded arms (from 8.6 s) look unnatural.** Cause: each hand is pulled by `reach` to a point on the other
   side of the chest; nothing shapes the forearms into a stacked fold. Look at a reference first (a Roblox emote with
   folded arms, or a video) before re-posing.
4. **Unchanged and fine per Alan:** the throw. The flight, the landing and the swap were not commented on.
5. **Still open for Alan:** the three "for Alan to judge" points above, and the sounds (cut, not yet heard by him).
6. **First step, a bug from the second recording** (the primary session's, after the hand-over; raw
   `.planning/emotes/aplus-second-run-raw.mp4`, 2032 x 800, 1st's light at 11.97 s, landing about 19.8 s, the real cards
   from about 22.3 s; no script error). It was a team match, so two pages stood side by side. The copy landed about
   1.6 times too big, in the middle over 1st: about 0.40 to 0.70 across, its top off the screen, its bottom at 0.74
   down. The real Page1 was at 0.44 to 0.63 across and 0.07 to 0.74 down, Page2 at 0.65 to 0.84. Its bottom and
   left edge are nearly right, its size is not. Not yet explained: the Edit stand-in of a team spot (Fit 0.8) matched
   Roblox's own layout, so compare `rectangle()` with RoundEnd's real frames in the team layout (`makePage`, `LAYOUT`,
   `layOut`, every UIScale between the sheet and the page). 1.6 is more than the missing 0.8 alone would give. Fix it,
   check both layouts by numbers, and the next recording must pass in whichever mode the match is.

How to work it: re-bake after every cut change (the command under "Build"), check by numbers in Edit (`emote_preview.py
--run` and a dry run of the module, as above), then ask the primary session for a new recording. The pipeline's rules
still hold: [emote pipeline](../emote-pipeline.md).

## Second pass (2026-11-22, the new session)
**Looked at first:** the first recording's own frames of 1st (a slim avatar), two a second. Seen: reading, the card
hides chest and face and the hands hang under it; held up, the hands are together at the forehead and the card floats
over the head, off to the kid's left; from 5.0 it slides through the air to over the right hand; the "fold" is two
nearly straight arms in an X at the waist, the hands sticking out past both sides.

**Why (measured in Edit on the plain body and five of the bots' saved outfits):** a clip stores joint turns, and the
same turns put the hands in different places on every body: held up, a card's width apart on the test kid, 0.01
heights apart on two slim bodies. The lesson was already written for Nap and Good Game
([lessons](../lessons.md)): a hand that must be on something is bent there on each body after the clip.

1. **Both hands on the card's side edges, on every body.** In both hands the card's place now comes from the body
   alone (`held` in the module): at the belly reading (clear of chest and hips), up in front of the face over the
   snap, then over the head with its bottom edge 0.01 heights clear of the head part. Each frame both arms are bent
   again onto its two side edges, level, with the scene's own `bendArm` and `rig` (`bend`, from
   `RunService.PreSimulation`; `APlus.stop` ends it). **Needs from the primary session: `rig` and `bendArm` lent in
   `Cutscene.kit`** (one line; without them the module runs and the hands stay where the clip puts them). Numbers,
   six bodies, with the scene's own two functions' text: left and right the same to the thousandth; each hand's
   middle 0.02 to 0.04 heights outside its edge (a fifth of the hand's own width), on the card's plane within 0.003;
   0.45 of the card's height up its edges reading, 0.12 held up (0.05 and 0.10 on two bodies whose arms are short:
   both hands lower by the same). Over the snap the card turns round between the hands (0.35 s), as before.
2. **Folded arms.** No avatar can fold its arms the way a person does: the shoulders are too far apart for the arms
   (the hands meet only at the middle of the chest on all six bodies). The old pose reached for points across the
   chest, which straightened the arms into the X. References: the fold in Alan's video (9 to 11 s: forearms across
   the chest, one over the other, hands tucked) and the end pose of our own clip Camera Flick C, made by Roblox's
   move generator from "cross the arms ... ending with arms crossed" ([emote log](../emote-making.md)): how a fold
   is posed on these bodies. The arms' joint turns now come from that pose (`CROSS` in the cut), from the palms'
   brush on (8.4 to 9.1). Seen only as my own offline box drawings of the dumped numbers, on the plain body and two
   outfits: forearms crossed tight and high on the chest, elbows out, hands near the opposite shoulders; no hand
   outside the body's outline. Not seen in Roblox by anyone.
3. **The landing (both recordings).** Two causes, both fitted to the second recording's numbers (predicted 0.405 to
   0.705 across and its bottom at 0.75 down; measured 0.40 to 0.70 and 0.74): the scene writes its camera after the
   module's step, so the camera still held the flying camera's lens (70 degrees against the scene's 50: 1.5 times
   too big); and Roblox counts a screen piece's position from under its top bar (58 px;
   [GuiBase2d.AbsolutePosition](https://create.roblox.com/docs/reference/engine/classes/GuiBase2d)), which put it
   that much too high in both recordings. Now: the scene's own `fov` for this frame, and positions measured from
   the full-screen layer's own corner. Checked in Edit against a stand-in of the results screen with Roblox's own
   camera (`WorldToViewportPoint`), solo, team with Page1 starred, team with Page2 starred: middle, width, height
   and turn the same to 0.01 px (2046 x 801 window, 786 steps of the whole emote, no error). **An earlier Edit
   check of this was empty:** its stand-in was never read, so it tested the no-card fallback, which sits on the
   solo spot. Edit has no top bar, so the 58 px is proven only by the recordings' numbers and Roblox's page.
4. **The switch to the right hand: Alan picked "both hands until the throw"** (2026-11-22, of two plans in words;
   the other kept the card beside the face in one hand with a fist on the hip, four moves in a second and a half).
   Built: 5.0 to 5.5 both hands bring the card down in front of the face to the chest, its top edge under the chin;
   it is shown there, chin up, a nod at 5.9; from 6.3 the right hand draws it back, out past the shoulder (6.75) and
   behind it (7.2), the left letting go over the first quarter second and staying out in front; from 7.25 the throw
   as recorded. **Not as I told him:** I said the right hand would first move under the middle of the card's bottom
   edge while the left still held it. No avatar's arm reaches there (under a card at the chest, on the body's
   middle line). Instead the right hand keeps its side edge at 6.3 and its place on the card glides to under the
   bottom edge's middle while the arm sweeps back (6.3 to 6.75), so the hand is on the card all the way and the card
   stands on it for the throw as before. Numbers on three bodies: both hands on the edges and level from 4.9 to 6.3
   (0.12 of the card's height up at the top, 0.30 at the chest); from 6.3 to 6.75 the right hand never off the
   card's plane (0.000) while it glides; the left on its edge at 6.4 (within 0.016), 0.11 to 0.14 off by 6.5, clear
   after.

**Checks:** `tools/emote_preview.py --run` with throwaway scripts (the module's text, the scene's `rig` and
`bendArm`, bodies made unparented and dropped in the same call; no Play, the camera only read, no picture). The
clip is baked again (`APlusClip` draft and `a-plus.rbxm`).

## Third recording (step 6, the primary session's, 2026-11-23)
- **Muted Play recording** (`.planning/emotes/aplus-third-run-raw.mp4`, 2032 x 800, 58 frames a second, 1st's light at
  7.08 s; with the sounds laid in: `aplus-third-run-sound.mp4`, the flap 2.2 s and the slap 7.8 s after the light, the
  track turned down a little because a file peaked at full): A+ on 1st, Next One on 2nd, So Close on 3rd, a
  free-for-all; no game error. The primary session lent `rig` and `bendArm` in `Cutscene.kit` first (commit
  23297af6e). 1st was the same slim avatar as in the first recording.
- **Seen in my stills of 1st** (18 moments, and six close up at the end): reading, the card at the belly with a hand
  on each side edge, the face clear above it; held up, both hands at its two bottom corners, the same through both
  turns; down in front of the face to the chest, both hands on its sides, shown there; from 6.3 the right hand
  carries it out past the shoulder and back, the card standing on it, the left hand out in front; the throw; the
  palms; from 9.1 the forearms crossed high on the chest, each hand at the other shoulder, no hand outside the body.
  At 10.3 s the real card is up where the copy was, the same size; the primary session saw no jump at the swap.
- **One thing seen, not explained:** from about 10.3 s (the camera's leaving, the real card already up) the kid's
  head is a plain grey block for a few frames and dark by 10.6, before the body goes. At 10.2 it is still a face.
  The module makes and changes nothing of the head, and bends the arms only until 6.75 s; it looks like the scene's
  own fade on the way home, on this avatar's head. Not chased; the primary session also saw one book of the stack
  white in that frame.
- **Not yet:** a team match (the landing there is proven only by Edit's numbers), the bots' other bodies in Play,
  Alan's look. Still his to judge from before: the landed card covers 3rd for the last 2.6 s; So Close's sigh is cut
  by A+'s first sound; the sounds.

## Uploads (step 6, the primary session's, 2026-11-24)
Alan's go, in the primary session: "go both" (commit 0216ca0be).
- **The clip:** `rbxassetid://127645622092530`, approved at once; in `rounds.emote_clips` as `APlus`. Checked in
  Edit: the upload loads with the draft's 331 keys, 5,296 poses, 11 s and the same pose sum. The draft `APlusClip` is
  deleted from the open place, so Studio plays the upload, and the marks come from the module's `MARKS` (Snap 2.0,
  Release 7.4: the draft's own).
- **The sounds:** `aPlusFlap` `rbxassetid://99441125733451` at volume 1; `aPlusSlap` `rbxassetid://83907119716558`
  at volume 1.6 (the level of Book Kicker's thud). Both "Reviewing" at Roblox and loading in Studio (0.34 s each).
  The volumes are the primary session's numbers, not heard in the game.
- **Roblox's answers:** `assets/animations/emotes/uploads/a-plus.json`, `assets/audio/emotes/uploads/a-plus-flap.json`
  and `a-plus-slap.json`.
- **Not done:** A+ pickable outside the Dev button (Alan's decision on who gets which emote); a team match in Play;
  the open points under "Third recording".

## Sound (step 5)
- **From the video Alan picked** (`a-plus-gemini-api-1.mp4`; its sounds were in what he OK'd), measured every 10 ms,
  not heard by me: the paper flap from 2.29 to 2.57 s, its crack at 2.38 to 2.40; a faint swish on the throw at 7.46
  to 7.52 (not used: the card says no whoosh); the smack at 7.99 to 8.25, its peak at 8.00, just under full loudness.
- **Cut into two files, not uploaded:** `assets/audio/emotes/a-plus-flap.ogg` (0.335 s, raised 13 dB to a peak of
  -6.4 dB; its crack 0.115 s in) and `assets/audio/emotes/a-plus-slap.ogg` (0.335 s, as it was, peak -0.9 dB; the
  smack 0.035 s in).
- **When they play** (seconds after 1st's light; `APlus.sounds` in the module, names for `Audio` at step 6):
  `aPlusFlap` at 2.2 (Snap + 0.2: its crack at 2.32, as the card reaches the top of the snap); `aPlusSlap` at 7.8,
  the landing. `firstSound` 2.2: the runner-ups' sounds stop before the flap. Volumes are step 6's.

## The real card, and an A+ on its back (2026-11-24, the primary session; from Alan's own Play)
His words: [his problems with the winners' emotes](../../playtests/2026-11-24-alans-problems-with-the-winners-emotes.md).
This replaces "The card the kid holds" above: the scribbled look-alike is gone.
- **The front is the match's real report card:** a copy of the real page with every word left as it is. The page is
  filled in when the winners' moment starts, about 1.7 s before the copy is made. Left off the copy: the Double
  button, the mission slip and its star (they pop in on the real card). In a team round it is the winners' card
  (1st's own team's), and it lands where that card sits, as before (`realPage`, `rectangle`: unchanged).
- **Your level bar** is hidden while the real card is, so it was missing on a copy. `src/client/RoundEnd.luau` now
  keeps the hidden bar where it will start from, and the copy shows it: nothing appears at the swap.
- **The back** (seen while the kid reads, the first 2 s): a red-pen "A+" inside the real card's own red ring, over a
  smug smiley, one eye winking and one brow up. All pen strokes drawn by code (Path2D), no new picture, no upload.
  Letters could not be used: a letter is drawn at 100 points at most, a third of the size needed.
- **The kid's own team's card** (Alan's second look: in a tied team match 1st "held up the report card ... for the other team"): the card was chosen by the gold star, and a tie has none. It is now chosen by the kid's own team (`who.teamId`, handed over by the scene), star or no star.
- **Unchanged:** the body, the times, the flight, the landing, the swap, the sounds.
- **My reading of "when they turn it around":** the turn the emote already has (2 s in), so the real card is what is
  seen from then on. If he meant the A+ side shown until the throw, the two faces swap and the card turns in flight.
- **Checked:** the back in Edit on a sheet of the card's shape (the strokes fit the paper, even room all round);
  all four changed scripts compile in Studio. **Not run in Play; a team match still not seen.** Alan looks in his own
  Play ("end: a+"; for teams "mode: team DM" first).

## On a duel's roof (2027-01-01)
There is no match report card to throw, so the sheet is the red-pen A+ and smiley on both sides and lands in the middle of the screen
([decision](../../decisions/2027-01-01-the-duel-ending-hits.md)). Seen in stills in Edit, not in Play.

## Files
- `src/client/emotes/APlus.luau`: the card (its real front, its red-pen back), its flight, the swap, the camera jolt, the sound times.
- `src/client/RoundEnd.luau`: the real report card; keeps the hidden level bar ready for the copy.
- `tools/emote_cuts/a-plus.lua`: the body cut, `CUTS.APlus`.
- `assets/animations/emotes/a-plus.rbxm`: the baked clip.
- `assets/audio/emotes/a-plus-flap.ogg`, `assets/audio/emotes/a-plus-slap.ogg`: the two sounds.
