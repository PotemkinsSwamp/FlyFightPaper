# Director (marketing replays)

## What the player sees
Nothing: a Studio-only tool for marketing clips ([creative plan](../plan/MARKETING-CREATIVE-PLAN.md)). It records a
real match, then replays it exactly with the game's own planes, skins, trails, shots, hits, shreds and crumples, and
films the replay with a scripted camera and no screen writing.

## Where it stands (2026-12-16)
**Four clips are finished** (Reversal, 21.5 seconds, the same day as the last two; each clip's film without music is in `clips/clean-film`)**:** Team fight (the edit pass, 2026-12-15), [Outnumbered](../plan/CLIP-SCRIPTS.md#1-outnumbered-47-seconds)
(one unbroken 47-second flight) and Street Race (16.5 seconds), both tall and landscape, both final 2026-12-16. The way that worked: plan and check the whole
flight outside Studio, film it in stretches, lay it on the song, tune the sound by measuring. How it began:

Built 2026-12-14 on Alan's go ("Yes, build it"): recorder, replay and director camera. **First Play test passed
(2026-12-14, main place, muted, not saved):** an Ace bots match recorded (50 s, 12 planes, 14 folds logged); the
replay's planes sat **exactly** on the recording (gap 0.000 studs at the second they were placed); skins, trails and
paper shreds played on the replay planes; every camera kind cut as written; no screen writing (the game's screens are
switched off every frame; a first version that switched them off once let them back). Not yet: framing tuned per
shot, sound in a recording, takes kept across Play sessions. Takes live only for the Play session they were recorded
in. Next: the clip scripts and Alan's first scene ([beats](../plan/MARKETING-CREATIVE-PLAN.md#scripted-scenes-the-bots-act-a-director-camera-films-alans-idea-2026-12-14)).
**Overnight run (2026-12-14):** first clip made and sent to Alan (a triple fold, tall, 19 s) in Claude's test copy.
Added for batch work: the moment finder, screen positions for the tall crop, camera offsets per shot, and screens
moved out of PlayerGui during a replay (switching them off still let the score bar into a few recorded frames).
Studio's `video_capture` gives 2176x800 at about 30 frames a second **with the game's sound** on this PC; it starts
on the hangar screen a few seconds before the replay. The test copies on disk have the town from before the Nov 30
rebuild (the rebuilt town lives only in the online place).

## Rules
- **A take can't be saved to the PC from an online place** (2026-12-27: Roblox refuses a game's calls to this PC, so `save` fails in FFP Test). Film everything
  from a take before Play stops. The match may go on behind the replay: its ending stays out of the picture (`DevReplaying` in `RoundEnd.luau`).
- **Filming switches** (Studio only, cleared after): Root `DevPlainLook` gives everyone the same plain R15 character and stops the bots' paper balls at the winners;
  Root `DevFilm` the chase bots ([bots](bots.md)). On your own side, set workspace `TopPilots` to `{}` or the chalkboard shows player names.
- **What looked fast (page video, 2026-12-27):** the camera 20 studs behind the shooter on the line to its target, 70 to 74 degrees wide, and the replay sped up 1.3 to 1.6
  times. Half a second before a kill the camera glides past the shooter to 30 studs behind the target, so the scraps fill the picture and hide the cut.
- **Recording** notes every plane in `workspace.Planes` 30 times a second (its `Root` position and turn), every
  attribute as it changes (state, skin, trail, build, health), and every combat message the client hears
  (`CombatEvents`, `CombatCosmetics`).
- **Replay** puts the live planes away (they and their messages stay hidden until Play stops: the replay is one-way)
  and builds replay planes in `workspace.Planes` from each plane's recorded build (`LoadoutData`, `Aircraft.build`),
  so the game's own skins (`PlaneLooks`), trails (`PlaneTrails`), deaths (`PlaneDeaths`) and gun motion work on them
  unchanged. Each frame it places every plane between its two recorded samples, applies attribute changes at their
  second, and hands the recorded combat messages to `CombatEffects` with their times moved onto the replay's clock.
  A plane back from a fold, or with a new build, is built again. Replays run at normal speed (shots move by the clock);
  slow motion is done in editing.
- **Dressing:** a replay can give any plane another skin or trail (`dress`), for example the hero in the Dragon.
- **The camera** follows a shot list on the replay's clock; each entry is a hard cut, or a glide when it has
  `blend = seconds` (the camera eases from where the shot before it would be now to the new one). Kinds: `chase` (behind),
  `back` (in front, looking back past the plane at its chaser), `shoulder` (behind and beside, looking at `to`),
  `side`, `pass` (a still camera where the plane will be `lead` seconds later, `side` studs over: it rips past),
  `hold` (a still camera beside where it is), `orbit` (circles that spot), `wide` (high over the room, or `from`).
  `fov` sets the lens, `smooth` eases instead of locking. No list: a plain chase on the plane with the most folds.
- **Controls:** Dev menu > Director (record / stop, replay following the top pilot, next pilot, the scene's shots,
  stop). From Studio's tools: `PlayerScripts.DirectorControl:Invoke(action, ...)` with `record`, `stop`, `replay`,
  `cut`, `log` (every fold with its second), `heroes`, `check` (the replayed planes' gap to the recording, in studs),
  `find` (`chases`, `combos`, `crashes`, `gaps`, `low`, `fights`: one line per moment with its seconds, best first),
  `where` (a plane's spot at a second), `track` (the last replay's plane on screen, for the crop), `status`,
  `save` / `load` (a take to and from the PC by name, so a code change or a crash doesn't lose it), `put` (a text
  file to the PC). Saving needs `tools/director_files.py` running and the test copy's HttpEnabled.
  Return one value per action (a second value does not arrive).
- **A shot's own camera:** `offset` (plane-space studs: right, up, behind) moves a chase/back/shoulder/side camera;
  `ahead` sets how far ahead a chase looks. `shoulder` sits behind the plane on the line from its target (both stay in
  frame; the first version put the camera behind the plane's own tail and lost it on turns). `pair` frames the plane
  and `to` side by side (wide clips). Following cameras stop short of walls instead of going inside them.
- **Filming:** Studio's `video_capture` stops at 30 s and starts about 6 s before the replay, so one capture holds
  about 21 s of replay; longer clips are filmed in pieces split at a camera cut (the replay is exact, so the join
  doesn't show). Studio only draws in front and with the screen awake: `tools/keep_screen_awake.ps1` while filming
  when Alan is away (a sleeping screen also slowed a recording's clock to a crawl).
- **What filmed well (2026-12-14 night, 4 outside reviews):** a fold reads when the camera cuts to a `hold` on the
  plane being folded (a shoulder shot alone shows only far specks); shoulder shots on a big skin need
  `offset = (12, 12, 50)` or the hero fills the frame; skins with big trails (Dragon Embers, Photo Finish, Holo
  Rainbow, Smoke Bomb) are filmed from the front or side, never from behind; `pass` and `hold` can land inside hanging
  props (a tube) and walls, so keep such stretches under a second; a replay started before the last one ends (no
  wait) chains several replays into one capture with no game screens between them (S8); still cameras far from a
  fight get blocked by buildings (no line-of-sight check yet), so wide battle shots aren't possible yet.
- **Editing:** `tools/cut_clip.py` finds the replay's first frame in the recording, crops tall 9:16 around the plane
  (from `track`) or wide 16:9, levels the sound to -16 LUFS, joins pieces (`--join`) and adds the end card
  (`--endcard`: the game's title art fades in low over the last 1.8 s). Slow motion (`--slow`) is off by default:
  blended and motion-estimated in-between frames both left marks on the fast paper shreds (2026-12-14). Clips go to
  `D:\FlyFightPaper-footage\clips\<date>\`, raw recordings to `...\raw\<date>\`.

## Directed shorts (2026-12-14, Alan's redo)
The first clips (automatic replays cut every 2 s) were rejected: "way too choppy", too close, no direction
([decision](../decisions/2026-12-14-clips-redo-directed-shorts.md), [plan](../plan/MARKETING-DIRECTED-SHORTS.md)).
- **Staged takes:** `stage` / `stageFile` write a take from a plan instead of recording a match: each actor (cast
  from a recorded plane kept with `keep`) flies its waypoints by the game's own autopilot; `follow` sits behind
  another actor; `fire` and `fold` write the combat messages; the report lists waypoint times, gaps, anything flown
  through. A staged take is choreography with the game's planes, flight rules and effects, **not a recorded match**.
- **`move` shots:** eased from one framing to another over the shot's length. A framing: `off` (right, up, behind)
  in `space` "heading" (default, level with the plane's direction), "plane", "world" or "line" (over the shoulder,
  on the line from its `look.on` target); or `pos` / `spot` (a still camera, or where an actor will be at a
  second); `look` = { on, ahead, with, mix }; `fov`. `lag` trails the camera, `roll` leans it with the bank.
- **`path` shots:** one unbroken move through several framings (`keys` = time, offset, look-ahead, lens), on a
  smooth curve: what makes a clip read as directed; a whole short can be one `path` shot.
- **What the first directed night taught (2026-12-14):** tall frames are narrow, so a wide lens (`fov` 84) and
  30 to 45 studs behind or beside the plane; keep cameras behind and above inside a street (a side camera is
  squeezed against the buildings) or fly over the roofs; stay on the side away from a following villain; never
  film a big-smoke trail (Dragon Embers) from behind; keep look-ahead under about 10 studs or the plane sinks to
  the frame's edge; hanging planets and rings near the ceiling get in the way above y 370. The camera's aim is
  averaged around the present, not behind it (aiming at where a fast plane was pushed it out of frame).
- **Tall:** `tall = true` lays the camera on its side so the 2560 x 1080 screen holds a real tall picture.
- **Recording:** ffmpeg's `ddagrab` screen capture of the game view at 60 fps (picture) + `video_capture` (sound),
  lined up on the replay's first frame by `tools/cut_short.py`; a 1.5 s lead-in is cut off (a plane is plain white
  until its skin loads). Plans live on the PC as JSON (written by small Python files in
  `D:\FlyFightPaper-footage\shorts\`) and are loaded by name (`stageFile`, `filmFile`).

## Action shorts (2026-12-14, Alan's second and third rulings)
The flowing shorts were "very slow paced"; Alan wants film-dogfight action
([decision](../decisions/2026-12-14-clips-fast-paced-action.md)): real maneuvers, a clear reversal, the fold. The
first try at that, "Reversal" with 14 hard cuts and close cameras, was the right pace but "nauseating"
([decision](../decisions/2026-12-14-clips-smooth-camera-pulled-back.md)): fewer hard cuts, smooth moves, pulled back.

### Camera rules from the references (measured 2026-12-14)
Red Tails (Me 262 intercept), the "Fighter" cobra short and Top Gun: Maverick's last dogfight, outside shots only
(sheets in `D:\FlyFightPaper-footage\references\alan-2026-12-14\study\`):
- **Outside shots almost never cut straight to another outside shot.** A cockpit shot sits between them. The "cut a
  second" rhythm is cockpit, outside, cockpit. We have no cockpit, so our outside camera must change angle by moving.
- **Outside shots are long and wide.** Red Tails: 1 to 10 s, middle about 3.5 s. Maverick: 1 to 4 s, middle about 2 s.
  A plane is a twentieth to a third of the frame's width, and the key shots hold both planes.
- **The speed comes from the planes and the camera's own move**, not the cut: planes cross the frame, fly at the
  camera and rip past it, and the camera pans to follow (the size changes because they come closer).
- **A still or slowly drifting camera is common**; when it moves, it tracks beside or pans. It is off to one side and
  a little above or below, almost never straight behind.
- **A hard cut lands on a steady frame the planes are flying towards** (or after a plane has wiped past the lens).

What we do with it:
- Four to seven camera set-ups in 15 s, joined by glides (`blend`, about a second). At most two or three hard cuts,
  each onto a still camera the planes are coming at.
- Cameras 40 to 100 studs out (a plane's box at w 15 to 35 in the scout), both planes in frame wherever the story is
  about both. Close only when a plane passes a still camera.
- The camera stays on one side of the flight (the planes' left) so they keep crossing the screen the same way.
- A camera that keeps its place in the room (`space = "world"`, or a still `spot`) lets the planes turn under it;
  a camera tied to a plane's heading swings round with every turn, which is the sickening part.
- Measure the camera while a take replays: turn rate stays under about 120 degrees a second (a fly-by pan may reach
  190), and a spike in the thousands is a hard cut.
- A camera high above a plane gets `through = true` on its shot: without it the camera snaps down to the monorail
  beam whenever the plane flies under it (the keep-out-of-buildings rule).
- A glide must finish before its plane goes straight up: a camera tied to a plane's heading flips sides when the
  plane passes vertical, and the glide shows the jump.
- The chase camera sits over the hunter's back (above it, its flame trail behind the camera): from further back the
  hunter and its trail fill the frame and the plane ahead is a speck.
- Changing how closely one plane follows another moves everything that plane does afterwards: stage again and read
  the path report before filming (a tighter follow put the hunter through a monorail post).
- A far, long-lens camera hears little: guns are quiet from there. Check the loudness per half second after the cut.
- Before a take, replay a few seconds once and cut: on a cold replay the planes can stay invisible (only their
  trails) for the first six seconds. A Play that has run for hours loses frames; restart it before the finals.
- Looking down on the town from above hides the planes in the busy colours; level or from below puts them against
  the plain walls and ceiling. From straight above, over roads, works too (the whole wing shape shows).
- No music (Alan adds it in his own tool); the game's sound effects stay.

### Weapons and looks in a staged fight (Alan's fourth ruling, 2026-12-14)
Alan's [ruling](../decisions/2026-12-14-clips-real-weapons-plain-paper.md): real weapon use, kills by weapon from a
distance, plain paper planes, each short in three looks.

- **Each weapon at its real rate** (numbers in `config/catalog.json`): pellets as a stream, ten a second, in bursts;
  a heavy shot (crayon, pencil) as one shot (`from` and `to` a hundredth apart).
- **Staged shots used to hang in the air** where they were fired (the "stream of crayons under the plane"): the
  stage sent a zero `fan` with every shot, which broke the drawing of a shot in flight. Fixed 2026-12-14: no `fan`.
  After any change to how shots are drawn, measure a staged shot's speed in Play before filming.
- A dodged heavy shot is aimed a dozen studs to the side the lead is leaving (`miss`); the stage aims at where the
  target will really be, so without `miss` it always lands.
- The stage knows the pencil's speed and aims a slow shot at where a fleeing target will be; `skin = ""` or `trail = ""` on an actor means none, whatever the cast wore.
- **Cast actors from a bot, never from the player's own recorded plane:** the game treats such an actor as the
  player's (the screen darkens near the ceiling, the plane is hidden from a camera behind it).
- **Plain paper look:** a plane with no skin is tinted red on the left and blue on the right by the tint
  (`SurfaceAppearance.Color`) on its paper texture; the part's own colour does nothing. While filming, set that tint
  to white on the `paper` pieces and hide the sticker pieces, every frame. Nothing in the game changes.
- The plane behind sits 50 to 60 studs back. The kill is filmed from behind the firing plane's shoulder: the shots
  go out, the scraps come off, the plane ahead tears apart, the camera's plane flies through.
- A thick trail (Glitch Pixels) fills a camera that sits behind its own plane: rare skins fly without trails.
- **At their real size shots do not show on a phone-size clip** (a pellet is 0.6 studs and crosses the gap in two
  frames; the pencil is 0.9 studs wide). The filming script draws them bigger, on film only: pellets three times,
  their tracer four times as wide and nearly solid, the pencil four times. Tell Alan whenever a clip does this.
- The pencil is fired from about 85 studs back: nearer, its flight is under six frames.
- **Guns and kills are heard in a film** (fixed 2026-12-14; before that every staged fight was close to silent and
  this page wrongly blamed the game). The game plays another plane's gun within 250 studs of the camera and a kill
  within 450, from the match's messages; the replay drew those messages but never handed them to the sound code.
  Now `CombatEffects.replay` also calls `Audio.replay`, and while a film runs the live match under it is not heard.
- A skinned plane can fail to draw for seconds in one take and be fine in the next: count the frames in which the
  lead's model is missing while filming, and look at the middle of every take, not only its ends.
- Probe for a clear stretch before staging a kill (rays in sixteen directions from the spot): due east along
  z 374 from the pencil-case bridge is clear for 600 studs; south of z 560 the rug ends under the desks.

- **Guided eraser and slowed misses (2026-12-15):** `weapon = "eraser"` chases its target by the game's own homing rules.
  It loses a target more than 30 degrees off its nose, so fire it from no higher than about 45 studs up at 185 back; it
  is only faster than a plane for its first 250 studs. `loses` is the second the chalk cloud hides the target. A heavy shot with `track` and no `hit` is
  a miss that slows with the film: at real speed a crayon is on screen for a tenth of a second.
- **A dodge the viewer can follow (Alan, 2026-12-15):** keep the shot until the missile has gone past. Hang the camera on
  a plane that flies dead straight (the shooter), so it does not turn away with the dodge; pull up 0.65 s after the
  eraser gets within about 60 studs, and slow that second 2.4 times. The stage report's "nearest N studs" is the check
  (14 read well).
- **Studio's own recorder** (the Studio tool's video capture) sees only the game, never the desktop, so it is safe while
  Alan uses the PC. It stops at 30 s and often draws 15 pictures a second: film at 40% speed and speed it back up.
- **A plane's guns can hang loose under it** in the first take after Play starts (the skin had not finished loading).
  Film once, throw it away, film again; enlarge a plane in every take to check.
- **Mythical skins fire their own shot, whatever the gun:** the Dragon's pencil is a fireball, the UFO's eraser a green
  ring. A script that needs a visible pencil needs another skin.
- **The chalk cloud in a film:** stamp `CloudAt` and `CloudUntil` on `workspace.Arena.ChalkEraser` on the client at
  the take's second; set `CloudUntil` to 0 after. **The train** runs on the server clock: start the film when
  `MonorailRules.headAt(now + the kill's take second)` reaches the spot (a lap is 74 s).
- A camera on world offsets (`space = "world"`) stays steady behind a weaving plane; on the plane's own heading it
  swings with every turn. Hanging paper chains push a camera forward unless the shot says `through = true`.

- **Maneuvers in a staged take:** a path step `{ move = "barrel_roll" }` flies one of the bots' own moves
  (BotService's break turn, snake, barrel roll, split-S, wingover) or `pull_up`, `half_loop`, `loop`; `segs` gives
  the segments by hand (seconds, which way the lift pulls, how hard, spin); `side = -1` mirrors, `scale` stretches.
  A `to` step may add `spin` and `rolls` (an aileron roll on the way). The plane's wings follow the pull, as a
  player's do, so it rolls right over and flies inverted. The stage report gives each step's end time and place.
- **`scout(name)`:** a dry run of a plan's camera with no picture: four times a second, each plane's size and place
  in the tall frame, whether something hides it, how near the scenery is, glides included. A plane's box at w 30
  shows at about a fifth of the frame's width. Use it to catch hidden and off-frame planes; judge walls on a filmed sheet.
- **Tall frame lessons:** a level camera behind a plane sits inside its trail (thick trails hide the plane and
  everything ahead); two planes 50 studs apart never fit side by side, so a pair goes up the frame or on a slant
  (behind, to the left and above); a still camera the planes rip past works; cameras 15 to 30 studs out are too
  close (Alan, 2026-12-14).
- **Smoothness is measured in the game** (frames a second while the replay runs), not by counting repeated frames
  in the recording: a still camera's frames count as repeats. Studio must be the front window: behind another
  window it draws 15 frames a second. Picture and sound are filmed in two passes (the replay is the same every run).

### Longer fights with several planes (Alan's fifth ruling, 2026-12-14)
[Decision](../decisions/2026-12-14-clips-rare-skins-cheering-room-longer-fights.md): rare skins are the keepers, the
room watches and cheers, clips get longer with more planes. Furball (25 s): one plane, three fights in a row (a chase
down the street, a pull-up over the bridge onto the hunter's tail, a climb to a head-on pass and a last chase to the
desks), with two more pairs crossing its nose, one chasing the other with its guns going.
- **The room cheers:** the filming script sets `DevRoomWatch` to the lead's name before the take and fires
  `DevRoomMove` = "pump" at each kill's second ([desks](desks-and-service.md)). End on the kid: after the last kill the
  lead's path is aimed at the head of the kid at the desk and the camera stays on its tail, zooming in, so the cheer
  fills the picture. A still camera there loses the plane in a second and leaves the kid at the edge.
- **Extra planes need their own clear lane.** A pair that only crosses is cheap (one flies a line, the other follows
  38 studs behind and fires), but the town is tight: probe the lane with a sphere cast (radius 8) from Studio before
  staging, several candidates in one call. A pair must cross 40 to 50 studs ahead of the lead to pass through the
  picture; crossing right over the lead shows as a wing at the top edge.
- **A camera aimed between two planes loses the near one** when the far one is hundreds of studs away and higher: the
  aim point moves a fixed share of that distance. Look at the lead alone until the other plane is close; it flies
  into the picture by itself.
- **Clear old trail pieces at the start of a take.** Between takes the room's ordinary bots fly again, with their
  trails; the pieces freeze in the air when a film starts (ribbons and squares hanging in the street). The filming
  script moves every child of `workspace.Trails` far below the room in the take's first half second.
- **Pellets fired past the camera** fill the lens at film size: a hunter behind the camera misses to the side away
  from it.
- **Studio's capture stops by itself at 30 seconds.** A take over about 22 s does not fit if the film starts a tool
  call after the capture (about 6 s late). Start the film first with a delay (`task.delay(2.5, ...)` in one call),
  start the capture in the same batch, wait 29 s, stop. If the sound's start still cannot be found, give it by hand:
  `--sound-start T` (`A0=T` for `finish2.sh`).
- **The chalk eraser can fog a take.** The live match runs under the film; when its chalk cloud goes off where the
  camera flies, the room turns white. The filming script sets `CloudUntil` to 0 on its own copy of
  `workspace.Arena.ChalkEraser` before and during the take.
- **Skins not drawn:** a take filmed right after its plan is staged can show no planes at all. Run the whole plan
  once, cut, then film.

### Planes apart, never in a line (Alan's sixth ruling, 2026-12-14)
[His words and what was measured](../decisions/2026-12-14-clips-no-lines-no-clipping.md). For every staged fight:
- Never three or more planes one behind another. A chaser sits to one side and at another height and weaves on its
  own; `follow` with no `side` and `up` copies the leader's path and reads as a train.
- The stage report's **TOO CLOSE** line must be empty before filming: it lists every pair of planes that comes within
  40 studs of each other while both fly (`apart` in the plan changes the 40), with the nearest distance and when.
- Two followers of one leader need different `side` values well apart: near their place a follower aims at the
  leader itself, so two close ones end on the same spot.
- No head-on runs of one group through another.
- A plane that belongs to one part of a short only can leave: `leave` (stage seconds) on the actor; the film takes it
  away there. A plane that joins later waits from the start, crawling out of the picture (skins need the lead-in).
- A tall picture is `fov` degrees from top to bottom (the Director narrows the lens for a camera on its side), so it
  is narrow: half its width at d studs is tan(fov/2) x 9/16 x d, about 18 degrees each side at `fov` 62. Planes that
  must share a tall picture are stacked in height, not spread sideways. The dry run's numbers are right (100 = edge).
- A camera never glides from behind a plane to in front of it in a straight line (it passes through the plane): go
  round the side with a `path`. Through a half-circle turn, a camera that stays behind the plane whips the whole room
  round, and one that stops where it was leaves the plane tiny: put a still camera (`pos`) at the middle of the
  turn, a little above, and the plane goes round it close, top side to it; then glide back onto the tail.
- `look = { pos = point }` aims a still camera at a fixed point in the room (the kid at the desk).
- A plane is only big near the camera. For a still camera on the kid at the desk the planes come past the camera
  close (25-30 studs) and along its line of sight, then pull up in front of him; a plane that loops straight back
  comes down the next one's lane, so the first one climbs away to the side.
- The live match keeps running behind a film: after a few minutes of Play its scraps and trails drift into the
  picture. Film soon after starting Play; if a sheet shows stray scraps, restart Play and film again.
- **Trailer (2026-12-14, version 3; Alan's verdict open).** Cut with Alan's fan-edit tool, clipAF (`D:\FanEdit\studio`, run as
  `node D:/FanEdit/studio/packages/cli/dist/cli.js <command>`; its guides are in its `skills/` folder). The edit is one
  HTML file written by `shorts/trailer.py` in the footage folder (`TALL=1` for the phone cut) into the `trailer` and
  `trailer-tall` projects there; `lint`, `render --quality delivery --fps 60` (about a minute), then `audio` on the
  render for loudness. What Alan ruled out on version 1 ("that looks and sounds horrible"):
  - short pieces of the fights shown out of order ("it feels like you cut parts out and we were jumping time"): a
    trailer is whole fights, each one unbroken stretch that runs into its kill, played one after another, changing on
    the music's bar lines;
  - the game's own music ("not action-packed"), added whooshes, riser and bass hit, and "everything at once": action
    music under the game's own gun and kill sounds, nothing else added.
  - music "not timed well" (version 2): the track's own final chord carries the last kill's bang and the title pops a
    moment after, over the ring-out; scenes change where the music changes (its pickup into the loud part, then every
    four bars); the next scene's sound comes in a quarter second early while the old one fades, and the picture
    dissolves ([his words](../decisions/2026-12-14-clips-follow-the-plane-two-new-clips.md)). Find the track's hits
    with a fine loudness scan (ffmpeg to raw samples, 20-50 ms windows); the tool's bar lines were half a second off.
  The four keeper clips were filmed over the same street, bridge, river and desk, so each scene is trimmed to a part
  the others do not show (my reviewer's finding); a better trailer needs fights filmed in other parts of the room.
  Music: Kevin MacLeod, "Volatile Reaction" (incompetech.com, CC BY 4.0): the credit line in
  `clips\trailer\MUSIC-CREDIT.txt` goes wherever the trailer is posted.
- In a clip the kid at the desk cheers once, not on repeat (Alan, 2026-12-14: the repeated fist pump "looks very weird").
- **The jittery plane (Alan, 2026-12-14) was the follower's flying, not the recording.** `follow` switched between two
  aiming rules 12 studs from its place, so a plane sitting behind another twitched in roll: on Team rush 60 of 360
  frames in the follow stretch had a jump in turn rate over 1.5 degrees (measured from the replayed plane's `Root`
  each frame at 60 fps). It now steers for one point 60 studs ahead of its place: 0 of 84 frames. The screen
  recording still repeats about 5% of frames (the game draws 59.7 a second on a 60 Hz screen); that is not what he
  saw, and it is left alone.
- Team rush (`shorts/teamrush.py`) is the worked example of all of this: six planes, lanes of their own, the camera
  at the middle of a half-circle turn, one circle round the plane for a kill behind it, one cut to the kid.

### Tall and landscape (Alan, 2026-12-14: Roblox shows videos in landscape)
Every short is cut both ways: tall (1080x1920, phones) and landscape (1920x1080). Same flying, same sound recording,
two picture takes: `filmFile(name, true)` films tall (camera on its side), `filmFile(name, false)` landscape, cut with
`cut_short.py --wide` (`WIDE=1` for `finish2.sh`). The landscape take has its own camera settings, made by the plan
library when a plan is written with `WIDE=1` (the plan is saved as `name-wide`):
- With the tall frame's lens a landscape picture shows the planes at half the size. The lens closes in: to 0.75 for
  a camera within 50 studs of its plane, to 0.58 for a far or still one.
- A camera behind a plane rides lower (0.6 of its height; 0.4 when it is under 30 studs behind, or the near plane
  drops out of the bottom) and 1.4 times further to the side, where a wide picture has its room.
- A shot can name its own height (`wup`): the last shot, flying at the kid at the desk, sits higher (1.2), or the
  plane covers his face.
- The dry run (`scout`) measures the tall frame only: judge a landscape take on a filmed sheet.
- Record the sound in a landscape take (camera upright), so left and right are right.
- Find a song's drop and bar lines in its bass (under 120 Hz, quarter beats), not in its loudness: loudness put Smash It's drop one
  beat late, and the kill landed beside it (Reversal, 2026-12-16). A drop needs quiet right before it; a climb straight into it
  does not read as one (Alan heard it at once). Bright gun sounds (bands, tacks) are judged above 2 kHz: 6 dB under the song there.
- Look at the last second of a still ending card: the edit tool took a small scrap leaving the picture for a repeated frame and held
  the one before it, so a torn corner stayed to the end (fixed in `edit_pass.py`, 2026-12-16).
- The kid's cheer uses a random arm each time: film the stretch again until it is the one the camera sees.
- A paper puff is real pieces in the game: some 440 scraps in the plane's own colours, moved on the take's clock and pushed
  aside by the plane that flies through (Street Race, 2026-12-16). Hide the folded plane once, not every frame: set again
  every frame, Roblox's drawing falls behind and another plane's body stays standing while its guns fly on.

### A flight longer than the recorder (2026-12-16)
Studio's recorder stops after 30 seconds, and a 47 s clip filmed at half speed runs 93. The whole flight is planned as one
take; it is then played once per stretch, at half speed only inside that stretch, and one stretch is recorded each time. The
stretches meet on the same picture of the same flight (found by comparing pictures), so nothing has to be hidden. Files in the
footage folder's `shorts/`: `outnumbered_one.py` (plan and stretches), `sim.py` and `check_one.py` (fly it outside Studio:
walls, distances, beats, what the camera sees), `one_edit.py` (joins and song). Learned on the way:
- **Film every stretch in the same Play.** The desk kids and the shadows differ from one Play to the next and show at a join.
- **Look at a strip of every hit.** The numbers were right while the red plane flew through the train and burst at its tail.
- **The test mute moves every new sound into its own silent group**; a sound take has to put its sounds back in `World`.
- **Start the recorder in the same batch as the film**, and check the PC is free: other programs' test runs halve the frame rate.
- **Check the landscape framing of every stretch before filming** (`WIDE=1 python check_one.py cam -v`): a landscape picture is
  short, so a camera aimed between two planes loses the upper one. Aim nearer the hero (`wlook`), keep both inside 80 of 100.
- **Below about 50 frames a second, wait:** at 47 to 49 the half-speed film stuttered; at 57 and up it did not.
- The first stretch also has a white moment while Studio loads, so the cut can start too early and a piece of the flight goes missing
  at the join (2026-12-16, about 0.8 s). Trim that recording first, and compare the pictures on both sides of every join.
### How loud the game is in an edited clip (2026-12-16)
[Alan's ruling](../decisions/2026-12-16-clip-folds-sound-like-paper.md): weapons well under the song, a fold is a paper puff.
Measured on Outnumbered with `shorts/mixcheck.py` (it takes the song out of the finished clip again): guns and launches 12 to
21 dB under the song, the planet's explosion 4 under, a fold 2 to 4 under. **Measure above 2 kHz too**, where paper crackles:
a crinkle 9 dB under the song overall was still 6 to 8 over it there, and Alan heard it "over the music"; now level or under.
`puff.py` makes the folds, four different ones; it is laid on the finished clip's own clock (`over` in `edit_pass.py`), so speeding the
footage up or down never bends it.
### One unbroken take: slow motion and riding a shot (Alan, 2026-12-14)
[His direction](../decisions/2026-12-14-clips-follow-the-plane-two-new-clips.md): stay with the main plane, no hard
"click" change, the camera goes with the pencil and comes back. What the Director has for it:
- **Slow motion:** a plan's `slow` list (`lib.slow(from, to, rate, ease)` in clip seconds). The take's own clock is
  slowed, so planes, shots, scraps' start and the camera slow together. `filmFile` returns the film's real running
  time; `clock` (the door's `"clock"`) gives the take second now, so a filming script times cheers by the take, not by
  the wall clock.
- **Tracks:** a `fire` line with `hit` and `track = "name"` writes the shot's flight (launch to hit) into the take as
  a track. A camera shot can sit `on` a track like on a plane, and while the take plays the Director moves the game's
  own shot along the track every frame (the game's "update" message), so the pencil the camera rides is the real one
  and slows with the take. The stage report prints `name: fired, hits, flies N studs`: put the hit time back into the
  plan (the fold and the slow motion end there).
- **No cut onto the shot or back:** every shot of the take is a glide (`blend`, `through`). A glide given less time
  than its neighbours' gap becomes a hard cut by accident: check the sheet.
- **A shot's flight is a tenth of a second.** At a rate of 0.06 to 0.1 the camera has about 1.7 s to go round it; the
  ride's camera keys are written as shares of the flight so they survive a change of range.
- **A tall picture needs its own ride:** behind and above the pencil, close to its line; the landscape ride swings out
  to the side.
- **Recording a take with slow motion:** the film's start is found as the scene change that has the film's real
  running time after it (`cut_short.py --real`, `REAL=` for `finish2.sh` and `look.sh`): a game screen that appears
  before the film fooled the old finder. Record 40 s and have the filming script wait 1.5 s before `filmFile`
  (tool calls arrive late by a varying amount).
- **Look at what the recorder caught before cutting.** The screen recorder films whatever window is in front: when
  Alan was at the PC in another Studio window, a clean-looking take was a recording of his game.
- **The film's start is marked with a white flash.** The filming script shows a white screen for six frames just
  before `filmFile`; `cut_short.py` cuts from the end of that flash and only falls back to scene changes when a
  recording has none. A take whose last shot is still has no scene change at its end, which fooled the older finder.
- **Studio must be the front window for a clean take, and stay there.** Behind another window it draws 15 frames a
  second. `rec3.sh` with `MINIDLE=3` keeps it in front (15 never fires: the keeper's own nudge resets the idle
  clock). While Alan is at the PC, rehearse with Studio's own video capture: 15 frames a second, but the framing,
  timing and stage report are true; the clean takes wait until the PC is free.
- **A paper plane seen from straight ahead is a thin line.** An opening camera sits ahead of AND above its plane
  and looks back down at the skin.
- **Bots in the room leave trails across the film.** A match is running behind the staged planes, and its bots'
  trail pieces (lines of coloured squares) cross the picture. The filming script moves every piece in
  `workspace.Trails` out of sight on each frame for the whole film; staged planes wear no trail.
- **A second on a sheet is the least a kill needs.** A camera that leaves a tenth of a second after a hit shows no
  burst: stay half a second. A victim 100 studs ahead reads on a long lens from well behind the shooter (60 studs
  back, lens 40), not on a wide lens from its shoulder.
- **The pencil's hit is silent in a staged take** (the game plays the pencil's bang at launch and the kill sound of a
  distant plane very quietly): the filming script plays the game's own explosion recording once at the hit second.
- **Loading new Director code without Rojo:** the main place has no live sync. Stop Play, replace the text in the
  module's `Source` in Edit with `execute_luau` (check it with `loadstring` first), start Play. Nothing is saved.
- **My reviewer's faults on the first cut, fixed before Alan saw it:** the plane behind us was too small to read (a
  long lens from far ahead, held a second: both planes large); after the loop the plane ahead was a speck (it weaves
  slower, we fire from 62 studs, the camera sits closer over our shoulder); in landscape the kid's raised paws were
  under the frame (camera further back, aimed lower); our plane crossed his face (camera further left).
- **My second reviewer's faults, fixed before Alan saw it:** a quarter-second camera whip at the pencil's launch
  read as a hard cut (the ride's keys respaced: the swing takes 0.6 s); the plane ahead was out of the picture
  through the loop (the loop shot starts wider and aims between the two planes).
`shorts/looppencil.py` is the worked example.

### A team fight in one take (Alan, 2026-12-14)

Ten planes, seven kills, one unbroken camera (`shorts/teamfight.py`, 20 s with the title). What made it readable:

- **Ten skins need a longer run-up.** With the usual 1.5 s lead-in the main plane was still bare paper in the first
  quarter second. `lib.py` reads `LEAD` from the environment; the team fight is written and cut with `LEAD=2.5`
  (`SKIP=2.5` for `look2.sh` and `finish2.sh`, and the filming script's last argument).
- **Five planes 50 studs apart cannot all be large in one picture.** The opening starts large on the main plane
  (from ahead and above) and draws back until the team is in frame; the eye then knows what the small shapes are.
  A team comes in as a loose group stepped up towards the back (`z0`, `y0`), then fans out to its lanes.
- **Lenses for a pair of planes are given as the angle from side to side.** `lib.py` lenses are written for the
  tall picture's long side: a tall 40 is only 23 degrees across, so two planes side by side that the landscape
  picture holds fall off both edges of the tall one. `fa()` in `teamfight.py` takes the side-to-side angle and
  writes the right lens for each format (and a tighter angle for the tall picture where its planes still fit).
- **First kills from behind an enemy.** After the opening the camera flies on backwards through the oncoming team
  and settles 62 studs behind one of its planes on a long lens: that plane shoots down the plane ahead of it, then
  is itself shot from the front and bursts at the lens. Seen from the side against a wall the same kills were specks.
  A gun only fires inside about 26 degrees of its nose, so head-on kills happen at 100 studs or more.
- **A chaser sits on the far side from the camera.** A plane that follows its target with `side=` on the camera's
  side flies through the lens on its way in.
- **One kill at a time.** Leave about a second between two kills in the same patch of sky (measure when the first
  wreck has left the picture), or the two clouds of paper read as one.
- **The live match changes under a long filming session.** Its control zone (800 red and blue squares in
  `workspace.ControlZone`) appeared mid-session and drifted through two takes. Hide it once on the client with
  `LocalTransparencyModifier = 1` (plus `DescendantAdded`); re-hiding 800 parts every frame cost 24 frames a second.
  Look at the first sheet of every new take for anything that was not there before.
- **Measure before recording.** A pass that plays the film and prints where each plane is on screen (inside the
  16:9 cut or not, and its share of the width) at chosen seconds answers framing questions in 25 s, with no
  recording and no sheet. Ten time points a pass; more times out the Studio link.
- **The ending Alan turned down (2026-12-15):** the camera swung round the winner's side 24 studs out onto a spot on
  the plane's own path and the picture faded to paper colour under the title. Too close, and no real transition.

### The ending and the end card (Alan, 2026-12-15)
[His rulings](../decisions/2026-12-15-clip-ending-and-end-card.md). Status: in the Team fight clip, tall and
landscape; Alan: "Yes, keep it" (`clips\keep\team-fight*.mp4`).
- **Rough drafts first:** a new beat is filmed alone (one or two planes, a simple camera, Studio's own
  `video_capture`, which works while the PC is in use) and sent for his yes before the full take. The drafts' plans
  are `shorts/ending.py` and `shorts/pencil.py`.
- **The ending take:** a still camera (`pos`, aimed at a fixed `look.pos`) at the south-west edge of town,
  (-420, 345, 520), looks back across the streets at the bell tower. The winner comes down the lens's line at 70 studs
  a second, tips down 112 studs out, is 26 studs under the line 70 studs out (out of the bottom of the picture), then
  a hand-written pull (`segs`, roll 90 = lift straight up, 0.9 s) and a steep climb bring it back up close to the
  lens, belly to us, and out of the top. His notes that set this: "more of a dip", the spot must "show off the city",
  and the plane coming in must not be "a speck".
- **The lens opens while the plane is out of sight:** a long lens (30) while it comes at us, so it is 28 to 45% of
  the tall picture's width, easing out to the city lens (48) over 1.1 s from the moment it tips down.
- **Getting the winner onto the lens's line:** it has to arrive from the bell tower's side. After its kill on the
  west side it turns east along the tower's south face (z 140) and makes one right-hand turn onto the line. A
  waypoint inside a plane's turning circle (46 studs at 105 studs a second) is never reached: the plane circles it.
- **The last kill is off the line and low** (60 studs to the lens's right): a wreck on the line falls through the
  ending's picture for two seconds, beside the plane.
- **From the last burst to the ending camera:** the pencil's ride goes on round the burst (the pencil's track stays
  where it hit: keys after the hit are offsets from that spot) to in front of it, looking back at the winner coming
  through the scraps, then draws back to the still spot. A pan from the burst to the winner is half a turn of empty
  classroom.
- **The end card rides the belly** (`shorts/endcard_belly.py IN OUT START STILL HOLD`, run on the cut clip, tall or
  landscape): from START the camera is still and from STILL seconds later the lens is too (read both off the
  picture's frame-to-frame change at the sides). The plane is the largest thing that differs from the still
  background; the emblem sits on it at 0.8 of its width while it rises, lets go at mid-picture (or when the nose
  leaves the top of a landscape picture), settles on a damped spring and grows to full size over 0.4 s while the game
  behind blurs and dims; the last frame is held. In landscape the emblem is as tall as the picture allows. No upload
  and no in-game picture is needed.
- **The emblem** (`.planning/endcard/`): every piece is drawn alone by Codex on see-through sheets
  (`sheets/sheet-1..7.png`: the concept plus 3x close-ups as references, "each item alone and complete, transparent
  background, no shadows"), cut apart by `cut_sheets.py` into `pieces/`, and laid back to front by
  `build_emblem.py` with a soft shadow that falls only on the pieces under it. Positions are written for the left
  half in the concept's pixels; every piece gets its mirrored twin, red swapped for blue. The title is the game's
  own `title.png`; the top planes are the game's own `plane.png`; the bottom planes are the same plane redrawn in red
  and blue paper and turned half round, so all four fly straight out from the logo. Output: `emblem.png`
  (1080 x 1920, see-through).
- **What the picture tool cannot do:** asked for a paper plane seen from straight above, it draws a flat diamond
  (Alan: "paper lips") every time; a plane is drawn at the real plane's three-quarter angle and only turned. A piece
  the sheet shows already mirrored (the blue half of a burst) is turned back before it is used as a twin.
- **The pencil shot** (his "you've just frozen everything"): fired from 160 to 220 studs (it used to be 90), slowed
  about 3.5 times (it used to be 10), the target breaking into a hard climbing turn as the pencil leaves
  (`segs`, 2 s, roll 125 to 150). A target its shooter is not following can break 0.3 s early; one being followed
  cannot (the follower flies on a spot behind it, and that spot swings its nose off the target). The camera rides straight behind and a little above the pencil with its
  lens on the target (`look` on the shot), so the pencil stays in the bottom of the picture pointing at a plane that
  is banking away. From 350 studs the target is a speck for half the flight.
- **Filming facts found on the way:** a plan's file name needs its `.json` (`stageFile("ending.json")`); a cast must
  be loaded and kept first (`load` a recorded take, `keep`); the front-window helper must be given the Studio
  window's own process id (Studio restarted = a new id, and the helper then raises the wrong window: 15 frames a
  second). A take whose tail is a still picture can stop early: the card is held in the edit.
- **The sound take:** its own Play, started without `DevMute`, and the filming script holds the game's `Match` sound
  group (`SoundService.World.Match`) at volume 1 for the take. Since 2026-12-14 the game silences match sounds at
  the main menu, and the Director films from the menu: without this a take records the pencil bangs and nothing
  else. Run the take twice and keep the second: in a fresh Play the first shots are 15 dB quiet while their sounds
  load. Check the cut against an earlier keeper's levels, half second by half second, before sending.
- **A chase round a corner cannot be held by one still camera in a tall picture:** from any one place the two planes
  sit side by side. Stay on the hunter's tail, on the wing away from the quarry, and keep the stretch short (the
  hunter flies it at 1.5 times its speed with a waypoint's `at`).

## The edit pass
Alan (2026-12-15): a finished clip "needs an edit pass ... exciting, cool, action-packed ... music, visual effects
... that whole cinematic pass". A first quick pass (music laid under the finished clip, the same zoom-shake-flash on
every kill, a colour split, a speed-up) he refused: "you kind of just threw some things at a wall". What the research
says works and why: [edit craft research](../research/EDIT-CRAFT-RESEARCH-2026-12-15.md).
**Status: the whole Team fight clip is built and sent 2026-12-15, tall and landscape, 15.3 s (`clips\keep\team-fight-edit.mp4`, `-wide.mp4`, `-phone.mp4`); Alan: "Yes, keep it".** Next clips: [scripts](../plan/CLIP-SCRIPTS.md), waiting for his edits; the order of work and the rules in short are the `clip-craft` skill. The refused first draft's script is gone.

The rules the pass follows (each from the research page):
- **The song leads.** Its section is chosen and its beats measured first; every kill lands on a beat, the biggest
  on the drop (where the full beat crashes in), the end card on the track's own last hit.
- **Kills are synced, not cuts**: the clip stays one unbroken camera.
- **The footage's speed follows the beat**: dull flying is rushed (1.5 to 2.5 times, with motion blur), the two
  pencil rides stay slow (filmed slow in the game, real frames), nothing dull plays at normal speed.
- **Three sizes of hit, never one:** a gun kill gets a small pop (a 3-frame freeze and a small camera turn); a
  pencil kill lands on the music's drop and gets a longer freeze, the drawn cut-paper impact frame for about 0.08 s
  (5 frames at 60 a second: 2 frames was "a flash of nothing", 9 "lingered a little too long", then 6, then 5; the 2 to 3 frame
  rule is for drawn animation at 24 a second; taken out of Outnumbered on 2026-12-16, so ask before using it) and a bigger shake (the music is not turned down or muffled before it: see the decision note); the end card gets the song's last hit.
- **Our own materials, not the dark "phonk" kit:** no full-screen flash, no colour split, no dark corners; one
  bright grade from start to finish. Nothing flashes more than three times a second; no accent longer than 8
  frames; the plane is never hidden.
- A sample of one stretch goes to Alan before the whole clip is built.

How it is made (`shorts/edit_pass.py` in the footage folder; `python edit_pass.py` alone runs its check that every
kill lands on its beat, `python edit_pass.py OUT.mp4` renders the tall clip, `python edit_pass.py OUT.mp4 wide` the landscape one):
- **The spec is a timeline in frames**: `real` pieces (the footage as filmed), `curve` pieces (a rush through given
  output-frame/raw-frame points, its speed easing to real speed where it meets a `real` piece), `hold` pieces
  (hit-stop). Kills are given as raw frames and put on bar lines counted from the start of the edit.
- **Read each kill's frame off a frame-numbered strip of the clip, not off the plan's times:** the clip's kills fell
  0.15 to 0.4 s later than the plan's seconds (the slow-motion ride takes 1.17 s on screen, not 1.0).
- **The music, measured** ("Volatile Reaction"): one beat 0.3869 s (155.07 a minute), the drop at 132.79 s with the
  track's own quarter-second gap before it, the last chord at 159.285 s. Fold the track's high sounds over one beat
  to find the beat; loudness jumps alone gave three different answers.
- **The recorded clips repeat about one frame in four** (the screen capture misses them: 380 of the Team fight
  clip's 1,299 frames are copies). At normal speed nobody sees it; slowed or re-timed it judders. So the tool finds
  the copies and makes every picture from the REAL frames either side of its moment. Check a render for repeated
  frames (frame-to-frame difference under 0.25 at 270 by 480) before anyone sees it.
- **Motion blur and in-between pictures with what is installed:** OpenCV's DIS flow works out how the picture moves
  between two real frames (it left half as much unexplained as Farneback on our footage); in-between pictures are
  drawn along that movement, and a rush averages enough of them that no step is over 3 pixels. A fixed handful shows
  as stepped copies on a fast pan.
- **Where the movement cannot be found, draw nothing in between:** the result is a melted or double picture. The
  tool measures what the movement leaves unexplained: over a quarter of the plain difference = not found, and the
  real frames are shown as they are (a scrap burst is such a place). At real speed the bar is stricter (0.17): the
  melted frames just before the two pencil hits measured 0.18 and 0.20. A picture that barely changes gets no
  in-between either: it only made the held end card flicker soft and sharp.
- **Camera whips are found first, and are not bursts:** a whip is the whole picture sliding at least 7% of its
  width a frame, with the slide explaining the change (OpenCV's `phaseCorrelate` on small frames); pairs between two
  whip pairs are whip too, fewer than three in a row is none. Inside a rush every frame of a whip is drawn as a
  streak along the slide, half the jump to the next picture each way. Judging whips by "movement not found" smeared
  the wrecks after two kills into streaks (a burst changes the whole picture too) and let single sharp frames pop
  through a streak, nine to eleven changes a second.
- **The song is cut, on its own grid:** ten beats of build, the drop, sixteen beats, then its last eight beats, so
  the second pencil hits on the join and the end card is in place on the last hit (70 beats after the drop,
  159.87 s; the bright accent 1.5 beats before it is not the end). The loud part repeats every two beats (each
  two-beat piece is as like one half a bar away as one a bar away), so a join half a bar off is safe. The two pieces
  overlap 12 thousandths of a second.
- **Each piece of the clip's own sound is forced to its picture's exact length** (`apad`, `atrim` after `atempo`):
  `atempo` alone drifted, and after twenty pieces the second pencil's bang came 55 thousandths early.
- **The clip's own sound is evened out and limited by itself** (`acompressor`, then a limiter at 0.4) before it
  meets the music: far gunfire sat 10 to 15 dB under the music, and one limiter over the whole mix pushed the MUSIC
  down 5 to 15 dB under each pencil bang, which is the music cutting out again. The last limiter (0.72) is only a
  safety; the file peaks at -0.3 dB.
- **Landscape uses the tall impact picture turned over its diagonal** (`cv2.transpose`): the pencil then lies at the
  landscape shot's angle, and the burst is not blown up 2.2 times to fill the width.
- **The source is the recording with the end card in it** (`clips\2026-12-15-directed\team-fight.mp4`, tall and
  wide have the same moments on the same frames). The kills at 5.4 and 7.7 s make no sound in the recording itself
  (too far from the camera in the game), and it is silent from its 18.1 s mark on.
- ffmpeg wants `d=0.12`, not `d=.12`.
- **The shake is a small turn** (at most 1.6 degrees, by strength squared, fading in under half a second) and keeps
  running through a hold, so a freeze reads as a hit and not as a dropped frame.
- **Sound follows the picture**; through a hold it keeps running and the next rush takes the difference back. The
  music plays through a pencil ride untouched; the only quiet before the hit is the song's own.
- The drawn impact frames (crayon, chalk, cut paper; made by Codex from the real hit frame) are in
  `.planning/edit-pass/`. Alan picked cut paper (`impact-cutpaper.png`).

### A whole clip in the game's own place (Outnumbered, 2026-12-15)
Scripts in the footage folder's `shorts/`; what is in the clip: [clip scripts](../plan/CLIP-SCRIPTS.md#1-outnumbered-47-seconds).
- **First Fold is a Team Create place: an edit in Edit is saved online by itself.** So nothing is changed there; the
  filming helper (`film_kit.luau`) runs in the Play client and is gone when Play stops.
- **Before filming:** join a match so the twelve kids sit at their desks, then switch the server's `Bootstrap` script
  off in that Play: no report card, winners' circle, votes or bots' chalk clouds over the film (Alan: "tired of seeing
  match things"). `DevMute` must be set BEFORE Play starts; set later, it silences nothing.
- **Frame rate with Studio behind other windows** is a quarter of Studio's Maximum Frame Rate setting (15 at 60, 60
  at 240). Only Alan can change it. Takes are flown at half speed (`RATE=.5`, the ending `.4`) and sped up in the cut.
- **The real eraser, pencil and crayon:** the Studio switch `DevShot="none"` round a shot gives the weapon its own look;
  erasers and crayons that must curve, miss or hit a planet are drawn by the kit on the take's own clock.
- **Anything on real time drifts against a slowed take** (the train, the fallen plane's crumple), so a copy of the
  train and our own crumple run on the take's clock. A dry run shows neither the train nor the drawn shots: tell Alan,
  who watches, or film the real thing.
- **The chalk haze switches on and off in one frame** as the camera crosses the cloud's edge; the kit thins it out on
  the way out and fades the last big puffs, and on the way in the edit spreads the colour jump over half a second (`tints`).
- **Check the plan really changed before filming** (`plans.sh` lists which plans did): two takes were flown with the
  old camera because a command had been refused.
- **A chase needs both planes in the picture.** With the camera on the Dragon alone its fight with the UFO looked like
  one plane flying about. The camera aims between the two, the hunted plane flies about 100 studs ahead (at 180 it is a
  speck on a phone), and where they fly side by side a long lens looks across one at the other.
- **The stage camera's tilt (`roll`) flips in one frame when its plane rolls past upright:** `roll=0` in such a shot.
- **An independent reviewer, then a second look at only the fixed spots,** found what the sheets did not: an eraser
  drawn through the Dragon, a camera inside a ring, a scrap over the game's name (Outnumbered, 2026-12-15).
- **A dodge or a crash is checked by numbers, then by eye:** where the shot is, seen from the Dragon, and its roll at
  that moment (`shared.dodge`); the first "crash" passed 4 studs over the roof and I had called it good.
- **Sound takes** (`sound_plans.sh`, `snd.sh`): the same plans at full speed with the same slow motion, so a sound
  take's seconds are the film's seconds. The game plays the guns; the kit plays the game's own recordings for what it
  draws itself (crayon, eraser, the bangs). The match sounds are turned up five times for it: the guns sat 25 dB under
  the bangs.
- **The edit** (`outnumbered_build.sh`, `outnumbered_edit.py`): the pieces and sound takes become one source, then
  `edit_pass.py` lays it on the song; run without an output name it only checks every hit is on its beat. Its joins
  between takes were whip pans made in the edit; Alan refused them as jump cuts, so `edit_pass.py` now refuses to render
  one, and `route.py` (same folder) checks before filming that the plane can fly from each beat to the next. Hits are read off frame numbers (`strip.py`). Songs differ in loudness (this one is 7 dB
  quieter than the Team fight's): set `music_volume` for each and compare the finished clips.

## Code
| File | What it does |
|---|---|
| `src/client/Director.luau` | The recorder, the replay, the director camera and the moment finder (Studio only) |
| `tools/cut_clip.py` | Cuts a replay recording into a tall or wide clip (crop on the plane, slow motion, sound level) |
| `src/server/DirectorRelay.server.luau` | Studio only: carries the Director's takes and tracks between the client and the PC |
| `src/client/DirectorStage.luau` | Writes a staged take from a plan: actors flown by `FlightRules.autopilot` along waypoints, their shots, hits and folds as match messages |
| `tools/cut_short.py` | Cuts a directed short from the 60 fps screen recording (picture) and Studio's recording (sound); turns a sideways-filmed tall short upright |
| `tools/director_files.py` | The PC's side: a local file drop on 127.0.0.1:8766 (`D:\FlyFightPaper-footage\takes`) |

Also touched: `CombatEffects` (its `replay` door; live messages ignored while `DevReplaying`), `PlaneDeaths` (a plane
put away dies off screen), `DevTools` (the Director rows), `Bootstrap` (starts it).

## Related
[Marketing creative plan](../plan/MARKETING-CREATIVE-PLAN.md) · [Bots](bots.md) · [Damage and deaths](damage-and-deaths.md)

Back to [HOME](../HOME.md)
