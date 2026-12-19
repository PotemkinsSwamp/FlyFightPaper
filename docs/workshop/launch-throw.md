# Launch throw

The log of making the launch throw (the kid reaches into the desk hangar's open back, grabs the plane and throws it
down the runway), from the [first three minutes plan](../plan/FIRST-MINUTES-PLAN.md) piece 6. Alan 2026-12-02: it has
to look really good on every avatar, so three ways of making it are tried side by side first (the bake-off); the
final build is done on Fable 5.2.

## The stage (measured in the place, 2026-12-02)
- Desk `Workspace.Arena.DeskNorth3`: top at y 108, 330 x 210 studs. The `desk-hangar` (half a paper cylinder with
  ribs, the desk's number on top) sits at the desk's back edge, right in front of the `school-chair`: 110 wide,
  50 tall, 70 deep. Its back (the chair's side) is closed today; the runway runs from its front to the landing ring
  past the desk's front edge.
- The plane is small next to it: 8 x 7 studs before its body's visual scale (about 2.2), so about 18 long.
- **Every pilot's kid already sits in their chair** (`AvatarService:assign` on every spawn, players and bots: the
  avatar scaled to 140 studs standing, seated by Roblox's sit pose, hips on the seat). I first wrote that no kid sits
  there: wrong, I had only looked for Roblox's own characters (`CharacterAutoLoads` is off). **Why a player never sees
  their own kid** (Alan 2026-12-02: a tester said so; checked in Play the same day: the kid sat 66 studs behind the desk camera and 30
  above it; pictures `.planning/launch-throw/desk-view-now.jpg`, `kid-behind-the-camera.jpg`): at the desk the chase
  camera sits 24 studs behind the plane and 6 up (`ChaseCamera`), inside the hangar's back, looking down the runway;
  the kid sits about 70 studs behind it, so always behind the camera. The throw is the fix: it starts over the kid's
  shoulder.
- Decorations have CanQuery off: raycasts miss them; measure from part sizes or pictures.

## What makes a hit's throw dramatic (Alan's recording, 2026-12-02)
Alan showed Throw Food for Animals' throw (his own Studio-free recording, 25 s; frames read at 15 a second) and
called our first reference video "very soft". What theirs does, beat by beat; a reference for the drama, not a look
to copy:
- **The camera does most of it.** From the over-the-shoulder aim view it cuts to low and close in front of the
  character, wide lens, the body filling the screen; it swings round them during the wind-up; at the release it whips
  off after the food with a white streak behind it, then rides behind the food down the course.
- **A big body move:** crouch, twist, throwing arm far back, then a whole-body lunge. About 0.75 s from the cut to
  the release.
- **Then a new point of view:** the landing is seen from the ground, the animal coming in to grab the food, with a
  rising count and a reveal.
- **They swap the body:** the thrower is a plain blocky body still wearing the player's hat and shirt (Alan: "they
  couldn't make that animation work with any model").

## Shot card (Alan's staging, 2026-12-02; full version, about 1.8 s to the release)
Alan: "you see your character reach in, grab it, pull it back, the camera moves behind the shoulder ... your
perspective is the paper airplane ... it's moving as it's being thrown. It throws, and then the camera zooms in and
then you take the perspective of the plane and you're flying." The kid's feeling: power, like a pitcher. My picks,
his to change: the first camera sits inside the hangar looking out at the kid (the plane's own view, as theirs takes
the animal's), and the kid lifts off the seat on the throw.

| Time | What you see (the camera) | The kid | The plane |
|---|---|---|---|
| 0 to 0.4 | Swings round inside the hangar to face its back as it flips open: the kid's face looms in the opening. Low, wide lens | Leans in, eyes on the plane | In the hangar |
| 0.4 to 0.8 | The kid's hand shoots in at you and grabs; a small shake | Lunges, hand deep in, pinches it | Grabbed |
| 0.8 to 1.3 | Carried with the plane: yanked back out and up to just behind the throwing shoulder; the plane in front of you, the runway ahead | Pulls it far back past the ear, elbow high, body twisted, leaning back | In the hand, nose to the runway |
| 1.3 to 1.6 | A held beat, slowly pushing in | Coiled at the top | |
| 1.6 to 1.8 | Rushes forward with the plane, speed streaks | Explodes forward, lifts off the seat, arm whips over; lets go at about 1.75 | Leaves the hand |
| 1.8 to 2.3 | Zooms in behind the plane into the chase view | Follow-through, pointing after it, at the edge of the picture | You fly |

A click or tap skips it at any point; Settings can turn it off. Bodies: Alan is open to a swap like theirs if odd
bodies break it, but on 2026-11-21 he ruled out a plain body on the winners' stand ("people won't see their character
model", [decision](../decisions/2026-11-21-plane-stays-in-the-hand.md)). So the bake-off tries both: the player's own
body, and a plain one wearing their head, hair, hats and clothes; he picks.

## Method 1: Roblox's own generator (2026-12-02)
`generate_animation` (the Studio link) with Alan's own words ("reach in and grab it, kind of move down ... pick it
up and then launch it, throw it"; the tool takes the user's words as they are). **It uploads the clip to the account
by itself** (`rbxassetid://121282415931551`, private; I didn't know it would). Result: 18 s on its own standing test
figure (Roblox's new jointed rig, no Motor6Ds), a long crouch with both hands low, then both hands up; no one-handed
reach into anything and no overhand throw. Weak as it stands; a fair try gives it the shot card's words (Alan's OK
to use them as the prompt). **Second try, the shot card's steps** (uploaded too: `rbxassetid://139372844524671`,
private): 24 s; read from its hand and head positions, not yet watched: it sits nearly still for about 15 s, then
leans forward with the right hand out (the reach) and lifts the right arm high and forward near 22 s. No pinch, no
hold by the ear, no snap. Both clips kept at `ServerStorage.RBX_ASSISTANT_ANIMGEN` (and its test figure at
`Workspace.Rig`) until the bake-off ends; delete both before any place save.

## Method 2: from a reference video (prompt for Alan's Gemini run)
> One continuous 12-second shot, fixed camera, no cuts. A simple smooth grey mannequin child sits on a small school
> chair at a plain light-wood school desk. The camera is level with the child's shoulders, from the child's right side
> and a little in front, so the whole child, chair and desk are in frame with space above the head. Plain light-grey
> background, soft even light. On the desk, right in front of the child, lies a white paper tunnel shaped like half a
> cylinder lying on its side, about one and a half times as wide as the child's shoulders and as tall as the child's
> forearm is long; its open end faces the child. Inside it sits a small white folded paper airplane, about two-thirds
> as long as the child's forearm, nose pointing away from the child. Hard rules: only the child's right hand touches
> the plane; the left hand stays flat on the desk the whole time; the plane stays the same folded paper airplane and
> never changes shape; the child stays seated. 0 to 2 s: sits upright, eager, hands resting on the desk either side
> of the tunnel, looking at the plane. 2 to 4 s: leans forward and a little down and reaches the right hand into the
> open end of the tunnel. 4 to 5 s: pinches the plane's body under the wings and slides it back out toward the chest.
> 5 to 6.5 s: sits up tall and raises the plane beside the right ear, nose forward, elbow back, a short pause at the
> top. 6.5 to 7 s: throws it forward and a little up, over the top of the tunnel, with a quick snap of the arm.
> 7 to 9 s: follow-through: the right arm stays stretched forward, pointing after the plane, the body leaning
> forward; the plane glides away out of frame. 9 to 12 s: holds the pointing pose, then sits back. The feeling:
> eager and excited to fly: quick, confident, a little showy.

**Result** (Gemini API, `tools/gemini_video.py`, 360p, about $0.28): `.planning/launch-throw/gemini-1.mp4`. A good
reference: it reaches into the tunnel's open end at 3-5 s, pinches and slides the plane out, holds it by the right ear
(5.5-6.5 s, longer than the card), throws at about 6.5-7 s and points after it to about 9.5 s; the left hand stays on
the desk. The tunnel is drawn as a whole cylinder, which doesn't matter for the arm. **Alan: too soft; it has to
be dramatic** (above). Not used.

**Second round (waiting on Alan's go; 360p, about 35 cents each).** Two videos: one with the moving camera, so Alan
can judge the drama before anything is built, and one with a fixed camera for the body, to build from.

*A. The camera (15 s):*
> One continuous 15-second cinematic shot, no cuts; the camera moves. A simple smooth grey mannequin child sits on a
> small school chair at a plain light-wood school desk in a big bright classroom. On the desk, right in front of the
> child, lies a white paper tunnel shaped like half a cylinder lying on its side, about one and a half times as wide as
> the child's shoulders and as tall as the child's forearm is long, open at both ends; one open end faces the child.
> Inside it sits a small white folded paper airplane, about two-thirds as long as the child's forearm, nose pointing
> away from the child. Hard rules: only the child's right hand touches the plane; the plane stays the same folded
> paper airplane and never changes shape; the child stays at the desk. 0 to 3 s: the camera sits low inside the
> tunnel beside the plane, wide lens, looking back out through the open end at the child; the child leans in, face
> filling the opening, eager. 3 to 4.5 s: the child's right hand shoots into the tunnel straight at the camera and
> pinches the plane under the wings; a small camera shake on the grab. 4.5 to 7.5 s: the camera is carried with the
> plane: yanked back out of the tunnel and swung up and round to just behind and above the child's right shoulder, so
> the plane sits in the lower front of the picture and the long desk stretches ahead; the child pulls the plane far
> back past the right ear, elbow high, torso twisted, leaning back, coiled like a baseball pitcher. 7.5 to 9 s: a held
> beat at the top, the camera slowly pushing in, tense. 9 to 10 s: the throw: the child explodes forward, lifting off
> the seat, the whole upper body lunging over the desk, the right arm whipping over the top; the camera rushes forward
> with the plane as it leaves the hand, white speed streaks at the edges of the picture. 10 to 15 s: the camera closes
> in right behind the gliding plane and follows it as it soars off the front of the desk and across the classroom;
> behind it, the child's arm stretched out, pointing after it, slides out of the picture. The feeling: dramatic,
> explosive, powerful: a big wind-up and a mighty throw.

*B. The body (15 s; the camera as the first video's, fixed):*
> One continuous 15-second shot, fixed camera, no cuts. [The first video's set, camera, tunnel and plane, word for
> word.] Hard rules: only the child's right hand touches the plane; the plane stays the same folded paper airplane and
> never changes shape. 0 to 2 s: sits upright, eager, hands on the desk either side of the tunnel, looking at the
> plane. 2 to 3.5 s: lunges forward and down and drives the right hand deep into the open end of the tunnel.
> 3.5 to 4.5 s: pinches the plane's body under the wings and yanks it back out. 4.5 to 7 s: a big wind-up like a
> baseball pitcher: pulls the plane far back past the right ear, elbow high, torso twisted to the right, leaning back,
> the left arm pointing straight ahead down the desk. 7 to 8.5 s: holds, coiled and tense. 8.5 to 9.3 s: explodes:
> lifts up off the seat, the whole upper body lunging forward over the desk, the right arm whipping over the top and
> releasing the plane forward and a little up, the left arm pulling in. 9.3 to 12 s: big follow-through: leaning far
> over the desk, the right arm stretched far forward, pointing after the plane as it glides out of frame. 12 to 15 s:
> drops back onto the seat, pleased. The feeling: dramatic and powerful, not gentle.

**Second round's results** (Alan's go; $0.70; `.planning/launch-throw/gemini-2a-camera.mp4`, `gemini-2b-body.mp4`):
- *A, the camera:* the drama is there: the face and hand coming at you from inside the tunnel, the over-the-shoulder
  hold, speed streaks on the throw, then riding behind the plane. The props go wrong: from about 5 s the kid holds
  the tunnel, not the plane, and the tunnel flies off with it. Good for judging the camera only; in the game the
  props are ours, so that can't happen.
- *B, the body:* bigger than round one: a real pitcher's wind-up with the left arm pointing ahead (about 4.5-8.5 s).
  The release is still small (no lunge off the seat) and the plane flies off backwards. Filmed from the left side,
  not the right. Usable for the reach and the wind-up, not the throw.

## Method 3: hand-made with reach-for-the-target joints (2026-12-02)
Key poses from the shot card; the right hand is placed on the plane (in the hangar, then by the ear, then at the
release) and the arm's two joints are solved to reach it, so the grip holds on any body. Built as a preview in
Studio's Edit (no Play, no upload, nothing saved): `tools/launch_throw_preview.lua` ([tools](tools.md)), on the real
desk, chair and hangar. Videos (1280x720, real speed and `-half`, plus `side-by-side-half.mp4`):
`.planning/launch-throw/build/` (not in git).
- **How it is built.** The kid is made and seated exactly as `AvatarService` does (140 studs standing, Roblox's sit
  at 0.2 s). The hips and chest are keyed by angles (lean in, twist back, explode forward and up off the seat); each
  arm reaches a target with two joints (the elbow pointed by a pole); the head looks at the plane, then down the
  runway. The plane is held in the real hand from the grab to the release (it never floats where an arm falls
  short). The hangar's back is cut off its mesh in two doors that swing open (an editable copy; the real hangar is
  hidden meanwhile). Speed streaks are thin white lines at the picture's edges on the throw.
- **The grip had to change.** A blocky hand is a 27-stud square plate, bigger than the 17-stud plane: holding the
  tail from behind, the hand hid the whole plane from the over-the-shoulder camera. The hand now holds the plane's
  right side by the tail, fingers pointing in; from behind the hand is edge on and the plane sits between the head
  and the hand.
- **The chair's back is tall** (to y 200, above the kid's head; its front face about 30 studs behind the hips). A
  pitcher's big twist puts the shoulder and hand through it, so the twist is smaller (about 27 degrees) and the hand
  stops beside the ear, in front of it: not "far back past the ear". The over-the-shoulder camera sits inside the
  chair's back: the back is hidden for those frames (a copy of the chair without it is shown); the game would need
  the same.
- **Short arms lunge.** Bodies with short arms (36 studs against the plain body's 45) can't reach the plane from the
  seat: they slide forward and lean in until they do, and their head goes into the hangar's opening. Alan's own dog
  body (23-stud arms) can't reach at all: like the hit game Alan showed, it plays on the plain body wearing his own
  dog head, hats and clothes (Alan, 2026-12-02); its big head makes the scaled body smaller (36-stud arms).
- **Hats and hair sit by their attachments.** A kid built outside the running world never has its accessory welds
  solved, so each hat or hair item still lies where it was made; the first videos took that spot and lost almost all
  of them (every body looked stripped). Each item now sits where its attachment meets the body part's matching one
  (`HatAttachment` to `HatAttachment`), as Roblox fits them. With them back, big hair and ears filled the picture
  where the lens passes the head (the yank, behind the shoulder), so a hat or hair item fades see-through while it
  sits between the lens and the plane or right in front of the lens, as Roblox's own camera fades what blocks it
  (Invisicam); the game would need the same.
- **Numbers per body** (`_G.EMOTE.check()`; the plain body is the same on all three, 45 studs of arm, about 3
  studs into the chair's back at the shoulder pad):

  | Body | Arm | Lean in | Hand to plane at the grab | Hand off its ear spot |
  |---|---|---|---|---|
  | mxya, own (shortest) | 62 | x0.8 | 0 | 0 |
  | sleepyfrog, own (middle) | 36 | x3.2 (slides forward) | 0.7 | 7.9 (stops lower, nearer the shoulder) |
  | itsella, own (tallest) | 36 | x3.05 (slides forward) | 0 | 0.4 |
  | any of them, plain | 45 | x1.1 | 0 | 0 |
  | Alan, plain + dog head | 36 | x1.7 | 0 | 0 |
- **Reviewer's pass** (an independent agent on all six videos, 2026-12-02). Fixed: the grab didn't read (the hand only
  grazed the wing's tip: the fingers now go well over the wing's edge); the yank was four unrelated views in 0.3 s
  (now one move, carried round the plane's left side and up over it, to behind the shoulder); the plane hidden between
  the head and the hand in the held beat (the lens now higher, looking down past the head); a low release slid along
  the hangar's roof (the throw now rises clear of it); faint speed streaks (thicker). Not fixed, for Alan:
  sleepyfrog's big paper back accessory sweeps through the hangar and the picture (on the plain body it doesn't fit
  and floats); a plain body's blocky arm fills a third of the picture at the grab; mxya's own face hides behind the
  opening's top edge; the lift off the seat and the follow-through happen off screen (the camera has gone with the
  plane).

## In the game (2026-12-02, Fable 5.2)
Alan after the last videos: "make the camera stay farther from the head build the animation into the game and i can
test it by playing the game no need to send and render videos anymore"
([decision](../decisions/2026-12-02-launch-throw-in-the-game.md)). Method 3 is the one built; what the player sees
and the code are on the [desks page](../systems/desks-and-service.md). How it differs from the preview:
- **One set of moves, three users.** The poses and the camera are numbers only (`src/shared/LaunchThrowMoves.luau`),
  run by the game (`src/client/LaunchThrow.luau`), by the Edit preview (`tools/launch_throw_preview.lua`, which now
  loads the game's code instead of carrying its own) and by tests. The port gave the preview's own numbers back
  (plain body: reach x1.10, arm 45.1, grab and ear 0, 2.8 studs into the chair's back at the shoulder).
- **A show over the real takeoff, on your screen only.** The server's takeoff is untouched and starts on the click:
  moving the real plane by hand would snap back the moment the server takes it. So the real plane rolls out hidden
  (`LocalTransparencyModifier`, as `PlaneDeaths` hides a dying plane; its safety bubble is switched off by a local
  `InHand` mark) and a copy of its look is held and thrown. After the release the copy flies relative to the real
  plane: the gap along the runway closes in half a second (fast off the hand, about 300 studs a second easing to the
  plane's own speed), height and sideways melt away until the takeoff ends, so it glides down onto the real plane's
  climb through the ring and never drops onto the runway. Measured on a 110-speed plane: 54 studs up over the hangar,
  14 over the desk's front edge, on the real path from 3.0 s. You get the controls when the takeoff ends.
- **The stand-in kid.** Posed part by part as in the preview, so no animation clip and nothing uploaded: a copy of
  your seated kid with its joints taken out, or the plain body made on your own machine from your avatar when your
  arms need more than 1.3 times the plain body's lean to reach (the preview's numbers: plain 1.1, long arms 0.8,
  short-armed bodies 3.0 and more). The chair pose is read off the real kid's joints.
- **The camera keeps clear of the head.** A distance from the head's middle that grows with the head (2.4 times its
  reach plus 8 studs: 55 studs for a plain head); nearer than twice that, the lens is eased outward, never under the
  hangar's floor or into the wall behind (62 studs of room: the wall is 85 behind the seat, the chalkboard about 70).
  The behind-the-shoulder spot itself is further up and back for a bigger head. Only on the throw (1.6 to 1.72 s)
  is it let go: the lens rushes forward over the head, which has dropped out of the picture; kept on, it pushed
  the lens out ahead of the plane.
- **The hangar's doors need three small models.** Cutting a mesh while the game runs needs an experience setting we
  don't use, so the hangar is cut ahead (`tools/art/hangar_doors.py`: the shell without its back, the back's two
  halves; each keeps the hangar's picture spots and, by two pin-point triangles, the whole hangar's box, so the game
  gives it the hangar's own size, place and picture). Uploaded on Alan's yes (model 101974544364990, Approved; each
  piece compared triangle by triangle with the hangar's mesh: same places, picture spots and normals, no turn). If
  they won't load, the hangar hides while the lens is inside it. The chair hides whole while the lens is in its tall
  back.
- **The doors re-cut (2026-12-18).** The first cut sorted each of the back's triangles whole to the side its middle
  was on. The back's two faces are one big triangle each (corner to corner to the top) plus slivers, so the right
  door owned that whole triangle and the left door was slivers ([picture](../../.planning/hangar-chest/doors-cut-wrong.png)):
  the fault Alan saw in the launch. The tool now splits a triangle that lies across the middle and closes each door's
  cut edge with a strip. Checked before the upload by numbers (each half 1,527,962 of the plate's 3,055,925 square
  units, nothing across X = 0) and after it in the editor (one door red, one blue: a straight split from inside and
  outside; swung open, each carries Astra's tapes, brads and pull tab). Only the two doors were uploaded again (model
  89195129073694, Approved, record `upload-recut.json`); the shell is the first upload's.
- **After Alan's first Play** ([playtest](../playtests/2026-12-02-launch-throw-first-play.md)): only the arm goes into
  the hangar (the kid slides forward, turns the right shoulder in and down, hardly leans; the head's front stays at
  the opening); every beat but the throw itself plays about 1.6 times slower (`Moves.clock`: 2.8 s from the click to
  the release); the launch is sent so that the takeoff ends about a second after the release (at 0.4 s for a
  110-speed plane, at once for a slow one, up to 1.5 s for the fastest), so you get the controls up to a second later
  than before.
- **Drama, Alan's picks** (same playtest note): held beats in the pace itself (`PACE` in the moves: the grab, and the
  pull-back's dead stop by the ear), knocks on the lens in real time (off with Reduced shake), sounds fired as the
  real clock passes `Moves.EVENTS`, the music off while `Cutscene` is set (`Audio.luau`), loose sheets and dust at the
  release, and the lens behind the kid until a quarter of a second after the release (`Moves.HOLD`), then the chase
  with the speed streaks. Release at 2.93 s. The sounds are stand-ins from the game's own, waiting for his ear.
- **Alan's avatar:** on 2026-12-02 at about 22:30 his avatar was a plain body with a cap and sunglasses, no dog
  (read from Roblox); the dog case could not be re-checked.
- **Not done:** no sound of its own (the takeoff's sounds play); other players and bots don't see the throw.

## Comparing
Each clip on three avatar bodies (bot outfits: the shortest, the tallest and a middle one) at DeskNorth3, the same
camera, side by side; a reviewer's pass, then Alan.

Back to [HOME](../HOME.md)
