# Load plan: fast joins on a phone, same look

**Done 2026-10-28 (Alan):** first phone join 48.8 s with Skip at 10 s accepted ([decision](../decisions/2026-10-25-fast-phone-loading.md)).

Draft for Alan's OK (2026-10-25). Alan published privately and played on his phone: the menus showed their words but
no paper art, and the town took minutes to appear. "I've seen mobile games with more advanced maps and menu UI and
theirs loads no problem." Measured cause: [performance](../systems/performance.md) ("Phones").

## What the player sees
On a phone, first join: the loading screen, then whole paper menus within about 10 seconds; the town drawn and
sharp by the time they reach their desk (about 30 seconds on Wi-Fi); a second join faster (the phone keeps what it
downloaded). Nothing pops in while flying. The town looks exactly as it does today, on PC and phone.

## Why it's slow (numbers)
- The place asks for about 4,500 separate files: ~900 shapes and ~3,500 pictures. Fast mobile games reuse a small
  kit of pieces and shared pictures, so they ask for a few hundred.
- Almost nothing is reused: each building is one big model cut into 16 pieces (Meshy) or 5-43 (Blender), and every
  piece has its own shape and its own 3-4 pictures (colour, bumps, roughness, sometimes metal) at 1024 x 1024.
- About 340 of those building pictures are one flat colour (169 bump, 81 roughness, 59 metal, 32 colour maps).
- 136 of 2,079 town parts have no texture pack, so they fetch 3-4 pictures each instead of one pack.
- Streaming is off: a phone gets the whole town at once, and the menu pictures wait in the same line.

## How it works (four steps, cheapest first)
1. **Load before you get in.** The loading screen downloads the menus' ~176 pictures first, then every shape and
   picture of the town (up to 3 minutes on a slow first join, with a real progress bar), and only then lets you in.
   It prints how long each step took (phone: type /console in chat), a bonus, not a test: what Alan sees counts
   (Alan 2026-10-25).
2. **Same-look trims (no new art).** Flat pictures become one tiny shared picture per value, or none (a flat bump
   map draws the same as no bump map): ~340 fewer downloads. Every part gets its texture pack (after a Ctrl+S, the
   pack harvest `town_toys.py packs`). Checked with side-by-side close-ups before and after.
3. **Streaming on, without pop-in.** Roblox sends what's near you first. Each building and toy arrives whole
   (Atomic); the classroom, desks and the big landmarks are always loaded (Persistent); the radius covers the whole
   town you can see from the air, so it fills in while you're in the menu and at your desk, not while flying. The
   loading screen waits only for the room. Checked on PC and phone for anything popping in.
4. **One picture set per building band, if step 1's numbers still say pictures.** Re-bake each building with its
   pieces sharing bigger sheets (16 x 1024 becomes 4 x 2048: the same pixels, so the same sharpness) and tighter
   packing (today ~45% of each sheet is padding), and merge pieces where the shape limit allows (20,000 triangles a
   shape): about 4x fewer picture files and fewer shapes. This is the big one: re-bake 46 buildings (Codex, Blender),
   re-upload ~600 files (each checked on a contact sheet first), redo the saved collision (~40 min) and the packs.

## Next three steps (Alan 2026-10-25, after the fresh-join phone test; do them in order, until all are done)
The test: 44.9 s with no paper art (the menu's pictures queue behind the ~1,600 town files sent at join), then
1 min 2 s more for the town ([playtest](../playtests/2026-10-25-phone-fresh-join.md)).
1. **Menus first, for real.** StreamingEnabled on. The town (and other heavy room pieces) is
   `ModelStreamingMode.PersistentPerPlayer`: a player gets it only after the server adds them
   (`Model:AddPersistentPlayer`), which the server does once that player's menu pictures are in; then it stays on
   their phone (no streaming out, so the phone's crash checks always see every wall). Play waits for the town if it
   isn't there yet ("Unfolding the town..."). The Explore audit's spots get fixed: the loading count in
   `NativeAssets.ready` (would hang), `Tutorial.airRoutes` cache, `TrainMotion` and `ChalkCloud` cached parts, winner
   desks, `SpeedPickups`, Planes models. Check: Studio Play (Device Simulator phone), then Alan's fresh join: menus in
   seconds.
2. **Load recorder.** Each join saves its times (room, menu pictures, town, done) and device kind to a DataStore;
   read in Studio. Check: Alan's next join appears with its numbers.
3. **Repack the town's picture sheets** (was step 4): each building's pieces share tighter-packed sheets (today ~45%
   of each sheet is padding), same pixels per stud so the same sharpness; colour, bump and shine. Re-bake 46 buildings
   (Codex, Blender), contact sheets, upload (Alan's go: "until all steps are done"), redo saved collision and packs.
   Check: close-ups before/after (same look), fewer and smaller files, Alan's fresh join under a minute.
Streaming first looked like no gain (the whole town must be on the phone); it is kept for one thing: the order.

## Build order after Alan's OK
Step 1 now (code only; Alan's go 2026-10-25). Step 2 next (no uploads except the tiny shared pictures). Step 3 after Alan OKs the pop-in
test plan. Step 4 only if Alan's phone numbers after steps 1-3 still show pictures as the wait; its own short plan
first.

## Checks
- Alan's phone: the /console load times after each step (first join and second join), and whether menus show whole.
- Studio: same viewpoints before and after (close-ups of 3 buildings), FPS, nothing missing; `GraphicsTexture` memory.
- Done when a first join on Alan's phone shows whole menus within ~10 s and the town drawn by desk time.

## Alan's answers
2026-10-25: load before you get in, but only the menu has to wait (then Skip); target under a minute for everything,
seconds ideally. Smaller building pictures OK where no difference shows, with before/after close-ups first.
Close-ups shown (3 buildings, bump/shine maps at half size): Alan said go, whole town
([decision](../decisions/2026-10-25-fast-phone-loading.md)).

## Progress
- 2026-10-25: step 1 built: a ReplicatedFirst script asks for the loading screen's art and font, then the menus',
  before the game arrives; the loading screen waits for the menus' pictures and the town (batches of 40, the bar is
  the true share finished, 3 minutes at most) and always lets the player in. Studio: 6.4 s to get in, 425 / 0 tests.
  The first build Alan published read SurfaceAppearance maps (not allowed) and stuck on the loading screen.
- 2026-10-25: Alan's phone (some files already on it): about 2 minutes; ~1 minute at 5% (the menu pictures), then
  75%, then the big building pictures. Alan: wait only for the menu, then Skip and the rest loads later; but
  everything should load in under a minute, seconds ideally. Built: the main menu's pictures first, then a Skip
  button (the loading carries on behind the menu). Alan OK'd smaller building pictures where no difference shows,
  before/after close-ups first (step 2).

- 2026-10-25 (load step 1, menus first): built. Streaming on; room + rug `PersistentPerPlayer`, sent when the
  player's menu pictures are in (30 s fallback); menus start before the town, the rest of the game once its parts are
  in; Play/Fly/Training wait for it. Studio Play: main menu 2.7 s, town parts in 4.0 s, all pictures 14.2 s; no
  errors; joined a match with 12 planes, the town drawn; 425 / 0 tests. Next: Alan publishes, fresh phone join.
- 2026-10-25 (load step 2, load recorder): built. Times now count from the first script on the phone (ReplicatedFirst);
  each join sends them with its device kind and screen size, the server keeps the newest 50 (`LoadLog`). Studio test:
  the join appeared with its numbers. Check left: Alan's published join shows up.
- 2026-10-25 (load step 3, repack): method chosen so the look can't change: each building's UV islands are only
  moved by whole pixels (no scaling, no turning) onto shared sheets, so every pixel copies byte for byte (Codex script
  `tools/art/repack.py`, checked by sampling old vs new). Open question: does Roblox keep a 2048 picture at 2048? Its
  docs say both "up to 4096" and "1024 x 1024"; a 2048 stripe test (id 112459253586917) reads back as 1024, but
  EditableImage itself stops at 1024, so a close-up in a drawing Studio decides. If 2048 shrinks, sheets stay 1024
  (fewer gains: tighter packing only).
  Pilot: the clock tower's 16 pieces on 4 shared 2048 sheets, uploaded (all approved; records in
  `clock-tower/repacked/`, not yet in the game). Tighter packing gave no pixel savings (the old packing was already
  as tight as the 4 px padding allows), so the gain is files. All 45 buildings planned (`*/repacked/repack.json`, every
  check PASS): picture files 1,893 -> 732, pixels 4.8% fewer (each building's last sheet sized to fit; 111 pieces keep
  their own maps where sharing would add pixels or a piece is too big). Left out on purpose: bell tower and sweet shop
  (moderation caution, as with the smaller maps). Contact sheets of all 107 new colour sheets looked at: nothing
  symbol-like (big black areas are hidden undersides, already approved before).
  Checked in a drawing Studio: a 2048 stripe picture shows every stripe up close, so Roblox keeps 2048. Old vs repacked
  clock tower, same spot and camera: ~1/255 average difference, 0.27% of pixels visibly off (picture noise):
  `.planning/repack-clock-tower-old-vs-new.jpg`. Uploaded: all 44 buildings' 440 repacked pieces and 356 shared
  pictures (all Approved; 1 shape upload refused once, went through on retry); every new shape's size matches its
  old piece. Records in `*/repacked/*.upload.json` (not yet copied over `parts/`, so rebuilds still make today's
  town). Next (after Alan's step-1 phone test): swap live in the Studio copy (new shape loaded with exact collision,
  new SurfaceAppearance), packs in slow batches, Alan saves; then copy the records over `parts/` and rebuild.

## Cost
Steps 1-3: $0 (code, place settings, a few tiny uploads). Step 4: Codex on Alan's ChatGPT plan, free uploads, about
3-4 sessions; the upload risk is managed by the contact-sheet check. Each phone test needs Alan to republish.
- 2026-10-25 later: step 2's pictures done. Every town bump/shine map (normal, roughness, metalness) re-uploaded at half
  size (1,154 files) and flat ones share 33 tiny pictures (`assets/models/flat-maps.json`); colour maps untouched. The
  bell tower and the sweet shop's swirl roof kept theirs (moderation caution). The town's picture pixels: 2,749M ->
  1,488M (46% less); separate town pictures 2,263 -> 1,963. Every piece now has a texture pack (the 136 that had none
  too). Studio check: old and new pictures drawn the same way differ by 0.5/255. But the old saved packs on a few
  buildings were stale (they still drew the materials from before the 2026-10-10 "stronger materials" pass), so the
  fresh packs show the cereal-box tower grainier and darker, the notebook and clock towers paler, the ceiling moon
  darker: `.planning/load-maps-town-before-after.jpg`, for Alan. Uploads: Approved 1,186, Rejected 1 (a plain grey
  map; those 4 ring-binder pieces keep their old one).
- 2026-10-25 (evening, loading order): pictures were never really preloaded (id text is ignored; fixed: labels).
  Now: loading-screen art (kept drawn) -> menus in the order players meet them (8 side by side) -> town parts ->
  Skip (with a note) -> range, plane pieces (2 s limit), town (40 x 6). Cold tests on the PC (`tools/cold_cache.py`):
  Studio cold 20.4 s in all, menus done 10.5 s; Studio alone waits ~5-6 s before any first picture, the real app
  doesn't (0.8 s). Alan's real-PC cold join (menus 4 at a time): loading screen 1.3 s, Skip 28 s, all 48.7 s; phone
  (12 at a time) 1 min 46 s. Menus are the wall: ~150 files, ~51 MB (PC: ~0.7 s per file; phone: ~1.3 MB/s).
  Smaller files don't help (Roblox re-stores every upload as its own PNG). Next: fewer files (sheets) and fewer
  pixels (right-size ~15%, one tinted strip, shared boards ~15 MB), previews before any upload.
- 2026-10-25 (night, v328 real-PC cold join, menus 8 at a time): loading screen 1.1 s, Skip 23.6 s (was 28.2),
  plane pieces done 31.0 s (was 44.8), but all 79.2 s: one town group of 40 never reported back and the step waited
  45 s on it (Studio saw the same twice). Fix: every request gets a flat limit (town groups 12 s, not 48 s); the
  pictures keep loading on their own. Menus are still the wall: ~1.2 s a file on the real PC even 8 side by side.
- 2026-10-25 (night, menus cut, look unchanged): 21 menu pictures no screen used (old hangar and results screens,
  ~15 MB) dropped from the list; every other piece shrunk to 1.33x its drawn size on a 1080-tall screen (measured in
  Play) and the small ones packed into 14 sheets (`tools/ui_sheets.py`, `first/UISheets`). Menus before Skip: 128
  files / ~60 MB -> 46 files / ~39 MB. Studio check: home, settings, shop pixel-identical, hangar pages differ only in
  the turning plane; no old piece file fetched. Alan's real-PC cold join (v335): loading screen 1.6 s, Skip 5.3 s
  (was 23.6), range 7.5, planes 12.9, all 16.3 s (was 79.2). Next: a phone fresh join.
- 2026-10-25 (late): phone fresh join (v335): loading screen 10 s (its art shared the slow link with the menus, so the
  board showed blurry), menus 29.7 s (bar stuck, then a jump: 8 downloads sharing ~1.7 MB/s finish together), all
  56.4 s. Fixed: the loading screen's art downloads alone first (30 s at most); phones load menus 3 at a time. Alan:
  the goal is the whole load faster, not Skip sooner. Menu pieces now sized for 1080 (`ROOM` 1.0): 79 pieces in 11
  sheets + 2 files. 7 results pieces' `ready/` files differed from what Roblox had (rebuilt from the online pixels).
  Repacked town swapped into the Studio copy (all 43, packs OK), then found a defect: a visible strip of the notebook
  tower's roof is flat grey in the repacked sheet (painted as a hidden underside); the old maps show lined paper.
  Swapped back (`swaplua FOLDER parts`); the repack needs a check of every blacked-out region before it ships.
- 2026-10-27 (nonstop downloading): one queue for the whole load, 8 requests side by side on every device (phones
  were at 3: ~1 MB/s vs ~2.2 MB/s at 8), from the first menu picture to the last town group; the town is asked for
  once every menu picture is requested, the range's pictures fill the gap, plane pieces keep their 2 s limit without
  holding up the rest. Studio cold test, same conditions: old all 56.5 s (44.2 s after the loading screen), new all
  30.0 s (25.2 s after it); menus 7.0 s, Skip-ready 7.0 s. Next: Alan publishes, phone fresh join.
- 2026-10-27 (repack check, Codex): `tools/art/repack_compare.py` rendered all 46 repacked buildings against today's
  pieces in Blender: 28 identical, 18 with only small highlight/seam spots (21-68 px). The notebook tower's grey bar is
  NOT in the repack files: both versions draw lined paper there with byte-identical map values (evidence in
  `.planning/repack-check/root-cause.txt`). So the bar came from Roblox's side of the Studio swap (the uploaded
  shape or its texture pack). Next: swap the notebook tower alone in Studio and read the bar's mesh/pictures there.
- 2026-10-27 (picture formats, PC cache): menu pictures (ImageLabels) arrive as PNG (~1.1-1.2 MB a 960x540 cork
  tile); 3D pictures (Decals, SurfaceAppearances) arrive GPU-compressed (KTX2, BC1 solid / BC3 see-through, zstd).
  Test, no upload (an old unused 960x540 cork tile): on a Decal in a ViewportFrame it came as BC1 960x512, 153 KB
  (~7x smaller), drawn in the menu with the same colour and ~15% softer grain up close
  (`.planning/menu-3d-test-side-by-side.jpg`, `-zoom.png`). Roblox fetches it only as sharp as it's drawn.
  Next: the menu backgrounds drawn this way, checked on a phone.
- 2026-10-27 (night): phone fresh join v361 (one queue, 8 at a time): loading screen in 1.9 s but blurry until ~42 s,
  menus 50.0 s, all 81.2 s: SLOWER than v358 (3 at a time: menus 35.5, all 58.6). Phones back to 3 at a time (one queue
  kept). Menu boards now 3D pictures (`first/BoardPlate`): Studio cold all 25.9 s (was 30.0); the boards' fine grain is
  23-34% softer close up (`.planning/board3d-*`), Alan to judge. Next: Alan's look, publish, phone join.
- 2026-10-27 (late night): every menu-only piece drawn the 3D way too (`first/MenuArt`; Alan: menus only, frame rate
  matters only while flying). Sheets regrouped into 7 menu-only + 5 flying sheets (same pixels, 14 free uploads, all
  approved); a piece any flying screen shows stays an ordinary picture. Main menu and Training look the same
  (stretched level bar fixed); 60 fps in the menus with 80 little 3D windows. Studio cold: all 19.3 s (boards only 25.9,
  before 30.0). Phones 3 at a time. Next: Alan publishes, one phone fresh join.
- 2026-10-28: phone fresh join v364 (3 at a time + 3D menus): bar moving 8.9 s, blurry until 35.5 s, menus 48.5, all
  91.3 s: SLOWER again (v358: 58.6). Two causes found in `client/Loading`: (1) the 4 boards and 14 menu-only sheets were
  put on screen (almost see-through) all at once at the start, and the engine fetches anything drawn by itself, so on
  the phone they all came at once past the 3-at-a-time line; now each is put on screen only when its turn comes.
  (2) Since the one queue, the town came in while the menus were still loading (v361 town 42.0 / menus 50.0) and the
  engine fetched the town it drew alongside; phones now wait for the menus first, as v358 did (PC unchanged). The 3D
  menus' own gain on a phone is still unmeasured (hidden by (1)). Studio cold tests can't show either. Next: phone join.
- 2026-10-28: Alan: the WHOLE loading screen was blurry (board, title, card, plane), then sharp all at once, so it is
  not one picture's download. Possible causes (forum reports, unconfirmed): Roblox softens pictures when a phone is
  short of memory; ViewportFrames draw at the phone's lower logical resolution. The load recorder now also saves
  frame rate / picture memory every 2.5 s ("fps/texture MB" in `LoadLog.recent()`), to line up with when it sharpens.
  Tried in the same build: a free line after the loading screen shows (nothing else starts until the phone has no files
  waiting, 6 s at most; logged as "free line (waiting N)"), in case its full-size pictures queue behind the menus. If
  the screen turns sharp within seconds, that was it. The recorder also logs files waiting every 2.5 s.
- 2026-10-28: phone v367: bar 13 s, sharp 35.8 s, all 88.7 s; the free line didn't help. The recorder found the cause:
  at the loading screen the phone already had ~2,980 files waiting (Roblox's own line, not ours), draining to ~0 by
  ~37 s, and picture memory stayed at 8 MB until then (the loading screen's pictures weren't in memory: the blur).
  StreamingEnabled was OFF in the published place: `serve.project.json` set it false, so every Rojo connect turned it
  off and the town (~2,800 files) went to every phone at join, ahead of everything. Fixed: serve sets it true, Studio
  set true (Play check: menus 3.9, town arrived 5.2 after them, 9,256 town pieces on the client), and `LoadLog` marks
  any join with streaming off ("STREAMING OFF"). Next: Alan publishes, phone join.
- 2026-10-28: phone v368 (streaming on): loading screen sharp at 0.8 s (Alan: "sharp immediately"), menus 4.4 s (was
  48.5), town arrived 7.3, range 33.3, planes 44.0, all 59.3 s. After the town arrives Roblox fetches its ~3,000 files
  itself (7-33 s); our own pass over the town then took 15 s more re-checking files already in. Dropped: the town's
  share of the bar now follows Roblox's line (`RequestQueueSize`), done when it stays near empty for 1 s (60 s cap).
  Expected ~44 s on the phone; the rest is the town's file count (the repack is the next lever) and the planes (11 s).
- 2026-10-28 (repack, Roblox side): notebook tower swapped alone in Studio: no grey bar this time (2026-10-25's bar was
  most likely a pack still loading). But in Roblox its repacked bump sheet flattens the shading (paper creases and
  window-frame depth gone); with no bump map, or a flat one, the creases come back, so the shapes are fine. Its shapes
  (same normals, same UV handedness, read back with EditableMesh) and its bump pixels (uploaded = files) check out;
  cause unknown, notebook only so far: the clock tower's repacked swap matches today's (1.5/255 mean difference). Note:
  Studio had been drawing many town pictures soft (memory), so compare only freshly loaded pictures.
  Town file count (Studio, unique downloads): buildings ~2,300, rug toys 262, rug 284, classroom decor 142 (3 plants
  64, 6 pencil cups 30), ReplicatedStorage 503; desks, chairs and hangers are plain parts (nothing to download).
  Next: every building swapped and photo-compared (`.planning/repack-swap/`); ones that differ stay as today's.
- 2026-10-28 (repack in the Studio copy): every building swapped and photographed before/after from a fixed camera
  (`.planning/repack-swap/`, results.jsonl, contact pages page-1..5.jpg). 41 kept repacked (same look; a few sharper
  only because Studio had been drawing the old pictures soft). Kept as today's: notebook-tower (bump sheet flattens the
  shading) and open-book-hall (roof and walls on sheet 93875336326006 draw grey and metallic, still grey an hour on).
  No repack records: bell-tower, sweet-shop (left out on purpose), sticky-note-tower. Town downloads ~3,100 -> 2,153
  files. Studio Play: loads, 60 fps. Not yet done: copy the 41 buildings' records over `parts/` (so rebuilds keep the
  repack) and harvest their packs after Alan's Save to File; Alan's look, publish, phone join.
- 2026-10-28: phone fresh join v390 (41 repacked buildings): all 58.9 s, no faster than v368 (59.3). The town's line
  had ~2,100 files (was ~3,000) but took ~37 s (was ~25): each sheet file is bigger. Picture memory on the phone rose
  from ~70 MB to ~575 MB; cause unknown (the repack uploads already went up with half-size bump/shine and shared flat
  maps, `town_toys.py send`, so it is not that; maybe a 2048 sheet stays sharp whenever any of its 4 pieces is near).
  Reverted (Alan): records back in `parts/`, Studio swapped back. The repack is parked: fewer files did not mean faster.
  Planes are now asked for all at once before the town is sent (they had waited behind its line, 10 s at the end).
- 2026-10-28 (repack memory dig, Studio): v390 was not only the repack: it also ran the "no second pass" loading
  (its log has the "town pictures" step; v368 has "preloaded"), so either change could be the ~575 MB. Ruled out:
  missing texture packs (a repacked sheet already had its pack; a new picture combo gets one ~5 s after it appears);
  the second pass on a PC (Studio Play, today's town: 177 MB without it, 178 with it; it costs ~11 s). Studio on a PC
  never shows it: one building in an empty scene used 7.7 MB today vs 2.6 MB repacked. Phone clue: on the cold v390 join
  memory climbed 24 -> 575 MB as the last ~1,000 files (the sheets) arrived; v368 stayed 29-68 MB while its ~3,000
  arrived. A phone-safe repack (1024 sheets, the documented map limit) saves only 559 -> 530 picture sets (2048: 224),
  so it is not worth doing. Next: one phone fresh join of today's town with the current loading code (Studio now)
  tells which change it was: ~70 MB means the 2048 sheets; ~575 MB means dropping the second pass (put it back).
- 2026-10-28: phone fresh join v402 (today's town, no second pass, planes first): picture memory peaked at 49 MB, so
  the 2048 sheets were the ~575 MB and the current loading code stays. Fully loaded 48.8 s (Alan: ~47; v368 59.3),
  menus 6.6, planes 9.0, town arrived (Skip) 10.0, bar at 50% ~8 s. The rest is Roblox's own line of ~3,000 town
  files: 3,003 -> 64 between ~10 and ~45 s (v368 drained the same ~3,000 in ~25 s, so its speed varies join to join).
  Our queue no longer adds time; 30 s needs fewer or smaller town files at join.
- 2026-11-30: phone join v1232: loading screen gone at 9.8 s, but ~800 files still waited after it (other screens
  38.9, done 43.4) and the in-game menus were blurry ~30 s; the training board never sharpened (Alan). Changed (Alan's
  go): no "free line" wait (1.0 s); phones send the town once the main menu's pictures are in, not the in-game ones too
  (1.7 s); the in-game screens' 12 files drawn faintly for the whole visit (the engine throws away undrawn preloads);
  the town's shapes asked for before the town is sent (server `TownShapeIds`); behind the menu only the hangar and
  small screens (shop, emote shop, playtime map and training range load when opened: 124 files out of the line); the
  bar follows only what the screen waits for (menus 40%, town arriving 10%, shapes 50%). Alan's Studio Play: menus 2.0,
  shapes 3.5 (old 4.0), done 8.4. Next: Alan publishes, phone join (not cold; the log shows each step).
- 2026-11-30 (later): phone v1234 (not cold): loading screen gone at 4.9 s (v1232 9.8), done 20.0 (43.4); but the
  in-game pictures came last (8.4 s: asked in the same moment as the plane pieces and shapes) and some main-menu
  pieces were soft a few seconds; the Training board's title still never sharp. Alan's first-impression order: what a
  player sees first loads first (menu in when the screen goes, ~4 s; the next likely tap, Play or Training, ~2 s later).
  Now: main menu (+ the plane's pin and the gift note) -> town shapes -> Play's and the Training board's pictures, all
  at once and kept drawn -> plane pieces -> town; hangar, settings, unlock and the training range only after those;
  shop, emote shop and playtime map when opened. The Training board's pieces are ordinary pictures now (first/MenuArt
  and tools/ui_sheets.py lists; a 3D-drawn title stayed soft on the phone). The main menu stays 3D-drawn (Alan: ordinary
  pictures would cost an estimated +2-4 s). Next: Alan publishes, phone join.
- 2026-11-30 (evening): phone v1235: menus 2.4, town shapes 6.9 (screen gone at 7.0), Play's and Training's
  pictures together 11.4, other screens 29.4. Alan: better, but at the desk the quick stats, Health/Lift bars were
  blurry. Cause: the desk menu (DeskHangar) and flying display (FlightHUD) use pieces of the hangar, shelf and unlock
  sets, which were in the late group (29 s). Now those pieces go with Play's, and Play's pictures go alone first;
  Training's and the plane pieces follow once they're in, then the other doors. Still to know: Play's pictures are big
  files (menu sheets made for 1080-tall screens), so on a phone they take seconds even first in line; smaller sheets
  of just the pieces Play shows would be the next lever.
- 2026-11-30 (night): skins load ahead (Alan: crane, then dragon, ~30 s each from a click). Every skin look already had
  its texture pack in the place (1,771 of 1,771), so nothing was made. Now, after the join's loading, each skin's hangar
  photo is built out of sight on your build, the way a click builds it (shape meshes, piece meshes, pictures, drawn faintly
  3 s so its packs stream), one skin then a 5 s pause, dragon and crane first; it keeps going in matches. The phone's
  times land in the load log as a `skins ahead` note. Next: Alan publishes; phone check: crane then dragon quick.
