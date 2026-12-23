# Weapons

## What the player sees
Ten weapon families made of school supplies: paper pellets, the Point Popper (a pencil-lead tube that sprays leads), staples, thumbtacks, the Stubby Crayon (a slow, heavy hit), rubber bands, spitballs (they stick and weigh you down), paperclips (a fast "railgun"), guided erasers (slow homing missiles) and pencils (huge, slow, deadly). Left and right mouse fire the two weapon types on your plane. Every weapon fires the instant you click.

## Where it stands (2026-11-07)
**Pictures (2026-12-04):** off the plane (fold cam card, backpack, shop) each weapon is a crayon picture drawn from its model, not the model; on the plane it stays the model ([decision](../decisions/2026-12-04-weapon-pictures-off-the-plane.md)).
Shots now fall in an arc past their range (2026-11-07, tests pass; Alan's feel check to come). The Point Popper,
Thumbtack, Stubby Crayon and Spitball Straw are in with their own models (2026-11-07: Codex concept renders Alan picked,
built in Blender by `tools/art/weapons.py`, uploaded; waiting on Alan's look in Play): a clear tube of pencil leads on an
orange cradle, a clear pin tub hanging by its rim with a cardboard barrel, a crayon in a striped crayon-box sleeve with a
red band, and a striped party cup hung upside down on a yellow strap with a green straw. Each has its own sound (Alan's
picks 2026-11-07: a balloon pop, a pneumatic air burst, a soft heavy thump, a wet splat; client `Audio`). Alan made
the Crayon slower, shorter and weight 4 after his first try (then, 2026-11-08, a bit faster and flatter again: 400
studs/s, 350 range and drop 30 made it impossible to hit with); since 2026-11-08 it is heavy (heavy mounts only), so
only the Cardboard Gunship carries two; he approved the Spitball as a support weapon. A gun's weight both fills the body
and slows the plane ([Planes and hangar](planes-and-hangar.md#rules); Staple 2, Spitball 1 since 2026-11-08).
All six work, look and sound different; combat approved by Alan (2026-10-07). Sound levels from the 2026-10-13 playtest are in, waiting on Alan's ears.
Paperclip reworked and the shot timing fixed 2026-11-06; Alan confirmed staples and set the glint's strength in the air.
**Match aim measured (2026-10-21, Alan asked if matches miss like the Range did):** in a match shots leave along the
nose, where the green dot is drawn (the Range bug can't happen there). 30 s of 11 bots' real flight recorded on the
server, then "dot exactly on the ring" shots fired at it with the real hit shapes: pellets hit 99% at 150 studs, 88%
at 300, 61% at 450; pencils 89% / 47% / 21%. Knowing where the bot really went, 100% at every range, so every miss is
the ring's guess (bots turn and jink during a long flight); a turn-following guess gained only 0-7 points, not built.
**Screen delay measured (2026-11-06):** five bots' server positions against where Alan's screen drew them, in his Play:
every bot drawn 0.18 s behind (to within a third of a stud). The server allowed 0.1 s, so on-ring shots at a 90 studs/s
bot passed about 7 studs behind it. `combat.view_delay_seconds` is now 0.18; `max_rewind_seconds` went from 0.25 to 0.33
to keep the same room for ping. Live servers' delay can't be measured from Studio.

## Rules
*Moved word for word from the old rulebook (GAME_SPEC.md, version 1.0). Starting tuning, not tested balance.*

Projectile positions and hit resolution are server-owned. Predict cosmetic muzzle flashes/trails locally;
never accept client damage or kill claims. Every shot has a unique ID, owner actor/life, spawn time, type,
and expiry. Swept travel tests prevent tunneling. Physics bodies are not required for every pellet.
Resolve the earliest eligible collision. No large pencil splash, homing pencil, homing rubber band, or
self-inflicted explosive damage. Friendly-fire damage and friendly homing locks are off in team modes.

All hits obey target health, current protection, match eligibility and server cooldowns. Discard invalid
shots, duplicate sequence numbers, nonfinite vectors, stale life IDs, excessive fire rate and impossible
muzzle transforms. Team projectiles may pass friendly planes but still hit world scenery. Hits on giant
avatars/scenery stop projectiles without awarding combat points.

Two default pellet guns provide 40 nominal damage/second against 120 health (three seconds ignoring travel,
misses and first-shot timing). Test all legal whole-loadout extremes; a six-gun heavy must not be judged by
one-gun metrics. Pencil 260 damage means ordinary planes usually die, heavy 300-health reference survives
with 40. Eraser damage is 30. Table data defines all six gun families.

| Weapon | Damage | Weight | Speed (studs/s) | Fire timing |
|---|---:|---:|---:|---|
| Paper Pellet Gun | 2 | 2 | 1500, one long flat arc: true for ~340 studs, can hit to ~750 | Hold; 0.1 s per shot; 30 shots then 1.5 s cooling |
| Point Popper | 2.5 per lead, 14 leads | 3 | 660, ~140 studs range | One click, two pops 0.2 s apart; 1.4 s from click to click; two Poppers fire together |
| Staple Burst Gun | 4.7 (14 a burst) | 2 | 1450, ~800 studs range | Hold; 3 shots, 0.09 s apart, each kicking the aim up 0.75 degrees (Recoil, below); 1.05 s between burst starts (2026-11-08: 13.3 a second like a Pellet's, was 17.5 and ~900 studs) |
| Thumbtack Shooter | 6 close in, 3 at 300 studs, 2 at 500 | 2 | 900, ~500 studs range | One shot per click, up to 3 a second |
| Spitball Straw | 3, and it sticks; each stuck one soaks 1 a second and makes every hit on that plane 5% harder | 1 | 600, ~350 studs range | One shot per click, up to 2 a second |
| Rubber Band Repeater | 1.8 | 2 | 1400, ~1050 studs range | Hold; 0.06 s per shot; 80 shots then 1.5 s cooling |
| Precision Paperclip | 12 to 150 studs, 60 at 600, 120 from 1000 on | 2 | 3600, ~2420 studs range | One shot per click; mounts take turns, 3.75 s reload each; aim help 2.5 degrees |
| Stubby Crayon | 40 | 4, heavy mount | 600, ~450 studs range, drop 8 | One shot per click, 2 s reload |
| Guided Eraser | 30 | 3 | 200, slowing to 110 | Click to launch unguided or hold through the 1.5 s lock; 4 s reload |
| Pencil Launcher | 260 | 5 | 650, ~1800 studs range | One shot per click, fires on the click; 4 s reload |

A saved plane that got too heavy loses its cheapest guns until the weight fits, when the save loads (`Catalog:fitMounts`; Alan 2026-12-22).

Only automatic weapons (pellets, rubber bands, staple bursts) keep firing while the button is held; every other weapon fires
once per click (Alan 2026-11-07). On phones, holding FIRE (or auto-fire) keeps those firing as each is ready: the client
sends `repeating` with the trigger (`CombatService.receive`). Bots press again for each shot.

Speeds above are launch speeds. Unguided shots lose speed with distance (drag, down to 55-70% of launch speed at the end of
flight) and fall a little (drop, 80 studs/s^2 for pellets down to 3 for pencils); `drag`, `drop` and `lifetime` in
`config/catalog.json` set the range. Range runs pellet < staple < rubber < pencil < paperclip. Erasers keep their own rule below.

Past its range (the end of `lifetime`) a shot doesn't vanish: it slows hard (`combat.shot_fall_drag`) and arcs down
(`combat.shot_fall_gravity`) for up to `combat.shot_fall_seconds`, nose first, and still hits with its usual damage
(`CombatRules.shotOffset`; a weapon's own `fall_drag` and `fall_gravity` replace the shared ones: the Pellet's keep its curve even, with no
sudden braking, Alan 2026-12-22; an Eraser whose time is up stops seeking and falls the same way, `CombatRules.eraserFall`).
A weapon with `leads` (the Point Popper) fires that many shots at once (`CombatRules.leadFans`): they fly in one tight
bundle for `fan_after_studs`, then spray out in a circle: one lead straight on, five round an inner ring, eight round the outer one, each starting
straight up. The ring opens at one steady rate, `fan_studs` out by `fan_full_studs` (`CombatRules.fanRadius`). A plane
seen from behind is a thin T: all 14 leads hit to about 90 studs, 8 at 105,
and 5 near the end of its range. Its DPS counts every lead. A weapon without its own model can borrow another's
(`Aircraft.STAND_IN`, empty now). The four newer weapons keep the hit box they were balanced with (`Aircraft.AMMO`:
pellet, staple, pencil and pellet ammo boxes); a piece named `clear` is see-through plastic (`plane_pieces.py`), and the
Popper's lead draws thicker than its hit box would make it so it can be seen.

A fold made by a falling shot pays the fold-at-a-distance bonus ([economy](economy-and-shop.md)). See
[the decision](../decisions/2026-11-07-four-new-weapons-and-falling-shots.md).

A Spitball sticks to the plane it hits (`sticks` in the catalog; `FlightService:spit`), up to 5 on a plane in all,
whoever shot them; a hit on a full plane knocks the oldest off (`CombatRules.stickSpitball`). Each one is weight
(Alan 2026-11-07): it burns Lift 50% faster, slows the plane 6% and pulls it down 2.5 studs/s (a full load: 3.5x Lift
burn, 30% slower, sinking 12.5 studs/s, so holding height takes about a 10 degree climb; `spitballLiftBurn` /
`spitballSpeed` through `BoostSpeedFactor`, `spitballSink` through `Updraft`, so bots feel it too). Each of your
spitballs still stuck when the plane folds counts as 4 damage toward credit (`spitballCredit`): about 3 earn an
assist; if the plane goes down with no hit in the last 15 s, the most spitballs gets the fold. None fall off for 6 s
after the last hit, then the oldest every 3 s (`CombatRules.spitballsLeft`); any fan blows them all off, landing at the desk
clears them, and a new plane starts clean. While stuck, each one soaks the paper (Alan 2026-11-08: wet paper falls apart):
`combat.spitball_soak_damage` (1) a second (Alan 2026-11-08: one launcher hitting every shot does 6 + 5 = 11 a
second, the weakest gun but comparable; a fully soaked plane takes up to 60 more without a fan), as its shooter's damage toward the fold, shedding a few paper scraps but no
hit marker (`CombatService:soak`), so a soaked pilot heads for a fan. Every plane shows a wet paper blob on itself per spitball, and your own
screen gets a splatter per spitball that slides off when they go (client `Spitballs`). No HUD counter (Alan 2026-11-07).

Thumbtack damage falls with distance the same way: full to 100 studs, half at 300, a quarter at 500. The Hangar card
says which way a weapon's damage goes.

**Recoil** (Alan 2026-12-22): a gun with `kick_deg` (the Staple) turns the pilot's nose and aim up by that much a shot, and only the
hand brings it down (`FlightController`, from `state.kick`). The aim help would hide it, so a burst's second and third shot leave as far above
the ring as the nose still is, up to the kicks so far (`CombatRules.recoil`; the client sends that height as `above` with its aim, the server
caps it). Pulled down in time, the burst flies straight. A bot's shots stray instead: its kick is 2.5 times
as hard (`BOT_KICK` in `CombatService`) and it holds down half its `trick_reliability`, so its Staples hit about as often as a person's. In Studio, Dev menu > Match > "Staple
kick" changes it in the air; live, the `balance` entry can (`weapons.staple.kick_deg`).

**Wet paper tears** (Alan 2026-12-22): each stuck spitball makes every hit on that plane, whoever fires, 5% harder
(`combat.spitball_wet_each`, `CombatRules.spitballTear`); the soaking itself isn't a hit.

Paperclip damage follows how far the shot flew (`damage_by_range` in `config/catalog.json`): 12 at 150 studs or less, 60
at 600, 120 from 1000 on, in straight lines between. Its aim help is its own `assist_deg` (2.5 degrees, everyone's is 3; a phone's shrinks
with it: `AimHelp.bend`). 1.5 was tried for an evening and was too hard. See
[the decision](../decisions/2026-11-06-paperclip-rewards-distance.md).

**The aim mark follows the whole arc, and goes only where a shot can't get there** (Alan 2026-12-22, [his words](../decisions/2026-12-22-no-target-you-cannot-reach.md)):
the ring and the diamond sit as far above the plane as the shot will have fallen when it arrives, the fall past its range counted
(`CombatRules.lead`, `flightTime`, `shotFall`), so they climb as the plane gets further off. The Pellet's is 13 studs up at 341, 41 at 500, about
135 at 700. There is a mark as long as the shot would arrive flying forward faster than it falls (`CombatRules.marked`); past that, and where no aim
gets there at all, the ring, diamond, bracket and line are gone. Out to: Pellet about 750 studs, Popper 230, Spitball 395, Crayon 540, Thumbtack 555; Staple,
Rubber Band and Pencil 1,000 (never past that, except the Paperclip, which pays for long shots). With two guns, one mark can show without the other.
A mark that shows stays to the very end and a new one needs 10 studs to spare, so it doesn't flicker. Without a mark nothing bends the shots
(`FlightState.leadFor` is nil). Bots aim and hold their fire by the same rule. The small dots over far planes stay: they say where the enemies are.

A paperclip aimed at you glints (`ClipGlint.luau`; Alan 2026-11-06): the enemy is over `combat.glint_min_studs` away, in
clear view, and their nose has stayed within its own `assist_deg` of hitting you for `combat.glint_hold_seconds`. In view, a
bright flash on their plane; out of view, a reddish glint spread along the bottom of the screen, leaning to
their side. No sound and no picture file. In Studio the attribute `DevGlint` on `ReplicatedStorage.FlyFightPaper` makes
every enemy glint, to judge the look; `DevGlintPeak` there sets the red glint's strength live.

A quick click on a burst weapon stays held until the burst's last round is out, so every round leaves on a fresh aim
(CombatController). Before 2026-11-06 the later rounds of a tapped burst flew along the plain nose. The lead ring
already used each weapon's speed, drag and drop.

Automatic weapons fire while held at per-mount cadence. Burst staples queue three rounds with 0.09-second
spacing and 1.2 seconds between burst starts; releasing before a new burst stops new bursts. Paperclips and
pencils require a press, not unlimited server repeats. Erasers can launch on a press or while held with a
complete lock, subject to their per-mount reload and active-shot cap. Identical semiautomatic launchers
in a group fire one ready mount per press using stable round-robin order. One press must not spend both
pencils. Each mount's readyAt changes only when that mount fires. Assign buttons by the lowest-numbered
filled mount, never by weapon family. The hangar refuses a third type and labels filled mounts L or R.

Each pellet shot adds 1 heat, with a limit of 30 per mount; rubber uses a limit of 80. Releasing the trigger
drains heat at the limit divided by 1.5 seconds. The shot reaching the limit fires, then that mount cannot
fire until all heat drains over 1.5 seconds, even if the trigger stays held. Other mounts remain independent.
The server enforces this for players and bots; predicted shots use the same heat rules and respect server
cooling deadlines. Each button with a cooldown gun has its own heat bar labelled Left or Right; it fills with
heat and turns red with "Cooling" during cooldown. If both buttons have cooldown guns, show both bars.

Reload continues through flight/overlay/service. Existing mounts retain their cooldowns after repair/refold.
Replacing a type cannot finish an in-progress cooldown early: new types start their normal initial reload
at service completion, and reused mounts retain any later prior readyAt. A real respawn creates a new life
with spawn rules. Do not use ordinary repair/refold to reset projectile counts.

A player's guns meet at the range of the target they're aiming at (the client sends it with the aim; the server clamps
it to 20-3000 studs, and `Aircraft.converge` keeps the 20-stud floor for the shots drawn on the shooter's screen too:
without it a target on top of your plane, at a wall, drew both streams backward past the tail, Alan's clip 2026-12-14);
with no target, at the weapon's full reach, so the streams never cross on the way (Alan
2026-11-06: an X past 150 studs); a bot's at its lead point (2026-11-08; until then bots kept
`combat.gun_convergence_studs`, 150, which is now only the fallback). Fixed at 150, the two
wing guns crossed and flew past either side of a plane seen from behind at 300 studs even with the dot red on the
ring (measured 2026-10-19; Alan: "the shots don't make it"). After the fix, Play: 12 of 12 aimed pellets hit
targets crossing at 220 studs, and 6 of 6 at 130.

### Guided erasers
Initial lock: 1.5 seconds of valid target alignment/visibility within 750 studs. Incoming warning on the target.
Launch speed 200 studs/s through 250 studs flown, then falls linearly to 110 studs/s (0.55x) at 750 studs
flown and stays there. At 500 studs flown, speed is 155 studs/s. Use distance traveled along the shot's path,
including turns, rather than distance from the shooter. Client visuals follow the same slowdown.
Turn limit 90 degrees/s; eight-second lifetime. Guidance loses useful tracking behind solid
cover; retain last observed direction briefly (at most 0.4 seconds), then fly unguided to impact/expiry rather
than knowing the target through walls. No reacquisition through scenery. Erasers must visibly be avoidable.

At most TWO active erasers per pilot across all mounts. Register before spawning and release exactly once on
impact/expiry/removal. A full cap blocks launch without consuming a ready barrel's reload. Death/preset swaps
cannot free the cap while old missiles still exist. Initial death policy removes that pilot's surviving
projectiles with actual destruction callbacks; normal refold retains live projectiles and the cap. Multiple
attackers can each have two; this is not a global target shield.

## Code
| File | What it does |
|---|---|
| `src/client/CombatController.luau` | Mouse buttons to weapon groups, sends shots to the server |
| `src/client/CombatEffects.luau` | Your own shots drawn on the click frame, tracers, hit markers, damage ring |
| `src/client/Spitballs.luau` | Wet blobs on planes and the splatter on your screen for stuck spitballs |
| `src/client/WeaponMotion.luau` | Launcher pieces moving when they fire (under a shape skin, from the moved gun) |
| `src/shared/CombatRules.luau` | Heat, reloads, bullet drop and drag, eraser homing, hit tests |
| `src/shared/WeaponLoadouts.luau` | Weapon choice to a legal starter loadout |
| `src/server/CombatService.luau` | The server's final word on every shot and hit |
| `src/shared/Balance.luau` | Live balance: the Configs entry `balance` changes listed numbers between half and double, from the next match on. `tests/unit/Balance.spec.luau` |

## Tuning numbers
**How balance is tested** ([Alan's choice](../decisions/2026-12-21-balance-by-simulation-then-bot-matches.md)):
1. **Simulation:** `py -3.11 tools/balance_sim.py sweep --levels 10,40` flies thousands of made-up matches in about a minute with
   the game's own numbers, so whole planes (guns, parts, booster) are judged together. `check` compares it with the saved real
   matches: run that first, and after any change to how bots fly or guns fire (its rules are copied from `BotService`,
   `CombatService`, `FlightRules`, `CombatRules`). Plane shapes: `tools/plane_shapes.json`, measured in Studio. It can't see the
   town, wall crashes, team play or a real person's tricks.
   (2026-12-22: its bots repaired 16 times more often than live ones; fixed. It agrees with the real matches better, 0.41 from 0.32, and a takedown takes 150 damage, as live; folds a match are now too many, 70 against 55.)
2. **Bot matches:** `python tools/weapon_test.py ruled 2` plays muted matches in the open First Fold Studio with five planes at
   one skill, and prints how often each wins its duels (about 9.5 minutes a match). Studio only: the workspace attributes
   `DevBotBuilds` (`BotService`) and `DevBalance` (`RoundRuntime`).
3. **Real players:** `python tools/read_matches.py` once strangers play.

The records are nearly all bots, so agreeing with them does not prove the simulated *people*: they need everything people have. Without the
aim help the big gunships looked weak and the Paperclip fair, both wrong (2026-12-22). New behaviours can be tried before they are built: the
fields read in `weapon_rows` that the game doesn't have (`breath`, `share`, a flutter through `fan_studs`). Simulated people never pull a
kicking gun down; bots do, by their skill.

Six guns were rebalanced on 2026-12-22: [the decision and the results](../decisions/2026-12-22-paperclip-bolt-action-pellet-weaker.md).

Both tools take `--balance '{"weapons.pellet.damage":1.6}'`: numbers on trial, without touching the game's own.

**Live balance (2026-12-20, Alan: a safety net for a game-breaking number between updates).** Creator Hub > Configs >
the entry `balance` (JSON) holds only the changed numbers, for example `{ "weapons.pellet.damage": 3 }`. The server takes it
as each match starts and gives it to every player's game (the root's `Balance` attribute), so no fight changes under anyone.
It may change: each weapon's `damage`, `shot_interval`, `burst_period`, `shots_before_cooldown`, `cooldown_seconds`,
`projectile_speed`, `kick_deg`; each part's `base_speed`, `base_health`, `base_turn`, `base_lift` and `*_delta`s; each booster's
`boost_seconds`, `speed_factor`; `combat.respawn_seconds`, `combat.spawn_protection_seconds`. Anything else, or a number
under half or over double the game's own, is ignored. An empty entry puts the game's own numbers back. Seen in a muted Play:
`combat.respawn_seconds` 8 made the server's refold time 7.9 s at the fold instead of 4; a price was refused.
`config/catalog.json` `weapons` (damage, speed, drag, drop, reload); `config/gameplay.json` `combat`.

## Related
- [Combat approved](../decisions/2026-10-07-combat-approved.md)
- [Eraser fires on any click](../decisions/2026-10-13-eraser-fires-on-any-click.md)
- [Damage and deaths](damage-and-deaths.md)
- [Planes and hangar (mounts)](planes-and-hangar.md)
- [Playtest 2026-10-13](../playtests/2026-10-13.md)
- [Milestones](../plan/MILESTONES.md)
- [Glossary](../GLOSSARY.md)

Back to [HOME](../HOME.md)
