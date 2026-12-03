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
  their own kid** (Alan 2026-12-02: a tester said so; read from the code, not yet seen in Play): at the desk the chase
  camera sits 24 studs behind the plane and 6 up (`ChaseCamera`), inside the hangar's back, looking down the runway;
  the kid sits about 70 studs behind it, so always behind the camera. The throw is the fix: it starts over the kid's
  shoulder.
- Decorations have CanQuery off: raycasts miss them; measure from part sizes or pictures.

## Shot card (my timings; full version, about 1.5 s to the release)
The kid's feeling: eager to fly. Quick, confident, a little showy.

| Time | The kid | The plane | The camera |
|---|---|---|---|
| 0 to 0.3 | Sits up, hands on the desk either side of the hangar; the hangar's back swings open | In the hangar, nose to the runway | Low over the kid's right shoulder |
| 0.3 to 0.7 | Leans forward and down, right hand into the open back | | |
| 0.7 to 0.9 | Pinches the plane under the wings, slides it back out | In the hand | |
| 0.9 to 1.3 | Sits up tall, plane beside the right ear, nose forward, elbow back; a short hold at the top | | |
| 1.3 to 1.5 | Throws forward and a little up, over the hangar, down the runway | Leaves the hand at about 1.45 | Leaves the kid with the plane, riding behind it |
| 1.5 to 1.9 | Follow-through: arm out, pointing after the plane, leaning forward | Flying | Then you fly |

A click or tap skips it at any point; Settings can turn it off.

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
the desk. The tunnel is drawn as a whole cylinder, which doesn't matter for the arm. Next: turn it into an animation.

## Method 3: hand-made with reach-for-the-target joints
Key poses from the shot card; the right hand is placed on the plane (in the hangar, then by the ear, then at the
release) and the arm's two joints are solved to reach it, so the grip holds on any body. Not started.

## Comparing
Each clip on three avatar bodies (bot outfits: the shortest, the tallest and a middle one) at DeskNorth3, the same
camera, side by side; a reviewer's pass, then Alan.

Back to [HOME](../HOME.md)
