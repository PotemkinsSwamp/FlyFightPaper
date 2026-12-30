# Flight

## What the player sees
You point the mouse where you want to go and the plane flies itself there, banking into turns. On a phone or tablet the left thumb pushes a steering stick instead and the right thumb holds Fire, 2 and Boost ([touch plan](../plan/TOUCH-PLAN.md)). Takeoff from your desk is automatic. Flying burns **Lift** (your paper plane's staying-up power); when it runs out you glide down but can still steer. Upward fans refill Lift and push you up; speed bolts and boost make you faster.

## Where it stands (2026-10-18)
**A plane left upside down rights itself (Alan 2026-12-22, built 2026-12-23; flown by script in Studio, he sets the feel in FFP Test).** Upside down for half a second,
even while steered, and the aim rolls level (200 degrees a second); the nose never moves. A loop is left alone: one pull or push that began right side up and goes on, pauses under half a
second forgiven. Tipped sideways stays. `FlightRules.upright`, `flight.upright_*` in `config/gameplay.json`; off with Settings > Screen > "Stay upright" ([plan](../plan/HITS-AND-UPRIGHT-PLAN.md), section 2).
Works and approved in play. A scrape knocks the nose and aim away from the surface and wobbles the plane (2026-10-18,
waits on Alan's feel check; rule in [damage and deaths](damage-and-deaths.md)). Boost now pushes along the nose even with no Lift. **The shake: found and fixed 2026-12-13.** Roblox's Adaptive physics (the place's PhysicsSteppingMethod was Default, which is Adaptive) steps slow, simple assemblies at 60 a second and fast ones at 240; at any frame rate under 60 a frame shows one 60 Hz step and the next two, so a slow plane (Toilet Roll, Cardboard, any plane flying slowly) moves short, long, short on screen and the chase camera, aimed at it, wobbles too. Measured in Alan's own flight (Phantom at 57-72 studs/s, 38 fps): the plane's per-frame movement off by about 60% every frame, the view wobbling 0.84 studs; with **Workspace.PhysicsSteppingMethod = Fixed** (240 a second for everything): off by 8%, wobble 0.18 studs (47 fps). The setting cannot be set by a script, only in Studio's Properties (or the place file: both Rojo project files carry it). Alan: "it looks smoother for sure but it still wobbles"; holding still the plane sits on its target (0.0 deg off), so what is left is a small hitch when a frame holds 4 of the 240 steps instead of 5, and the plane trailing the aim by up to 15 deg while steering; he called it "subtle enough where we can move on". The 12-plane frame check passed with it ([performance](performance.md)). Not yet: the place save. Earlier notes, kept: Toilet Roll body jitter (Alan 2026-11-14: in a match the whole plane shakes back and forth; only that body; not reproduced yet). Ruled out in Studio Play 2026-11-14 (scripted flights, chasing bots and side-to-side steps): the turning motor overshooting (the two big bodies are ~6x harder to turn and hit its 1e6 torque cap, but the nose followed its target with no back-and-forth), health dipping (the camera shakes on every drop; none), crash shapes bigger than the drawn plane (exact, same as the look), the drive pushing off-centre. Next: a read-only recorder while Alan flies it.
Fixed 2026-11-18: a 0-second frame (Studio) made every takeoff's speed infinite, so all planes taking off were deleted
and the flight loop then errored every frame; FlightService and BotService now skip such frames
([lesson](../workshop/lessons.md#scripted-play-tests-2026-11-16-the-skins-and-trails-check)).
Touch (2026-10-23): steering stick and Fire/2/Boost buttons built, not yet tried in the phone simulator or on a phone.
**Brake and phone speed matching (2026-10-29, Alan's pick from [phone aim options](../plan/PHONE-AIM-OPTIONS.md)):
built for testing, not yet felt by Alan.** PC: hold Space, "BRAKE" under the view. Phones: a BRAKE button (above Boost), and close
behind an enemy the speed eases down to its speed, "SPEED MATCH" under the view (Settings > Speed match, on by
default; Alan tried it on his phone 2026-10-29 and keeps it). Braking while speed matching doesn't stack: the
brake's speed wins. The paper-flaps look on the plane comes after Alan likes the feel.
**The drift (built 2026-12-24, not published, softened the same night after his first try, "a little too strong"; [his words](../decisions/2026-12-24-hits-drift-and-the-mended-plane.md)).** Hold the brake and turn hard while the plane still has its speed: the nose whips round up to 1.5 times as fast while the plane slides on the old way; as the speed is spent it fades to the brake as it was (1.15 times). Worked out for the starter: a quarter turn in 0.62 s (0.52 in the first try, 0.68 with
the old brake, 0.78 without), a half turn in 1.43 s (1.33, 1.5 and 1.68). Nothing tells players. Bots don't use it. `Rules.drift`; `brake_drift_turn_factor`, `brake_drift_response` and `brake_drift_full_deg` in `config/gameplay.json`.
**Moving the phone buttons (2026-10-30, [controls plan](../plan/CONTROLS-PLAN.md) part 1): checked in Studio
Play 2026-10-30 (phone view). Alan's phone try 2026-11-04: Save kept the layout on his account (read from the live save 2026-11-05) but the buttons showed in the game's spots. Fixed: one tight saved button going home knocked the others home; Alan confirmed on his phone 2026-11-05.** Settings > Phone buttons > Move: drag FIRE, 2, BOOST and
BRAKE anywhere on the right half (the left half is the stick's), clear of each other and the top bar; a button in a bad
spot is drawn on top with a red disc and slides back to its last good spot when let go; Save, Reset, Cancel. Saved as
shares of the screen (`touchLayout`); lesson frames follow a moved button. Studio Play uses a throwaway profile, so
"still there after rejoining" can only be checked in the published game.

## Rules
- **The camera is the calm one (2026-12-24, [decision](../decisions/2026-12-24-calm-camera-for-everybody.md); built, not published):** no shake, the horizon stays level while the plane banks on screen, and the plane is seen from 1.35 times as far (`ChaseView`).
  Settings > Screen > **Crazy Camera Flight** (off; the attribute `LegacyCamera` from `Options`, saved as `legacyCamera`) brings back the old one with its loops and rolls. Bots see through the same view.
  **Faster than cruise, the view widens (72 to 84 degrees) and lines of air rush past, for everybody** ([his words](../decisions/2026-12-24-the-speed-effects-come-back.md); `Airstream`, `ChaseView.lens`).
- **Nobody flies steeper than 70 degrees** (`flight.pitch_limit_deg`, 80 before), people and bots alike.
- **Cheat checks (2026-10-17 audit):** the server compares each human plane's position and turn every 0.25 s and
  snaps it back if it moved too far; a booster's extra speed only counts while it fires; 6 snaps in a row (1.5 s)
  lose the plane like leaving the room. Every step, a jump faster than 2.5x cruise (+40) since the last position the
  server saw change runs that check at once, so a teleport and back inside 0.25 s is caught.
*Moved word for word from the old rulebook (GAME_SPEC.md, version 1.0). Starting tuning, not tested balance.*

Primary mouse points the desired nose direction (the plane steers at the spot on the aim circle's line at the nose dot's range, so the dot settles on the circle even though the camera sits above and behind; Alan 2026-10-21); automatic banking shows turns. Automatic forward speed
uses derived stats. The weapon type in the lowest-numbered filled mount is primary: LMB or gamepad ButtonR2.
The other type is secondary: RMB or gamepad ButtonL2. These gamepad bindings cover firing. Every mount of a
type uses the same button. Either type can occupy either button, including erasers and pencils. Both buttons
fire independently and can be held together; automatic guns keep firing while a semiautomatic gun on the
other button fires once per click. Shift boosts if equipped; Escape opens overlay. GUI actions consume
pointer input and must not fire weapons. Use a center dead zone,
configurable sensitivity, and bounded look steering so crosshair/camera feedback does not produce runaway spin.
No manual yaw/roll requirement. Camera follows behind/above with collision correction and restrained shake.
Provide sensitivity, volume, reduced camera shake, and quality options from the main menu.

Use the same bounded movement step for humans and bots. Pitch limit is 70 degrees; no realistic stall
minigame. Minimum forward flight prevents hovering except the explicit landing state. Apply acceleration/
turn smoothing rather than instant orientation changes. Use fixed simulation time with bounded catch-up;
never let a low frame rate increase speed, recharge, damage, or elapsed-paid time. Local predicted rendering
must reconcile to authoritative state without accepting impossible client poses.

Lift drains one second per ordinary flight second from a loadout-dependent maximum. At zero, maintain
steering but reduce forward speed to 70% and enforce a descending component (initially 12 studs/s).
Fans can rescue before impact; no fixed time-to-death is promised. An upward fan adds 15 seconds of Lift for every
second you stay in its gust (clamped to maximum, every pass, no reuse timer) and pushes you up at 30 studs/s. Horizontal fan benefit is 1.15× for 2.5 seconds; refresh rather
than multiply overlapping copies. Fans do not refill optional boost. Boost drains its separate seconds while
held and augments speed by the equipped module; clamp stacked environmental speed to a safe validated limit.

- **Your keys (PC; [controls plan](../plan/CONTROLS-PLAN.md) part 2, built and checked in Studio Play 2026-11-05):** Boost, Brake and
  Got it can be changed in Settings > Controls; saved as `keys`, rules in `KeyBinds`. Names below are the game's keys.
- **Brake (Space, PC; Alan 2026-10-29):** while held (and not boosting) the plane flies at `brake_speed_factor` of
  its speed and turns `brake_turn_factor` tighter; the server drains Lift `brake_lift_drain_factor` times as fast
  (attribute `Braking`), so it can't be held all match. Speed changes ease at `speed_ease_per_s`.
- **Speed pickups:** each adds speed for a few seconds and `boost_seconds` of Boost, up to a full tank (Alan 2026-11-06);
  a plane with no booster gets only the speed.
- **Speed match (phones; `SpeedMatch`):** it follows only a plane you are really tailing: within `pick_range_studs`
  and `pick_cone_deg` of your nose, flying within `same_way_deg` of your heading (a plane crossing in front or coming
  head-on never counts; the nearest such plane is picked). It keeps that plane while it stays within
  `keep_range_studs`/`keep_cone_deg` (another plane passing in front can't steal it) and lets go `lost_seconds` after
  losing it, or at once when it folds. Your speed eases to the enemy's, a little faster while further back than
  `follow_studs` (so you close in), never faster than your own speed nor below `floor_factor`, which is low enough for the fastest
  plane to sit behind the slowest; a pickup's and a dive's speed count ([2026-12-23](../decisions/2026-12-23-your-own-day-launch-at-once.md)). Boost cancels it. No
  extra Lift cost (it only works while tailing). Off: Settings > Speed match (phones only).

**Help near walls (built 2026-12-26, in the public game since 2515, 2026-12-27; new players still crash 0.58 times a minute of flying, [numbers](../plan/REAL-OPPONENTS-PLAN.md)):** 1.5 s before a wall, the ceiling, the floor or a building the plane turns itself away
(`FlightRules.steerClear`; numbers: `flight.wall_help` in `config/gameplay.json`). It follows the aim help: full for a new player, nothing at half help and below. Not near
your own hangar. In the hidden PC copy a new player's plane with nobody steering flew 96 s without a crash; at half help it crashed 6 times in 94 s. Its feel in real hands is not checked.
**Smoother stick, on trial:** the Dev menu's "Stick: next feel" goes through three curves (`TouchControls`, FFP Test only) for Alan's thumb on a phone.

## Code
| File | What it does |
|---|---|
| `src/client/FlightController.luau` | Mouse-aim steering on your screen (and the touch stick's turning). Holds the mouse from LAUNCH until a second after a fold (`FlightRules.holdsMouse`) and renews that hold all through a flight, because Windows drops it without a word ([why](../playtests/2026-12-21-the-mouse-leaves-the-game.md)) |
| `src/client/TouchControls.luau` | Phones and tablets: the floating steering stick (left half), Fire / 2 / Boost / Brake buttons, drawn as peel stickers with a tinted crayon fill rising inside (Alan 2026-10-28, `assets/ui/touch/`, concept `ui-concepts/touch-buttons-c.png`); only while flying on a touch screen (and in a lesson's read pause); turns off Roblox's own walk stick and jump button |
| `src/client/Overlay.luau` | "A menu or pop-up is over the game" (`OverlayOpen`): on until the last screen using it has closed; frees the mouse and holds the guns ([why](../decisions/2026-12-24-shorter-matches-and-the-cursor.md)) |
| `src/client/MouseFence.luau` | Keeps a free pointer inside the window during a match or a lesson ([why](../playtests/2026-12-21-the-mouse-leaves-the-game.md)) |
| `src/client/ChaseCamera.luau` | Chase camera (its view's numbers are `src/shared/ChaseView.luau`'s, shared with the bots' eyes): with the mouse it turns with the hand (`FlightController.state.mouseAim`, [decision](../decisions/2026-12-21-the-mouse-aim-turns-the-camera.md)), on phones it follows softly; speed zoom, shake, stays in the room; draws the airstream's lines on the player's own screen. Looking around the hangar was built and scrapped the same day (Alan 2026-12-18, [decision](../decisions/2026-12-18-hangar-you-can-look-around.md): it made the plane hard to flick and everything fits in the still view; it may come back). **The desk camera** (Alan's yes 2026-12-18, Astra's pick in the real hangar): while parked the lens is 77 degrees and 22.8 studs behind the plane (72 and 24 in flight), widened on screens narrower than 16:9 so a tablet sees the same width; the launch throw starts from it (`Camera.VIEW`). |
| `src/shared/Airstream.luau` | The airstream's numbers (Alan 2026-12-07, [the booster decision](../decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)): wind lines at the screen's edges while the plane is faster than its build, where each starts and is by its age, how many by the speed, and that letting go of the boost ends them. Sizes and counts OK'd by Alan on the film |
| `tests/unit/Airstream.spec.luau` | No line starts over the plane, each only moves outward on the screen, lines only while faster than the build and more with speed, gone a third of a second after, and at once when the boost is let go |
| `src/server/FlightService.luau` | Server side of every plane: spawn at desk, takeoff, fans, speed pickups, death and landing hooks; puts a plane that jumps or turns too fast back where it last flew properly ("Your plane wobbled and got straightened out") and records why (`putBack`, 2026-12-19) |
| `src/shared/FlightRules.luau` | Lift drain and flight limits |
| `src/shared/TouchLayout.luau` | Phones: where a moved button may go and where saved buttons land on any screen (tests: `tests/unit/TouchLayout.spec.luau`) |
| `src/shared/KeyBinds.luau` | PC: the keys a player can change, swapping and the save check (tests: `tests/unit/KeyBinds.spec.luau`) |
| `src/shared/SpeedMatch.luau` | Phones: which enemy you are tailing and the share of speed that matches it (tests: `tests/unit/SpeedMatch.spec.luau`) |
| `src/client/SpeedPickups.luau` | Spinning speed-bolt markers |
| `src/client/FanSpin.luau, src/client/FanWind.luau` | Fan blades turning and wind swirls |

## Tuning numbers
`config/gameplay.json`: `flight` (speeds, turning, Lift, autopilot; mouse: `aim_degrees_per_pixel` for a slow hand, up to `aim_fast_factor` times that between `aim_slow_px_s` and `aim_fast_px_s`, `aim_lead_max_deg` how far the aim may get ahead of the nose, `aim_circle_give_deg` how far the circle may leave its place; touch stick: `touch_stick_deg_per_s` full-push turn rate, `touch_stick_curve` gentleness of small pushes, `touch_stick_radius` share of the screen's short side), `world.fans`, `world.speed_pickups`.

## Related
- [Mouse-aim flying](../decisions/2026-10-07-mouse-aim-controls.md)
- [Takeoff is automatic](../decisions/2026-10-13-automatic-takeoff.md)
- [Fans refill continuously](../decisions/2026-10-13-fans-refill-continuously.md)
- [Desks and service](desks-and-service.md)
- [Planes and hangar (speed, turn and Lift per build)](planes-and-hangar.md)
- [Playtest 2026-10-13](../playtests/2026-10-13.md)
- [Milestones](../plan/MILESTONES.md)
- [Glossary](../GLOSSARY.md)

Back to [HOME](../HOME.md)
