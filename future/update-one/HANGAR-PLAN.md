# A hangar other pilots recognize

**Future work. Do not build the transformations, themes or decoration models during the board pass.** [Return to Prestige](PRESTIGE-PLAN.md).

The [career goals board](ACHIEVEMENTS.md) now reserves six display pieces in the combined test. Its first four public pieces and two interior pieces are trial choices. The examples below still cover the larger future collection.

## Placement study | 2026-12-13

[Top view](board/DeskLayout.png) / [Interactive measurements and launch comparison](DeskLayout.html) / [Five printable sheets](DeskLayout.pdf) / [Alan's decision](../../docs/decisions/2026-12-13-desk-layout.md)

Sheet 5 is the proposed placement schedule. Derive X and F from the desk facing down the runway, with F zero at the chair-side edge. A and B accept the same objects. C can also hold the larger class. A shelf, picture, arch, runway print and roof topper each require their own type of support even if the dimensions would fit elsewhere. Keep small items at their authored scale. Mark incompatible positions before selection. The eight decoration positions include a conditional roof mount and one forward left mount for either a shelf or a picture. A stays at the front. C moved 24 studs toward the chair so the same layout clears the original classroom pencil cups. Leave the pilot camera and throw alone.

**Tally treatments.** Reserve a dedicated spot between A and the scratches for a tall double-sided sign. Show the same earned marks and total to passing pilots. Try a cinema marquee or a projector with a cut-paper light pattern as future alternatives. Keep the count readable in daylight. Keep the light local so it doesn't obscure the runway or another pilot. Treat the carving and sign as views of the same count, never separate progress.

**Launch and room checks.** All 12 player pads in UpdateOne-FlightTest were measured in Studio Edit via part transforms, including non-queryable pieces. The four neutral pads have no player display plan. The original classroom was checked against the 12 desks and props in the source models and the local classroom FlightTest. The outer vault from tools/art/toys.py agrees with the bounds of the 244 faces in assets/models/toys/desk-hangar/doors/mesh-faces.txt. The shell is 110 wide, 70 deep and 50 high. Use the inside of the arch and folded feet on sheet 2 for interior height checks.

**How the paths were checked.** Sampled LaunchThrowMoves and ServiceRules in Studio with a detached seated R15 rig at DeskNorth3. The photos show the same layout from DeskSouth4. The desk camera used 24 back, 6 up and 60 ahead. Wind-up poses use the game's camera. After release the lens follows Moves.ride toward an ideal chase target, without network smoothing, extra shake or camera collisions. The two numbers on sheet 4 mark release and the roof crossing. The blue and red paths on sheet 3 share the same flight geometry but have different starts. The samples end on the first frame at or past the planned handoff.

The desk and interior solids, saddle, paired posts and both effect limits were checked for pairwise overlap. The trajectory check used conservative per-frame part boxes for the hands, arms, head, upper torso and held plane plus the camera center and 81 points along its center sight line. Checked the starter and a 31.1 by 24.09 by 7.98 test box. The 36 body and wing samples were built with nose_5 and tail_5. Speeds 75 and 134 bracketed the calculated structural combinations with starter mounts. This is an early rejection test. It cannot certify every avatar, skin, attachment or particle. The camera can pass through the roof. Hide its decorations in step with the local shell and never let the rear doors carry tall props.

**Before building rewards.** Review [both placeholder runs](../../docs/playtests/2026-12-13-desk-fit.md) before treating the proposed limits as final. Recheck the right-hand capsule against the latest main build, preserve all runway lights, and test the largest moving skins, camera angles, landing and a second viewer. Room 14 uses a smaller carving in the trial. The desk badges, moving decorations, burst animations, shop previews and saved placement are not built.

## The point

Alan wants a player flying past a desk to notice what its owner achieved. The owner should enjoy showing off the space as much as seeing it themselves. A Prestige reward that only shows up in the owner's menu misses that purpose. The interior still deserves attention because the owner sees it before launching and every time they refold.

Start with **65% outward-facing, 35% inside**. 60/40 is an acceptable alternative if the interior feels unfinished. Count distinct rewards by where they make their strongest impression. Count a set once, never once per mesh, color or animation. A theme that changes both gets one primary classification. A full set of 20 might use 13 public rewards and 7 interior ones. This is a planning example, not a production order.

| Display area | Example share of 20 | What it could show |
|---|---:|---|
| Exterior | 3 | Entrance surround, trim and light treatment, a distinctive door or silhouette |
| Roof | 2 | Revolving globe, earned topper tied to a standout achievement |
| Desk | 4 | Trophy, collectible, small moving display, achievement plaque visible from a neighboring runway |
| Runway | 2 | Edge lights or a custom paper surface with clear takeoff markings |
| Launch | 2 | Short confetti pop or a celebratory paper burst when the owner takes off |
| Interior | 7 | Trophy shelf, miniature planes, posters, medal rack, honorary certificate, framed keepsake, themed back wall |

## Three ways to collect

1. **Achievements.** Earn individual display pieces by doing something identifiable. Examples to tune after beta data include a folded-plane trophy for 1,000 folds, a pennant for 100 wins, a rotating globe for 100,000 studs flown, a golden calendar for a 30-day streak and a display for completing mastery if mastery ships. These counts are brainstorming. Each prize needs a matching accomplishment, a visible progress counter, a clear source label and a preview of where it goes.
2. **Prestige.** More exclusive, immediately recognizable rewards. At 5 change the architecture, at 7 grant the special launch effect, at 9 add animated decorations and at 10 grant the ultimate transformation. Keep these recognizable from the air. Plan a short reveal at 5 and 10 showing the player's desk before and after. See the [reward ladder](PRESTIGE-PLAN.md).
3. **Themes.** A whole theme could change form, materials, colors, lighting and interior styling together. Holiday, event and limited shop themes could eventually be sold. No pricing or art approved. Keep achievement trophies and Prestige identifiers visible on a paid theme. Selling the same earned display in different paint would undermine its meaning.

## How to use the collection

- Equip a base theme, then choose featured earned decorations by display position. Avoid automatically piling every unlocked trophy on the desk. Show a preview from the owner's launch view and an outside flyby. Let the owner clear a slot or restore a saved arrangement without losing ownership.
- A new theme must preserve the runway, hangar opening, launch controls, plane clearance, collision boundaries, sight lines, required markers and all attachment positions. Cosmetics grant no cover or flight advantage. Resolve incompatible combinations in the preview, never silently discard a favorite.
- Use a durable achievement record separate from the equipped layout. Tell other players which feat earned a piece. Save the equipped choices, validate ownership on the server, replicate only display IDs, and clear the previous owner's layout on a desk change. Support late join, switching desks, respawn, Prestige and returning after a timed event.
- Check at full flight speed, from a neighboring desk, inside the hangar and from the chase camera. Ask a second player which display belongs to which pilot. Preserve silhouettes at distance. Cap the number of moving props. Keep launch effects brief, readable on phones and away from the pilot's view. Test 12 occupied desks and simultaneous launches before accepting.

## Saved planes and space

Proposed six loadouts in one row. Three are free. The next three open permanently at Prestige 1, 3 and 5. Use the existing ready-made Presets shelf's six narrower cubbies as a starting point. Current loadouts use five 345-unit cubbies. Presets use six 300-unit cubbies. Locked positions should be dark with a padlock and the required Prestige emblem. No scrolling unless a phone test proves necessary.

**Before beta decision.** Changing the existing five-slot promise after people save planes risks losing trust. Preserve already-used slots and builds. Decide with Alan whether to reserve the final slots now, retain five for existing pilots or simply make the sixth earnable. A permanent game pass to open the extra slots early is an option. Decide what an existing buyer earns on reaching the corresponding Prestige. Check the desk picker, rename, save, range and mobile paths. This is separate from the confirmed Robux part-warning task. No capacity or purchase change is active.
