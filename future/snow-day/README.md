# Snow Day | FlightTest vault

[Open the concept book](index.html) or read [Alan's choices](../../docs/decisions/2026-12-14-snow-day.md). Winter scenery, frostbite, heaters and falling ice now run together in a separate local place. [Flight checks](../../docs/playtests/2026-12-14-snow-warmth.md) and [ice placement](../../docs/decisions/2026-12-14-snow-warmth.md).

## Full classroom

Open FlightTest/SnowDay-FlightTest.rbxlx in Studio and enter Play. The original room appears in Edit. The client adds a removable winter finish in Play. Fly over the pond, follow the train, check the windows and pass through the high hoops. The desk centers stay open. Watch for clusters that shake and shed ice. The smaller roof fringes stay still. See [placement rules](../../docs/decisions/2026-12-14-snow-surfaces.md) and [checks](../../docs/playtests/2026-12-14-snow-room.md).

The [denser ground pass](../../docs/playtests/2026-12-14-snow-surfaces.md#fresh-snowfall) fits continuous banks around the walks and extends to the nearby trees and benches.

## Rebuild the standalone trial

From the science-lab checkout run `python -B future/snow-day/build.py` with NumPy, Shapely 2 and triangle. It reads the independent update-one/Vault/trial-classroom.rbxlx generated in the [two-room rehearsal](../science-lab/README.md). It checks key dimensions, builds the independent city, sky and park batches, checks path clearances and writes the client and packed data to FlightTest/SnowStudy.rbxmx and the separate local place. If the latter is open it stages a .building file. Close the trial and rerun to install. No other place is written. Don't promote the test place to production.

winter.py fits the wider finish to the current plan and the measured roof heights in surfaces.npz. It uses the city plan's polygons for the paved routes and water. The original bell and park remain in build.py. Shared pieces use one shape and a list of placements. The window frosting, light flurries and cooler view are visual only.

The height archive is included. No scan is needed for an unchanged city. If roofs move, gather new measurements before rebuilding. survey.py accepts a temporary directory of upward-facing triangles from the room meshes, one .bin per building or prop group. Use the prefix of the part name before the slash. Map object vertices from the actual mesh bounds through the part size and frame before storing the coordinates in the format at the top of survey.py. The survey records the highest surface at each whole stud. Rounded edges, signs and openings still need Play inspection.

SnowStudy.luau is a Studio-only client loader. The packed geometry lives under it as asset data. It compacts one editable mesh at a time before displaying it outside Arena. Its local Only attribute can show a named batch alone for diagnostics. Set to Bare to hide all and clear it for the full layer. Removing SnowStudy hides only the scenery. Use the original rehearsal for a clean room without the rules. For a release use reviewed baked assets and the shared map lifecycle, then check memory and performance on phones.

Only the disposable test copy skips unbaked cosmetic swatches under the replicated asset library to avoid automatic Studio texture pack requests. Meshes use the diffuse image where available. This is a map preview, unsuitable for checking skin finishes. The original classroom is untouched.

## Art direction

The approved [portable heater](Heater.png) is in SnowDay-FlightTest. See the [measurement chart](heater.html) and [Play comparison notes](../../docs/playtests/2026-12-14-heater.md). heater.py builds the appliance offline with Roblox parts. WarmAir.luau turns the front of each copy toward its clear approach between the trees and animates its lamp and tubes. Alan wants a concept before each new prop or building, then an assembly from Roblox parts. The fans and heaters represent actual appliances in the classroom.

Desk observation for the next pass: Alan felt a brief catch in a drift and could not repeat it. The snow is visual only. Eight downward checks hit the original DeskSouth3 surface under the drifts. Consider a small powder spray on a skim, kept separate from the desk's usual impact rules.

Use current Classroom City as the physical layout. The FlightTest references in the gallery came from the local classroom copy. The generated images change some shapes, lettering, distances and object counts. Keep existing signs, the original train, planes, roofs, supported rails, hangars and landmarks when building. Preserve navigable widths. Keep mobile supports anchored. Use one snowman, the pond version with a paper cup, buttons, pencil and craft sticks. Use the measured rug locations in Frost.luau. Show clear routes through the snow and one or two changed approaches with banks, never invisible collision.

The heater's orange glow against blue snow draws attention (design C2 and L11). The grille, bare rug and wet reflections carry the cue when color is lost (C7). The thinner ice edges blend into roof snow at a distance. Reserve saturated cyan tips, a broad darkening crack, chips and positional sound for pieces that can drop. No need to outline every roof.

## Playable cold trial

Trial values for Alan to judge. Fly for a minute outside warm air. The cold note points toward an active heater. Skim the edge of the warm air or fly through the rising light above the grille. An unlit unit does nothing.

warmth.py builds a shared heater model and adds the round clock, flight speed and status display connections to the disposable XML only. Frost.luau supplies positions, timings and the server's per-life calculations. WarmAir.luau shows the shared cycle. FrostBars.luau draws the local temperature feedback. Run Frost.spec.luau through the Studio project connection in Server mode. It is separate from the game scripts.

### Frost and warmth

- Measure continuous exposed flight time, independent of score, rank and folds. Start after launch protection. First 30 seconds at full speed, then gradually reach a 12% cruise penalty over the next 90 seconds. Start a new life warm. Keep normal turn rate, boost control and braking. Do not penalize empty Lift twice. Measure actual speeds on the slowest and fastest builds.
- Frost creeps from the outside corners of the existing health, Lift and boost strip. The backing shifts blue and small icicles grow below the strip. Keep numbers, icons, active fill and low-health warnings readable on phones. Never tint the whole view. Melt from the edges when warming.
- Four heaters alternate diagonal pairs every 40 seconds with two seconds of overlap. The warm region extends 156 studs sideways and 182 vertically from 94 studs up. The inner 59% clears cold. The coils pulse and fade in their last five seconds. Use a pass through the core to remove all accumulated chill. A glancing pass removes some. No need to stop or hover. A heater does not heal. Keep Lift refill on the fans initially to avoid replacing both resources with one stop.
- The pad has a permanent snow clearance and is passable scenery. Future work includes dynamic melting. Stop growth above it and break falling ice on entry. Keep hangars, scripted launches and sheltered ducts clear. Check that a pilot can reach warmth without crossing an entire map or camping in the scoring ring.

### Falling ice in FlightTest

[Studio checks](../../docs/playtests/2026-12-14-snow-ice.md). Icefall.luau locates the undersides above the existing speed pickups, the bell roof and the middle ceiling fixtures. Each pickup gets a pair of staggered clusters. The server samples the drop to the next solid surface. IceDisplay.luau animates clones of a shared ice shape baked by build.py and decoded by SnowStudy.luau. Run Icefall.spec.luau on the Studio server during a Snow Day match. It uses stand-ins for pilots and does not move the player.

- Natural releases begin after seven seconds, then one every six to ten seconds across the room. Selection is independent of pilots. Watch for 1.45 seconds of chips and shaking. A server-reported impact on the supporting surface near an attachment can start a shorter 0.48 second warning. Ice has no solid collision of its own. Passing through a hanging tip does not activate it.
- A falling cluster takes a quarter of starting health from the first unprotected plane it catches. The server checks relative motion between updates. No special scoring yet. The cluster shatters at contact, disappears for twelve seconds and grows back over seven. A heater can melt falling ice. Smaller static ice on the outside of buildings and desk-side light fixtures stays decorative.

### Remaining ice and visibility work

- Check coverage beyond the marked routes. Tune the delay and damage after a human flight. Add a stronger crack and positional sound if warnings are easy to miss.
- Test glancing wing contact and moving surfaces. The first pass uses the plane center with a small margin and measures the floor at setup.
- Check the short delay on the bell ledge so the lead plane can clear it. Vary following distance and speed. Reward an intentional fold once, respect team rules, and leave natural drops uncredited. No random drops aimed at pilots.
- Try two 45 to 60 second blizzards in an eight-minute match. Give a warning, keep the closest route legible and suppress long-range tags through heavy snow. Preserve objective direction. Avoid piling a storm, heater blackout and dense drops onto the same route. Restore visibility before podiums.
- Try a human pursuing a bot, then reverse roles. Test cold recovery near a heater swap, repeat entry, warm-zone boundaries, slow phones, high latency, joining mid-storm, back-to-back votes and a map change during a drop. Bots use the same cold rules and warnings.

## Students

Use the existing seated reactions. Stagger short shoulder shivers, tucked elbows and rubbing hands on Snow Day. At the lab rumble turn toward the crater, then vary flinching, ducking or throwing hands up as the rocks arrive. Let students settle. Never interrupt launch, hangar interaction or winners. Clear the previous room's reaction on transition.

## Crossing the courtyard

Prototype a three-second travel shot within the existing countdown. The [storyboard](Transition.png) is a static direction study. A simplified exterior can stand in for Recess until the actual playable map is ready.

1. Lift the sash and follow the paper planes through it. Keep the leader nearly fixed in frame. Nearby edges move faster than the distant school.
2. Bank left across the yard. A close slide support or window frame briefly covers the view and hides the room swap. Let the next room's sound come in early.
3. Enter the lab through its open window, head toward the volcano and peel away to the desk view. Reverse the geography going back. For Recess, end or start outside. Never show students moving between rooms.
4. Between City and Snow Day keep the same landmark in view. Sweep frost across the pane or thaw it to reveal the changed room. Skip travel for a repeat map. Provide a short reduced-motion dissolve and hold only a covered frame if the destination is late. Clear hazards, camera effects and map-specific UI before the reveal.

Test all six three-map pairings and the six valid two-map allocations with all modes present. Verify votes, ties, repeated modes, late joins and safe return to the original classroom without doubled props, frost, timers or old camera ownership.
