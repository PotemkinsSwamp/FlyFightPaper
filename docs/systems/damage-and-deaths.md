# Damage and deaths

## What the player sees
Shots and crashes take health. Grazing a wall or the train's side at a shallow angle is a scrape: a little damage, and the plane is knocked away and wobbles so you have to steer back; hitting more head-on crashes. A crash crumples your plane into a paper ball; being shot down tears it into paper shreds. The camera follows your remains until you respawn about four seconds later. The pilot who did the final weapon damage gets the **fold** (the game's word for a kill), unless someone else did half the plane's health or more in the last 15 s: then they get it and the finisher gets an assist plus +25 ([decision](../decisions/2026-10-17-fold-credit-big-damage-wins.md)). Others who did enough damage get an assist. A repair wipes earlier damage.

## Where it stands (2026-10-18)
Walls judged by angle (built 2026-10-18, waits on Alan's check): in Play a 15 degree graze along a wall scraped and
wobbled (8 health over 2 s of grinding), 45 degrees crashed; bots in a 2-minute match died only to weapons. Works. Death looks (shreds, paper ball, team colours) wait on Alan's eyes. Bot-vs-bot rams never land.
2026-10-20: a shot whose box already overlaps a plane where a server step starts now hits (a Blockcast alone skipped
it; `tests/unit/HitShapes.spec.luau` fails without the fix). Not yet seen in a match.
2026-12-04: plane collision changes from 2026-12-03 and 2026-12-04 rolled back (Alan: collisions with fast planes
came off screen, the aim ring was off; [decision](../decisions/2026-12-04-plane-collisions-rolled-back.md)). Planes
mostly pass through each other again. Next: the [plane into plane plan](../plan/PLANE-COLLISION-PLAN.md), approved 2026-12-22; step 1 measured
that about nine in ten collisions show air between the planes on the player's screen. Step 2, a player against bots, is built
and passes the same flights (2026-12-22); it is off in the public game and waits for Alan to fly it. Two players: step 3.

## Paper bites
**Built 2026-12-24, not published; Alan's first match found the holes vanishing on big skins and a second plane after a fold; both fixed the same night, seen in Studio's editor with the live skin code running, not yet in a match again or on a phone.** Alan on the look: "I think it looks good". For every tenth of health a plane loses, a bite comes out of its paper
and that same scrap, printed like the plane, flutters off ([Alan's rules](../plan/HITS-AND-UPRIGHT-PLAN.md#1-hits)). `PaperBites` on each screen; the sums are in `PaperCut`.
- **Every plane and every skin**, the 16 big ones too ([pictures](../../.planning/hit-feedback/torn-big-skins-2026-12-24.jpg)). 9 bites go, from up to 13 spots: each wing's front, two at its back and the tip; one through the middle; each side of the nose; the tail. Shuffled by the plane's name and `Life`, so every screen sees the same
  tears and no life repeats.
- **Nothing is left floating** (Alan: "there shouldn't just be a floating wing"). On a big skin the plane is built of little cubes first (`Cut.hold`): with every spot gone at once, all of it must still hang together by a real neck of paper; a bite that would cut a wing off shrinks until it doesn't. No bite where a gun hangs, none on the Ninja's scarf ends.
- **How:** the piece's own mesh is read once, the ragged hole is cut through it, and the piece wears the cut mesh in the same place and size, skin and all. The white rim is a second part, `TornEdge-...`; faces seen edge-on get none. A big skin is one mesh of up to 8,000 faces, so only the faces a bite touches are cut again (`HullBites`); its bones stay, so torn wings still beat.
- **Planes that went white on a phone (Alan, 2026-12-24, FFP Test 111; the cause is in public 2478 too; fixed, not published, not yet seen on a phone):** a plain plane's white edge part also holds the paper's white inside, in the very place of the coloured paper. It was drawn from both sides, so two surfaces shared one place and the device chose which showed: his PC the colour, his phone the white.
  Now it is drawn from the inside only. Proved in the editor by making the white part 0.6% bigger: the old plane went white with its tears, the fixed one stayed red ([old and fixed](../../.planning/hit-feedback/white-plane-old-new-2026-12-24.jpg)). A big skin's edge part holds only the rim, so it never had this.
- **On the frame the health drops:** each plane's next bite is cut ahead. Measured in the editor: the scrap leaves 0 to 2 ms after the health changes, longest frame 51 ms. A plane's first bite can come later if it is hit within about 3 s of appearing. Only planes within 500 studs of the camera are cut.
- **A bent part tears as it is** (2026-12-25, branch `part-upgrades`): the cut reads the bent copy's own size and place and carries its painted creases (`shade`, `PaperCut`).
- **A tear never puts the skin on again.** `PlaneLooks` takes a new part without `SkinPiece` on a plane for a rebuilt plane and dresses it anew; the white edge carries that mark (without it every tear brought a whole skin back, and a fold in that moment left it flying).
- **Skins that move keep moving, torn:** the Pirate's sails and the Phantom's cloak bend the torn mesh and its white edge (`FittedMotion` `Motion.swap`; their hole comes some frames later), so do the Shark's tail and the Race Car's wing (`HullMotion`).
- **Cost:** no step of a cut works longer than about 2 ms on the biggest skin (7,964 faces); the rest is waiting.
- **Looks only.** Hits and crashes use the plane's `Colliders`, which never change.
- **Repaired:** at the desk the pieces fly back in one by one under tape ([desks](desks-and-service.md)). A new life starts whole.
- **To see it:** Studio, Dev > Marks and bonuses > "Tear every plane": a tenth more each press.

## Rules
- **Scrape or crash by angle** ([decision](../decisions/2026-10-18-scrapes-wobble.md)): touching a building, the
  room or the train's side at under 25 degrees between the flight path and the surface (`combat.collision_crash_angle_deg`)
  is a scrape: health that grows the longer contact lasts, and the pilot's client knocks the nose and aim 10 degrees
  away and rolls the plane into a fading wobble (`flight.scrape_*`). More head-on is a crash. Empty Lift on the floor
  and the train's moving front always kill. Judged by `Rules.crashes` in `src/shared/FlightRules.luau` on both the
  server and the pilot's client. The pilot's client crumples its own plane the moment it feels a crash and tells the
  server, which agrees if the plane is really beside that solid part of the room (`FlightService:crashed`; Alan
  2026-11-07: a thin rail folded a plane that came back, because the server's 10-a-second check missed the touch).
- **Beginner rooms forgive** (built 2026-12-22, [decision](../decisions/2026-12-22-beginner-rooms-forgive-walls.md)): with
  `RoomClass` "rookie", a player's head-on hit costs `combat.beginner_wall` least to most of full health by its angle and
  turns the plane 20 degrees off the surface, at most once a second; it crashes only when the health is gone, or as
  below with no Lift on the floor and against the train's front. The pilot's client turns the plane and tells the server
  (`FlightController` `bounceOff`, `FlightService:bounce`, `Rules.wallCost`, `Rules.turnedAway`). Bots are not forgiven.
- **Never through or stuck in the room** (2026-12-24, not published; two players: "under the map", "stuck in a building instead of folding"). The touch check only sees what a plane lies against
  at that moment, and a screen that froze for a moment moves the plane 20 to 50 studs at once. On the real map, of 1,500 such jumps at the floor it missed 660 and pushed 455 further in. Three nets now:
  the pilot's screen looks along the way flown since the last frame and puts the plane back at the face it went through, where it folds or bounces by the rules above (`Rules.wallBetween`, `FlightController`);
  the server brings a plane from outside the room back to where it last flew free, between rounds too (`FlightService:outOfRoom`, `bringBack`; it used to wait 2 seconds and never looked in the break);
  and where walls don't fold you, a plane still within `combat.stuck_studs` of where it touched after `stuck_seconds` is brought back the same way. Coming back costs nothing and is recorded as `PutBack` ("outside", "stuck").
- **What planes hit** (Alan 2026-11-07): every real object in the room is solid, including the hanging Earth and the
  rug's small toys (cars, lamps, boats, the building site); `SOLID` and `ALSO_SOLID` in `tools/town_toys.py`. The
  `ALSO_SOLID` toys collide as plain boxes, which carry no shape data for phones to download. Lamps and the crane collide
  by invisible blocks fitted to their pieces (`SHAPED`), so flying under a lamp's head or the crane's arm is clear. Nothing outside the room is
  solid (planes can't get there). See-through
  on purpose: landing rings, hanging threads and runway lights (the landing path), and wall pictures. **The 16 desk hangars are solid since 2026-12-29** (Alan; before, planes and shots went through them; in FFP Test's Studio, not flown yet):
  walls, roof and back by their exact shape, open in front. A plane coming home is flown in by the game, so nobody crashes into their own. The camera ignores walls until the plane is flying (`ChaseCamera`): the back wall is nearer than it is.
  The old rulebook text below is superseded where it differs.

*Moved word for word from the old rulebook (GAME_SPEC.md, version 1.0). Starting tuning, not tested balance.*

Use swept-volume world collision with a visually honest plane proxy. Collision damage depends on normal
impact speed: light glancing contacts cause little; hard direct impacts are potentially lethal. Initial
thresholds: under 15 normal studs/s no damage; 15–45 scale 0–25% original max health; above 45 scale toward
100% by 95. Use a 0.6-second contact damage gate and push away from the surface to prevent repeated overlap
callbacks deleting the plane. Tune based on observed forgiveness, not just formula output.

**A player and a bot, new rule (built 2026-12-22, on everywhere since Alan flew it the same day, "the ramming does work. The collisions feel right"; [plan](../plan/PLANE-COLLISION-PLAN.md) step 2):** with
the root's `ScreenRams` "on", the player's own screen decides: `PlaneRams` looks every frame whether the two planes' exact
shapes touch as drawn, or crossed since the last frame (`FlightRules.planesMet`), crumples the plane that folds at once and
tells the server, which agrees when it could be true (`FlightService:rammed`: the record and the 0.33 s limit that shots use,
plus `combat.ram_claim_slack_studs`). A plane that is only being flown on over a gap in the connection (`PlaneGlide`) rams nobody. What it costs is the rule below, unchanged. Two bots, or two players, are still judged by
the server. **The switch:** the public game's Configs entry `screenRams` = false turns it off from the next match, without a publish
(`Balance.watch`); no entry means on. In Studio and in FFP Test: Dev > Match > **Ramming bots**, and **Send a bot at me** (front, side,
behind). "silent" only measures.

Planes pass through each other (no bounce); the server decides when their exact shapes touch, or when their centres
passed within 2.5 studs between two checks (`FlightRules.closestPass`, so a fast head-on pass is never missed; Alan
2026-11-07). A slow brush costs each 10% of original max health. A real ram (relative speed `combat.ram_closing_speed`
or more) folds the plane with less health
and the other loses that much plus `combat.ram_extra_health`, always keeping 1; equal health folds both (Alan
2026-11-06). Teammates, practice flights and lesson targets never ram. **A real ram is a fold for the plane that lives** (Alan 2026-12-16, RAMMED; before, ramming earned
nothing), unless it was still protected; when both go down, only an earlier weapon attacker can get the credit, as after any crash of a damaged plane.
**A folded pilot's shots already in the air fly on** and can still fold someone (same day, BEYOND THE BIN; before, they vanished with the plane). Friendly aircraft cannot be used as high-damage missiles.

An actual health-zero event or lethal out-of-bounds/destruction transition resolves exactly once. Final
eligible weapon damage gets kill credit. For an environment crash/Lift exhaustion/withdrawal/disconnect,
use the last eligible weapon attacker within ten seconds; absent that, award no kill to anyone. Other
attackers contributing at least 10% original maximum health within fifteen seconds get one assist each, excluding
the credited killer. Keep this per victim life; no assist per pellet. Team self/friendly damage is ineligible.
Validate simultaneous last hits using authoritative ordering, not client timestamps. Bots use the same ledger.

Warn near bounds; guide toward room interior for a short recoverable grace interval. Persistent escape causes
ordinary destruction, not teleport to a safe base. Collision and paper-shred effects contain no gore or damage
to human figures. Respawn delay starts at four seconds (a player watching the [fold cam](tutorial.md) may stay up to ten, or tap to come back from four); a player may instead remain in main menu.

## Code
| File | What it does |
|---|---|
| `src/server/CombatService.luau` | Kill and assist credit, hit tests; the Range's card targets (their Health and hits) |
| `src/server/HitShapes.luau` | Exact plane hitboxes on the server (and the pieces of the crash shapes); a shot starting inside a plane counts; under a shape skin the wings turn and the guns move as drawn ([planes and hangar](planes-and-hangar.md)); the Range card's flat box |
| `tools/hit_shapes.lua` | Run in Studio in Edit after adding a plane piece, weapon or shape skin: builds the exact hit shapes once and saves them in the place (`ServerStorage.PlaneHitShapes`), so servers don't build them |
| `tests/unit/HitShapes.spec.luau` | Plane hits: starting inside, hitting from outside, missing above. The Propeller Booster on all six bodies: at its measured spot, resting at 45 degrees, strap in the plane's colours, seven hit shapes (no spare band). The Balloon Booster on all six bodies: seven pieces fitted (no limp balloon), its planned size on the starter, strap in the plane's colours, six hit shapes (shots pass the balloon) |
| `src/client/PlaneRams.luau` | Plane into plane on the player's own screen, against bots, while `ScreenRams` is on: finds the touch, crumples at once, tells the server |
| `src/client/PaperBites.luau` | The bites: watches every plane's health, cuts its pieces, lets the scraps fall |
| `src/client/HullBites.luau` | The same for the 16 big skins: where each can lose a piece, and the cut of only the faces a bite touches. It reads a skin's pieces as fixed-size shapes and only once all of them are on (2026-12-26: before, the Mech never tore, and a skin changed at the desk could stop tearing for the rest of the visit) |
| `src/shared/PaperCut.luau` | The cutting sums (`tests/unit/PaperCut.spec.luau`) |
| `src/client/PlaneDeaths.luau` | Paper ball and shred death visuals; the Noob Blade's rider breaks into his six pieces, which fall as the ball does ([plan](../plan/BETA-TESTER-REWARD-PLAN.md)) |

## Tuning numbers
`config/gameplay.json` `combat` (collision thresholds, credit window).

## Related
- [Weapons](weapons.md)
- [Modes and scoring (points for folds)](modes-and-scoring.md)
- [Playtest 2026-10-13](../playtests/2026-10-13.md)
- [Audit 2026-10-07](../research/AUDIT-2026-10-07.md)
- [Glossary](../GLOSSARY.md)

Back to [HOME](../HOME.md)
