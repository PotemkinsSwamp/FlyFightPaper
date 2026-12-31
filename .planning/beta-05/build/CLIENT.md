# The 0.5 modes on the player's screen: what every helper needs

Read `AGENTS.md`, `docs/systems/day-modes.md`, your mode's bullets in `docs/plan/COME-BACK-TOMORROW-PLAN.md` ("How it looks") and your pictures in `.planning/beta-05/`
(open them, they are approved: match them). Load `.claude/skills/design-theory/SKILL.md` before any 2D screen.

## What the server sends (src/server/DayModes.luau, src/shared/*Rules.luau `snapshot`)
RemoteEvent `ReplicatedStorage.FlyFightPaper.DayView`: a table when something changed, `nil` when no special mode is on. ONE client module listens and shares it:
`src/client/DayState.luau` (exists): `DayState.view` (latest table or nil), `DayState.changed` (BindableEvent), `DayState.me` (own id as string),
`DayState.left(at)` (seconds until a server time, never below 0), `DayState.plane(id)` (that plane's model or nil), `DayState.name(id)`. Never connect to the remote yourself.
All times are server times (`workspace:GetServerTimeNow()`). `view.over` = true once it is decided. By `view.mode`:
- GRAB: `endsAt, red, blue, balls = { {id, team="red"|"blue" (the fallen plane's team), fell=id, x,y,z, endsAt} }, teams={[id]=colour}, strings={[id]=0..5}, points`
- INK: `phase ROUND|PAUSE|OVER, round 1..2, endsAt, inky={ids}, clean=count, outlined={ids}, order={ids}, points`
- HOMEWORK: `state MIDDLE|CARRIED|DROPPED, carrier=id, team=colour of the carrier, at={x,y,z} or nil while carried, red, blue (hand-ins), endsAt, overtime, backAt, desks={red={x,y,z},blue={x,y,z}}`
- GOLD: `leader=id, score, gold={ids}, bellAt, points={[id]=step 1..15}`
- LAST: `phase FIGHT|SHOWN|BREAK|OVER, round 1..3, left (planes flying), flying={ids}, stepAt (next change of the lights), light={x,z} (where it ends), startedAt, points`;
  the lit circle is computed on the client from `startedAt`: `LastPlaneRules.lightAt(seconds since startedAt, light, room)` -> { x, z, radius } (radius 0: all dark)
Marks on a plane's model in `workspace.Planes` (attributes, nil when off): `Inky`, `Strung` (1..5), `Homework`, `Gold`, `Outlined`; also `Team` ("team:1" red, "team:2" blue, "" none),
`State` ("FLYING", "DESK", "TAKEOFF", "LANDING", "DESTROYED"). The model's `Root` part is its body, about 8 x 1 x 10 studs, nose along -Z. A model is replaced at every new life.

## House rules for code
- Client only, Luau, tabs, short comments saying why. A module returns a table with `start()`. The main session calls it; don't touch Bootstrap or any file you weren't given.
- Everything you make is Anchored or welded with Massless, CanCollide/CanTouch/CanQuery = false, CastShadow = false. Nothing you make may ever stop a shot or a plane.
- **Costs nothing on other days:** no loop, no instance while `DayState.view` is nil or another mode is on; clean up everything when it ends. Loops in ONE RunService connection.
- **Slow phones:** `require(script.Parent.LightMode)` says whether low mode is on (look how others use it); then a plainer version (fewer pieces, updated every second frame).
  No per-frame string building, no instance creation per frame: make once, move, reuse.
- No new uploads. Pictures that don't exist yet are named under `UIAssets.day` (`src/first/UIAssets.luau`, the main session fills the ids): use `UIAssets.day.<name>` and make the
  thing still understandable if the id is "" . Use game pieces that exist (PaperUI, TornPaper, UIAssets) for everything else.
- Words are short and plain, for teens and adults too. Words sit fully inside their paper. Never colour alone: a shape or word goes with it.
- No unit tests for looks; pure helper functions with a decision in them get a spec in `tests/unit/`. Don't run the test runner, Studio or git. Run `python tools/check_code.py`: 0 NEW.
- Report shortly: files, functions, what must be called where, what you were unsure of. No code in the report.
