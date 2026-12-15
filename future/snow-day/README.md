# Snow Day | FlightTest vault

[Open the concept book](index.html) or read [Alan's choices](../../docs/decisions/2026-12-14-snow-day.md). Winter scenery, frostbite, heaters and falling ice now run together in a separate local place. [Flight checks](../../docs/playtests/2026-12-14-snow-warmth.md) and [ice placement](../../docs/decisions/2026-12-14-snow-warmth.md).

## Full classroom

Open FlightTest/SnowDay-FlightTest.rbxlx in Studio and enter Play. The original room appears in Edit. The client adds a removable winter finish in Play. Fly over the pond, follow the train, check the windows and pass through the high hoops. The desk centers stay open. Watch for clusters that shake and shed ice. The smaller roof fringes stay still. See [placement rules](../../docs/decisions/2026-12-14-snow-surfaces.md) and [checks](../../docs/playtests/2026-12-14-snow-room.md).

The [denser ground pass](../../docs/playtests/2026-12-14-snow-surfaces.md#fresh-snowfall) fits continuous banks around the walks and extends to the nearby trees and benches.

## Pond giant

The [measurement chart](snowman.html) and [Play inspection](../../docs/playtests/2026-12-14-pond-giant.md) cover the approved size. snowman.py runs from build.py after the snow survey. It groups native parts under Arena/PondGiant and moves only the two pond boats in the local copy. It uses Roblox's built-in sphere mesh for oval forms.

GiantPose.luau reads the two yardsticks and mittens. GiantMotion.luau and GiantContact.luau use the same clock and poses for movement and contact. All nine groups stay dangerous between gestures. Contact checks run against copies of the parts in a private WorldModel, with an extra curved surface check for mesh ovals. The plane crumples on contact. Launch protection, lessons and breaks between rounds remain safe.

GiantSwat.luau gives a close pass priority over a snowball. Both arms sweep with a random lead, with no countdown or flash. A hit from a pilot can trigger three different angry gestures. The base stays on the ice.

The trial looks toward the city from 155 to 820 studs within about 50 degrees of the center line on either side. Check the view from the head and both eyes. One mitten winds back. Aim locks 0.58 seconds into the motion and release is at 1.10 seconds. A smaller lead across his field of view and a varying miss distance give crossing pilots room to escape. Aiming uses 158 studs per second and at least 1.05 seconds of travel to the intended point. The ball follows a fixed arc and folds a plane on contact. Solid obstacles can stop it sooner. Turns back into the protected strip cancel the throw.

Run GiantSwat.spec.luau through the Studio server connection after joining at the desk. See the [overarm tests](../../docs/playtests/2026-12-15-overarm.md) and [body contact checks](../../docs/playtests/2026-12-15-pond-patrol.md).

## Tape roll clearance

The isolated trial applies tape_roll.py to the loaded classroom during assembly. The four painted topper meshes stay unchanged visually. Separate invisible walls in Arena follow the oval opening and its flared ends. The boost, detection volume and overhead ice use the same center. Recheck the source dimensions before reusing this correction on another classroom revision. The source classroom and main game still need their own checks.

Run TapeRoll.spec.luau in Studio Edit or on the server with asset access. Run TapeFlight.spec.luau on the server after joining with the starter plane. See the [clearance check](../../docs/playtests/2026-12-14-tape-roll.md).

## Rebuild the standalone trial

From the science-lab checkout run `python -B future/snow-day/build.py` with NumPy, Shapely 2 and triangle. It reads the independent update-one/Vault/trial-classroom.rbxlx generated in the [two-room rehearsal](../science-lab/README.md). It checks key dimensions, builds the independent city, sky and park batches, checks path clearances and writes the client and packed data to FlightTest/SnowStudy.rbxmx and the separate local place. If the latter is open it stages a .building file. Close the trial and rerun to install. No other place is written. Don't promote the test place to production.

winter.py fits the wider finish to the current plan and the measured roof heights in surfaces.npz. It uses the city plan's polygons for the paved routes and water. The original bell and park remain in build.py. Shared pieces use one shape and a list of placements. The window frosting, light flurries and cooler view are visual only.

The height archive is included. No scan is needed for an unchanged city. If roofs move, gather new measurements before rebuilding. survey.py accepts a temporary directory of upward-facing triangles from the room meshes, one .bin per building or prop group. Use the prefix of the part name before the slash. Map object vertices from the actual mesh bounds through the part size and frame before storing the coordinates in the format at the top of survey.py. The survey records the highest surface at each whole stud. Rounded edges, signs and openings still need Play inspection.

SnowStudy.luau is a Studio-only client loader. The packed geometry lives under it as asset data. It compacts one editable mesh at a time before displaying it outside Arena. Its local Only attribute can show a named batch alone for diagnostics. Set to Bare to hide all and clear it for the full layer. Removing SnowStudy hides only the scenery. Use the original rehearsal for a clean room without the rules. For a release use reviewed baked assets and the shared map lifecycle, then check memory and performance on phones.

Only the disposable test copy skips unbaked cosmetic swatches under the replicated asset library to avoid automatic Studio texture pack requests. Meshes use the diffuse image where available. This is a map preview, unsuitable for checking skin finishes. The original classroom is untouched.

## Art direction

The approved [portable heater](Heater.png) is in SnowDay-FlightTest. See the [measurement chart](heater.html) and [Play comparison notes](../../docs/playtests/2026-12-14-heater.md). heater.py builds the appliance offline with Roblox parts. WarmAir.luau turns the front of each copy toward its clear approach between the trees and animates its lamp and tubes. Alan wants a concept before each new prop or building, then an assembly from Roblox parts. The fans and heaters represent actual appliances in the classroom.

Powder.luau adds loose snow on contact. SnowStudy.luau passes it the rendered mesh and transform for each drift, including shared props and train cars. A small spatial index narrows the search before testing the nose, belly and wings against actual snow triangles. The impact burst and wake are local effects. There is no added collision, friction or permanent track. Run Powder.spec.luau on the client to test the geometry.

Use current Classroom City as the physical layout. The FlightTest references in the gallery came from the local classroom copy. The generated images change some shapes, lettering, distances and object counts. Keep existing signs, the original train, planes, roofs, supported rails, hangars and landmarks when building. Preserve navigable widths. Keep mobile supports anchored. Alan chose [the bucket and mittens](../../docs/decisions/2026-12-14-pond-giant.md). The original smaller studies are for comparison only. Use the measured rug locations in Frost.luau. Show clear routes through the snow and one or two changed approaches with banks, never invisible collision.

The heater's orange glow against blue snow draws attention (design C2 and L11). The grille, bare rug and wet reflections carry the cue when color is lost (C7). The thinner ice edges blend into roof snow at a distance. Reserve saturated cyan tips, a broad darkening crack, chips and positional sound for pieces that can drop. No need to outline every roof.

## Playable cold trial

Trial values for Alan to judge. Fly for a minute outside warm air. The cold note points toward an active heater. Skim the edge of the warm air or fly through the rising light above the grille. An unlit unit does nothing.

warmth.py builds a shared heater model and adds the round clock, flight speed and status display connections to the disposable XML only. Frost.luau supplies positions, timings and the server's per-life calculations. WarmAir.luau shows the shared cycle. FrostBars.luau draws the local temperature feedback. Run Frost.spec.luau through the Studio project connection in Server mode. It is separate from the game scripts.

### Frost and warmth

- Exposed flight time begins after launch protection, independent of score. In calm air a new life gets 30 seconds at full speed, then a gradual slowdown to 12% after another 90 seconds. At the storm's peak time counts three times as fast and the cap reaches 22%. Both changes ease with the storm. Accumulated frost stays until warmed or on a new life. A heater can clear it during a storm. No damage or additional glide penalty. Test the slowest and fastest builds by hand.
- Frost creeps from the outside corners of the existing health, Lift and boost strip. The backing shifts blue and small icicles grow below the strip. Keep numbers, icons, active fill and low-health warnings readable on phones. Never tint the whole view. Melt from the edges when warming.
- [Four heaters](heater-map.html) alternate diagonal pairs every 40 seconds with two seconds of overlap. The warm region extends 156 studs sideways and 182 vertically from 94 studs up. The inner 59% clears cold. The coils pulse and fade in their last five seconds. Use a pass through the core to remove all accumulated chill. A glancing pass removes some. No need to stop or hover. A heater does not heal. Keep Lift refill on the fans initially to avoid replacing both resources with one stop.
- The pad has a permanent snow clearance and is passable scenery. Future work includes dynamic melting. Stop growth above it and break falling ice on entry. Keep hangars, scripted launches and sheltered ducts clear. Check that a pilot can reach warmth without crossing an entire map or camping in the scoring ring.

### Falling ice in FlightTest

[Contact checks](../../docs/playtests/2026-12-14-ice-contact.md). Icefall.luau samples the supporting surface for each point on the arches, hoops, tubes, roofs and middle ceiling fixtures. winter.py supplies candidate building edges from the height survey. IceDisplay.luau fits one shared shape from build.py to each point. Run Icefall.spec.luau through the Studio server connection during a Snow Day match with no real pilots in the test path. It creates its own temporary wing.

- All hanging ice can fall. Natural releases begin after seven seconds, then one every six to ten seconds across the room. The ice shakes, sheds chips and turns amber to red over 2.1 seconds. A confirmed impact on the ice starts a shorter 0.85 second warning. Nearby clusters can react independently during the same cooldown. The normal schedule still spaces out drops per lane.
- Contact with hanging ice breaks it. The server checks the aircraft's shapes and motion between frames. A falling cluster checks moving plane centers with a margin. Both cost 25% of starting health. A brief shared grace prevents an immediate second charge. No individual fold credit yet. The cluster disappears for twelve seconds and grows over seven. Warm zones melt falling ice.

### Blizzard trial

Four 40-second storms begin with 7:15, 5:20, 3:25 and 1:30 left in an eight-minute round. Each has an eight-second warning. Snow builds for seven seconds, gusts for 24 and fades over nine. Wind direction alternates. These times and the cold curve are trial choices.

Blizzard.luau reads SnowRound so a late join sees the current phase. BlowingSnow.luau emits three layers in world space and reduces the particle count at low quality. SnowStudy.luau starts the effect and notice. warmth.py uses the Science Lab warning layout, countdown and reduced motion support with the winter paper in StormNotice.png, rendered at native size from StormNotice.svg using resvg. The assembly embeds the art in the local place. Chalk takes priority over storm visibility while inside its cloud. Snow hides distant pilot labels and outlines. Frost.luau samples the same storm clock on the server and sends speed loss to FrostBars.luau.

Run Blizzard.spec.luau in local Studio for timing and restoration checks. See [the first visibility tests](../../docs/playtests/2026-12-14-snow-blizzard.md) and [the four-storm and powder test](../../docs/playtests/2026-12-14-snow-powder.md).

### Remaining ice and visibility work

- Check coverage beyond the marked routes. Tune the delay and damage after a human flight. Add a stronger crack and positional sound if warnings are easy to miss.
- Check moving surfaces and real wing contact during turns. The landing surface is measured at setup.
- Check the short delay on the bell ledge so the lead plane can clear it. Vary following distance and speed. Reward an intentional fold once, respect team rules, and leave natural drops uncredited. No random drops aimed at pilots.
- Check fairness with other players and bots in the [blizzard trial](#blizzard-trial). Tune after a manual flight.
- Try a human pursuing a bot, then reverse roles. Test cold recovery near a heater swap, repeat entry, warm-zone boundaries, slow phones, high latency, joining mid-storm, back-to-back votes and a map change during a drop. Bots use the same cold rules and warnings.

## Students

ColdDesk.luau joins the existing RoomLife fidget slot through warmth.py in the standalone trial. Students alternate shoulder shivers with arms folded and rubbing their hands together. Timing varies by pilot and the blizzard shortens the waits. The hand target adjusts for short arms. Ordinary launch and fold reactions keep priority.

[The combined trial](../science-lab/README.md#three-map-rehearsal) uses the lab rumble to cue a look toward the crater and staggered flinches, ducks and raised hands. The reactions end with the eruption.

## Crossing the courtyard

[The combined rehearsal](../science-lab/README.md#three-map-rehearsal) uses the existing three-second countdown. The [storyboard](Transition.png) guides the miniature school exterior. The following is the longer-term direction, including Recess.

1. Lift the sash and follow the paper planes through it. Keep the leader nearly fixed in frame. Nearby edges move faster than the distant school.
2. Bank left across the yard. A close slide support or window frame briefly covers the view and hides the room swap. Let the next room's sound come in early.
3. Enter the lab through its open window, head toward the volcano and peel away to the desk view. Reverse the geography going back. For Recess, end or start outside. Never show students moving between rooms.
4. Between City and Snow Day keep the same landmark in view. Sweep frost across the pane or thaw it to reveal the changed room. Skip travel for a repeat map. Provide a short reduced-motion dissolve and hold only a covered frame if the destination is late. Clear hazards, camera effects and map-specific UI before the reveal.

Test all six three-map pairings and the six valid two-map allocations with all modes present. Verify votes, ties, repeated modes, late joins and safe return to the original classroom without doubled props, frost, timers or old camera ownership.
