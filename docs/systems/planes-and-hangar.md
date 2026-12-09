# Planes and hangar

## What the player sees
A plane is four parts (nose, wings, body, tail) plus weapons on mounts. Slim bodies are fast and fragile, heavy bodies are tough and slow and carry more. In the hangar you build, compare, save and name five builds (click the name, up to 20 letters, Roblox-filtered). In the [Range](tutorial.md) it edits the Range's own five instead. Weapons that can't fit are crossed out with a crayon X saying why.
The hangar opens on the build you fly; saving makes a build the one you fly next, and at your desk **Save & fly – 120
Paper** also refolds it. Switching builds with unsaved changes asks first.

## Where it stands (2026-12-06)

- **Mythicals draw their own gun (2026-12-09; the Dragon and the Origami Crane so far):** a skin with a `gun` entry in `config/skin-shapes.json` hides the plane's guns and draws its own at four fixed spots (slot 1 left inner, 2 right inner, 3 left outer, 4 right outer; an empty slot shows nothing), in one of three models by the weapon's weight (`class` in the catalog: light, medium, heavy). The Dragon carries **hatchlings** under its wings at 0.75, 0.9 and 1.05 of a fifth-size Dragon; the Crane carries **paper blossoms** on stems (bud, half open, full bloom). The drawn shot starts at the themed gun's muzzle (the hatchling's mouth, the bloom's middle) and joins the real path as moved guns' shots always have; where the server's shot leaves, its speed, damage and hits do not change. The gun's hit and crash shapes move to the themed gun. Models and pictures: `assets/models/skins/guns/` (uploaded 2026-12-09, Alan's go; `tools/upload_mythical_guns.py`). The Dragon's shots are drawn as fire (`FireShot.luau`; Alan's four beats, 2026-12-09). **Not built:** the Crane's themed shot, the hover, and the other four Mythicals' guns. **Seen in Play only with two light guns** (buds, small hatchlings); medium, heavy and the outer pair are covered by tests, not yet looked at.
- **Boosters are being remade (2026-12-06):** balloon rocket, rubber-band propeller, twin bottle rockets ([decision](../decisions/2026-12-06-boosters-become-balloon-propeller-bottle-rockets.md)). The propeller is built in Blender to its measured plan (`tools/art/propeller_booster.py`; shape checks pass, painted: `.planning/boosters/propeller/round-12/check.jpg`, on the starter: `.planning/boosters/propeller/preview/for-alan.jpg`). Its Roblox pieces are uploaded (2026-12-06, all approved): nine pieces wearing one picture in `assets/models/planes/booster-propeller/` (ids in its `uploads.json`, a spot for each body in `pieces.json`), skin copies in `planes/skin-sheet/` (listed in `config/skin-pieces.json`; shown on five builds in `.planning/boosters/propeller/pieces/`). **In the game since 2026-12-06 (files; the place file gets it at the next save and rebuild):** `plane_pieces.py` writes the Spool Booster's model from that folder (`BOOSTERS`), pieces in the booster's own frame with a `Spot_<body>` attribute per body; `Aircraft.build` hangs it at that spot, the propeller resting at 45 degrees; only the tight band is fitted (the other two wait in the model's `boost_spool-spare` folder for the client to swap in, so they can't be hit or crash); under a whole-shape skin `SkinFit` lifts it by its strap. Seen in Play on all six bodies, both teams and free-for-all, two printed skins and the seven whole-shape skins: `.planning/boosters/propeller/in-game/`. It moves on every screen (`BoosterMotion.luau`, numbers in `BoosterSpin.luau`): five turns a second while its plane boosts, a wind-down of about 1.3 s that ends on the resting pose, one backward turn when the tank is topped up, and the tight, medium or slack band by thirds of the tank; a local copy is drawn moved while the real piece hides, as with the guns (seen on a flying plane in Play, 60 frames a second with 12 planes, one of them with the propeller: `.planning/boosters/propeller/in-game/spin-and-band.mp4`). Not done: wind streaks, its sound, the new name, and frame rate with all 12 planes carrying it. The Balloon Booster (2026-12-06): plan and painted preview OK'd, built in Blender on `tools/art/booster_kit.py` (`balloon_booster.py`), its picture and eight pieces uploaded (`assets/models/planes/booster-balloon/`). **In the game's files since 2026-12-06** (the Elastic Booster's id, `boost_band`): `plane_pieces.py` writes its model the same way, with the limp balloon in the `boost_band-spare` folder and the balloon's `Anchor` and `NeckDrop` on the model; the balloon itself is no hit or crash shape (`HitShapes.place` skips the piece with `Role` "tank"; the straw, strap, tape, neck and clip count). On every screen (`BoosterMotion.luau`, numbers in `BoosterSpin.luau`) the balloon thins and shortens toward its top-back point as the tank empties, the knot and clip ride up with its neck, the limp balloon stands in at 15% and below, and a top-up puffs it up with a 10% bulge over 0.25 s. The balloon, its limp twin and its neck never wear a skin (Alan); the strap's halves do (their two skin copies were uploaded 2026-12-07; the place gets them at its next rebuild). Seen in Play on all six bodies at four tank levels, both teams, two printed skins and six whole-shape skins, and filmed draining, limp and puffing: `.planning/boosters/balloon/in-game/` (Alan: "the baloon looked good", [note](../playtests/2026-12-07-balloon-booster-pictures-and-film.md)). Not done: its air jet, sound and new name. The Twin Bottle Rockets (2026-12-07): plan and painted preview OK'd, built in Blender on `booster_kit.py` (`bottle_booster.py`), picture, twelve pieces and three skin copies uploaded (`assets/models/planes/booster-bottles/`). **In the game's files since 2026-12-07** (the old Twin Booster's pieces are gone from `pieces.rbxmx`): see-through bottles (plain green plastic, 65% see-through, no picture), and the soda in each stands as high as the boost tank is full, sinks toward the bottle's bottom, shows nothing when empty and sloshes a tenth too high for a quarter second on a top-up; shots pass the soda (`Role` tank); the label and strap wear a printed skin. Checked in Play on all six bodies, both teams, three printed skins and one real flight (soda matched the tank at every reading): `.planning/boosters/bottles/in-game/`. Alan (2026-12-07): the caps wear the skin too; their skin copy is uploaded on his go (approved; `skin-sheet/boost_twin-caps.fbx`, in `config/skin-pieces.json` and the 30 printed skins' looks; preview `.planning/boosters/bottles/preview/for-alan-2-caps-wear-the-skin.jpg`). **The gush is in the game's files (2026-12-07, Alan: "yes build the gush"):** when a boost starts with soda in the tank, both caps spray plain balls of soda and foam in a cone for a quarter second, then it cuts off; gone in half a second; numbers in `BoosterSpin.GUSH` (preview: `.planning/boosters/bottles/gush/`). Caps and gush checked in Play (2026-12-07, tests 907/907): the caps wear four printed skins, the gush starts with the boost, is gone in half a second, does not show while boost is held or on an empty tank, and in a real flight goes straight out the back; from the pilot's own view it is hard to see (small, under the plane, behind the white boost streak). Pictures and film: `.planning/boosters/bottles/in-game/`; Alan has not judged them yet. **Jet, streaks, sounds and names (2026-12-07, Alan's OK on the previews):** the balloon's air jet, the propeller's wind streaks, a sound for each booster and the names Balloon Booster, Propeller Booster and Twin Bottle Rockets are in the game's files and seen in Play (tests 911/911); Alan played them the same day ([note](../playtests/2026-12-07-boosters-in-play-effects-and-sounds.md)): the old white streak behind a fast plane is removed; the three changes he OK'd as beats are built and filmed in real flights (2026-12-07, tests 915/915; films in `.planning/boosters/whole-hold/`; Alan: "yes to all three"): the bottles spray and sound for the whole hold, the balloon's jet and hiss run to the empty tank, and an airstream shows on the player's own screen ([flight](flight.md)); Alan's answers the same day: loops, streaks, the propeller's sound and the caps under skins all right, loudness set by his ear with a dev slider (0.15 / 0.2 / 0.15: [sound](sound-and-effects.md)); frame rate with all 12 boosting not measured (his word: move on; counts in the decision note). Open: under the Shark Jet no booster shows, old or new (its belly line in `config/skin-shapes.json` sits above the drawn belly); spinning, the blades would reach 0.11 to 0.13 studs into the Dragon's belly on the two gunships and graze the Stealth's (at rest they clear).
- Customize groups skins and trails under Common, Rare, Legendary and Mythical dividers. Each tier has its own paper colour. Locked cards are dimmed. Select one for a full-colour preview, or select an owned item to wear it.
- The binder holds 16 Common (eight added 2026-12-06), twelve Rare (Treasure Map, Cherry Blossom, Chrome and Graffiti added 2026-12-06/07), five Legendary and two Mythical skins; the Skins tab scrolls. Sixteen trails drop from Trail chests. Folded Petals and Dragon Embers come with the Mythical skins. Each player can wear one skin and one trail across builds. Both the binder and the Shop open a chest on their own screen. [Chest prizes and purchase choices](economy-and-shop.md#classroom-treasure-chests).
- The chest opening aligns three illustrated poses at the rear hinge. The card leaves room to see the whole open case. Each of the eight cases has a dedicated 1024px open image.
- On the Trails page the plane starts facing up, slightly turned and seen from behind and above. Its exhaust streams down a ruled sheet, whose lines bend under the cloaking wake. Dragging the plane holds the chosen view.
- The Ninja's scarf follows the plane's movement and its wing blades catch the light. Shark Jet breaches, Hot Rod's flames move and its pipes backfire, Stealth's lines glow, and Race Car gets a traveling reflection. [Ninja flight check](../playtests/2026-11-17-ninja-in-flight.md)
- Common skins cover the plane and booster with printed sheets. [Common skins in Play](../playtests/2026-11-16-common-skins.md) Rare skins add moving layers within 200 studs, on the upper faces and, in step, on the undersides (every layer but the words: Comic Book and Graffiti keep theirs on top, [decision](../decisions/2026-12-06-skin-ladder-and-next-skins.md)). Skins cover the team square and circle on the wings. [Rare animations and performance in Play](../playtests/2026-11-16-scripted-looks-check.md)

Shape skins are
fitted by `SkinShapes.luau` from `config/skin-shapes.json` (the crane: five pieces uploaded 2026-11-13, guns hung under
the wings with their whole length under the wing, drawn shots start from the moved gun and slide onto the real shot's path within 15 studs (2026-11-16: drawn the whole way
1-3 studs off, hits looked like misses), its moving pieces (`WeaponMotion.luau`)
move from there, the real ones staying hidden at the desk too; the body's belly stops at the real body's bottom
and its roof is low, and the wings, neck and tail join the stretched body's side edge; boosters wear its printed sheet,
uploaded 2026-11-14, and move straight up or down, never turned or resized, until their top touches the belly's middle,
`ref.keel` in the config; their tape strap's top tucks inside) ([skins plan](../plan/SKINS-PLAN.md)). Under a shape skin
the server turns the real wings' hit and crash shapes up to the skin's wing angle and puts the guns' and booster's where
the screen draws them, by the same fit (`SkinFit.luau`; built 2026-11-14, checked in Play: wings 32 degrees, same size,
guns and boosters exactly on the drawn ones; boosters within 0.04 of touching the belly, mesh against mesh, on all 18
body and booster builds; not yet flown past walls). **The Dragon keeps its proportions and is the hitbox** (Alan 2026-11-15): one mesh and one 1024 picture set (colour,
bumps, shine, metal, the eye's glow), drawn at one size, never stretched, for the
Dragon and all five Legendaries: **as much of the chase view as the same plane without a skin** (Alan 2026-11-19, after
"as long or as wide as the plane, never bigger" of 2026-11-18 drew skins at 2.4-5% of the screen against the plane's
6.8-7.7%). `config/skin-sizes.json` holds, per skin and body, how many times "as wide as the plane" it is drawn with each
wing (nose_0, tail_0) and what each other nose and tail multiplies that by (a long nose pushes the centred skin away from
the camera); `tools/skin_sizes.lua` measures it in Studio's Edit (rays through the 1280x720 chase camera on the precise
shapes, within 1% of the drawn triangles; about 2 minutes for all six bodies) and `SkinFit.screenSize` reads it. A mix not
in the table falls back to the 2026-11-18 size. Measured: plain planes cover 0.8% (Swift Fold, Swept Wings) to 8.6%
(Toilet Roll Gunship, nose and tail 3); skins land within 1% of that on the four check builds, and within 5% on 207 of
216 mixed builds (worst 11%, the Swift Fold with nose and tail 3). Skins can be thinner or thicker targets than the plane
and up to 1.3 times as wide (Alan: "it's just cosmetic"; the plane's weight, health, lift and speed don't change; the
contact gate grows with the hit shapes). Alan's Play look 2026-11-19: "sizes look right". Centred on the plane, wings at its wing height (`even` in the config; `Aircraft.build`
stamps the build on the plane). On the server its own precise shape replaces the body, nose, wings and tail as the hit
and crash shape (`HitShapes.place`). **The five Legendaries hit and crash with a hidden trimmed copy** (`hullHit`, Alan
2026-11-18): the drawn skin less its extras (the Race Car's spoiler, the Shark's top fin, the Ninja's scarf), every tall
fin cut flat where a normal tail fin ends (0.10 of the length above the skin's body top: about half of each), made by
`tools/art/skin_hit_hulls.py` (one FBX, one upload, `.planning/skins/hit-trim-preview.jpg`). **Guns under a big skin (Alan 2026-11-19: they floated and their clips showed from above):** each gun hangs at the nearest spot to where it hung before where its clip (the patch of its top within 5% of its height: the spitball's cup, the eraser's two hooks, the thumbtack's rim, the crayon's band; traced as strips, not a box) is fully under the drawn skin seen from above with a whole grid cell to spare, clear of the other gun on that side, on its own side of the middle (under the skin's body when the wing can't hide it) and where the underside over it has no wall or gap a flat top can't touch across (else the smoothest such spot; else hidden to half a cell). It touches by its crown (the top 1.5%: a cup's rim or a hook's ends sit lower), at the highest of the four nearest grid cells, so it tucks a hair into the skin rather than float; tilted to the slope (at most 15 degrees, points in a gap left out). `config/skin-undersides.json` holds each skin's underside as a 0.1-stud grid at its own size and each weapon's `clips` and `crowns`, measured by `tools/skin_undersides.lua`; `SkinFit` hangs the guns, so hit shapes and shots follow (1.6 ms a plane, 18 ms at worst for a Rubber Band plane that fits nowhere). Measured on all 5,040 legal body x wings x weapon x slot guns under the six even skins (Edit-mode rays on the exact triangles, 2026-11-19): every gun but the Rubber Band Repeater hides its whole clip; one gun floats over 0.1 studs (an eraser on the Race Car, heavy body, 0.11); 7 tuck 0.15-0.94 into the skin (none shows above it; Rubber Band and one spitball on heavy bodies). The Rubber Band Repeater's full-length rail fits nowhere: all 251 stick out at both ends, centred on the wing front to back (Alan's rule, [decision](../decisions/2026-11-14-shape-skin-model-sheets.md)). The crane keeps its own rule (guns turned with its wings). Alan 2026-11-19: "it looks good" (full test run skipped on his call). The Dragon has nothing that tall and keeps its one shape; guns hang under its wing outside its body, the booster under its
belly. Its boosters wear its printed sheet (its own body scales at the body's scale size, `picture` in `config/looks.json`; Alan saw it in Studio 2026-11-16: "its good"). Not checked in Play yet; the monorail train still tests the corners of each crash shape's box, which for the
Dragon reach past its wings.
The shelf's big photo and its cubbies wear your skin too, and so do the desk menu's big photo and its pinboard of
loadouts and presets (2026-11-14: under the crane the big photo showed the real plane under it, the pinboard no skin);
a crash crumples into a ball of the skin's printed pieces.
Every skin card can be previewed before owning it. The Studio-only Dev: skin button can also try one in flight. The server wears the
tried skin too, unsaved (`HangarService` "devSkin"), so a shape skin's hits and crashes follow it (2026-11-16: before that
the server kept hitting the plain plane under a tried-on Dragon).
The hangar keeps each plane photo between clicks and swaps a new plane in only once it has loaded; after a buy the
server sends the fresh profile at once. Playtest fixes and Alan's replay: [notes](../playtests/2026-11-13-crane-and-skins-tabs.md).

**Hangar buying, built and checked in Play 2026-11-12 (Alan's notes, [playtest](../playtests/2026-11-12-shop-window-and-hangar-buying.md)).**
A part above your level is greyed with a drawn padlock and "Level 20"; one you can buy shows "3,500 Paper"; card words
are bigger (gear cards show size and weight only). Trying on a part you don't own: a yellow "3,500 Paper" button, a green Robux button with its price
(`Customize.unlockRobux`, the approved table) and Cancel, in one row (Alan 2026-12-05, layout A: "looks good"); above
your level the Paper button is greyed with a padlock and "Level 20". A locked part's Robux is the part plus a skip that
falls as you level, both halves on the line above the buttons ([decision](../decisions/2026-12-05-hangar-buy-row-and-skip-level-price.md)). Buy without enough Paper opens a "Not enough Paper" note over
the sheet with Get Paper (the shop) and Unlock now. A card click clears the last buy's reply. Gear cards: a slimmer Hit
row so size and weight read bigger. The note dims the whole screen (past the sheet). Pictures: `.planning/hangar-buying/`
(not in git). Alan OK'd the pictures 2026-11-12 ("it's good").

**Guns touch the plane (Alan 2026-11-11: they floated).** Every gun hangs by its highest point (`Aircraft` `topOf`):
on the body pair from the wing root (`ROOT_UNDER`, per wing set), on the wing spots from the wing (`Mount1`/`Mount2`,
`tools/art/plane_pieces.py`), and a crowded gun shrinks toward its top. The pellet gun hangs upside down, by its paper cradle's flat
bottom (`FLIP` in `plane_pieces.py`; Alan 2026-11-19: it hung by its straw). Checked on exact shapes in Studio: all 1,500 body x wings x weapon x spot placements touch, none pokes through.
Not yet seen by Alan.

**Presets (step 2 of the [classes plan](../plan/CLASSES-PLAN.md)):** six fixed planes, each open from its level (`classes`
in `config/catalog.json`, the newer weapons now have their own models). The Hangar shows them on their own tab; the desk
menu's "Switch to presets" flips its cork strip over to them (`DeskHangar.luau`). Players call their own builds loadouts.
A preset flies without owning its parts (`Catalog:classLoadout`, `SelectedClass`) and can't be changed; a refold accepts it
(`Catalog:isClassLoadout`). The pick isn't saved yet, like a picked build: rejoining goes back to build 1.

**Hangar rework built; Alan played it and OK'd it 2026-10-21; try-on/Select approved with the tutorials 2026-10-22** (the desk's quick menu is next) ([plan](../plan/HANGAR-PLAN.md),
[decision](../decisions/2026-10-20-hangar-build-shelf.md)): the first screen is a cubby shelf (one still 3D plane per
build, `BuildShelf`), the big photo, tape name label (click to rename), reference-style stat sheet (each row: label, five boxes, the real number; Weight "2/6"; Alan 2026-10-21) and Customize. In Customize a card click only tries the part on (crayon ring, "Trying it on"): the plane shows it and each number shows its change from what you have on now, in green or red; **Select** puts it on and it becomes what the next card is compared with; Cancel or clicking the equipped card stops trying (a part you don't own shows Buy instead of Select). Gear you own skips this: pick a spot number, click the gear, it goes on. A new name shows straight away while it saves. Booster cards say how much speed for how long. Gear fits all ten weapons on one page in shorter cards (name, Hit boxes, size and weight; Alan 2026-11-08); the box under them says what the weapon on the picked spot, or the card you're trying on, does in plain words, no numbers (Alan 2026-11-08; `description` in `config/catalog.json`); since 2026-12-05 that text and the price or level line sit together on one torn tape in plain ink (no loose lines; the Skins and Trails pages' line is on the parts pages' tape, with Find in chests / Robux / Cancel under it, [buying looks](economy-and-shop.md)). Gear comes off with Clear spot,
or every spot at once with Clear all (Alan 2026-11-11; `BuilderModel:clearMounts`; the same taped paper as Clear spot
in red, `hangar/source/button-red.png`: the green one recoloured, tape kept, uploaded 2026-11-11); Customize is a binder (`HangarCustomize`) with index tabs (Body, Nose, Wings, Tail, Gear, Boost), the 3D plane
on the left page, cards on the right, a page turn when switching tabs. Art uploaded 2026-10-21
(`assets/ui/hangarshelf/`, `UIAssets.hangarShelf`). Not yet seen in Play. The desk's quick menu has its own design
([decision](../decisions/2026-10-22-desk-quick-menu.md)).

Earlier (2026-10-18):
Softer coloured-paper team colours in (checked in Play: every plane red 214,78,72 / blue 70,128,214). Paper
textures on every part and booster (107 pieces; Classic in `paper-sample/`, the rest in
`assets/models/planes/paper-set/`), checked in Play in both team modes and free-for-all; `tools/art/plane_pieces.py` picks up any piece with a "mesh"
id in `paper-sample/` or `paper-set/uploads.json` ([decision](../decisions/2026-10-18-paper-look.md)). `Aircraft.paint` tints a textured piece through its SurfaceAppearance.
Plane parts redone (Stage 8). Smart weapon placing and the crayon X are in. Team and free-for-all colours are in.
One hangar flow ([decision](../decisions/2026-10-17-builds-change-at-the-desk.md)): Edit from the desk, Save / Save &
fly, opens on the flown build, unsaved-changes warning. Checked in Studio Play 2026-10-17; not yet played by Alan.
Weapons tab: clicking the weapon already on the picked mount takes it off; the button reads "Clear weapon spot"
(checked in Studio Play 2026-10-17).

## Rules
*Moved word for word from the old rulebook (GAME_SPEC.md, version 1.0). Starting tuning, not tested balance.*

Use studs, seconds, degrees in configuration; normalize internally where needed. Every actor has a unique
actor ID, controller type (internal), life ID, participant ID and match ID. A loadout has four structure IDs,
ordered weapon mounts, optional utility ID, and at most two distinct weapon types. Never equate a bot actor ID with
a Roblox UserId. Validate catalog versions and references server-side.

Each body has base speed/health/turn/Lift. Other parts contribute additive deltas. Equipment mass is the guns'
weight (the capacity they use: one weight per gun, Alan 2026-11-08) plus the booster's own hidden weight. Formulas:

```
health = clamp(body.base_health + sum(part.health_delta), 45, 400)
speed = clamp(body.base_speed + sum(part.speed_delta) - 2 * equipment_mass, 45, 155)
turn = clamp(body.base_turn + sum(part.turn_delta) - 1.5 * equipment_mass, 45, 240)
full_lift_seconds = clamp(body.base_lift + sum(part.lift_delta) - 1.5 * equipment_mass, 45, 125)
```

Apply archetype speed ceilings as an additional guard: heavy 95, standard 135, slim 155. Display final derived
stats before purchase/equip. Equipment mass never appears in the health formula. Collider size follows the
visible body scale; it cannot shrink to slim while keeping heavy mounts. Large bodies must retain a maneuver/
speed disadvantage after legal part combinations. Use stat enumeration to catch unintended dominant builds.

Starter: classic standard body/parts, two pellet guns, no utility. This yields 120 health, 106 speed,
167 degrees/second turning, and 90 seconds Lift. A Toilet Roll with a Pencil, two Pellets and default parts yields
180 health, 73 speed, 124.5 turning, 81.5 Lift. These are arithmetic fixtures, not measured flight behavior.

Mount rules: use ordered compatible attachment positions. Heavy accepts heavy/medium/light; medium accepts
medium/light; light accepts light. Total capacity AND mount types AND owned/level-eligible selections must
pass. No free heavy compatibility from other parts. Purchasing a weapon unlocks its type, not consumable
copies. Each utility costs mass and supplies its own boost meter; one utility slot, starter empty.
The Gunships (Alan 2026-11-08, so health times guns no longer runs away; mounts cut to 3 on 2026-11-12, still too
strong): both have three mounts, heavy, heavy, medium. The Cardboard Gunship (220 health) carries 10: two Pencils, or two
Crayons and a light or medium gun. The Toilet Roll sits midway between it and the Courier Fold on every stat (180 health,
87 speed, 135 turn, 92 Lift) and carries 8: two Crayons, or one Pencil and a medium gun, never two Pencils (Alan leaned 8
over 9; one number in `config/catalog.json`). The fixed planes on them: Bomber a Crayon and two Pellets, Carrier three
Pellets.

Precision Paperclip uses 2 capacity; Rubber Band Repeater uses 2. Weapon class still controls mount
compatibility (paperclip medium, rubber light). Saved presets that exceed capacity or contain more than two
weapon types after tuning fall back to the starter build on join, keeping their names, ownership and account
progress. A build saved when its body had more mounts keeps its guns, packed in order into the mounts that take them;
the rest are dropped (`Catalog:fitMounts`). Pending refolds still recover normally, including the once-only refund of reserved or delivered refolds.

## Code
| File | What it does |
|---|---|
| `src/client/LegendaryTrailEffects.luau` | Bends the glass wake along Stealth's flight path, opens and closes Shark Jet's jaw, draws Race Car's individual spark bursts, and bends Pollen Bloom's translucent gold plume along the same rotating gust as its grains and flowers. The plume widens and thins with distance, then fades near the chase camera. Flowers follow the recorded flight path at the fraction set by `travel` in the trail settings. Their lifetime stretches to cover the same path at that speed. The gold fades across intersecting surfaces to hide hard edges. Loose gold grains drift outward. Coin Spray uses the same path history for slow tumbling coins above sea-green water with blue edges. Raised foam uses a separate moving mask over the wave crests. Cherry Petals starts just inside the printed tail opening at wing height. Pink fades to white behind the original petal mesh. Petals flutter, spread and fade as they pass the camera. Spray Paint starts at the same outlet and fans into five bands with a fine spray texture. Drops take their band colour and regain their water texture when reused by water trails. Treasure Path spaces flat brown dashes and red X marks along a single spiral that rotates around the parchment dust. The hangar scales the route to its shorter display. Volcano uses overlapping rounded clouds of soot. Each cloud rolls, expands and fades at its silhouette, with warm light on the side facing the central fire. Each bank carries two smaller rolls. A shared texture shades finer curls across the dense ash. A short spray of hot sparks marks the vent. The hangar supplies its own camera position for the cloud shading. Molten rocks follow short arcs along the recorded flight path, with tapered fire tails and smaller drifting embers. Tie-Dye forms a twisting crystal lattice. A single dye pattern crosses four cells, with broken white fold marks and shallow recesses so the spiral stays visible. An inner lattice turns the opposite way and shows through the outer layer. Before distance fading, the outer layer has 47% transparency and the inner has 11%, on top of individual facet shading. Notebook Doodles scatters about 44 marks at irregular intervals. Each pencil takes about 0.73 seconds per drawing, including the lift. It traces at a fixed distance behind the plane, then releases the drawing to drift along the line over about 16 seconds, fading as it goes. The mirrored graphite spirals and their drawings rotate together around the flight path once every eight seconds. Two miniature classroom pencils take turns drawing on the spirals. Each tip follows the end of its growing stroke, then lifts to the next drawing. The finished mark rides the same line. Without editable mesh access the original shapes fade in. Stars and hearts trace the existing folded shapes and fall back to those solid shapes if the device cannot build outlines. Devices without editable meshes use coloured wedges for Tie-Dye and connected strokes for the other continuous plumes. |
| `src/shared/Catalog.luau` | Parts and weapons, stats, which builds are legal |
| `src/shared/Aircraft.luau` | Puts the plane meshes together, mounts, team colours |
| `src/shared/BoosterSpin.luau` | The rebuilt boosters' motion numbers. Propeller: spin, wind-down, top-up twirl, which band shows. Balloon: how long and fat it is by the tank, when the limp one shows, the top-up puff. Bottles: the soda's level and width by the tank, the top-up slosh, and the spray for the whole hold (`GUSH`: a cap's balls, where each is by its age, which are out each frame). The balloon's air jet (`JET`: its puffs) and the propeller's wind streaks (`STREAKS`: how strong by the turning rate, each piece) |
| `src/client/BoosterMotion.luau` | Draws on this screen the Propeller Booster's spinning propeller and its medium or slack band, the Balloon Booster's shrinking balloon, its limp twin and the knot and clip riding up, and the Twin Bottle Rockets' soda level and their spray (plain balls from a shared pool); the balloon's air jet and the propeller's wind streaks (the same balls, see-through); starts and stops each booster's own sound on its plane (`Audio.ride`) |
| `tests/unit/BoosterSpin.spec.luau` | Five turns a second while boosting, a wind-down that ends at rest, one backward turn on a top-up, the band by tank thirds; the balloon's sizes by the tank, limp at 15%, a 0.25 s puff bulging 10%; the bottles' soda level by the tank, staying inside the plastic, a top-up's slosh; the spray's cone and reach, that it lasts as long as the boost with soda in the tank (a burst, then half as thick) and is gone a fifth of a second after; the jet's ten puffs, their reach and fade and how they shrink with the balloon; the streaks only at speed, tapering |
| `src/client/NinjaMotion.luau` | Bends the Ninja's scarf tails in response to flight and moves the reflections across its wing blades. |
| `src/client/PirateCloth.luau` | Moves the approved Pirate sails and flag on the original cloth grids. The local flight preview calls it. Pirate still needs fitting and wiring in the game catalog. |
| `src/client/LegendarySkinMotion.luau` | Moves Shark Jet's breach, Hot Rod's flames and pipes, Stealth's lights and Race Car's shine on their fitted hulls. |
| `src/client/PlaneLooks.luau` | Draws skins on this screen only: swaps each paper and trim piece for its printed-sheet copy (`config/skin-pieces.json`) wearing the skin picture plus its creases ([skins plan](../plan/SKINS-PLAN.md)) |
| `src/client/RocketSmoke.luau` | Rocket Smoke, approved by Alan after flying it (2026-12-09): a long white-hot fire with a nozzle glow, a thick white plume, three thin vapor rings with faint rainbow edges on a loop, and an open vapor cone flashed on the third ring. The ring is a free Creator Store mesh. The cone is built in code because every free cone is closed at the back. Fair play: on another plane, smoke and rings between your camera and that plane turn see-through, and the cone is always at least half see-through. On your own plane the rings and cone stay faint. It measures the plane only from parts within 40 studs of its Root. **Not hooked in yet**: `PlaneTrails` must call `new`/`step`/`destroy` for `rocket_smoke` once Codex is done editing the trail files. |
| `src/client/PlaneTrails.luau` | Leaves deepens the fold of the existing green leaf mesh. A travelling gust lifts groups of leaves, bare twigs and leafy sprigs sideways along the recorded flight path. About one in six turns yellow near the end. Draws trails on this screen only: each row of `config/trails.json` out of the tail of a flying plane wearing it. Soft smoke, sparkle dust and flat squares are Roblox particles (Roblox's own pictures); stars, notes, bubbles, cubes and the rest are small pooled parts moved every frame (plain shapes made there, or the uploaded models). The "Dev: trail" button puts one trail on every plane ([skins plan](../plan/SKINS-PLAN.md), "Trails: how it works") |
| `src/shared/SkinMotion.luau` | Where a Rare skin's moving layers sit at a moment: each layer's map from the printed sheet to its picture (slide, spin, crossing, flash, snap, slam, spray; the same sums as `tools/art/skin_motion.py`); a sprayed Graffiti word takes each plane's own place from `config/graffiti-fit.json` (`SkinMotion.fit`, made by `tools/art/graffiti_fit.py`: whole words on every wings + body pair, a new place each time round) and the Decal settings that draw it on one plane piece (`config/skin-motion.json`, `config/skin-pictures.json`; test `tests/unit/SkinMotion.spec.luau` holds the preview tool's own numbers) |
| `src/shared/BuilderModel.luau` | The build you are editing in the hangar |
| `src/client/Hangar.luau` | Main-menu hangar: the shelf screen, stat sheet, name label, plane photo |
| `src/client/BuildShelf.luau` | The cubby shelf: one still 3D plane per saved build or class (tests for classes: `tests/unit/Classes.spec.luau`) |
| `src/client/HangarChests.luau` | Chest shelf, illustrated odds sheets with rarity totals, individual chances, duplicate refunds and ownership, plus paid and earned openings. |
| `src/client/HangarWidgets.luau` | Retains the book, stat sheet, cards, scroll position and button handlers across changes in the binder. Regression: `tests/unit/HangarWidgets.spec.luau`. |
| `src/client/ChestOpening.luau` | Plays the hinged chest opening in the Shop and binder. The clasp stays on the front, the lid stays up behind the prize, and glints accompany the backpack unlock sounds. The card shows the prize, rarity, owner count and duplicate refund. |
| `src/client/ChestArtwork.luau` | Displays each chest on the shelf and aligns three illustrated poses at the rear hinge during the opening. The prize holds the full open illustration. |
| `src/client/HangarTrailPreview.luau` | Draws the selected trail in the plane's 3D preview, with the flight meshes, camera-facing smoke and a compact effect behind the fitted tail. |
| `src/client/HangarCustomize.luau` | The Customize binder: category tabs, part and gear cards, buying, Save; the rarity groups and preview, chest, wear and take-off buttons on the Skins and Trails pages |
| `src/client/FireShot.luau` | The Dragon's themed shot, for a skin whose gun says `shot: fire`: a flash in the hatchling's mouth, a fireball the size of the real shot with a short flame tail, sparks where it ends; 3D glowing shapes drawn over the real shot by `CombatEffects`, which still moves it |
| `src/client/SkinShapes.luau` | Shape skins (Legendary, Mythical): draws the skin's pieces on this screen where `SkinFit` puts them, hides what they cover, draws the guns under the wings ([skins plan](../plan/SKINS-PLAN.md)) |
| `tools/art/skin_hit_hulls.py` | Blender: the five Legendaries' hidden hit copies (extras off, tall fins cut where a normal tail fin ends) as one FBX plus each copy's box; then `tools/skin_sizes.lua` measures the skin's screen sizes |
| `src/shared/SkinFit.luau` | Shape skins' one fit for screen and server: measures the plane's parts, places the skin's pieces, and says where each real wing turns (about the drawn hinge) and each gun hangs |
| `tools/skin_undersides.lua` | Studio Edit: each whole-shape skin's underside grid and each weapon's clip and crown for `config/skin-undersides.json` (guns hang by them); run it for every new whole-shape skin or weapon model |
| `tools/skin_sizes.lua` | Studio Edit, once per body: each whole-shape skin's screen size for `config/skin-sizes.json` (with each wing, then each nose and tail); run it for every new whole-shape skin before it ships (`SKINS = { id }`) |
| `tests/unit/SkinFit.spec.luau` | Every whole-shape skin has its screen size for every body, wings, nose and tail. Under the Dragon, on four builds: one size, its measured screen size, centred, its shape replacing the body, nose, wings and tail as hit shapes, guns under its wing, booster on its belly. Under the crane, on two builds: wing shapes turn by its angle about the drawn hinge at the same size, gun shapes move by the screen's offsets, crash shapes refit on a skin change; no shape skin moves nothing |
| `src/server/HangarService.luau` | Saving builds and buying parts |

## Tuning numbers
`config/catalog.json` (24 structures, 6 weapons, 3 boosters, starter build). `config/skin-sizes.json` (whole-shape skins' screen sizes, measured, not hand-tuned). `config/skin-undersides.json` (where guns hang under them, measured).

## Related
- [Plane colours by mode](../decisions/2026-10-13-plane-colours.md)
- [Toilet Roll Gunship](../decisions/2026-10-13-toilet-roll-gunship.md)
- [Balanced bot builds](../decisions/2026-10-07-balanced-bot-builds.md)
- [Weapons](weapons.md)
- [Art: models](../art/models.md)
- [Playtest 2026-10-13](../playtests/2026-10-13.md)
- [Milestones](../plan/MILESTONES.md)

Back to [HOME](../HOME.md)
