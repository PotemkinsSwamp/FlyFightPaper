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
  `cut`, `log` (every fold with its second), `heroes`, `check` (the replayed planes' gap to the recording, in studs).

## Code
| File | What it does |
|---|---|
| `src/client/Director.luau` | The recorder, the replay and the director camera (Studio only) |

Also touched: `CombatEffects` (its `replay` door; live messages ignored while `DevReplaying`), `PlaneDeaths` (a plane
put away dies off screen), `DevTools` (the Director rows), `Bootstrap` (starts it).

## Related
[Marketing creative plan](../plan/MARKETING-CREATIVE-PLAN.md) · [Bots](bots.md) · [Damage and deaths](damage-and-deaths.md)

Back to [HOME](../HOME.md)
