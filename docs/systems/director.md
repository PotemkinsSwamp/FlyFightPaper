# Director (marketing replays)

## What the player sees
Nothing: a Studio-only tool for marketing clips ([creative plan](../plan/MARKETING-CREATIVE-PLAN.md)). It records a
real match, then replays it exactly with the game's own planes, skins, trails, shots, hits, shreds and crumples, and
films the replay with a scripted camera and no screen writing.

## Where it stands (2026-12-14)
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
- **The camera** follows a shot list on the replay's clock; each entry is a hard cut. Kinds: `chase` (behind),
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

## Fast-cut shorts (2026-12-14, Alan's second ruling)
The flowing shorts were "very slow paced"; Alan wants film-dogfight pace
([decision](../decisions/2026-12-14-clips-fast-paced-action.md)): a cut about every second, planes big in frame,
real maneuvers, a clear reversal, the fold.
- **Maneuvers in a staged take:** a path step `{ move = "barrel_roll" }` flies one of the bots' own moves
  (BotService's break turn, snake, barrel roll, split-S, wingover) or `pull_up`, `half_loop`, `loop`; `segs` gives
  the segments by hand (seconds, which way the lift pulls, how hard, spin); `side = -1` mirrors, `scale` stretches.
  A `to` step may add `spin` and `rolls` (an aileron roll on the way). The plane's wings follow the pull, as a
  player's do, so it rolls right over and flies inverted. The stage report gives each step's end time and place.
- **`scout(name)`:** a dry run of a plan's camera with no picture: four times a second, each plane's size and place
  in the tall frame, whether something hides it, how near the scenery is. A plane's box at w 30 shows at about a
  fifth of the frame's width. Use it to catch hidden and off-frame planes; judge walls on a filmed sheet.
- **Tall frame lessons:** a level camera behind a plane sits inside its trail (thick trails hide the plane and
  everything ahead); two planes 50 studs apart never fit side by side; what works is close (15 to 30 studs) on one
  plane, ahead of and above a victim looking back at its hunter (long lens, `fov` 60), high above and behind
  looking down (both planes up the frame), and a still camera the planes rip past.
- **Smoothness is measured in the game** (frames a second while the replay runs), not by counting repeated frames
  in the recording: a still camera's frames count as repeats. Studio must be the front window: behind another
  window it draws 15 frames a second. Picture and sound are filmed in two passes (the replay is the same every run).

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
