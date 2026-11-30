# Town rebuild plan: the town from plain parts, same look

Draft for Alan's OK (2026-11-30). Follows the three approved pilots (bell tower, abacus hall, stacking-cup tower;
[decision](../decisions/2026-11-30-cup-and-abacus-pilots-go.md)). How a building is rebuilt, with the lessons:
[lessons, "Rebuilding a building from parts"](../workshop/lessons.md).

## What the player sees
The same town, building by building, with a phone join that no longer waits for the town. Up close some surfaces are
a little smoother than today (as on the abacus). Every building is shown to Alan old-beside-new, in town and up
close, before it replaces anything.

## Why (numbers, counted in Studio 2026-11-30)
- The town (`Workspace.Arena` + the rug) asks for **3,081 files**; the 46 buildings alone hold **2,368** of them
  (each piece has its own shape and 3-4 pictures). Cars, lamps, trees and the playground: ~270. Rug: 284.
- The pilots show the way: a building made of Roblox's own blocks, wedges, cylinders and balls, painted with the
  town's **7 shared pictures** (cardboard, smooth cardboard, paper, cut edge, thin edge, metal, wood, clock sticker),
  costs 0-4 files of its own instead of 16-160.
- After this plan: the buildings need **~25 files** (15 of their own + 3 new shared shapes + the 7 shared pictures),
  so the town drops from ~3,080 files to **~740**. The town's shapes the loading screen waits for: 675 -> ~95.
- Parts: today 7,101 in the town; after, **~17,000** (big towers ~300 parts each, halls ~180, small ones ~120). The
  frame-rate check runs at that number before the whole town is changed.

## How a building is rebuilt
- **Boxes, wedges and steps** are plain parts: walls, floors, window frames, glass and sills, doors, steps, toy
  bricks (Roblox plastic, free), flags, roofs (a pointed roof = blocks + wedges).
- **Round things** use Roblox's own cylinder and ball (free): tube walls, jars, logs, chalk, straws, portholes,
  water tanks, bushes. A rounded box (lunch tin, pencil tin, pencil case, glue bottle) = boxes + cylinders along
  the edges + balls at the corners, the usual Roblox trick, no file.
- **One shape used many times**, stretched to each size like the cup (each costs 1 file for the whole town, previewed
  in Studio before its upload): a **cone** (pencil and crayon tips, the spire roof, the water-tank roof, the glue
  cap, paintbrush tips), a **thick ring** (the tape roll on top of the tape tower, the tape dispenser's roll), a
  **thin wire ring** (the notebook's spiral, the binder's rings). The bell tower's arch is tried on the gateway
  first.
- **A toy on a roof that no plain part can make** (scissors, stapler, tissue puff, eraser-hall dome, pencil
  shavings, palette, lollipop swirl, egg cup, wooden arch) keeps one shape, wearing a shared material and a plain
  colour instead of its own pictures: 1 file each.
- **Colours are matched on screen in town**, kind by kind (lesson from the abacus).

## The order (biggest savings first, look-alikes together so each batch reuses the same kit)
"Files" = today's files of its own -> after.

**Step 0, no new looks: the three approved pilots go into the town.** Bell tower 160 -> 4, abacus hall 24 -> 0,
stacking-cup tower 16 -> 1. Also the one-time plumbing: a rebuilt building is saved in the project as its list of
parts, the town build puts it in place of the old pieces, and the 7 shared materials are added to the project (today
they exist only in Studio). Needs a place save (Alan's go). ~195 files saved.

**Batch 1, the five biggest after the bell tower** (~424 files -> 0 of their own + the cone and wire ring):

| Building | Files | How |
|---|---|---|
| Monorail station south | 109 -> 0 | toy-brick legs as parts; lunch tin as a rounded box; rims as cylinders; metal |
| Clock tower | 79 -> 0 | brick walls and windows; clock faces = the bell tower's clock sticker; roof = wedges |
| Notebook tower | 79 -> 0 | paper walls, ruled lines as thin parts; spiral = wire ring x many |
| Milk carton tower | 79 -> 0 | carton walls and gable top as parts and wedges |
| Brick water tower | 78 -> 0 | stacked brick floors; tank = wood cylinders + cone roof |

**Batch 2, the book family** (~358 -> 0): book apartments 76, book-stack spire 75 (cone roof), book-stack garden 64,
porthole book tower 64 (round windows from cylinders), open-book hall 40, book-stack lookout 39. One book kit: cover,
spine, page edges as cream parts with thin stripes.

**Batch 3, the round family** (~429 -> 1): tube tower 75, pencil-cup tower 71 (pencils = 3 boxes make a hexagon +
cone tip), paint-jar tower 64 (cylinders, drips from balls), crayon-box tower 64, tape-roll tower 63 (thick ring),
pencil-pillar tower 52, sharpener tower 40 (shavings shape: 1).

**Batch 4, the tall boxes** (~441 -> 1): tissue-box tower 64 (puff shape: 1), cereal-box tower 64, banner tower 64,
monorail station north 64, gateway towers 64 (the bell tower's arch if it fits, else +1), pencil-case bridge 64,
juice-carton tower 57.

**Batch 5, the halls with a toy on top** (~425 -> 7): ring binder 47, jenga 43 (wood blocks), pencil-case hall 40,
scissors gate house 40 (1), glue tower 39, tape dispenser depot 39 (1), paint-palette school 37 (1), sweet shop 37
(1), eraser hall 36 (1), stapler offices 35 (1), egg-carton market 32 (egg cup x many: 1).

**Batch 6, the small ones** (~151 -> 1): ruler-stilt tower 25, pencil-tin tower 25, sticky-note tower 24, log-cabin
tower 24 (logs = wood cylinders), chalk-box depot 18, block arch 18 (arch shape: 1), shoebox hall 17.

**Shading pass, after all six batches are in town** (Alan, 2026-11-30): the rebuilt buildings lack the soft painted
shading today's pictures carry. One shared way for the whole town, planned as a how-it-works note for Alan's OK first.

Later, only if a phone join still waits: cars, lamps, trees and the playground (~270 files), then the rug (284).

## Keeping the game working throughout
- One batch at a time. A building is swapped only after Alan's go on its old-beside-new picture; until then the old
  one stays.
- Same names (`bell-tower/...`) and the same spot, so the bots' fly-through holes, the crash walls and the winners'
  scene (which hides winners behind buildings) keep working. After each batch: the tests, a bots-only match in the
  background, and a look in Studio at the holes and walls.
- Collision: plain parts are solid exactly as drawn, so there is no exact shape to bake (today's ~40-minute step
  shrinks to the few kept shapes). Walls and roofs are solid; small decorations (glass, trims, studs) are not.
- Phone loading: a rebuilt building shows its real colours at once (only the 7 shared pictures to wait for); its old
  entries leave `config/town-colours.json`, so the server never repaints a new piece with an old colour.
- Going back: the old pieces stay in the project's history, so any building can return.

## Holds (Alan's go, each)
Each batch's old-beside-new pictures; each new shared shape's upload (preview first); each place save; publish (Alan).

## Cost
No Codex. One helper agent per building, up to three at once, ~150k tokens each (~7-8M for the 41 left;
[decision](../decisions/2026-11-30-town-rebuild-helpers.md)). Per batch: one independent review of the pictures on
Opus (~160k tokens, as for the pilots) and a bots-only match in the background (almost free). Uploads are free.
**Real cost, first helper batch (2026-11-30):** milk carton 271k, brick water 281k, monorail south 347k tokens, about
300k a building, twice the guess: ~12M for the 41 left, plus ~1M of reviews. Each took ~25 minutes side by side.

## Status
Approved by Alan 2026-11-30 (order, step 0, batch 1, place save). **Step 0 done:** the three pilots stand in town (`tools/art/town_swap.luau`; today's pieces in `ServerStorage.TownOld`), the town is now kept from the place by `tools/save_place.py`, saved to Roblox v1192. The plumbing was smaller than planned: no parts-list files, the place is the town's copy. **Batch 1 done (2026-11-30):** clock tower, notebook tower, milk carton, brick water tower and monorail station south stand in town (Alan's go after one review and its fixes; saved to Roblox v1213; 2,512 rebuilt parts in town). The station's invisible tunnel walls went with it (its parts are solid, the tunnel ray-checked open). **Batches 2-6 built overnight (2026-11-30):** all 38 rebuilt at compare spots (`Workspace.PilotCompare`, not saved), each batch reviewed once and fixed; pictures and notes on one page, `.planning/town-rebuild/index.html`. Alan looked (2026-11-30, [his calls](../decisions/2026-11-30-town-rebuild-look-review.md)): no batch go yet. Next: a shared cardboard look (texture + soft shadows) planned and tried on 2-3 buildings for his look, and the old models' faults fixed (one colour per brick column, pencil-tin rim, block-arch door, sharpener blade, metal binder rings); lollipop swirl picture and sharpener curl shape as uploads, preview first. **Cardboard look (2026-11-30):** three shared pictures made by `tools/art/kraft_pictures.py` from today's own kraft (fibre speckle + soft blotches, same average as the old blank one so matched colours hold; its bump picture; a soft darker-edge shading Decal for big side walls); middle strength approved by Alan, uploaded (`assets/materials/kraft-*.upload.json`) and tried on chalk-box depot, monorail station north and cereal-box tower (test material "FFP Kraft Test", Organic tiling). Alan approved it: it is the town's cardboard in the kit (`K.shade` adds the shading Decals; the pilots' own scripts point at it too), applied in Studio to the buildings in town (not saved) and all 38 rebuilt with it. **Model faults fixed (Studio, 2026-11-30):** one colour per brick column (banner tower, gateway towers, crayon-box tower; banner tower's upper front posts brick all the way up), pencil-tin rim on the rounded edge, block-arch door 16 x 25 (the town's usual), binder rings on Roblox metal (kit kind `steel`), sharpener blade as a real one (steel strip, cutting edge, shavings slot, one screw). Pictures: `.planning/town-rebuild/cardboard/`. Waiting for his look. **Lollipop swirl (2026-11-30):** the sweet shop's kept lollipop wears today's own swirl picture shrunk to 256 px (gaps filled; `assets/models/sweet-shop/lollipop-256.png`, uploaded and Approved) instead of 192 swirl pieces; the shop is 336 parts. Alan's go after a Studio preview (front, close, back, in town). **All 46 in town, saved (2026-11-30, Roblox v1232):** Alan's go ("they look good, replace all"); the last six were re-swapped after a Team Create shutdown. **Look pass** ([decision](../decisions/2026-11-30-town-look-pass.md)): `tools/art/town_materials.luau` (8,361 pieces), shading Decals on every material (4,498), `src/client/TownLines.luau`. The far room not drawn from the desk hangar was Alan's own graphics setting (Alan, 2026-11-30). Next: Alan plays with Studio in front while his frame rate is read live, then tests, phone join.
