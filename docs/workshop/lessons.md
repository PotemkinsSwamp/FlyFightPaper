# Lessons learned

Hard-won rules from building this game. Each one cost real time (or, once, Alan's account) to learn. Moved here from
Claude's private memory on 2026-10-15 so everyone working on the game can see them. Add a lesson when the same
mistake would be easy to make twice.

**Release inactive editable art (2026-12-09).** The moving skins worked individually in Studio. Keeping several invisible models beside the hangar previews exhausted the client's editable memory. Both mesh and image creation could then return nil. Keep the packed source for a review switch, destroy the old editable objects and build only the selected look. Check several switches in the same Play session.

## Emotes on real bodies
- **Look at a sitting pose from the side on Alan's own avatar before changing how it sits** (2026-11-25, Nap: two
  guessed fixes failed in his Play). Measure where the body really is: rays cast up at the avatar (`workspace:Raycast`
  with an Include list, a 0.1-stud grid) found his costume's bottom 0.45 studs under his shoes; the part's box alone
  could not say. A clip that tucks the feet under the body floats one end on every body: fix the pose, not the rule.
  **But rays hit the collision shape, not what is drawn** (same day, in Play): his hips' shape is a cone reaching
  0.45 studs under the drawn bottom, so resting on it floated him. Judge a sit on a zoomed screenshot; `sit` now
  rests on the legs only.
- **In Edit, a changed joint `Transform` does not move an avatar with AnimationConstraints** (its parts stay put), so
  a bend done in code cannot be judged from an Edit picture; read places from `rig`'s `at` and draw them with
  anchored parts (as `tools/emote_clips.lua` does), or check in Play.
- **A posed avatar's `GetBoundingBox` can be the standing one** (2026-11-25, the Emotes page's card stills in a
  ViewportFrame): frame on the parts' places from the joints (`kit.rig`'s `at`), hats and hair with the part they
  are fixed to.
- **A clip's joint numbers do not say what the pose looks like** (2026-11-22, Magician): Roblox's "Curtsy" read from its keys as a forward bow of about 40 degrees with the right arm swept across; on a body it is a curtsy, legs crossed and hands out, nothing tipping forward. The turns were real and cancel out along the body. Before telling Alan what one of Roblox's emotes is, pose it on a rig in Edit and look (a picture is his go), or say plainly that only its length and its hips' height are known.
- **Read the scene's real camera and Alan's rulings on it before a shot card's camera column** (2026-11-22, Bubblegum:
  my card said "steady, close on 1st" and had the camera creep in; the scene shows all three and his ruling of
  2026-11-20 is "No zoom in on 1st"). The header of `src/client/WinnersCutscene.luau` says both.
- **A reference video shows the whole act, prop included, and uses its seconds** (2026-11-22: a 10 s video with all
  the movement in its first 6 s and no bubble, to keep the body easy to trace, he called "a little sped up" and could
  not judge). Ask for 15 s when the card runs past about 8, and spread the beats over it.
- **`reach` on a hanging arm:** this body's shoulder joint sits at the arm's inner edge, so its own straight hang has
  the elbow joint outwards at 0.96 of the joint-to-joint length. Start the arm from `CFrame.identity` with the pole out
  to the side; a pole behind put the forearm 0.06 heights inside the chest (2026-11-22). Check a new arm pose against
  the same measure on the rest pose (`build({})`) before believing an overlap number.
- **`tools/emote_trace.py` only reads Toy Pilot's kind of video** (it looks for the white plane). For Bubblegum a
  scratch script measured head, hips and pink pixels per frame; write one per video rather than bending the tool.
- **A reviewer who sees only stills judges a fast effect by its outline** (2026-11-22, Bubblegum's 0.7 s tear: read
  blind as "a tent or curtain edge"; Alan on the video: "I think it looks good"). Tell him the verdict first, send
  the video and a slow clip, and build none of the reviewer's changes before he has looked.
- **Draw a lens effect's outline from its own numbers before a Play run** (same day): twelve moments drawn with PIL
  from the scene's constants showed a round dab on a thread reading as a lollipop and corners in the curves, for
  nothing; the recording then needed no second try for those.
- **A new Dev button can land under an old one** (2026-11-21: "end: kicker" sat under "2nd/3rd" for a day; my
  recordings set the attribute by script, so nobody pressed it). After adding one, list every button's
  `fromOffset` in `src/client/FlightHUD.luau` and check no two share a slot, before telling Alan to press it.
- **A clip that looks right on a plain body can put the hand on the face on most real ones** (2026-11-21, Good Game's
  wave: fine on 4 of the 12 bots, on the face or chest on 7). A clip turns joints by fixed angles; bundle bodies have
  other shoulder places and arm lengths. Before showing a hand pose, measure where the hand ends on every seated
  bot's body (a standing copy, the clip held at a few moments, the hand in the chest's own frame) and look at the
  worst one, not the test kid. `Workspace.Retargeting` (Default, Disabled, Enabled) changed nothing in Play.

## Uploads and Roblox moderation
- **A config file rewritten mid-task gets baked in by the other session** (2026-12-06, propeller's skin copies):
  `upload_paper.py sheet meshes` rewrites `config/skin-pieces.json` at once, and a parallel session's
  `tools/generate_config.py` run copied the half-done list into `src/generated/SkinPieces.luau`. Finish and commit the
  config, its generated file and `skin-looks.rbxmx` together, straight after the step that rewrites the config.
- **`.env` lines are `KEY = value`, with spaces (2026-12-06):** a tool that splits on `=` without stripping both sides
  sends no key ("Missing API Key Header"). Strip the name and the value (`tools/read_telemetry.py` does).
- **Far room not drawn (blue sky past the desk hangar): check the player's graphics setting first** (2026-11-30): it was
  Alan's own Roblox graphics quality, not the town; at low quality Roblox draws a shorter distance.
- **Studio Play frame rate read from a tool is capped when Studio isn't the window in front** (2026-11-30): RenderStepped
  counted 15 fps in the menu, over the town, with all shading hidden and with all 12,965 rebuilt parts hidden; Stats
  CPU ~60 ms either way. Measure with Studio in front (ask Alan) or on a published build, never from a background run.
  **Live reading while Alan plays** (2026-11-30): he cannot type and fly at once, so don't ask him to call out spots.
  One `execute_luau` on the Client starts a RenderStepped recorder that keeps half-second bins (frames, slowest frame,
  `Stats` render times, draw calls, camera spot, his plane's `State`) in `_G`; a background PowerShell logs the front
  window (`GetForegroundWindow`) every 0.25 s. He plays, types "done"; read `_G`, keep only bins with Studio in front,
  sort by plane state (DESK = hangar, FLYING = match).
- **Load lists come from what each screen draws, not from picture-set names** (2026-11-30): the desk menu (`DeskHangar`)
  and flying display (`FlightHUD`) borrow `hangar.bar`, `hangar.buttonGreen`, `unlock.buttonCream` and six `hangarShelf`
  stats pieces; the main menu borrows `hud.pinRed`. Moving the hangar sets later left Play's stats and bars blurry
  (phone v1235: in at 29 s). Before moving a set in `client/Loading.luau`, grep the screen's modules for every
  `<alias>.<set>.<piece>` they use. Asking for files "all at once" does not put big PNG sheets ahead on a phone: Play's
  and Training's ~20 sheets still took 9 s after the menu's (v1235); order by stage instead, smallest needs first.
  Alan's phone tests are warm joins (no reinstalls): compare `LoadLog` step times, not totals.
- **Team Create shuts down after big bursts** (2026-11-30): the shared session's server closed the place three times
  ("The server has shut down", code 288; nothing in the local log) a minute or two after thousands of changes at once
  (10,000 parts moved; 2,800 preview Textures added and removed twice). The same 12,800 changes in steps of 250 with
  3 s pauses went through. Previews stay off the shared session: clones under `workspace.CurrentCamera` (Archivable
  off), originals hidden with `LocalTransparencyModifier`, adornments in `CoreGui`.
- **Uploads fail with CERTIFICATE_VERIFY_FAILED when Norton checks web traffic** (2026-11-30; on 2026-12-16 the file was gone and a plain upload worked: try that first): Norton puts its own
  certificate on secure connections and Python's list doesn't have it. Join Python's list (`certifi.where()`) and
  `C:\ProgramData\Norton\Antivirus\wscert.pem` into one file in the temp folder and run the upload with
  `REQUESTS_CA_BUNDLE` pointing at it. Nothing is switched off. Or, for a picture (2026-12-04): serve its folder with
  `python -m http.server 8765 --bind 127.0.0.1` and give Studio MCP's `upload_image` the localhost URL; Studio
  uploads it and returns the id (write the uploads JSON by hand). Never hand Alan an upload command for this.
- **Our own sounds upload free through the same Assets API** (2026-11-21, Book Kicker): `assetType` "Audio", the file
  as `audio/ogg` (`tools/upload_texture.py --audio`); .mp3, .wav and .flac are also taken, up to 7 minutes and 20 MB,
  48 kHz at most. The limit: 100 a month, 2,000 once ID verified (create.roblox.com/docs, audio assets, read 2026-12-21). Unlike animations, a sound comes back "Reviewing", not approved at once: read its state again
  (`GET assets/v1/assets/<id>`) before judging a silent Play.
- **Finding music without ears (2026-12-21):** the store search (`toolbox-service/v2/assets:search?searchCategoryType=Audio`, no key) gives
  album, artist and length, and whole APM albums share a style: "CHIPTUNE", "8 Bit Days", "RETRO GAMING" (bass-heavy), "VIDEO GAMES".
  Measure in Edit with no sound at all: `AudioPlayer` wired to an `AudioAnalyzer` and to no output, 40 songs at once, `PlaybackSpeed` 4 for a
  whole song in half a minute (loudness second by second shows where it hits). Then Alan picks by number from links with a start time.
- **A test that sets `Sound.TimePosition` spoils the rest of that Play (2026-12-21):** every later `Play()` starts from the last value a script
  set, so songs seemed to skip and repeat. To reach a song's end in a test, shorten its `PlaybackRegion` instead.
- A large sheet can load successfully in Studio while each animation frame has too few pixels for a close-up. Inspect the held prize pose at player size. Give that pose its own image. Warm the image before the lid opens because a fully hidden copy may report `IsLoaded=false`.

- **Look under the see-through parts too** (2026-12-16, the reactions' folding sheets): a picture's hidden pixels keep a colour, and stretched edge colours
  there made wild streaks that a checker ignoring see-through would see. View the file without its alpha; fill everything 5 pixels past the edge with one plain colour.
- **A plane is gone for a moment between being folded and the desk** (2026-12-16): its old model leaves before the new one arrives, so a screen that closes
  "when my plane isn't there" closes on every fold. Found only by tapping through the whole trip, not by the screenshots.
- **Look at every texture before uploading.** Alan's account was banned twice on 2026-10-12 ("Discriminatory
  Content") because a bell-tower texture sheet had small bent leg braces laid flat as red hooks on black, which
  Roblox's image checker read as swastikas. The appeal was accepted the same day. A third strike likely means a longer
  ban, and Alan's account is the only upload route (no alt accounts: that would be ban evasion). Before ANY upload,
  make a contact sheet of every colour, normal and roughness map and look for symbols, hand signs, text or body
  shapes. Run `tools/art/fill_gaps.py` on hero pieces with shapes on black. Upload slowly.
  Badges and emblems too (2026-11-30, rank badges): a regular six-point star (two triangles) reads as a Star of
  David, so Swift and Hawk were held and redrawn with 7 points; 8-point stars with narrow points, single lightning
  bolts and laurels passed the look.
- **Cutting a mesh in two: split the triangles, don't sort them** (2026-12-18, the desk hangar's doors). A flat face is
  often one big triangle plus slivers; sorted whole by its middle, one half gets the lot. Clip each triangle at the cut
  and, before uploading, colour the halves red and blue and look from both sides.
- **An FBX uploaded with `--model` is a Model asset, not a mesh.** Its id as a MeshId fails to load (invisible
  parts; the Classic paper sample, 2026-10-18). Read the inner MeshPart's MeshId in Studio with `LoadAsset`
  (`tools/art/upload_paper.py lua`, `tools/town_toys.py`) and use that.
- **Roblox asset names are at most 50 characters** ("Asset name length is invalid", HTTP 400). Keep upload names
  short (`tools/art/upload_paper.py` uses "FFP plane <piece> <map>").
- **Every FBX uploaded through Open Cloud arrives turned 180 degrees** (front and back swapped). Model templates
  must carry the turn (like `assets/models/aircraft/aircraft.rbxmx`).
- **Open Cloud can stay "processing" past the uploader's 40 s.** Check the saved operation in
  `assets/ui/<screen>/uploads/` before re-running an upload.
- **"Roblox rejected this upload" can be Roblox's own hiccup, not moderation.** Read the saved operation
  (`parts/upload-tmp.json`): `"internal error"` is a server fault; delete that file and re-run `town_toys.py hero` (it
  resumes). Three buildings uploading side by side worked fine (2026-10-16, ~1,000 files in ~40 min).
- **"Reviewing" is not the verdict, and plain pictures can still be rejected (2026-10-25).** Of 1,187 bump/shine
  re-uploads, 1,186 came back Approved and one plain grey roughness map (ring-binder roof) Rejected. Read each new
  id's final `moderationResult` (Assets API GET, read only) before using any; never re-send a rejected picture,
  keep the piece's earlier accepted one.
- **Built parts get the same gap fill** (Dragon, 2026-11-15): fill every texel no triangle uses from the nearest used one
  (`upload_prep.py`, with the Dragon's paint scripts under `.planning/skins/dragon/`). For two-value pictures (metal, roughness) count only texels inside a
  triangle, or stray edge texels grow into rays. One FBX with several meshes arrives as a Model of MeshParts that keep their names.
- **An automatic unwrap can lay a model's faces in a pinwheel** (Hot Rod, 2026-11-16): Blender's packer turned the four wing
  faces a quarter turn from each other round a middle. `tools/art/sheet_model.py`'s `uv.upright` turns every island the same
  way up and packs without turning any (the Hot Rod lost 16% of its texels per length; six player's views showed no change).
  The safety sheet for such a skin: `.planning/skins/safety/` (`uv_dump.py` in Blender, then `sheet.py`: the gap fill and a
  before/after sheet to look at). A glow picture is always bright shapes on black: look at it hardest.
- **"Same model, new layout" is proven with numbers, not eyes** (Hot Rod, 2026-11-16): a note typed after a `#` in the middle of a
  spec line switched off five settings (light, bump); six side-by-side views looked the same to me and the reviewer measured the
  underside 15% darker. After any change to a `make_spec.py`, compare the new `spec.json` key by key with the approved round's, and
  compare each view's mean colour over the model's pixels (within 1 of 255 when only the layout changed).
- **A model only for looking at:** `Archivable = false` keeps it out of saves, publishes and Play. SurfaceAppearance has a glow now
  (`EmissiveMaskContent`, `EmissiveStrength`, `EmissiveTint`).
- **A freshly uploaded mesh can look invisible for a few seconds** after a place rebuild. Look again before debugging.

- **Fixing made-up text in AI pictures** (rulers, 2026-10-17): erase each dark glyph plus 3 px around it (AI text
  carries a light halo that otherwise shows as a pale blob), fill from the surrounding pixels without wrapping round
  the picture's edges, then letter real numbers at the ruler's measured angle, tops toward the ticks. Compare
  before/after at 2x. Menu pictures of the town: Studio captures, then Codex draws from them (`codex exec` in a
  scratch folder, ~4 min for three pictures, free on Alan's plan); tell it "no text, letters or numbers anywhere".
- **A full menu-sheet build repacks every sheet of a group** (2026-11-18): adding one piece to a full build moved all
  seven menu sheets (seven re-uploads) and, with 8 pieces added since the last pack, made nine. To add a piece, use
  `tools/ui_sheets.py --add folder/name`: it goes into free space on a sheet already loaded and only that sheet changes.
  (The tool used to crash on the self-cut chest atlas after wiping its folder; fixed: it skips pictures with no
  `uploads/` record and deletes nothing until everything fits, and keeps the upload record of any unchanged file.) To show one packed piece at full size
  without a repack, drop its line from `src/first/UISheets.luau` (the original upload loads instead), but that loads the full original:
  more to download (Alan 2026-11-18: load time first; undone the same day).
- **`ui_sheets.py --upload` rewrites the whole "3d" list from today's `UIAssets`** (2026-11-18): after `--add`, it also
  switched 9 pictures added since the last pack (report card included) to the 3D drawing, a change nobody had checked
  in Play. Compare the `["3d"]` line in `git diff src/first/UISheets.luau` and keep only the intended change.
- **`TextScaled` with a `UITextSizeConstraint` caps in screen pixels, not sheet units** (2026-11-18): under the sheet's
  scaling a capped 52 drew as 70 sheet units on an 801-tall window and 52 on 1080p. Pick a fixed `TextSize` (sheet
  units) instead; the Missions goal picks 52 or 42 by length.
- **Changing an uploaded menu piece** (2026-10-19): `tools/ui_pieces.py` reuses an existing `uploads/<piece>.json` and
  never re-uploads; delete that record (git keeps it) before the upload run, then put the new id in UIAssets.

- **Studio reads online pictures at 1024 at most** (2026-10-27): `CreateEditableImageAsync` of a 2048 sheet returns
  1024 x 1024 (an EditableImage limit; Roblox itself keeps textures up to 4096). Compare such reads at 1024, or sample
  by UV, never by pixel position.
- **A piece's `ready/` file can differ from what Roblox has** (2026-10-25): `ui_pieces.py` reuses old upload records,
  so a later re-cut never went up (7 results pieces: other sizes, other crops). Before building anything from `ready/`
  files, read the online pixels in Studio (`AssetService:CreateEditableImageAsync` + `ReadPixelsBuffer`; return them
  in ~66 KB chunks with `EncodingService:Base64Encode`, the MCP cuts replies near 100 KB) and compare.
- **`ui_pieces.py` trims every piece to its visible pixels**, so a 9-slice `SliceCenter` must be measured on the
  trimmed `ready/` file, not the brief's size (Hangar outline: 512 drawn, 480 trimmed, band in the outer 48 px).
  **A piece packed onto a menu sheet is smaller again** (2026-12-19, the report card's Double this match): `SliceCenter` counts the packed
  picture's pixels, the size listed in `src/first/UISheets.luau`, not the `ready/` file's. Cut for the old size, the right-hand tack was lost
  and the edge came out flat. Studio's output says it: "SliceCenter ... is outside the bounds of ImageRect".
- **Menu previews before upload: draw them at the game's real sheet coordinates** (a PIL script using the same numbers
  as the Luau). Alan caught a flat shelf (no top board), empty space and a stretched photo paper this way, before any
  upload (2026-10-21). Landscape paper art stretched into a tall box looks bad: drop it or get a piece in that shape.

- **Merging a branch into main doesn't push to GitHub** (2026-11-11): git runs no post-commit hook for a merge, so
  run `python tools/push_github.py` by hand after `git merge`. A test of the menu ids with `PreloadAsync` on id
  text says "Failure" even for good pictures; check `IsLoaded` on a picture label instead.

- **Look at every piece a Codex picture adds before using it** (2026-12-07, the welcome chest's banner sheet): asked
  for "a piece of string with a small loop tied at the bottom", Codex drew a hanging rope ending in a noose-like loop.
  Never ask for a tied loop on a hanging string; draw a string as a plain line in code. Codex's "transparent"
  pictures came with a faint glow both times this session: alpha under 40 is the glow (`a[a<40]=0` cleared it).
  2026-12-18 (Pit stop's wrench): the glow reached alpha ~150 round a white sticker edge; a ramp
  `alpha = clip((a - 150) * 255 / 85)` cleared it and kept the solid edge (`.planning/pit-wrench/preview2.py`).
- **Phone words: the notch squeezes the 852-point stage** (2026-12-18, the pit stop desk): screens drawn on an 852 x 393
  stage and scaled to the safe area come out at 0.86 on an iPhone 16 (734 points wide), so 19-point words land at 16.
  For about 18 points on the glass, draw phone words at 21. Measure `UIScale` in the device simulator, not on paper.
- **Previews in PIL overstate the game's lettering** (2026-12-18): Kalam Bold in Roblox draws smaller at the same size
  than the Kalam Regular file in a PIL mock-up; check word sizes on a Play screenshot before calling them big enough.
- **Product pictures on Roblox can be swapped in place** (2026-12-07, the boosters): `make_products.py --picture KEY`
  PATCHes each made product with a new `imageFile`; the read-back shows a new `iconImageAssetId` each, still off sale.
  Run it with `REQUESTS_CA_BUNDLE` pointing at certifi's bundle plus Norton's `wscert.pem` (see Norton above).

- **Look for other firms' shapes in every generated picture, zoomed in, before anything is taken from it** (2026-12-20). A concept for the Steam squad drew an empty person with a stud on the head, which is a LEGO
  figure; the pieces were ordered from it and it reached Alan's screen. Write "no stud, no toy figure" into the order. And when Alan names the one thing that is wrong, change that one thing: my redrawn figure with hair went too far, he wanted the old one without the stud. A check of all 3,685 pictures of the
  Steam game then found no second one, but three old screenshots of the Roblox game, one with Roblox's sign on it, that no script used: what comes along in a copied folder is looked at too.

## Making 3D models
- **Count the holes before uploading a slimmed or bent model** (2026-12-26, the plane parts). The game draws paper from the front only, so a dropped or flipped
  triangle is a slit onto the sky, and Blender's pictures hide it by drawing both sides. 344 pieces went up and all six planes had slits that pictures
  side by side had missed. The check: draw the model with and without back faces and count the pixels that differ, from 14 sides, today's model beside it.
  The causes: judging "nobody can see this" from four points a triangle (use lines of sight from all round), and joining folds that lie close together, which turns triangles over.
- **Measure a mesh's box from the corners its triangles use** (2026-12-26, the Toilet Roll's wrap). Cutting hidden paper away left loose corners behind; Roblox drops those,
  so the piece came in smaller than its written size and was stretched into a wide sheet. And look at new pieces in the game on a bright pink wall, today's piece beside them: this,
  a sunken band and tape that never bent were all missed in Blender's pictures.
- **`ApplyMesh` stops the game until the shape is in memory** (about 120 ms a piece, 344 at worst). `CreateMeshPartAsync` alone is not enough (still 94 ms now and
  then); `ContentProvider:PreloadAsync({part})` after it is (0.04 ms). See `shaped` in `src/client/PlaneLooks.luau`.
- **A one-angle concept picture is a close wide-angle shot: fit a real camera before reading any size** (2026-12-10,
  Noob Blade). Read as a flat (orthographic) view, the picture gave a blade a third too long and wings twice too deep,
  and the first two builds were wrong everywhere. What worked: fit a perspective camera to something in the picture
  whose true shape is known (the grid of square studs, both wings, plus the tip and wing ends) with
  `.planning/secret-skins/build/measure/camera_fit.py`, render the model through that camera at the picture's own
  size, and lay it over the picture. A second small view of the same thing disagrees by perspective too (the far end
  small in one view, big in the other): build between them. Judge a comparison at full size, never on a thumbnail of
  the whole sheet: two wrong "re-measurements" came from thumbnails.
- **A see-through shell with a level inside: what the bottles taught** (2026-12-07, Twin Bottle Rockets): (1) a liquid
  piece squashed toward the bottom comes out through the wall wherever the wall's bottom line rises (a shoulder): cut
  the liquid there and draw that piece back toward the cut by the same factor, so its bottom line slides along itself;
  narrow both about the bottle's own middle line just enough to stay inside the plastic; (2) everything sunk into a
  see-through shell shows, so roots go in 4 px, not 15%, and nothing stands inside it; (3) `booster_kit.py` bakes
  shadows per variant: every shell needs a variant above 0, and a liquid goes in another variant than its bottle or it
  bakes black; (4) `sheet_tools.py numbers` takes each shell as a copy: a nub built as its own shell halves the
  "parent's length" for every other card, so build it into the bottle's own rings; (5) the reviewer found the one real
  fault on the preview at a low level, not on the full model: render the lowest and the half level before the pass.
- **A booster from a model sheet in one session: what cost a round each** (2026-12-06, Balloon Booster): (1) a sheet's
  side view can draw a flat wire loop turned to face us, so its two arms look like two pieces: count wires and loops in
  the top view (I built two clip handles, the sheet has one); (2) `sheet_tools.py numbers` compares each piece's own box,
  longest side first, so a strip bent over something needs its card written as the bent strip's box, not its paper
  size; (3) its "attached" test looks at a piece's corner points only: a box sitting on a round neck passed nothing
  until it got a middle ring of points and sat 8 px deep; (4) read the shape under a part that hides it (the balloon's
  top under the straw) as "touching", 1 px sunk, or daylight shows from the side; (5) the reviewer's first three
  faults were all on the smallest module (a wire floating over its clip): look at that module's close-up yourself
  before spending the one reviewer pass.
- **Painting a model's picture by script: four faults that all look like "dirt"** (2026-12-06, propeller booster):
  (1) a baked crevice-shadow picture with no margin leaves each island's rim pixels black: dark dashes on every seam
  (bake with a 3 px margin); (2) baking shadows on a smooth-shaded copy tilts a big flat face's shadows into wedges
  (bake flat); (3) painting each triangle "a little past its edges" by a share of its size (2%) is 14 px on a long
  triangle and lands on the neighbour island (go past by under a pixel instead); (4) outlines drawn per triangle come
  out dashed on a face made of sliver triangles (measure each spot's distance to the piece's real edges). And Blender's
  own unwrap folded a round end's edge strips over each other: unroll such pieces by hand and count shared spots.
- **A model sheet's dark outline is its drawing style, not paint for the model** (Alan 2026-12-06, propeller: "soften
  the hard black lines ... even on our paper airplanes, we don't have hard lines like that"): shade edges softly (0.7
  of the piece's colour at the edge, gone 6 px in; the planes' creases are about 10% darker than the paper). Check a
  moving piece's stopped pose from the chase camera (upright, the top blade hid against the stick: it rests at 45
  degrees), and light a preview of anything hanging under a plane with more all-round light (at the skin previews'
  light its paint showed 25-30% dark: `booster_preview.py`).
- **A reviewer's "too thin / too short" needs the sheet's numbers before any change** (2026-12-06): of its shape notes
  on the propeller, the blade's thin neck was real (25% under the back view, row by row) and the "short shaft" was the
  sheet drawing the shaft over the bead. Measure rows on the sheet, then fix or drop the note.
- **Count a repeated feature with a mark per item, at 4x, before it goes on a card** (2026-12-06, propeller band): read
  at 2x by eye, the twisted band's coils came out 15; the matched close-up showed 9 (one every 60 px). Crop the run at
  4x, mark each coil (tooth, rib, link), divide the run's length by the spacing, and only then write the count.
- **A booster's position: ray-test the belly and tails on every body x tail first** (2026-12-06): the propeller drawn
  under the starter cut 0.03 studs into its belly and 0.24 into the flat Heavy Mk2; behind the body end it cleared all
  36 mixes except where a deep belly met the stick (Standard Mk2, Heavy: slide it back only until the stick clears).
  Build each mix with `tools/art/plane_assembly.py` in Blender, cast rays up through a BVHTree of body, tail and wings
  at the hub and along the stick, and compare with the piece's swept disc.
  **And look at each body's side view before trusting the sweep** (the Roblox pieces, same day): "as far back as the
  sticks clear" put the strap half under a step in the Courier Fold's and the Cardboard Gunship's belly (touching at
  its front edge, 0.5 and 1.7 studs of air over its back). The search also needs "the belly rises no more than 0.16
  studs along the strap's top" (`booster_preview.py spots`). A piece FBX read back into Blender is 1/100 size unless
  imported with `global_scale=100` (an empty render, not an error).
- **Size a skin by what players see, then check it on the tall bodies** (2026-11-18): equal target size (outlines from
  above, side and behind added) let flat skins grow far wider than the Cardboard and Toilet Roll Gunships, whose deep
  fuselage is most of their target (Ninja 1.8x, Race Car 2.1x the plane's share of the chase view). Before proposing any
  size rule, measure plain vs skinned chase-view share on those two bodies and on Swift Fold with Swept Wings.
- **Hanging one model under another: trace the touching patch, don't box it** (2026-11-19, guns under big skins): a
  weapon's top is a cup, two hooks or a ring, and its bounding box touched the skin by corners the top never reaches
  (0.15-stud floats). Store the real outline as strips; touch by the crown (the top 1.5%), since rims sit lower; read a
  height grid by the highest of the four nearest cells (the nearest cell or a blend floated guns on slopes and walls);
  check hiding with a whole cell to spare; refuse spots with a wall or gap under the patch. Sweep every body x wings x
  weapon x slot with rays on the exact triangles (fine enough for thin clips: 40 rows missed the crayon's band).
- **Tripo's API** (2026-11-15): `tsk_` keys (`TRIPO_API` in `.env`) work only on `https://api.tripo3d.ai/v2/openapi`
  (balance: `GET /user/balance`); the v3 address `openapi.tripo3d.com` says "Invalid API key". Plain Python requests
  are blocked (Cloudflare 403, code 1010) until they send a `User-Agent`. API credits are bought separately from the
  website's free plan: the key had 0, so free tests run on the website. Its multi-view mode takes front, left, back
  and right only.
- **`toys.py` bakes go black in two cases** (2026-10-16): a `lathe()` profile listed top-to-bottom (list it bottom-
  to-top: its custom normals assume that), and beams split into overlapping pieces (coplanar overlaps). Look at
  `render.png` after every build. Many thin beams fail the atlas check: unfold each plain box as one strip (`crane()`).
- **A turned frame's pictures are never cut** (2026-12-18, hangar boards): `ClipsDescendants` does nothing for anything inside a frame with `Rotation`, and a turned picture also escapes an upright parent's cut and even a SurfaceGui's own edges (a notebook page hung 3 studs past its clipboard; crayon cells showed full at any health). Keep every cut frame and its parents upright: turn leaf labels only, step each small piece along a sloped line instead of turning their row, and give a page that needs a quarter turn its own upright part.
- **World pieces can be previewed in Edit, without a Play** (2026-12-18, hangar boards): clone the client module beside itself, `require` the clone from the Studio tools, hand it a folder in `CoreGui` as its "PlayerGui", a stand-in plane (a `Root` part with the attributes) and sample data, set `CurrentCamera` to the game camera's spot and lens, then `screen_capture`; cut the middle 16:9 out of the wide Studio window (same height, so the same view). Twelve looks cost no Play. Packed pictures and taps still need one real Play.
- **Draw the concept over a real in-game screenshot** (2026-12-18, hangar boards): a concept painted freely cheats the
  camera, and two builds from such pictures were refused. Give the picture model the screenshot, say what must stay,
  and let it redraw only the new piece; Alan picked that one at once. Use a 16:9 shot: the Studio window is wider.
- **Writing on world paper:** Kalam is about 0.31 x TextSize wide a letter (letters about TextSize / 1.6 tall), so size
  words from that. A SurfaceGui on a part's Top face may read a quarter turn off: turn the page inside it.
- **Search the free Creator Store first**, then Codex in Blender, then Meshy last ([decision](../decisions/2026-10-12-creator-store-first.md)).
- **Free models can hide traps.** On 2026-10-15 a "Lego brick" (creator name "Roblox" plus invisible characters) held a
  script that ran only in Studio and built a pop-up window; many emoji-named near-identical uploads ("🪖 Army Man ...")
  follow the same pattern. Insert into a scratch folder, list every script and read it, keep only the mesh ids, delete
  the rest. `InsertService:LoadAsset` can't load other people's models; the Studio MCP `insert_asset` can.
  Again 2026-10-16: "Paper Boat Origami" 74278913481202 hides a "QualityEnhancer" script that fakes an "Error 501"
  and asks the developer to paste text into the command bar. Never use it; 9061318246 is the same boat, script-free.
- **A free mesh used as Part + SpecialMesh:** see-through textures that came from a SurfaceAppearance render as solid
  white sheets (three cobweb models); one with its own TextureId alpha worked. Read the mesh's size with
  `AssetService:CreateMeshPartAsync(...).MeshSize`; scale = wanted size / that. Rojo writes SpecialMesh ids as
  MeshContent/TextureContent, which Studio reads as MeshId/TextureId.
- **A Roblox light reaches 120 studs at most** (was 60 until Roblox doubled it in Sep 2025; checked 2026-12-13: Range
  200 reads back 120 on Spot, Surface and Point lights); it shows in Play, barely in Edit captures.
- **Style on the reference picture only**, never on buildings already in the game ([decision](../decisions/2026-10-01-art-target-reference-image.md)).
- **Blender buildings: build the objects the picture shows, separately** (Alan, 2026-10-15, on 13 Blender
  buildings): stacked boxes sit on each other with lips, overhangs and tape, blocks keep gaps, never one merged block;
  cut cardboard shows its corrugated flute edge; wood, cardboard and metal get real texture and baked shading; parts
  face the way the picture shows. Match the concept picture, measured into `sizes.md` first.
- **Check block depth against building footprints before drawing a street layout.** Layout D's blocks came out
  ~140-230 deep after roads, pavements and setbacks; our big buildings are 125-195 deep, so most never fit. Size the
  blocks from the buildings (two back-to-back rows plus a lot) first (2026-10-15).
- **Door knobs sit at half the door's height**, set in from the opening edge by about a fifth of the door's width, on
  the door itself (never on the frame, never low or at the very edge). Alan caught knobs off-centre on several models
  (2026-10-15); put it in every model brief and check it in close-ups.
- **Measure the concept picture before writing a model brief.** The bell tower took 4 rounds because the sizes in
  the brief didn't match the approved picture. Measure each part in pixels, convert with one scale, write a size
  table, then check the sums (posts x2 + opening = outer width; parts stack to the total height). The approved
  concept wins over old in-game templates. The full method (read the camera, measure every part, surface, line and
  colour, show Alan the sheet, then build and lay the model over the picture) is the `concept-to-blender` skill
  (`.claude/skills/concept-to-blender/`), made after the Origami Crane took four passes (2026-11-13).
- **Meshy fuses thin parts.** It turns wires into flat blades and makes every model one fused shell. Anything
  thinner than about 2% of the model's length, or anything that must move, gets built in Blender instead.
- **Meshy melts railings, rulers, crayons and pencils.** Every building gets a close-up sheet
  (`tools/art/closeups.py`) and melted parts are replaced through `touchup.json` before anyone sees it.
- **Plain Blender vertex colours show correctly in Roblox.** Pieces built from plain shapes with per-face colours
  avoid texture smudges and moderation risk.
- **A paper picture hides vertex colours (2026-12-25, the crumpled parts).** With a `SurfaceAppearance` that has a colour
  picture, in every alpha mode, painted shading does not show: the bend was there, the creases were not. It shows with no
  `SurfaceAppearance`, with one that has only grain and no colour picture, or with a plain `TextureID` (which takes no
  team colour, so it fits skins). Check painted shading in the game, not in Blender.
- **Moving a welded piece: set `Position` and `Orientation`, never `CFrame`.** `CFrame` takes the whole plane with it.
- **Concept pictures are game renders, never photos** (Alan, 2026-11-07, on the four new weapons): "they need to look
  like they are in a roblox game". Give Codex the approved reference picture as the style and show the piece in the
  game's scene (a gadget under a paper plane's wing over the toy city), stylized and chunky, not a product photo on a
  plain background.
- **Codex's picture tool refuses weapon words** ("illicit"), even for office-supply launchers, and once refused an
  empty cardboard tube with plugs. Keep weapon words out of picture briefs; model launchers straight from a written
  spec. When Alan sends real photos, model from the photos and get his OK on the render.
- **Batch art work.** Once the pipeline works on one model, send all concept briefs to Codex in one or two batches
  and run Meshy jobs side by side. Don't do one building at a time.
- **Codex test bakes go in a scratch copy.** `hero.py` treats its output folder as disposable and deletes the upload
  records of a placed building. Copy the inputs to a scratch folder and bake there.
- **Commit Codex's output before touching it.** Git only knows committed versions; `git checkout` on a fresh
  Codex export brings back the old file (cost a 20-minute re-export).

- **Rebaking a Meshy building:** use its original settings, including `--detail 2.5 --min-coverage 0.33` (the
  hero buildings' standard; parts.json records `detail` since 2026-10-16, older ones don't). A default-detail rebake
  of the paint-jar tower came out at half the triangles and had to be redone. A rebake drops every upload record,
  so all its pieces upload again.
- **Windows sometimes holds just-written files** (Errno 22 on overwrite, 2026-10-16; probably a scanner): they can be
  moved aside but not overwritten. `hero.py` and `fill_gaps.py` move old files aside before writing.
- **A word on a name tag must touch the tag's box** (2026-12-16): in a BillboardGui, Roblox does not draw a label that lies wholly outside the billboard's own
  size, even with ClipsDescendants off; it was "Visible" in code and missing on the screen. Overlap the box by a few pixels (`FlightHUD` `markWord`).
- **Plane pieces collide as boxes** (2026-11-11): every `AircraftPieces` MeshPart has `CollisionFidelity` Box, so a
  raycast measures its bounding box, not the paper. For an exact fit check (guns against wings), build the planes in
  a scratch folder in Edit, set the copies to `PreciseConvexDecomposition` and `CanQuery`, wait a moment, then cast;
  delete the folder after. Require a fresh copy of a changed module (`Clone()` it beside the original) or Edit runs
  the cached old one.

- **Putting a whole plane together in Blender** (2026-11-13, skins tests): the `paper-set` FBX pieces import centred
  on zero at a hundredth of a stud. Place each one by the CFrame and Size `Aircraft.build` gives it in Studio Edit
  (read `Appearance`, then destroy the test model); no flip is needed (a nose narrows towards -z). Scripts:
  `.planning/skins/tests/` (`pieces.json` holds two builds).
- **A painting that must line up with a page's code: paint over a flat guide** (2026-11-25, the Emotes page). Draw the
  page's shapes from the code's own numbers with PIL (the hole in flat pink), hand that to Codex as the first picture
  ("paint over this, every shape stays where it is") and ask it to paste the guide's exact pink shape back at the end:
  the glass came back pixel-exact twice. A written margin rule that disagrees with the guide wins over the guide (my
  "outer 3% plain" made both boards 40 pixels short): let the guide be the only source of positions. Small misses are
  fixed in pixels (stretch a plain stretch of slate), never by a redraw.
- **A wall is not a room** (same job): the first painting was one chalkboard filling the screen with the cart cut off
  at its shelf; the independent reviewer called it wallpaper. What made it a room: a floor running back to the wall, the
  whole cart on its wheels, things standing on the floor, the TV's top seen from a little above. The price was smaller
  cards (three across) and a slightly smaller glass.
- **Your own avatar in a pose without a Play run** (same job): in Edit, `StudioService:GetUserId()`,
  `Players:CreateHumanoidModelFromDescriptionAsync`, load the clip on its Animator, set `TimePosition`, then
  `Animator:StepAnimations(0)`; stand the copies in front of a flat pink part and `screen_capture` with a camera spot.
  Looking along +Z, world +X is on the picture's left. A SurfaceGui's pictures need a second before the capture; the
  first `screen_capture` after moving the camera can time out or return the last view, so check which batch it shows.
- **Codex picture job with a reference picture** (2026-11-13): `codex exec -s workspace-write - -i ref.png < prompt.txt`,
  with `-i` last (it takes several files). About 45,000-80,000 Codex tokens for 2-5 pictures.
- **Matching views of one model: paint over renders, once** (2026-11-15, Dragon six views): render the Blender model
  straight on from each side and have Codex paint each render (one job, all views): the outline stays 95-99% the
  same, so the views agree. Painting a painting again blurs and "fries" it (Alan): the final pass starts from the
  render every time, and approved paintings go in only as guides ("copy the legs from this").
- **Tripo multi-view with a flat flyer: feed it nose-up** (2026-11-15, Dragon): its four views (front, left, back,
  right) are all level, so they see the wings edge-on and Tripo guesses the wing shape (narrow blades). Turn the
  pictures so the nose points up and give it top, right side, bottom, left side as front, left, back, right
  (`.planning/skins/dragon/six-views/tripo-noseup/`); the model comes out standing on its tail, turned back in Blender.
  In Tripo Studio the cube icon is "Multi-view Images to 3D"; the stacked-pictures icon is "Batch", one model each.
- **Judge a skin from the player's view first** (2026-11-15, Alan on the Tripo Dragon): behind and above the plane
  (`render-chase.png` in `tools/art/sheet_model.py`) is what players stare at; six straight-on views never show it, so
  a model that matches all six can still fail there. Paint a concept of that view too and compare it before the rest.
- **Projecting paintings onto a model: what breaks it** (2026-11-15, the Tripo Dragon). (1) A painting made over one
  model's renders does not fit another model: outlines a few percent apart smear every thin part; paint over renders of
  the very mesh being painted. (2) Even then the generator keeps outlines only 94-98%, so thin, slanted pieces (struts,
  fin rims, ribs) streak: paint those by code, piece by piece, and project only onto broad smooth pieces. (3) Never
  fill the holes in a painting's outline before projecting: sky seen through a gap (under a horn) lands on the model
  as paint. (4) A back-face twin that shares its other side's spot on the skin must not be painted again (it
  overwrote gold with cream). (5) Blender's Smart UV with a 0.004 gap used only 40% of the picture; a 0.0015 gap and
  undersides at 0.6 size gave 825 texels per length instead of 650.
- **Tripo Smart Mesh, as delivered** (2026-11-15): parts are separate shells (the Dragon: 63 pieces), wing skin is ONE
  sheet (same colour top and bottom unless it gets a twin), about a quarter of the faces are buried and never seen,
  some faces point the wrong way (its material is two-sided). Its own texture is soft but sits exactly on the mesh:
  good as a flat colour guide and as the start picture for painting. Export (GLB) is free on Pro; the first click on
  Export sometimes does nothing, the second starts a ~20 s "Exporting" bar.
- **AI 3D tools paint flat on purpose** (2026-11-15): Tripo's high-detail texture (with "Remove Lighting" on) is plain
  colour; its look comes from light on sculpted shape plus its bump and metal pictures. Copying only the colour onto a
  low-triangle mesh gives flat paint. The working route is the standard bake: bump picture from the high-detail shape,
  and crease darkening plus edge brightening (Blender's ambient occlusion and pointiness) baked into the colour.
- **Tripo multi-view: every view at ONE scale** (2026-11-15): four head views each scaled to fill its own frame came
  back 20% too wide and tall; size each direction to our piece's box afterwards, or better, render all views at one
  scale. "Generate in Parts" cannot be combined with texture. A 4K textured H3.1 model costs 55 credits.
- **Painted skins want a matte finish, and a preview light that shows the paint as painted** (2026-11-15, Alan on the
  Dragon: "wrapped in plastic"). A painting already has its highlights; shine on top doubles them. Measure a preview
  against the reference by mean colour of gold and green before showing it: ours was 2.3 times too bright. Light the
  preview evenly from all round plus a sun, or faces turned down go dark brown and look like a paint fault.
- **Parts that touch wear one skin and share one outline** (2026-11-15, the Dragon's body beside its head; Alan:
  "fully inconsistent", then "a huge visible seam", then "not seamless"). Matching average colour and scale size does
  not hide a join: two scale designs meeting in a straight cut read as a seam, and so do two tubes whose outlines
  differ (12 flat sides against a smooth oval change the light and the silhouette). What worked: take size, colour
  and bump depth from the accepted neighbour, not from the sheet; lay ONE pattern across both parts by a shared
  layout (how far along, how far round), written into each part's own pictures; make the new part's first ring a
  copy of the neighbour's outline, corner for corner, and ease to its own shape further on. Render the join close up
  from the side, above and below BEFORE showing anything.
- **Reading a back line under fins: the notches between fins are the fins' feet, not the back** (same day): that
  reading sat 0.011 too high and buried the fins. Read the scales' top edge on a ruled zoom.
- **A generated repeat pattern is cut from its middle** (same day): the swatch's first column at the picture's edge
  was incomplete, and a tile cut there gave every belly plate a blunt tip. Codex's second swatch run also cost 107,000
  tokens against 47,000 for the first: quote a range.
- **Tripo from one three-quarter picture leans and bends; feed it a level front and back from ONE Codex job**
  (2026-12-05, the lab volcano; Alan: "the whole thing is warped ... why is it curved"). One three-quarter view from
  above gave a leaning cone with a dead-end tunnel. Codex drew front and back side by side in one picture, level, same
  size (`.planning/second-map/codex-views-volcano.txt`), cut into two squares at one scale; Tripo multi-view (HD Model,
  best quality, 70 credits on the Black Friday price, Privacy Private) came back upright with every side detailed.
  The website runs several models at once: start one, open `/workspace/generate` again, start the next.
  Pictures always come from Codex (Alan's plan); Tripo credits only make models (Alan, same day).
- **Tripo multi-view fails on a detailed plane, nose-up or level** (2026-12-07, Alan's Bumblebee, Mech, Crystal Jet
  and Boombox): its four slots are front, back, left and right; nose-up they hold top, bottom and the two sides, so
  nothing looks at the nose or tail and Tripo guesses how high and at what angle pieces stand (insect wings became
  upright petals). A side view also stacks the near and far copies of a pair, which Tripo builds as extra pieces.
  Only a plain shape (the Rocket) survived. Alan dropped Tripo for skins the same day.
- **A drawn model sheet's views are not one size: bring them to one length before Tripo** (2026-12-07, the six
  Mythical sheets). Codex drew the Golden Scarab's side view 23% longer than its top view and the Boombox's 11%; the
  FRONT view came out 18-40% too tall on four of six, and twin tail fins were drawn staggered (a side view in
  perspective) on two. `.planning/skins/tripo-input/cut_views.py` cuts a sheet into single views and `noseup.py`
  builds Tripo's four nose-up pictures with every view scaled to the top view's nose-to-tail length. Take heights
  from SIDE, never FRONT. A craft with pink or violet paint is cut with `keep` (taking the magenta background out of
  the colours turned the Pixel Invader's wings red and the Crystal Jet blue). A sheet job costs 19,000-37,000 Codex tokens; a one-view redraw goes in as "the same sheet
  with ONE change" with the old sheet attached.
- **A concept from the town's picture copies the town** (2026-12-05, the lab: "it relied too much on the reference
  image from the first map"). Photos of the real place alone lost the game's look; the photos plus the town picture
  labelled "use ONLY for the look (render, light, avatars, planes), NOT its city or layout" gave the right lab.
- **The app's browser pane has no internet for local pages**: a page that loads three.js from a CDN shows nothing
  there. Test it with the library saved beside a copy of the page, served by `python -m http.server` on 127.0.0.1.
- **Tripo multi-view: a row of things seen from two sides becomes a block** (2026-11-15, the Dragon's leg): four
  views that each showed three claws came back as nine claws, 3 by 3. Level views 90 degrees apart cannot show a
  slanted row. Give Tripo the part without the repeated pieces (plain cones are quicker built by hand), or expect to
  keep one diagonal and paint the rest over. A 2K texture costs 45 credits instead of 55 and is plenty for a small part.
- **Roblox Studio's texture generator** (2026-11-15): Fast = 1K colour, pale; Quality = SurfaceAppearance with colour,
  roughness and metal, real detail but its own design (it ignored "gold"); the hint picture argument failed through the
  Studio tool. Good for generic props, not for an approved design.
- **"Photocraft" for texturing is a mix-up; the tool is Modddif** (2026-11-15, looked up for Alan): PhotoCraft
  (photocraft.tech) is a free flat-image editor with no AI and no 3D. Modddif (modddif.com, web app) is the AI tool the
  2026 tutorials use after Tripo: load the mesh (GLB), give reference pictures, it paints from 8 views onto the model's
  own unwrap and lets you repaint one bad area at a time; free tier 2K, 150,000 triangles, projects PUBLIC (paid 4K;
  prices not verified). Untested by us; it is the same idea as our projection, done by a tool built for it.
- **TextureCraft is a free hand-texturing app, not AI** (2026-11-15, Alan installed it; getartcraft.com, Learning
  Machines): like Substance Painter: bakes AO/curvature from a high-detail mesh (`bake.highPoly.add`), smart materials,
  edge-wear/dirt/curvature generators, fill by part, paint with symmetry, exports colour/normal/rough/metal. No
  auto-unwrap (UVs come from Blender). It has a command line and an MCP server (`texturecraft-cli commands`), so it
  can be scripted. Installed on D (Alan's C is full): program `D:\TextureCraft\app` (MSI with
  `INSTALLFOLDER=...`), data and exports in `D:\TextureCraft\data` and `\export` (its Preferences "Data folder").
- **Before building a part, find the LATEST approved picture of it** (2026-11-15, the Dragon's legs; Alan: "that's
  the wrong leg ... we redid the legs"). Claude measured the legs (and the tail fan) off
  `model-sheets/dragon-b8-legs.png` because a handoff named that file for the wing; the design had since moved to the
  six final views (`.planning/skins/dragon/six-views/final/`, folded legs). Check the decision page for the newest
  "picked" entry and the newest picture folder, lay the part's crop from every candidate side by side, and show Alan
  the reference crop before the build, not after.
- **Do not send a simple, flat part through an image-to-3D tool** (2026-11-15, the Dragon's wing; Alan: "why did you
  feed it back through Tripo?"). Tripo earns its credits on sculpted detail (horn steps, plates). On a wing (bars and
  a sheet) it only re-guesses a shape we already had, fuses neighbours and roughens edges, and the bake copies every
  flaw. Ask per part: does it need sculpting, or only a correct outline plus paint? Outline-plus-paint parts are built
  from the reference picture and textured on top (paintings projected onto flat faces, or TextureCraft).
- **Pale and cream paint is not gold**: a metal mask taken from colour must test for strong yellow (saturation), or
  cream skin turns into dark metal.
- **Cycles shows through twin faces lying on each other** (transparent back faces); preview one-sided meshes in Eevee
  with backface culling.
- **Creature skins: brief them in plane words** (2026-11-14): "deep belly", "chunky", "muscular" made Codex draw fat,
  living sharks and dragons (Alan: "they're paper airplanes"). For more body under the wings say "a barrel like a jet
  fighter's fuselage, straight bottom line, not fat". The same image tool refuses "violent" pictures at random (shark
  teeth): ask for "a fun cartoon grin of small simple white triangles" and let it retry.
- **A small change to an approved sheet: edit the pixels, don't redraw** (2026-11-14): a Codex redraw asked to change
  only the Dragon's legs changed their whole look ("looks worse"); cutting the legs out of the approved sheet and
  pasting them further back (patching the gap from the band beside it) kept every other pixel and was approved at once.
- **Building from a sheet whose views disagree** (the Rocket, 2026-12-07; `.planning/skins/rocket/build/`): (1) a
  sheet's top view is lit from one side, so one half of the deck lies in drawn shadow, and the builder paints both sides
  from that half: paint the deck from the lit half (`paint.py`). (2) A piece painted from the view that sees it face-on
  (a porthole from the side) must be `unseen` in that view too, or the wall behind it takes another view's paint (grey
  streaks). (3) The top view draws other pieces over a wing's root or a deck (porthole domes, fins lying flat): clean
  those strips in the skin's painter (`paint_script_pieces`), never leave a flat copy under the real piece. (4) Write
  each card's `size` the way `sheet_tools.py numbers` measures (along the piece's own axes, the sunk root counted,
  largest first), or a right piece fails its check. (5) A hull with a flat top narrower than its widest line needs the
  builder's `shoulder`; one roundness number ties the corner's height to its width. (6) Measure the render's colours
  against the sheet's before judging the paint (`tone.py`): a washed-out red was the preview's light. (7) Small shiny
  details (windows, lenses, rings) are one piece per material, joined, with plain painted colours and one shine, deep
  enough to read from the chase camera: a shallow shell wearing the sheet's drawing read as "painted on" (Alan).
  (8) These sheets' side view looks a little down on the plane and from ahead (the Bumblebee, 2026-12-07): the far
  side's copy of a pair is drawn ahead of and above the near one, so two stacked blades can be one pair, not two
  pieces a side. Pair them up by finding each piece's inner details in both; take an off-centre height as the middle
  of the near and far copies.
  (9) When a sheet draws a small odd piece on something that copies a real thing, look up the real thing before
  numbering it: the Bumblebee's "small lobe" in four views was the AI's garbled hind wing (a bee has a forewing and a
  hind wing each side), and counting the views that agreed picked the glitch (Alan).
  (10) More from the Bumblebee's build: a body width read off the top view behind the wings was the fins' leaning tops
  (read it off the bottom view; the build came out with a crate for a tail); the builder turns a tube's section from
  its direction and straight up, so a wire that runs straight up or doubles back in a flat plane pinches: give a
  curling tube `"frame": "carried"` (each ring's section carried on from the last; drifting the wire sideways only
  spreads the twist over a few rings); a part's `texel` over 1 on big flat pieces takes the picture
  from the body and its bands go soft; a file the paint script imports runs inside Blender, which has numpy and no
  scipy; a piece the side view draws off the middle line stands ahead of or behind its drawing (the near fin 26
  behind): build it at the top view's place and read its paint that far along.
  (11) Before measuring a sheet, lay it beside the approved picture piece by piece (the Mech and the Pirate,
  2026-12-07): the sheet's artist shrank the Mech's piston struts to a ball with a gold band, and drew the Pirate's
  sails two thirds the size, its flag small and its yards gold. Those go to Alan as picture-against-sheet questions;
  compare sizes against a part both pictures share (the fins), and measure before writing a number on his page.
  (12) Parts a design draws stacked on each other (bolted plates, bands, edging) are raised pieces, not paint
  (Alan, 2026-12-07): the Rocket's painted plates read as texture. List them with the piece map, before the build. (13) "Raised" is not "layered" (Mech, 2026-12-07): every plate built as its own slab at one height with a
  gap round it read as tiles "thrown on" and was rejected. Before building, write the stack per surface (what lies on
  what) and get Alan's yes: a solid base (the wing's own skin, seams as lines), plates lying ON it that overlap its edge
  and touch their neighbours, bolts on top; compare the plates with the picture's in close-up before showing. Every side
  the main picture hides is built from its own picture (the sheet's bottom view), never left plain. A vent is a real
  recess with light inside and real slats over it. After a ruling picks one picture's version of a part (the balls), that
  picture is the reference and what the model is shown beside. (14) How the Mech's stack was built (2026-12-07,
  `.planning/skins/mech/build/make_spec.py`): a low plate and a high plate, each with its base sunk into what it lies
  on, the high one's outline grown a few pixels so it reaches over its low neighbours; two high plates side by side at
  ONE height fight where they overlap and bake a dark smear, so one is stepped down. A recess needs no cutting: lay a
  wall skin in pieces round the opening over the real wall (the vent's pocket), paint the floor as the light, and let
  the baked crevice shadow spare what glows (`ao.spare_glow`). A band the top view draws NARROW beside a flat plate and
  the three-quarter view draws TALL is a steep wall under that plate's edge (the visor): put the body's top corner on
  the plate's edge, then both views are true. Take the paint's tones from the picture the model is shown beside, by
  measuring both (the median colour of each material in the picture and in the render), not from an older picture.
  Match the SPREAD too (darkest tenth, lightest tenth): with only the middle matched the Mech read "very flat ...
  missing that shine, grit" (Alan); metal wants a light-to-dark sweep with a line of shine across each plate, brushed
  streaks, blotches and scratches, and deep baked shadows (`metal()` in the Mech's `paint.py`; the builder's
  `paint_script_all` hands the painter every plain-colour piece). Glass that glows is ONE piece: no bar across it, and
  where a plate lies over its edge let the plate's own edge end it (painted to a line or a mesh corner it came out in
  saw teeth). (15) The Pirate (2026-12-07, `.planning/skins/pirate/build/`): edging is one slab THROUGH the
  wing or fin, thicker than the wood and a little past its edge, so it stands off both faces and caps the edge with one
  piece; lay two crossing strips at different heights; a strip's end that runs into the hull is thinned inside the
  hull only (give the outline a point where it crosses the hull's side, or the whole strip slopes thin). A thick wing
  turns every edge strip into a square bar: set the wing's thickness with its strips on. Read gold or any flat colour's
  edges off the sheet by a colour mask, row by row (`measure/gold_probe.py`), not by eye. Where the views disagree on
  a height (the wing's level), take the one his picture and the three-quarter view agree with, say so, and write it in
  `traced.py`. A filled square sail is fullest a little below the middle and its foot comes back to the mast; fullest
  at the foot it leans like an awning (`kind: "grid"` in `sheet_model.py` makes the curved cloth). The preview's
  default shine mirrors the fill light as a grey veil that lifts every dark (wood's darkest tenth read 61 against the
  picture's 32, and it is why the Mech's shadows stayed lighter than its picture's): `specular: 0.15` in the spec. To
  show a model beside a picture, fit a PERSPECTIVE camera to landmarks (`fit_camera.py`); a flat fit turns the model,
  because the pictures are drawn close up; even so one rigid camera stays up to a tenth of the picture off.
- **Painting a model from an AI model sheet** (2026-11-14, `tools/art/sheet_model.py`): the sheet's views never line
  up exactly, so blending two views on one spot (by its normal) turns teeth and belly into noise; paint each spot from
  one view and cross-fade only in a thin band where two tie (a hard per-triangle switch leaves a zig-zag). A depth test
  tighter than a few pixels fails in speckles on steep faces: test whole faces. **The real cause of the Shark's
  scrambled belly:** cream bellies and white teeth are nearly the sheet's background grey, so a colour-difference
  outline has holes there; fill holes (background = only what the box edge reaches). The sheets also draw a thin
  white halo round every shape: a model's outermost edge picks it up as a white rim unless edge colours come from a
  few pixels inside. A view that doesn't draw a part (horns seen from below) must not paint it. And `blender -b
  --factory-startup` keeps the 2-unit default cube: delete it, or it hides a model built at unit length.
- **Count a sheet's pieces where left and right don't overlap** (Alan, 2026-11-14, on the Dragon head): from above
  the sheet has 3 pieces a side; the build had 6, because blades were counted in the side view, where the far side's
  pieces peek over the near side's, and then mirrored. Number every piece in every view first (the
  `concept-to-blender` skill's piece map). Also: points read off a zoomed sheet by eye land 3-6 px off (snap them to
  the drawn edge), overlapping plates of one colour can't be split by colour, and blades made from a few numbers
  (base, tip, width) can only be straight daggers: trace the outline.
- **Judge a model's parts one at a time, in close-up; a whole-model picture hides wrong details** (Alan and Gemini's
  review, 2026-11-15, after 14 Dragon rounds): the outline scored 0.83-0.93 while legs, fins and wing ribs were plainly
  off, because at whole-sheet size a leg is 40 pixels. Build one module alone and compare it with the same crop of the
  sheet (`match_views.py`); check sizes, thickness and attachment by numbers off the mesh (`sheet_tools.py numbers`),
  never by eye; list the sheet's impossible drawings (a fin laid flat for show) before building; never add an extra
  piece to fake a view. Blender-only looks (Freestyle lines, shader nodes) don't reach Roblox: paint them into the
  texture. The `concept-to-blender` skill has the steps.
- **A model sheet's views can contradict each other: ask Alan which view wins before building that piece** (Dragon,
  2026-11-14/15). Horns: top and front views high and spread, three-quarter view low and swept back (he chose the
  three-quarter). Tail fan: upright in the side view, flat in the top and bottom views (he chose upright; "a drawing
  error"). Guessing cost two rebuilds.
- **Gold armour pieces are thick ridged tubes, not thin traced plates**: six sides with the corners turned 30 degrees
  (`phase`), a `roll` so the face lies on the sloped surface, across and up radii read from two views
  (`tools/art/sheet_model.py`). Thin plates read as petals; this won the blind comparison on the Dragon's head.
- **A strut thinner than half the skin it lies on disappears inside it.** Thickening the wing skin to 6.5 px swallowed
  the gold struts; keep a strut's height just proud of the skin all the way to its tip.
- **Read outlines in numbers, not off zoomed crops by eye.** `.planning/skins/dragon/body-fable/profile.py` prints the
  side outline, sheet against model; a crop read with the wrong origin put the Dragon's belly 8 px too high.
- **The independent reviewer is good on clutter and thickness, unreliable on angles and sizes.** It asked for horns
  less upright, then preferred the more upright round in a blind pair. It agrees with the outline scores on the scored
  views: check its other claims against them.
- **Look at the texture picture itself, not only the renders** (Dragon, 2026-11-15). Painted wing detail stayed
  invisible for 14 rounds because the unwrap cut every gold facet into its own island: the 1024 picture was mostly
  gaps and the wings got about one texel per sheet pixel. `sheet_model.py`: `uv {angle: 66, margin: 0.004}` makes
  fewer, bigger islands, and `texel: 1.6` on a part gives a surface the player looks at more of the picture.
- **Lines drawn on gold read as scratches; bake the shadow instead.** `sheet_model.py`'s `ao` has Blender bake how
  hidden each spot is and multiplies that into the colour picture, so plates that overlap, rings tucked into each
  other and gold meeting green all get a dark crevice that reaches Roblox. `facets.highlight` puts a light line on
  raised edges and keeps dark lines for inward creases only.
- **Find out what a "wrong piece" in a flat view really is before moving it** (Dragon, 2026-11-15). The spike between
  the horns in the front view was read as a back fin; `mesh.npz` showed the tallest thing on the middle line was the
  upright tail fan, 500 px behind the head. Print each part's highest point before changing any.
- **Pasted review lists can reverse each other; say so before building** (Dragon, 2026-11-15). Claws went back, down
  and back, hooked forward, then straight back again; wing veins in, out, in; fin caps wide, slim, wide. Each list
  goes in the decision note with what it replaces, and Alan's own typed words outrank a pasted list (he approved the
  tail while the pasted list asked to remove what the tail causes).
- **Painting a smooth model from its sheet: four traps** (Shark Jet, 2026-11-16, `tools/art/sheet_model.py`).
  (1) A piece one view does not draw (wings in a side view) must hide nothing in that view (`unseen`), or it cuts a
  jagged strip out of the paint behind it. (2) A flat fin or wing is told its views (`paint`): left to choose, triangles
  part-hidden behind the body took another view's picture, and near a swept edge the corners' blended normals picked
  the top view. (3) A piece standing where another view draws a flat copy of something (the fin's lens on the fold box)
  takes its paint from a view that is clean there. (4) Two views never give one colour the same tone: let the bottom
  view take the belly (`bias`), because the side picture's cream goes grey at its edge. Also: when two views disagree on
  how tall a strip looks, ask what shape under it makes both true (a sloped shoulder) before moving the strip.
- **A needle nose cannot show a face head-on; do not fake it with geometry** (Shark Jet's smile, 2026-11-16). The nose
  shows the front its skin at about 10 degrees, so a grin painted for the side is stripes head-on. I cut the head's
  sides into fine steps (forward faces for the front picture, side faces for the side grin): head-on it matched, but
  at every angle in between both pictures showed at once as lines, and Alan called it what it was, a visible break.
  What he accepted in the end: the smooth painted head, and the front picture's smile painted on the underside of
  the nose, each underside point given the colour the picture has where that point is seen from dead ahead
  (`.planning/skins/shark/build/front_face.py`). When Alan names the route (Codex redraws the view), take that route
  first, and when he calls something a defect do not offer it back as a trade-off.
- **In a picture brief the approved picture is the design, not a guide** (eight Legendary sheets, 2026-11-16). I sent
  Alan's two approved concept pictures along but described each skin in my own words and added my own shape rules;
  Codex drew the words (eight wrong sheets, about 470,000 tokens). Cut each item out on its own, say "draw this exact
  thing, unchanged", let the words only list what is in the picture, and look at the cut-outs before sending. The
  picture tool's filter refused "stealth", "fighter", "ninja" and weapon words, and a cut-out that still carried the
  written name: paint the name out.
- **A picture that must read from ahead needs a steep surface to sit on** (Shark Jet's chin, 2026-11-16). The smile on
  the needle's underside (above) read from ahead and was a smudge from below ("that's still mangled"): a surface seen
  at 9 degrees stretches its paint six times when you look from the other side. What worked, in the P-40's way: a chin
  under the snout with a steep front (about 75 degrees), the mouth's front third laid round it. Four things each cost
  a round: (1) a band that wraps a corner is painted along the surface (how far round, how far down), never from two
  projected pictures, which disagree at the corner; (2) the chin's front must be rounded like a boat's bow, because a
  flat front with square corners makes the teeth jump in size at the corners and looks like a plate from below; (3)
  teeth sampled from the sheet's soft pixels blur when seen large: draw them crisp (tooth white or mouth dark by
  brightness) and give that patch more of the picture; (4) a half-faded band is a grey smudge: fade it all or
  nothing. In `tools/art/sheet_model.py`: `extra_stations`, `bottom_exact`, `uv.focus`, `paint_script`.
- **Nothing goes to Alan before an independent reviewer has seen it** (same day: "are you even using a visual qa agent
  that looks horrible"). I showed a rough mock-up, a separate box laid over the model, that only I had looked at. An
  idea is shown built properly or not at all; the reviewer (an Opus subagent, the pictures and Alan's words only,
  never my opinion) runs on every preview, and its "no" is fixed first. It found the square chin and the tooth jump
  that I had passed twice.

## Studio and the place file
- **A place approved in the hidden PC copy is looked at again in real Studio, from above, beside the approved picture** (2026-12-30, Fan Circle).
  `FindFirstChild` gave another one of several parts with one name there, lying the other way; its length became its thickness and filled the room with wood.
  I flew the lesson six times reading only the notes and buttons, and Alan saw it on my own pictures. Take a part's thickness as the smaller of its two sides, and look at the whole picture, not the piece just changed.
- **The hidden PC copy has no hangar furniture, so `HangarWalls` never runs there** (2026-12-29). A new player's desk
  froze over the flight on Alan's phone after every rehearsal there had passed. Hangar code gets its own run in Studio
  (its functions, fed a fake room) for a save with 0, 1, 2 and 3 finished matches before a publish.
- **A slow plane that shakes: Adaptive physics, not the camera (2026-12-13).** Roblox's default physics stepping (Adaptive) runs slow, simple assemblies at 60 steps a second and only fast or hard ones at 240. Below 60 fps a frame holds one or two of those steps in turn, so a slow plane jumps short, long, short and a camera aimed at it wobbles. Measure it before guessing: in RenderStepped, a part's movement divided by speed x frame time sits near 1 for smooth motion and swings 0.65/1.25 for this. Fix: Workspace.PhysicsSteppingMethod = Fixed. Scripts cannot read or set that property (even in Edit): it is set in Studio's Properties or in the place file / Rojo project.
- **A "gush" means pressure: fast, a cone, a clean cut-off (Alan, 2026-12-07, the bottles' soda).** My first preview
  sent a few balls out slowly and let them fall: "yours is a dribble". What read as a gush: about three times the
  speed with strong air drag (far in the first tenth of a second, then stopped), a cone, balls stretched along their
  way at the mouth so they run together into a jet, a steady rate that stops dead, and almost no gravity. For any
  liquid or air burst, show the pressured version first.
- **A photo rig's preview plane: three things that each cost a look (2026-12-07, the bottles).** (1) A model built by
  `Aircraft.build(..., true)` has no main part, and its pivot carries its first piece's half turn: `PivotTo(CFrame.new(p))`
  turns the plane to face backward, so every "from behind" camera looks at its nose. Move it with
  `CFrame.new(p) * model:GetPivot().Rotation`. (2) The `Team` attribute is the text `"team:1"` or `"team:2"`; a number
  repaints nothing. (3) Put the model in `workspace.Planes` with `State` "FLYING", `Boost` and `BoostMax` and the
  client's own modules (`BoosterMotion`, `PlaneLooks` on a `Skin` attribute) dress it like a flown plane. One MCP link
  kept open by a small script (as `tools/studio_cli.py` talks to Studio) takes 26 pictures in about a minute.
- **With Rojo off, Studio also misses generated files and art, not only the script you are editing (2026-12-06).** The
  open place had last session's `SkinPieces`/`SkinPictures` and none of the 104 new skin looks, so a printed skin left
  the new booster bare. Before a Play check, compare every script's byte count in Studio with the repo's (line ends
  as LF) and count each `SkinLooks` folder against `skin-looks.rbxmx`. A new mesh model from `pieces.rbxmx` goes into
  Edit with `AssetService:CreateMeshPartAsync` per piece (a throwaway script that reads the file writes the commands).
- **Studio's `video_capture` records 15 pictures a second (2026-12-07):** a half-second effect (the bottles' gush) gets
  seven frames, and resampling repeats some. Say so with the film, and read the effect's timing from a per-frame probe
  on the client, not from the film. The pilot's view is 2176 x 816: crop the middle 480 x 270 to show the plane 4.5x closer.
- **Lines too thin to see: a ParticleEmitter's `Squash` above 0 squeezes a particle thin, below 0 stretches it along
  its way, and neither gives a long thin line (2026-12-07, the airstream).** The old speed lines (size 0.06, Squash 4)
  drew nothing anyone could see. Long thin lines are plain parts with a stretched ball mesh, moved by `BulkMoveTo`.
  Start them nearer the lens than the scenery (16 studs, not 40) or the town hides them; white needs about 65% solid
  and 0.16 studs to show against the cream walls; a Disc emitter's `ShapePartial` does make a ring with a clear middle.
- **A Studio tool call gets its own copy of every module (same day):** `require(Shared.X)` from `execute_luau` is not
  the game's copy, so changing its numbers changes nothing on screen. To tune live, draw the effect from the tool's own
  copy in a throwaway render step, then write the numbers into the file.
- **A weak-keyed table forgets a Sound that nothing else holds (same day):** `Audio.ride`'s `rides` kept each sound only
  because its stop timer held it; a looping sound has no timer, was forgotten, and `Audio.still` then would not stop
  it. Found only by reading the sound each frame after the boost ended.
- **One Play per booster in scripted flights (same day):** `savePreset` with `fly = true` after joining did not change
  the plane on the desk; the build named before `join` flies. `video_capture` gave 30 pictures a second this time
  (2176 x 816). Two boosts back to back on the "loop" autopilot ended in a wall three times; one hold from full to
  empty survived every time.
- **Many Play pictures for almost no tokens (2026-12-06):** `tools/studio_cli.py screen_capture` saves the picture to
  disk. Build every case as an anchored preview plane high above the map (`Aircraft.build(..., true)`,
  `PlaneLooks.dressPreview`), aim the camera from a render step that reads workspace attributes, put a plain card
  behind the subject, shoot each case to a file and tile them with PIL: 168 shots became 13 sheets.
- **Flying any build in a scripted Play, no clicks (2026-12-06):** from the client, `RoundAction` "devAll" (everything
  unlocked for this Play), "savePreset" `{slot, loadout, fly = true}`, "mapReady", "join"; then `FlightAction` "launch",
  the player attribute `DevAutopilot` ("loop" or "hug") and `FlightAction` "boost", true. Read a drawn copy against its
  real part after `RunService.PreRender:Wait()`: read at any other moment the copy looks 2 to 4 studs behind (one frame
  of flight). `video_capture` films it; `ffmpeg -ss .. -t .. -vf crop,scale` cuts the part worth showing.
- **`skin_sheet.py` stops at its 98-piece check since the Spool Booster's old pieces left `pieces.rbxmx` (2026-12-06).**
  It only remakes the printed copies of every piece; fix its count when the last old booster goes.
- **A new piece's picture draws plain white for about half a minute in its first Play (2026-12-06, the balloon):** the
  mesh was there, its SurfaceAppearance had the right id, and the balloon was white until the picture arrived. Shoot one
  throwaway picture, wait, look at it, then shoot the set. And **read `DevMute` right before each Play**: the other lane
  shares this Studio and turns it off after its own runs (it was off again one Play after I set it).
- **Hiding a plane on one screen misses what's drawn beside it** (launch throw, 2026-12-03): setting
  LocalTransparencyModifier on the plane's parts leaves the guns' moving pieces (`WeaponMotion` copies in
  `workspace.WeaponMotion`) and the trail (`PlaneTrails`) showing, and setting it back to 0 uncovers the parts a shape
  skin hides (`SkinHidden`). Set the plane's `InHand` attribute (those modules hide with it) and keep `SkinHidden` at 1.
- **Studio Edit caches `require` across MCP calls** (2026-12-03): a spec re-run after a Rojo sync still tests the old
  module. For fresh code, clone the module beside itself, `require` the clone, and run the spec through `loadstring`
  with a `require` that hands back the clone (`script` set to the real spec). Team Create collaborators count in
  `Players:GetPlayers()` in Edit, so code that loops over players meets test Folders too: guard with `IsA("Player")`.
- **Roblox's custom matchmaking can't open a room** (2026-12-03): it only scores public servers that already have space
  and starts a new one only when all are full; reserved servers are never matched to. To keep groups apart (beginners'
  rooms) the game must move players itself; do it on arrival, while the loading screen is still up.
- **A new SurfaceGui can stay blank in an Edit capture** (desk carving, 2026-12-02): built in one call, its frames
  often didn't draw in the next `screen_capture`. Poke it in a separate call (toggle `Enabled`, set each frame's colour
  again), then capture; sometimes a second capture is needed.
- **The RoundRuntime specs settle matches with no planes** (2026-12-02): their runtime has no `flight` (or no `byId`), so
  new settlement code that reads `self.flight` needs a guard, or 3 specs fail at that line in Play.
- **A CanvasGroup can draw its pictures see-through in a match** (the level-up note, 2026-11-30). The same note drew
  solid on the main menu; in a match its index card showed the loadout picture through it, while a plain ImageLabel of
  the same picture drew solid. Roblox says a CanvasGroup goes blank past its memory cap and only flattens under Sibling
  ZIndexBehavior (switching to Sibling didn't help). Don't use CanvasGroup for game UI; grow a plain frame instead.
- **Ghost pictures on the screen: the cause and the one fix** (2026-12-17; it replaces hiding them scene by scene, below). A picture must be drawn to stay loaded, and at 0.99
  see-through it shows. At 0.9999 it loads, stays loaded and shows within a frame, and the screen changes by exactly 0 (60 stacked on black, measured on the captured pixels;
  0.99 gave 55 of 255). Always `src/first/Unseen.luau`; `tools/check_docs.py` stops a commit with any other number.
  Two more ghosts the same day, found by watching instead of looking: the chest opening still had the number written
  `.995`, which the check missed for want of a leading 0 (it reads both now); and the winners' scene showed the thin
  edge lines of buildings it had hidden (since 2026-11-30: hiding a part leaves the SelectionBox on it), so
  `TownLines` now drops the lines of a faded building. **To check for ghosts:** in Play, sample every shown picture
  each 0.3 s and list any that stays between 0.9 and 0.9998 see-through for a second; then brighten a capture of the
  dark scene (power 0.45), because 3D leftovers are not in that list.
- **A picture that was only downloaded still shows about half a second late the first time** (a chest's papers, 2026-12-17: the
  words stood alone in the dark). Draw it once, unseen, while the player is busy with something else: `PaperUI.warm`.
- **A touch's `Position` and a GUI's `AbsolutePosition` are measured from the same corner: add nothing** (2026-12-17). The backpack added
  `GetGuiInset()` to every touch, so it landed 58 points low and no phone could drag the zipper, from November until Alan said so. The mouse had the same error
  hidden by a bigger grab reach: try a drag on the phone layout with the finger exactly on the thing.
- **A setting forced by hand in a test is put back by the next profile refresh** (`Options.apply`, about every 3 s): switch it in Settings instead (2026-12-17).
- **A plain brown flash is a board waiting for its pictures** (2026-12-17): a screen's backing shows while `PaperUI.screen` keeps its
  board out of sight. The loading screen now stays until the main menu's board has drawn (`Loading.run`), and shows at once itself
  when its own art is in (`Ready`). Timed frame by frame with a temporary script in ReplicatedFirst: 0.21 s before, none after.
- **The 99%-see-through kept-drawn pictures show in a dark scene** (winners' scene, 2026-11-30). `KeepDrawn` and
  `KeepDrawnPlay` sit over the 3D world; in a lit room 1% is invisible, against a black room the Training picture's
  words read. Any new dark or black scene hides them while it runs (`WinnersCutscene.keptDrawn`). A faint shape only in
  the dark: check these first, and ask Alan what words he sees before guessing.
- **The place's TextChatService.ChatVersion still reads LegacyChatService, yet Play runs the new chat** (rank words in
  chat, 2026-11-30). `TextChatService.OnIncomingMessage` worked in Alan's Play without touching the setting, which
  scripts can't write anyway. Don't ask Alan to change it. Custom chat prefixes end when Roblox makes
  platform-integrated chat compulsory (May 2027).
- **A concept's pieces come from Codex on cut-out sheets, not from a script cutting the concept** (Treasure Map, 2026-11-28). Cutting `map-c.png` by colour left ragged edges, ghost letters where words were painted out and smudges where one item hid another (Alan: "poorly cropped assets ... visual discrepencies", then "why didnt you just have codex make the same assets but on a sheet you could easily cut them from"). What worked: per sheet, the concept plus 3x close-ups of each item, "draw the SAME items, each alone and complete, on a fully TRANSPARENT background, 40 px apart, no shadows" (briefs: `.planning/playtime/codex-sheet-*.txt`); 4 to 6 items a 1536 x 1024 sheet; labels asked for blank; the concept still gives every position and size (`.planning/playtime/cut_map.py`). About 65,000-75,000 Codex tokens a sheet. Check each sheet: one came back with words left on a label that was asked blank (its first pass had it right).
- **A concept screen's first Play shows what a preview can't** (Treasure Map, 2026-11-28). Three things the Python preview
  hid: (1) **letter sizes**: Roblox's `TextSize` is the line's height, not the letters' (Kalam Bold at 39 is about 30 px
  of ink), so a biggest size guessed from a stand-in font made every word a quarter too small; size words in Play from
  `TextService:GetTextBoundsAsync` against the concept's ink width and nothing else. (2) **The game's cream-edged crayon
  lettering reads blurry beside a concept drawn in plain ink**: the map's words are a plain label with one ink-coloured
  `UIStroke` (0.022 x size). (3) **Pieces cut out of one picture and laid edge to edge show a dark line at every join**
  when their see-through pixels are black: smooth scaling mixes the black in. Cure in the game: `ResampleMode =
  Pixelated` on those pieces; cure in the tool (next rebuild): spread the piece's colour into its see-through pixels.
  Compare with the concept in same-scale strips, concept above and Studio below, not by eye on the whole screen.
- **A screen's pictures are gone again by its first showing** (Treasure Map, 2026-11-28): the engine drops pictures nothing draws, so on the first open the words stood on a bare board for about a third of a second and a hidden button's words showed before its strip. `ContentProvider:PreloadAsync` at that moment took 3 s (an empty map): don't. What worked: start the pop-in when the always-drawn pictures report `IsLoaded` (a second at most; a piece at scale 0 never loads, so don't wait on one), and keep a hidden button's picture drawn at 0.99 see-through where it will appear.
- **Filming a scripted menu moment** (same day): arm the script with `task.delay(3.5, ...)`, then start `video_capture`; find the first frame by a pixel's colour, pull nine frames round it with ffmpeg `select` + `tile`, and look at them before sending. Four of five recordings showed a fault the still captures had not.
- **The upload tool needs the free `requests` Python package** (`python -m pip install requests`; missing on the new PC).
- **Codex runs commands, Blender and saves files from Claude's shell: leave out `-s read-only`** (solved 2026-12-15).
  From 2026-11-28 every command failed with `CryptUnprotectData failed: 2148073483`: that switch asks for a Windows
  sandbox that does not work on this PC. Without any `-s`, Codex uses Alan's own settings. Give it its own folder, a
  written order (`ORDER.md`: the goal picture, exact sizes, what to hand over, "background only, no windows, no computer
  control, only this folder") and start it with
  `codex exec --skip-git-repo-check -m gpt-6.3-astra -c model_reasoning_effort=high -C FOLDER -i goal.png - < start.txt`.
  Pictures it draws land in `%USERPROFILE%\.codex\generated_images\<session id>\` (session id at the top of the log).
- **Codex builds a skin, Claude reviews it (2026-12-08, skins lane).** The split that worked: one prompt file in the repo (what to read, his rules in his words, limits, two stops with Alan), Alan pastes one line into Codex, and Claude looks at each round (open the .blend for triangles and closed shells, the page beside his picture, the small rear drawing too) and writes a short paste-back note naming what is off, worst first. A review costs a few pictures; Claude building the same round costs several times that. Claude's four polish rounds on the UFO were not taken: it enlarged a part from the angled view alone, split a line the rear drawing draws whole, and three times attached a light the picture draws INSET (a ball on the edge, a holder under the wing, a socket in the wrong face) without first saying back to Alan what the light is. Codex got it in one round by marking up a picture, getting his yes, and thickening the wing's back edge so the light could be sunk into it.
- **Reviewing a Codex skin round: four ways Claude's own notes sent it wrong (2026-12-08, Crystal Jet, nine rounds).**
  (1) Judged the back against the big painting when the small rear drawing rules the back: "uneven stones" produced
  random lumps. (2) Over-tidied a rough design: "fewer, bigger slabs, shallow steps" produced clean planks ("too
  perfect ... cartoony"). (3) Swung paint too far each way: "near black in the cracks" killed the light, then "a
  bright rim on each slab" drew an outline round every piece. Ask for both ends in one note (narrow shadow AND where
  the light flows). (4) Gave brightness targets only; Codex hit them and the look still missed, because numbers say
  how much light, not where: add a blur test and a "no closed bright line" test. Also: before round 1, check whether
  the design reads as a Mythical from the chase camera (the first five rounds matched the painting and were still
  "legendary range"), and a 30,000-token concept picture drawn from the current model settles a direction faster
  than another build round.
- **Matching front and rear views from the picture tool: two steps** (2026-12-09, Boombox): asked for two views in
  one picture, Codex's image tool draws two different crafts. Draw the front view alone, then a second job with that
  picture attached ("THE EXACT SAME CRAFT as `front.png`, from behind") and a counted list of parts. Script:
  `.planning/skins/boombox/edge/c/run.sh`. And look at the real model before proposing a design on it: the Dragon
  has four tucked legs, which Alan and the first proposal both had as two.
- **A picture's words in another language: first one copy without words, then text** (2026-12-21, Steam, 43 pictures in four languages). I had
  Codex redraw 41 pictures once per language, about 164, where 41 copies without words plus the game's own fonts would have done: four times
  the pictures and the size on the disk, and every wrong word means a new picture. I never compared the two; Alan had to ask. Try both on one
  picture, show him, then order. When a drawn version is wanted (big crayon titles): ask for "the same picture with only the words changed",
  every word given exactly, all languages in one job (10,000 to 40,000 Codex tokens); it comes back in the same place. Look at every letter
  enlarged (a Chinese card said nitrogen for helium) and count the pictures (three instead of four means the order is unknown). Its safety
  filter refused one card about shooting and fighting, also without words. The scripts: `order_signs.py` and `make_signs.py` in the Steam
  project's tools.
- **A Codex picture brief must forbid every other tool** (2026-11-28): when its shell failed, Codex tried its own screen-control tool (`cua_repl`) to save the picture, on a PC Alan was using. The calls failed. The brief that worked (34,000 tokens, one clean pass, `.planning/playtime/codex-chest-open.txt`): "Use your image generation tool only ... do NOT run shell commands, do NOT use computer-use or screen-control tools, do NOT try any other way to save files. One generated picture is the whole job." A job left flailing: stop only the `codex.exe` whose path is `D:
pm-global` (the Codex app's own are in `WindowsApps`).
- **Things "inside" a drawn container** (2026-11-28, the notes in the chest's coins): draw the container once behind, then its own whole front pieces again in front. `pack_pick.py` finds whole coins in the chest picture (connected patches of gold between the dark crayon outlines, grown by the outline's width) and keeps those under a note that do not reach its words; a straight cut would slice coins. A one-picture Codex job with the no-other-tools brief costs about 35,000 Codex tokens and five minutes; say what is wrong in words on a redraw ("more wood, less yellow; the lid tipped back, not a wall") and attach the first try.
- **Never loop a menu action from the client** (2026-11-28, Collect all): `RoundRuntime`'s click budget lets six quick `RoundAction`s through, then one per 0.25 s, and drops the rest silently. Fifteen takes 0.12 s apart landed 13. Many of one thing = one action the server loops over (`takePlaytimeAll`).
- **Phone, tablet and 16:9 sizes in one Play run** (2026-11-28): `StudioDeviceSimulatorService:SetDeviceAsync(id)` works from the Client datamodel during Play (ids from `GetDeviceListAsync`); `AbsoluteSize` is already in the phone's points (the camera's smaller viewport, 750 x 381 on the 874 x 402 iPhone, is the safe area clear of the notch, not a shrunk screen: multiplying sizes up by device / viewport width gave strips of 73 x 19 that are really 64 x 16); `StopSimulationAsync()` in Edit afterwards. The running menu hides any cover a script shows: build your own instance of the screen in the Client datamodel (`require(PlayerScripts.FlyFightPaper.PickOne).new(playerGui, api).open()`).
- **Clean up a Studio preview by exact name, never by a pattern** (2026-11-29): a tidy-up that destroyed every module whose name ended in "Preview" also took the game's own `HangarTrailPreview` out of Studio; the menu then failed to load and Alan was left looking at the street. The file on disk was untouched: moving it away and back made Rojo put the module back. Name the clone something no real file can match (`ClaudeTemp...`) and destroy that one name; afterwards compare the folder's child count with the files on disk.
- **Measure a sound before offering it** (2026-11-29): library recordings differ in loudness by ten times or more and many start with silence; three "wood rattle" picks peaked at 5 where the coin ding peaks at 200, and Alan heard nothing. In Play (Client), put each candidate in a `SoundGroup` with `Volume = 0`, play it and sample `PlaybackLoudness` each frame: it reads the recording's own loudness in silence. Pick ones that are loud inside the moment's length, begin at the loud part (`start` in an `Audio.luau` definition) and set the volume from the numbers.
- **A menu picture at phone size with no Play run** (2026-11-28): in Edit, set the device, clone the screen's module beside the real one (so `script.Parent` works), swap any `LocalPlayer` use out of the clone's `Source`, `require` it and build into `StarterGui`; show the cover, put each piece back to its resting size (the pop-in shrinks them, tweens do not run), `screen_capture`, then destroy the gui and the clone. Scaling mode Fit to window gives a sharp picture (put the mode back after). A layout tried by setting sizes on the built pieces misleads: a button's word room and tap area follow its resting size, which only `PaperUI.set`/`phone` update; patch the clone's code instead. A picture for Alan's OK only; looks code is still proven in Play.
- **A new picture at real size in the game, no upload and one short Play** (2026-11-30, rank badges): take Play
  screenshots with the device simulator on `hd_1080` (captures come back 1:1; Studio's own window shrinks them ~0.88).
  For pieces that need the game's own words and paper (kill-feed slips), build them in Edit in a `StarterGui`
  ScreenGui with the real `PaperUI` and `UIAssets`, the new pictures copied into Studio's
  `%LOCALAPPDATA%\Roblox\Versions\<running version>\content	extures\` and shown as `rbxasset://textures/...` (a
  changed file needs a new name: Studio keeps the old one), capture once on black and once on white, and take
  alpha = 1 - (white - black)/255 to lay them onto the Play shots (`.planning/ranks/compose.py`). Delete the gui,
  stop the simulator and the copied files after. Roblox shrinks a 256 px picture as cleanly as a 128 one at 20-60 px.
- **In the game's crayon hand a "1" reads as a capital I** (2026-11-30 review: "1 whole match opens it" read "I whole
  match"): write numbers under 10 as words ("One match opens it") in short labels.
- **The phone main menu has no free corner** (2026-11-30, friends tag; three rounds with Alan): top-left is Roblox's
  buttons, top-right the alphabet strip, bottom-right the Rewards strip, bottom-left the invite note. A new menu piece
  goes into the board's own layout (`MenuBoard`, sheet units, with a `PaperUI.phone` spot) and its neighbours shrink
  to make room; a floating corner piece lands on something. Look at a phone-size screenshot before picking the spot.
- **A popup on the main menu needs its own phone sizes** (2026-11-30, welcome note): the board is drawn at about a third
  on a phone, so words there need about 1.5 times their PC size (the menu's phone strips use 46-72); check with the
  `DevPhone` attribute on `ReplicatedStorage.FlyFightPaper` in Play. A sticky note that must grow taller uses
  `ScaleType.Slice` (`InviteWelcome`), so its tape and peeled corner keep their shape.
- **Kalam is narrow for its size** (2026-11-28): words placed by a font size guessed from a concept came out two thirds as wide ("3,000 Paper" at 54 is 181 sheet pixels; the concept's is 270). Size live words by the concept's ink width (`sizeWords` in `TreasureMap.luau`, or `PaperUI.fitWords` with a size on the large side) and squeeze `LineHeight` to about 0.8.
- **New PC (2026-11-28):** the Claude app can start with a short PATH (no Python, git or Codex) until it is restarted; git refused the folder (owned by the old PC's user) until `git config --global --add safe.directory D:/FlyFightPaper`; the Studio MCP starter `%LOCALAPPDATA%\Roblox\mcp.bat` lived on the old C drive (Studio's Assistant > ... > Manage MCP Servers > Enable Studio as MCP server writes a new one); the desktop app has no `/mcp`, so a server that failed at session start needs a new session. `FlyFightPaper-WORKING.rbxlx` lags: the live work is the cloud place plus Rojo.
- **Edit-mode MCP `require` returns the module it loaded first**, even after Rojo synced new source. To test a fresh copy,
  clone the ModuleScript into the same folder under a new name, require that, destroy it (rewrite its own
  `WaitForChild` names if it requires a module that also changed).
- Rojo live sync brought the Ninja's bone names and part sizes into Edit with empty mesh IDs. A full Rojo build preserved those IDs. For a live-synced rig, load the configured mesh, copy its bind bones from the template, and check the equipped plane and its collision mesh in Play.
- In the Legendary trail FBX, Roblox put the glass wake's 13 independent bones under a separate root part. The uploaded mesh still retained its weights. Read the bone names and rest frames from the mesh, confirm each bone influences vertices, and attach those binds to the mesh template. `tools/art/fetch_trail_assets.py` does this for the wake.
- **Test players are plain tables** (2026-11-16): `player:GetAttribute` in a server path the unit tests reach errors there
  (FlightService.spec failed twice). Guard Studio-only player reads with `typeof(player)=="Instance"`.
- **Fresh code in Edit without a restart** (2026-11-16): Edit keeps old `require` results; clone the module under a
  new name in the same folder (and rename the generated modules it requires) to run the synced version, then delete the clones.
- **Runtime skin looks (2026-11-13):** `AssetService:CreateSurfaceAppearanceAsync` rejects uploaded pictures ("ColorMap
  value should be an EditableImage Content", NormalMap too), and an EditableImage is ~4 MB per 1024 picture. Make
  SurfaceAppearances ahead in an `.rbxmx` instead (Rojo live-syncs their maps, unlike MeshId). `AssetService:
  CreateMeshPartAsync(Content.fromUri(mesh))` does work on the client, and `MeshPart:ApplyMesh` swaps a mesh in place.
- **Open Cloud FBX uploads can take over 40 s** (2026-11-13): `tools/upload_texture.py` now polls 2 minutes. A run that
  stops on "still processing" saved the operation in `upload-tmp.json`: poll that operation for its asset id, never
  upload the file again.
- **A Play session whose window is behind others can sit on the loading screen** (2026-11-13): client modules started
  late in `Bootstrap.client.luau` (DevTools, PlaneLooks) have not run yet. Test a module by requiring it and calling it.
- **`ImageColor3` multiplies the picture (2026-11-12).** Setting the colour you want as the tint of a cream paper
  picture comes out darker and yellower: the shop's faded chalk green (104,133,118) showed as olive 98,117,96 in Play,
  and Alan disliked it. Tint = target / the picture's own colour x 255, then read the colour off a screenshot.
- **Compare looks in the same spot.** Copies of a building 300 studs apart, high above the map, drew visibly darker
  in one place than another (2026-10-25): move both to one spot (or swap them) before blaming the pictures.
- **Roblox keeps pictures up to 2048 (tested 2026-10-25), but `EditableImage` reads at most 1024**, so a readback can't
  tell you an upload's size; draw it up close in a drawing Studio instead.
- **The server deletes unknown things at the top of `workspace` on start** (`src/server/Bootstrap.server.luau`):
  world props go inside `workspace.Arena` (in `default.project.json` under `Arena`).
- **An uploaded mesh can carry a big PivotOffset** (the chalk eraser's was 1,250 studs down, so its cloud spawned
  underground). Place things from `GetBoundingBox()`, not `GetPivot()`, or zero the part's `PivotOffset`.
- **Anything turned by server time must wrap the angle first.** `GetServerTimeNow()` is about 1.8 billion seconds and
  `CFrame.Angles` uses 32-bit floats, so `now * speed` stops the part dead (duct fans, 2026-10-15). Use
  `(now * turns % 1) * 2 * math.pi` (`src/shared/DuctRules.luau` `fanAngle`).
- **One error in a client module's `start()` stops every module after it in `Bootstrap.client.luau`**: no flight
  controller, no camera, the plane flies straight. After renaming or removing a config key, grep `src/` for it.
  A compile check (`loadstring`) can't see it: on 2026-10-19 a value read above the line that loads it crashed the HUD
  and every menu after it (Tutorial and Play did nothing). After any client edit, start Play and read the console.
- **Rojo `.model.json` parts:** CFrame must be written `{"CFrame": {"position": [x,y,z], "orientation": [[row],[row],[row]]}}`
  (rows of the rotation); Enums as names, Color3 as 0-1 floats. `tools/ducts.py` builds the duct model this way, no
  Studio export needed.
- **A ParticleEmitter's own `Rate` is thinned out when the camera is far away**; an effect that must show from across
  the room launches its particles with `:Emit()` on a timer (`src/client/ChalkCloud.luau`).
- **Testing from Studio MCP:** threads started with `task.spawn` die when the command ends (use a real `Script`
  instance for a helper that must keep running); HUD markers follow the chase camera, not a `DevCamera` view; Studio
  throttles to ~12 frames a second in the background, so frame rate can't be judged there (Alan checks it).
- **`city-toys.rbxmx` is not only the town** (2026-10-16): it also carries the classroom's own pieces from
  `toy-placements.json` (desk hangars, runway lights, landing rings, ceiling rings, tubes, threads, the bell tower's
  clock hands, the floor fans, the schoolyard set). A town swap keeps them (`CLASSROOM_PIECES` in
  `tools/town_toys.py`).
- **After editing `config/*.json`, run `python tools/generate_config.py` before Play** (2026-10-16): a key the code
  reads but the generated module lacks errors the server's flight step every frame.
- **Exact building collision is computed once and saved in the place.** Alan presses Ctrl+S after new buildings
  are placed and their shapes are computed, BEFORE any `tools/save_place.py` rebuild, or about 40 minutes of
  computing is thrown away. `save_place.py` copies saved shapes onto rebuilt parts by MeshId; check with its
  `PRECISE_HEADER` test. A mesh with no saved shape loads as a solid **box** (planes hit the gaps; 2026-10-16, 453
  parts): run `tools/exact_collision.lua` in Studio after every rebuild with new meshes, wait while Studio is busy,
  then Ctrl+S.
- **After Publish As, Studio is editing the online copy, not `FlyFightPaper-WORKING.rbxlx`** (2026-10-17). Ctrl+S then
  saves to Roblox; the working file only changes with **File > Save to File**. Rebuilds (`save_place.py`) read the
  working file, so ask for Save to File (not just Ctrl+S) before any rebuild, and re-publish with Publish As after.
- **Exact collision can fill a hollow piece's opening.** The south station's lunch tin got a shape that blocked a
  wedge of its own track tunnel (2026-10-17). Check tunnels with a grid of raycasts after new shapes are computed;
  a piece that fails goes in `WALLS` in `tools/town_toys.py` (see-through mesh + plain invisible walls). Again
  2026-11-12: the tape-roll tower's roll had its left half's hole filled (Alan folded in it every time); the walls
  are the good half measured with rays and mirrored. The porthole, binder rings and ruler stilts were checked open.
- **Game scripts can't read a SurfaceAppearance's maps (2026-10-25).** `ColorMap` and the other maps need plugin
  rights: reading one in a LocalScript errors, and it kept a published build on the loading screen for good. Hand
  PreloadAsync the SurfaceAppearance itself. Loading is wrapped so any error still lets the player in.
- **A phone downloads the whole map when streaming is off (2026-10-25).** ~4,500 assets made Alan's phone wait
  minutes, and the menus' pictures queued behind the town's. Preload the menu art first (`Loading.luau`), and count
  every texture map (SurfaceAppearance ones too) when judging a map's weight.
- **Fewer files is not faster by itself (2026-10-28).** Merging the town's pictures into 2048 sheets cut its files
  ~3,000 -> ~2,100, but the phone took longer per file (all 58.9 s vs 59.3) and its picture memory went ~70 -> ~575 MB.
  Measure a picture change with a phone join (time and `LoadLog` texture MB) before shipping it.
  Change one thing per phone test: v390 also carried a loading change, so the memory jump has two suspects. Studio on
  a PC can't show phone picture memory (it keeps everything full size).
- **The MCP's `require` is its own copy (2026-10-28):** a module required from `execute_luau` in the Client VM is a
  separate instance from the game's, so patching it (e.g. `ScreenFit.kind`) changes nothing in the game. Test through
  attributes the game reads (`DevPhone`, `DevTouch`, `DevCover`, `DevScreen`, `DevLesson`).
- **AbsolutePosition and Position count from different tops (2026-10-28):** in a ScreenGui that ignores the inset,
  `Position` offsets count from the screen's top, but `AbsolutePosition` counts from under Roblox's top bar (the
  ScreenGui's own `AbsolutePosition` is (0, -58) on a phone). Subtract the ScreenGui's `AbsolutePosition` before mixing
  them; `WorldToViewportPoint` already counts from the top. Unsubtracted, a dodging note sat 58 points high over Health.
- **Right after Play starts, the viewport can read 1 x 1 with RenderStepped 0/s even with Studio in front**
  (2026-10-28): wait a few seconds and measure again before blaming the window (Alan: "studio is upfront").
- **Python heredocs turn `\n` into a real line break inside Luau strings** (twice, 2026-10-28: "Malformed string"):
  put `\n` escapes into Luau with the Edit tool, and loadstring-check every synced file.
- **Pressing keys in a Device Simulator Play switches it to keyboard** (PC words, no touch buttons): set `DevTouch`
  on ReplicatedStorage.FlyFightPaper in the Client VM before using `user_keyboard_input` (K skips lesson steps).
- **"The test tool's clicks stopped landing" was a real bug (2026-10-29):** the Hangar's Back and Customize ignored
  taps because the hover grow (1.05x) switched the phone tap area off mid-tap (fixed in `PaperUI.tapArea`). When a
  tap does nothing, log the button's `InputBegan`/`Activated` before blaming the tool. Device Simulator taps: a
  `user_mouse_input` click at (x, y) reaches GUI space at about (x - 62, y - 20) and `TouchTapInWorld` at (x - 62, y + 38).
- **No publishing while Alan is away from his PC (2026-10-29):** the desktop-control approval box shows only on the
  PC, and `FlyFightPaper-WORKING.rbxlx` lags Studio by days (art lives in the online copy), so an Open Cloud publish
  of the file would roll art back. Publishing waits for Alan at the PC (Publish As > Overwrite).
- **A ScreenGui made with `Instance.new` stacks by global layers (2026-10-29):** a button's word on layer 1 under a
  layer-6 button is hidden (the Tutorial's Close). Raise the word with the button, or set `ZIndexBehavior` Sibling.
- **A few files into Studio without Rojo (2026-10-28):** `python -m http.server 8765 --bind 127.0.0.1` in `src/`, then
  in Studio's Edit VM `script.Source = HttpService:GetAsync("http://127.0.0.1:8765/client/X.luau")` (works from the MCP;
  compare byte counts, check by requiring a clone). Stop the server after. **Dead since 2026-11-21:** the Assistant's HTTP allowlist refuses `127.0.0.1`; use `python tools/studio_push.py` (the text goes through the MCP in base64 pieces).
- **A SurfaceGui on a part's top or bottom face has its x along the part's z** (seen in Play 2026-11-21: Book Kicker's page rows ran up the page). Draw for that, or make the drawing the same from both ends; and draw a new pattern offline at its screen size first (`.planning/emotes/book-kicker-pages-preview.png` was made that way, with PIL): the first one was three times too coarse.
- **`DepthOfFieldEffect`'s near blur did not blur a book 1.8 studs from the lens** (Play, 2026-11-21: `NearIntensity` 1, the book far outside the sharp range, its pages a SurfaceGui: perfectly sharp). For something pressed on the lens, blur the whole picture with a `BlurEffect` instead.
- **Rojo serve can switch settings in the place, and publishing ships them (2026-10-28).** `serve.project.json` set
  `StreamingEnabled` false, so streaming was off in published builds for days (phones got ~2,800 town files at join;
  the loading screen stayed blurry 35 s). Serve now sets it true; `LoadLog.recent()` flags "STREAMING OFF" joins.
- **New models need texture packs.** After placing new models, Play gets slow (over a minute) until Alan presses
  Ctrl+S and `python tools/town_toys.py packs FlyFightPaper-WORKING.rbxlx` then `build` harvest the packs.
- **New maps on many pieces at once: Studio re-makes their texture packs and gets throttled (2026-10-25).** Swapping
  ~2,000 SurfaceAppearances made Studio ask for ~2,000 packs; most failed with HTTP 429 ("PBR textures may not be
  visible"). A piece without its pack draws a little differently (the notebook tower's walls looked brighter), and
  players see the pack. Re-make the missing ones slowly (new SurfaceAppearance, 10 every 25 s). Scripts can't read
  `TexturePack`, but `SerializationService:SerializeInstancesAsync` of the SurfaceAppearance shows it
  ("TexturePack" then the id), so packs can be checked and collected without saving the place.
- **A cloned SurfaceAppearance keeps its old texture pack (2026-12-13, rug carpet).** Clone + new NormalMap drew the
  old bump in Play, and Studio's pack re-make hit HTTP 429 even at 10 every 25 s. Make a fresh one
  (`Instance.new("SurfaceAppearance")`, copy ColorMap/NormalMap/RoughnessMap/MetalnessMap/AlphaMode/Color), 5 every
  30 s, then check every pack with `SerializationService` before a save.
- **Game scripts can't set `Lighting.LightingStyle` (2026-12-13).** It needs PluginOrOpenCloud: Studio MCP commands
  can (plugin rights), a client script errors. The style lives in the place; scripts change the numbers. For a Studio
  switch, a local plugin (it runs in the Play client too) copies a player attribute into the style
  (`tools/studio/LookStyle.plugin.lua`). Swaps a game script can do: rename MaterialVariants (parts follow the name)
  and reparent SurfaceAppearances (clone a stored twin; a clone keeps its texture pack).
- **What Soft gives up (research, 2026-12-13; Roblox's indoor-lighting tutorial and Unified Lighting post, 2025):**
  under Soft, local lights cast no shadows and bump/material detail mostly vanishes; Realistic gives local-light
  shadows and specular highlights. No screen-space reflections or real AO exist or are on the RDC26 roadmap. Soft vs
  Realistic is the old Voxel/ShadowMap vs Future; PrioritizeLightingQuality only picks what drops first on weak devices.
  supersedes: "indoor reflection probes reflect the room" (tested 2026-12-14: a shiny classroom floor showed blue sky
  and clouds under Realistic; Roblox reflects only the Sky).
- **Room reflections = a picture of the room as the Sky (2026-12-14).** Six 90-degree captures from the room's middle
  (Studio camera FieldOfView 90, centre square of a 1920x716 capture), `tools/art/room_reflection.py`. Which way each
  face points, tested with labelled faces: Ft = -Z, Bk = +Z, Lf = +X, Rt = -X (camera up +Y); Up = looking +Y with the
  camera's top toward +X; Dn = looking -Y with its top toward -X. Build camera frames right-handed
  (`CFrame.fromMatrix(pos, right, up)` with right x up = backward) or the render comes out mirrored. The same Sky shows
  through the windows, so paint sky where the faces look out of them. A stand-in face can be previewed from
  `rbxasset://textures/<folder>/` in Studio's install folder before upload. Flat faces only show reflections with a
  picture like this; a plain sky tint just washes them lighter. SmoothPlastic + Reflectance 0.2 reads as a polished
  floor; WoodPlanks with the same Reflectance showed nothing.
- **A light at an opening reads as glow coming out of it (2026-12-14, desk hangars).** To light a covered space like
  the open floor beside it, turn off the cover's CastShadow (client-side is fine) instead of adding lamps.
- **PreloadAsync with a sound's id as text fetches it as a picture and fails (2026-12-14):** "Asset type does not
  match requested type", three tries per sound, every join; nothing preloaded. Hand it `Sound` instances (unparented
  works). A run of those lines in the console at join is this.
- **Comparing two looks by numbers (2026-12-14):** hold the camera on fixed spots (`BindToRenderStep` after the game's
  camera, ScreenGuis off), capture both looks back to back, measure mean / middle / brightest tenth / colour / warmth
  (`R - B`) of each JPEG. Wide shots hid the glare Alan saw; the desk hangar from the plane at the desk showed it.
  `Options.haze` rewrites the Atmosphere density from Lighting's `MatchHaze`, so a live density test reverts; bots'
  smoke can fog a held shot for seconds: retake.
- **Full-screen overlays on phones need `ScreenInsets = None` (2026-12-14).** The default keeps a ScreenGui inside the
  notch's safe area, so a vignette stopped short and left a lighter strip that Alan read as a filter.
- **Realistic light has no ambient occlusion and no sky shading indoors (2026-12-13).** Ambient and OutdoorAmbient
  light every surface alike (a black-Ambient test lit the whole town evenly), so shade comes only from the sun.
  Fakes that work: flat black beams with a fading Transparency at building feet; a SurfaceGui with LightInfluence
  0.35 on surfaces facing away from the sun (the ceiling). EnvironmentDiffuseScale 1 with the default sky turned the
  room blue and flat. ColorShift_Bottom and a big up-facing SurfaceLight did nothing visible.
- **A flat Beam's width runs along its attachments' Y axis (2026-12-13).** For a strip lying on the ground, build each
  attachment with `CFrame.fromMatrix(pos, along, side)`; with Y up the beam stands on edge.
- **Never key a weak table by an Instance (2026-12-13).** Roblox can drop the Lua handle of a part no script holds, so
  `__mode = "k"` entries vanish while the part lives: the rug lost 146 of its pictures after the look flipped twice.
- **Skin looks' packs live only in the place (2026-11-30).** All 1,771 `SkinLooks` carry packs Studio made, but
  `tools/art/skin_looks.py` writes none, so a place rebuilt from `default.project.json` (or a re-made skin-looks file)
  starts without them and Studio asks for ~1,800 packs at once (429s). Collect them first (the check above) or re-make slowly.
- **Rojo live sync sometimes can't set MeshIds.** After syncing new mesh parts, check each `MeshId` is not empty
  in Studio before judging; rebuild with `save_place.py` only if they arrive empty. The sync can take a few seconds.
- **Studio only draws when it is in front.** Behind other windows, screenshots time out, frame code
  (`RenderStepped`) stops running, and FPS reads about 15. Check the `RenderStepped` count first. Test frame code
  with a Play-client clone of the module that uses `Heartbeat` instead. Prove fit with numbers: EditableMesh
  triangles give exact overlap (convex-hull checks overstated thin-wing clipping about 8x). Even in front, the 3D
  view only redraws while the mouse moves over it. Point the Play camera with the player attribute `DevCamera`
  (setting the camera directly gets overwritten). Judge sun shadows only with Studio in front at graphics level 21;
  Play quality resets to Automatic each start. For screenshots, hide every PlayerGui ScreenGui, then set `DevView`.
- **A 3D picture aimed at its box's middle still looks off-centre (2026-11-12):** perspective makes the near end
  bigger, so it pokes out of its circle. Centre the corners' on-screen spread instead (`UnlockMoment.view`'s `turn`).
- **Edit-mode `screen_capture` shows only the 3D world (2026-11-12):** no ScreenGuis (CoreGui ones neither) and no
  ViewportFrames, even inside a SurfaceGui (the SurfaceGui's own frames do show). To picture a part as a menu shows
  it without Play: build it in the world far from the map, camera at the picture's own angle (pass
  `camera_position`/`look_at_position`; a scripted roll is lost), post effects off, shoot it on a black then a white
  SurfaceGui sign (LightInfluence 0) and cut it out from the pair. The first shot after building can miss new pieces:
  take a throwaway shot first. White comes out 223 (tone curve: 0, 8, 31, 62, 97, 130, 158, 181, 199, 213, 223 for
  0 to 255 in tenths); undo it before cutting out. Put the camera, field of view and effects back after
  ([design examples](design-examples.md)).
- **Getting pictures when Studio won't draw** (2026-10-15): a PowerShell `AppActivate` isn't enough, and
  `screen_capture` still timed out even with Studio in front. What worked (desktop control, Alan's OK): click Studio's
  title bar so it draws, point the Edit camera by script (`workspace.CurrentCamera`, Scriptable, CFrame), then
  computer-use `zoom` on the viewport with `save_to_disk`. Tweens and animations freeze too while Studio isn't drawing,
  so a client effect (a paper target falling) can't be judged then.
- **Photographing skins and trails in Play (2026-12-04, fold cam cards):** `screen_capture` worked with Studio behind other windows (about 15 frames a second, 1920 x 726). Hide the HUD from a `BindToRenderStep` at `Last` priority (a Heartbeat hider loses to the HUD's own code). A skin at the desk from straight above: `DevCamera` on the player. A flying plane's trail: your own render step after the camera's, plus a big part with a `SurfaceGui` (`LightInfluence` 0) behind the stream as a flat backdrop (its colours come out darker than set). A test screen built from `execute_luau` runs in its own VM: `PlaneTrails.start()` never ran there, so trails made of 3D pieces draw nothing in `HangarTrailPreview`; test those through the game's own screens (set `Skin` / `Trail` on a flying bot client-side, then `DevFoldCam`). Alan's angle for a trail: from behind and above, about 45 degrees down, close.
- **Firing from a test script:** `CombatInput` packets need `seq` above the server's last one for that life (the real
  controls send their own); stepping `seq` by 500 always lands inside the accepted window (2000).
- **Undoing a commit when someone else has staged changes:** `git revert` refuses; restore the files instead with
  `git checkout <commit>~1 -- <paths>` and commit that.
- **Alan plays in the same Play session.** Before driving the plane from tools, check whether Play is already
  running; if Alan started it, read-only checks only. Even in a Play I started, he may join in and fly: before
  opening a test screen (`DevUnlock`) or sending mouse input, ask whether he is playing (2026-11-11: a test backpack
  popped over his match and a test drag went into his game).
- **The test copy is shared between sessions (2026-12-09).** An open `FlightTest.rbxlx` may be another lane's: its Play
  was stopped under a beta-lane recording, and its `DevNoBots` was the other lane's setting. Before using a copy you
  did not open: read its workspace attributes, put back every one you change, and expect to lose the Play. Its pictures
  and recordings work while Alan plays in the main Studio (the window need not be in front); a recording ends itself
  at 30 s; a frame-rate reading taken while his game runs is noise.
- **Claude's test copy.** For tests that need their own Play, build a copy of the place in the session scratchpad
  (`FlightTest.rbxlx`) and push code into it; details in [Studio and Rojo](studio-and-rojo.md).
- **After Codex jobs, Studio tools can vanish** because Codex starts its own Studio link. Codex's Studio link is now
  disabled in `~/.codex/config.toml`; if tools vanish again, stop only the StudioMCP processes whose parent is
  `codex.exe`, never this session's own proxy (stopping that kills the link until a new session). Codex picture jobs
  that hang at "starting" through the plugin work with `codex exec -s workspace-write - < prompt.txt`.
- **Studio link "connected, 0 tools" with no Codex running** (2026-10-17): nothing to stop and no restart needed:
  `python tools/studio_cli.py TOOL '{json}'` drives Studio directly (Play, execute_luau with `datamodel_type`,
  screen_capture, user_mouse_input with `mouse_button`). Check `tools/` before writing a helper.
- **Closing and reopening Studio** without desktop control: `Stop-Process -Name RobloxStudioBeta`, then
  `tools/save_place.py` if needed, then `Start-Process <place>.rbxlx`; ask first if Alan may be using Studio.
  Opening Studio through desktop control's `open_application` starts a second empty Studio.
- **Previewing a generated model without saving:** write it into a gitignored ModuleScript under a folder `rojo serve`
  syncs (`src/generated/`), then in Edit `require(module:Clone())` to rebuild the parts (2026-10-15: the 1 MB duct
  model reloaded in seconds). Delete the file afterwards so a Ctrl+S or rebuild can't keep it. Writing
  `assets/models/ducts.model.json` sometimes fails with `Errno 22` for a moment after the last write: retry.
- **Test-copy details:** set HttpEnabled; fetch files from the local file server with `nocache=true` (otherwise
  Studio serves old cached files); click real buttons with `user_mouse_input` `instance_path`; check a file exists
  before closing its Studio (on 2026-10-08 a restart deleted the only copy).
- **`MouseBehavior` says what was asked for, not what Windows does.** Another window in front for a moment ends the hold, and the
  property goes on saying `LockCenter`; only a change of it takes the mouse again (one frame of `LockCurrentPosition`, never
  `Default`; four frames of mouse movement read zero). Make a slip on purpose with user32 `ClipCursor(NULL)`; watch with `tools/mouse_watch.ps1`
  ([how it was found](../playtests/2026-12-21-the-mouse-leaves-the-game.md)).
- **Locking the mouse reads as a mouse move.** Switching `MouseBehavior` to `LockCenter` pulls the cursor to the
  middle, and the next `GetMouseDelta` reports that jump: the plane's aim jolted left after every LAUNCH click or
  lesson pause (2026-10-19). Ignore the mouse for 0.1 s after locking (FlightController).
- **Tests in Edit mode lie** (2026-10-19): the MCP Edit VM keeps old copies of required modules, so the suite showed 15
  failures in code nobody touched. Run the tests in Play on the server VM (no mouse needed while Alan plays).
- **Studio MCP clicks (2026-10-21):** `user_mouse_input` x/y are in the same space as `AbsolutePosition` (below the
  top bar), not window pixels; a rotated button (the Hangar's pencil) can be missed by `instance_path`, so click its
  `AbsolutePosition + AbsoluteSize/2`. A running Play never picks up Rojo edits: stop and start Play after each change.
- **A Lua value can't be stored on an Instance** (`board.before=fn` errors: "not a valid member"): keep it in a local.
  It made the Tutorial button do nothing (2026-10-19).
- **Stopping a background Codex job** (TaskStop) leaves `codex.exe` running and it can still write files; stop the
  codex.exe started at that time too.

- **Flat 2D scenery needs a still camera (Hangar Range, 2026-10-19):** a chase camera swinging round the plane made the
  painted flats slide past each other and showed their edges. A still camera with a moving crosshair keeps them flat;
  the plane must then point at what the crosshair is on (raycast plates and cut-outs, else the aim-help target), or
  shots land below the crosshair. Check reach in Play: plates 54° off the plane were outside a 30° aim limit.
- **Hook up a replicated model's parts as they arrive:** a client script that walked `RangeStage:GetChildren()` on
  the model's `ChildAdded` found none of its plates; listen to the model's own `ChildAdded` too.
- **`TextScaled` stops at 100 px:** on a big SurfaceGui canvas words stay small; lower `PixelsPerStud` so the box is
  under 100 px tall. Kalam pads its letters, so text boxes need to be bigger than the words look.
- **Edit-mode previews of new modules:** Edit caches `require`, so clone the module and point its requires at clones
  (UIAssets, TrainingCourse) to preview a builder without Play. **A whole menu screen, no Play** (2026-12-02, daily
  gift page and Treasure Map): clone `StarterPlayerScripts.FlyFightPaper` into ServerStorage (drop its scripts),
  require the clone's screen module with `game.StarterGui` as its PlayerGui and show its cover; Edit captures draw it,
  cork board included, at Studio's window size. A screen that reads `Players.LocalPlayer` gets a stand-in table
  (`GetAttribute`, `GetAttributeChangedSignal`) swapped into the clone's Source with `gsub`. Pictures load a moment
  after building: wait 2 s before the capture. Delete the screens and the clone after.
- **A SurfaceGui on a part's Top face lays its canvas width along the part's Z** (2026-12-02, desk tally marks): a
  96 x 22 stud strip drew only its first bundle. Make the long side the part's Z and turn it -90 degrees about Y
  (`desk.CFrame * CFrame.new(...) * CFrame.Angles(0, math.rad(-90), 0)`): the canvas then reads left to right with its
  top toward the desk's LookVector (the pilot's forward). Check the order on a top-down capture.
- **A see-through dim in an Edit preview may not draw** (2026-12-02, tally help): a 4000-thick UIStroke spotlight
  under a scaled sheet, panels below a sibling sheet, and panels in their own ScreenGui all showed nothing in Edit
  captures until a property was changed after creating them; the same panels dimmed fine in Alan's Play. Judge a dim in
  Play, or change its colour once before the capture. The tally help's dim is four TextButton panels round the card in
  their own ScreenGui (DisplayOrder 7) under the note's (8): the card stays lit and its own buttons keep working.
- **Edit previews are drawn at Studio's window size, not 1080p** (2026-12-02): the 1920 x 1080 sheet came out at about
  0.75 (an 801-pixel-tall view), so a reviewer measured 19-point words as 15. Tell a reviewer the real size (the
  report card is 680 x 900 at full size on 1080p) or measure in code.
- **A drawn stand-in needs a matching hitbox (2026-10-19):** the Range draws each target as a flat card, but hits were
  tested against the hidden plane under it (HitShapes), seen side-on as a thin edge, so long shots never landed. If
  the picture isn't the model, give the hit test the picture's shape.
- **Welding new parts onto a flying plane can drop network ownership (2026-10-19):** after `FlightService:refold` in the
  Range the server took the plane and flew it off with its own velocity. Give ownership back after any rebuild.
- **Measure the play area before laying out controls over a game view (2026-10-19):** the Range side-board preview was
  rejected partly because the targets' sweeps covered only about a quarter of the screen width; project each sweep's
  ends onto the capture first, then fit controls into what's left.
- **Overlapping see-through SurfaceGui flats sort badly:** a backing board drawn 1 stud behind its strips hid them;
  keep 3+ studs between layers, or don't overlap them. Never 9-slice a painted piece with folds across its middle.
- **Moving a model with a TweenService tween on a CFrameValue stuck halfway (2026-10-19, 3-4 times in Alan's Play):**
  a per-frame spring toward a goal can't stall and takes a click mid-move. Gemini CLI's free personal sign-in stopped
  working (Google says move to Antigravity); Codex is the second opinion for now.

- **A click on an empty spot of a menu is NOT "processed"** (`InputBegan`'s flag is false unless a button took it), so
  world click handlers must also check `Root:GetAttribute("OverlayOpen")`: the Range turned such clicks into shots and
  closed Customize (2026-10-21).
- **Two children with the same name: `FindFirstChild` returns only one** (2026-11-14, the crane drew grey): giving the
  crane a printed sheet made `skin_looks.py` write a second `origami_crane` folder, and `SkinShapes` found the one without
  its `Shape` look. One folder per id; check a generated model's names are unique.
- **A picture drawn over a button does not stop its clicks** (2026-11-13, Customize tabs "click on and off"): the
  index tabs tuck under the binder page, and a click on the page beside the cards turned the tab hidden under it.
  `Active = true` on the ImageLabel did not help; a see-through `TextButton` over the page (drawn before the cards)
  takes those clicks. Find it by clicking the edges of tucked-under buttons in Play and logging which one fires.
- **Sounds in Edit mode (2026-10-23):** `Sound:Play()` does nothing in Edit (TimePosition stays 0), but the newer
  `AudioPlayer` wired (`Wire`) to an `AudioDeviceOutput` plays, fades and reports TimePosition in Edit, so a timed mix
  (WinnersSound) can be heard and checked without Play.
- **Edit-mode `require` is cached (2026-10-24):** after Rojo syncs new code, a command-bar `require` in Edit still
  returns the old module (new config keys came back nil). To test fresh code in Edit, clone the package
  (`ReplicatedStorage.FlyFightPaper`), rename the real one aside, require from the clone, then restore the name.
  Pure-math checks (unit specs, the fake-pilot aim test) run this way with no Play at all.
- **Phone view in Studio (2026-10-24):** with Studio's Device Simulator (File > Beta Features > New Device Simulator,
  Alan turned it on), Play's viewport is a phone (749 x 381), PreferredInput is Touch and MCP screenshots show the
  phone screen. Without it, the `DevTouch` attribute on ReplicatedStorage.FlyFightPaper shows the touch layout on a PC.
- **Driving the phone view from MCP (2026-10-24):** 749 x 381 is the notch-free safe area; the screenshot also shows
  the notch strips at the sides (a default ScreenGui never draws there, so full-screen art needs `ScreenInsets = None`).
  MCP mouse clicks land in the wrong place under the simulator, and any MCP key press flips PreferredInput to keyboard
  (set `DevTouch` to keep the touch layout). Open screens with the `DevScreen` player attribute ("hangar:customize"
  opens the binder). Kalam reads small: aim for about 14+ points on screen, not 12. A click at (x, y) arrives as a touch
  at (x - 62, y) in GUI space, so tap a button at its AbsolutePosition centre + (62, 0).
- **`TouchTapInWorld` counts the top bar (2026-10-24):** its position is 58 points lower than GUI/InputObject space,
  so turn it into a ray with `ViewportPointToRay`, not `ScreenPointToRay` (the Range's strips missed by 28 studs).
- **Fitting a camera shot to the screen (2026-11-20, the winners' shot):** on a phone `Camera.ViewportSize` is only
  the notch-free middle (749 x 381 on an iPhone 17 Pro) while the 3D picture is drawn on the whole screen (873 x 401);
  an empty ScreenGui with `ScreenInsets = None` reads the whole size. `WorldToViewportPoint` counts from the
  notch-free middle's corner (negative x is in the strip), and a default ScreenGui cannot draw in the strips, so
  clamp anything pinned to a 3D point. Fit a shot both ways (width and height), never by width alone.
- **A button that shrinks when pressed loses clicks at its edges (2026-12-20):** Roblox's `Activated` asks where the button is at
  the release. New paper buttons use `PaperUI.onPress`, which counts a press where it began and marks the button "Pressed"
  (the tutorial waits for that: on a phone the press lands on the tap area, not the button).
- **A page that doesn't stop taps lets them through to what is under it (2026-12-20):** a `PaperUI.screen` with no Blocker needs
  `cover.Active = true`, and so does a note laid over a page. Through the Training board you pressed the main menu.
- **Two SurfaceGuis on one face: only one gets the taps (2026-12-20).** The mechanic's sign had its picture on one and an
  unseen button on another, and no tap ever arrived. Put the button in the same SurfaceGui as the picture, on top.
- **Tap areas placed from a 3D point onto a `ScreenInsets = None` layer (every `PaperUI.screen`) land a notch's width
  left (2026-12-20):** the camera's point counts from the notch-free corner, the layer from the glass's edge. Add
  `SafeArea.AbsolutePosition - cover.AbsolutePosition`. A script that taps a button's own middle never notices: draw the
  tap areas over the picture (`SHOW` in `.planning/phones/pages.py`) and look.
- **Alan's "laptop" view is not what most players see (2026-11-20):** the simulator's "Current device" is Studio's
  own pane, 2.55 times wider than tall here; a framing judged there is far looser on a 16:9 screen. Check HD 1080
  in the simulator's computer list too. Switching device works in the middle of a Play; a code change needs a new
  Play. Desktop control: ask for `robloxstudiobeta.exe` by name (the "Roblox Studio" entry alone shows no window),
  and the first screenshot minimises Alan's other windows and Studio itself (restore Studio with `ShowWindow`).
- **PreloadAsync doesn't fetch pictures given as id text** (2026-10-25): every `rbxassetid://` string reported
  Failure in 0.1 s in Studio and stalled 15 s on a client, so the loading screen and menus showed only words on a
  phone. Hand it the things that draw them (an `ImageLabel` with `.Image` set, a MeshPart, a SurfaceAppearance).
- **PreloadAsync fetches a list one file after another** (2026-10-25): 28 menu pictures in one call took over 15 s on
  a phone. Ask for each file on its own, many side by side. Some MeshParts kept in ReplicatedStorage (plane pieces)
  never report back, so give each request a time limit or they hold a slot for good.
- **The engine throws away preloaded pictures that nothing draws** (Roblox staff, 2026-02, won't fix): keep them drawn
  (almost see-through) until their screen is up; first/LoadingFirst's `KeepDrawn` does this for the first screens.
- **A phone fetches a picture only as sharp as it is drawn** (2026-10-25): preload labels drawn at 8 x 8 px "loaded"
  the loading screen's art in 0.5 s on a phone, as postage stamps; the screen showed them stretched (blurry) for 30 s
  until the full ones came. Draw preload labels near their real size (almost see-through); PC shows no difference.
- **Cold-load timing** (2026-10-25): `tools/cold_cache.py aside` empties Roblox's download cache (Studio and the
  Roblox app closed). Studio Play waits ~5-6 s before the first picture of a join arrives (even one 34 px pin); the
  real Roblox app gets it in under 1 s, so judge the first seconds on the real app. Studio Edit renders the town and
  warms its files, so a Studio cold test only measures menus and pictures fairly.
  A Studio cold test refills the cache for the real app too: clear it again right before Alan's join (2026-10-25:
  one join timed warm by mistake, menus 2.8 s).
- **Menu pictures download as PNG, 3D pictures compressed** (2026-10-27, PC cache `rbx-storage.db` + `rbx-storage/`):
  the same uploaded picture comes as PNG for an ImageLabel but as KTX2 BC1/BC3 + zstd (~7x smaller) for a Decal, even
  one inside a ViewportFrame. A Decal's height came back 540 -> 512.
- **Phones load menu pictures slower 8 at a time than 3** (2026-10-27): phone v361 at 8: menus 50 s, all 81 s; v358
  at 3: menus 35.5 s, all 58.6 s (a phone unpacks each PNG itself). A PC cold test can't show this: judge download
  counts per device on the phone. Same as the town's groups (6 beat 12).
- **Anything drawn is fetched at once, outside our queue** (2026-10-28): a label or 3D card put on screen, even 0.99
  see-through, is downloaded by the engine straight away; 18 such at the start of phone v364 jumped the 3-at-a-time
  line (all 91 s). Put a preload's picture on screen only when its turn in the queue comes. The same goes for the town:
  once it streams in, the engine fetches what it draws. A PC shrugs this off, so only a phone join shows it.
- **A ViewportFrame with a lower ZIndex than its parent isn't drawn at all** (2026-10-27): give it the parent's ZIndex
  and make it the parent's first child so the label's words stay on top (`first/MenuArt`).
- **Smaller picture files don't shrink the download** (2026-10-25): Roblox stores every uploaded picture as its own
  PNG (a 255 KB JPG came back as 975 KB; a 281 KB 256-colour PNG as 650 KB). Only fewer or smaller pictures help.

- **TextScaled turns off if TextWrapped is set false after it** (2026-10-29): `label.TextScaled, label.TextWrapped =
  true, false` leaves TextScaled false (words never shrink). Set `TextWrapped = false` first, then `TextScaled = true`.
- **Studio MCP `instance_path` clicks miss buttons in a frame with a UIScale and a centred AnchorPoint** (2026-10-29:
  the dev panel's "end" buttons). Fire the button's remote from the Client datamodel instead, or click real
  coordinates. A small Studio window counts as a phone (`ScreenFit`, under 540 points tall): PC layouts can't be seen
  in it.

- **Run the full tests in the background and poll** (2026-11-07): a long `TestRunner.run()` call through Studio MCP can
  fail with "Target is not reachable" though the tests are fine. Start it with `task.spawn`, write the result to a
  workspace attribute, then read that attribute in a second call. Check `get_studio_state` before any Edit call: Alan
  may be in Play, and a start-Play call then does nothing.
- **Unit tests in Edit, no Play (2026-11-11):** clone `ReplicatedStorage`/`ReplicatedFirst`/`ServerScriptService`
  `FlyFightPaper` and `ServerStorage.FlyFightPaperTests`, rename the real ones aside, run `TestRunner.run()` in a
  `task.spawn` that writes a workspace attribute, then restore the names. 35 of 39 suites run; ProfileRuntime,
  RewardQueue, RoundRuntime and ProfilePersistence fail to load in Edit (ProfileStore's `BindToClose` is server-only),
  so they still need Play. Saves grabbing Alan's mouse for a quick check.

- **Exact collision shapes cost phone load time** (2026-11-07): making 510 small rug toys solid with exact shapes took
  the phone's "town arrived" from ~10 s (v402) to ~40 s (v493); every part stores its own shape and phones download it
  with the town. Small toys collide as plain boxes (`ALSO_SOLID`). Read `LoadLog.recent()` after any change to the town.

- **Studio MCP drops the reply to long server calls** (2026-11-08): `execute_luau` on Server answered "Target is not
  reachable" for calls that waited (tests, a minute's sampling) though the code ran; short calls through
  `tools/studio_cli.py` kept working. Start long work with `task.spawn`, write the result to a workspace attribute and
  read it in a short call; for bot matches use `tools/run_bot_matches.py` in the background.
- **After any bot code change, fly a one-minute bot match and read the errors** (2026-11-08). The unit tests never run
  `BotService:steer`, and menus have no bots, so "471 passed, no errors" hid a brake check that errored every frame
  (`x and y and z` gives `false`, not `nil`, when `x` is false): every bot stopped steering and flew into walls.
  Alan saw it in the first veteran match. Check `kills`, `collision` and `LogService` errors after 60 s.
- **Attack a bot change before any match** (2026-11-08): list how each new rule misfires in real play first. The first
  Ace matches were wasted: all three Aces got the same build (the test hands builds out in a fixed order), the Crayon
  stand-off braked itself into easy prey, and "fire within the gun's range" loosened the old 450-stud limit. Ask what a
  real player would do (Alan: players shoot whenever they see the targeting ring). Per-bot hit rates in a one-minute
  match show a broken build fast: the Crayon Tank hit 2% while others hit 20-30%, which exposed that a bot's second gun
  had always aimed with the first gun's lead.

- **A pop-up's dim must cover the whole screen** (2026-11-12): a dim frame sized to the 1920x1080 sheet stops at the
  sheet's edge, so wide screens keep bright side borders (Alan spotted it). Make it 3x the sheet, offset one sheet up
  and left (`HangarCustomize` Not enough Paper note).
- **Studio dev switches must skip the unit tests' stand-in players** (2026-11-12): the `DevAccountLevel` switch also
  rewrote the test fixtures' profiles, so two ProfileRuntime tests failed until it checked `typeof(player)=="Instance"`.
  Run the tests after adding any Studio-only switch to profile loading.

- **"Owned" for a part means `Catalog:owns(ownership, id, level)`** (2026-11-12): free gear (0 Paper) is yours from
  its level and is never written into the save's `ownership`. The fold card checked `ownership` only and offered Alan
  the Thumbtack Shooter he had, for 49 R$. Any new "do you have it?" check goes through `Catalog:owns`.
- **`ImageColor3` multiplies the picture** (2026-11-12): tinting the cream circle with chalk green 104,133,118 came out
  olive 98,117,96 on screen. Pick the tint by the colour on a Play screenshot, not the number in the code.
- **Driving menus from `execute_luau`** (2026-11-13): the tool's code has its own module cache, so `require`ing
  MenuController gives a copy where `Menu.show` is nil; set the player attribute `DevScreen` ("shop", "home") instead.
  `VirtualInputManager` is refused there. `user_mouse_input` clicks work, but an `instance_path` click missed buttons
  inside a ScrollingFrame and a note: read the button's `AbsolutePosition + AbsoluteSize/2` and click those coordinates.
- **An overlay's darkening is its own Frame** (2026-11-13): the gift moment's `PaperUI.screen` cover colour at 0.5 didn't
  show over the main menu board in Play captures; a separate black "Dim" Frame (ZIndex 0, under the sheet) did.
- **Cutting a picture on a slant with no new upload** (2026-11-13, the gift box's lid): an `ImageLabel` showing a box
  of the picture (`ImageRectOffset/Size`) plus a `UIGradient` whose Transparency steps from 0 to 1 hides everything
  past a slanted line. Measured: the gradient's direction turns in screen pixels, and its 0..1 runs along the line
  through the label's middle in that direction, edge to edge (`min(w/|cos|, h/|sin|)` long). Its Color can shade the
  kept part along the same direction. Two such parts make a V cut (`GiftMoment.luau` `group`). Squashing the label
  unevenly moves the cut off the picture's line: grow such parts evenly.
- **Edit-mode captures show StarterGui screens, not CoreGui** (2026-11-13): a test ScreenGui in `StarterGui` appears in
  `screen_capture` without Play (good for layout and gradient tests; delete it after); one in `CoreGui` doesn't.
- **Studio captures are JPEG pictures** (2026-11-13): `screen_capture` hands back JPEG data; saved under a `.png` name,
  ffmpeg refuses the frames (PIL opens them anyway). Save frames as `.jpg` (`tools/film_gift.py`).
- **`PaperUI.fitWords` once per label** (2026-11-13): it hooks the label's Text changes itself; calling it again on
  every change stacks hooks. `say()` without `grow` already attaches it.

- **Placing a menu piece: measure it on the real art first** (2026-11-18, Missions strip under the plane): compose the
  screen from `assets/ui/*/ready/` pictures at the code's boxes (Fit inside the box, turned about its centre like
  `PaperUI.image`), then measure the gaps between the pictures' visible pixels, not the boxes. Never move a piece Alan
  approved to make room (the pinned plane's fly-in lands where it is).
- **A screen that stacks by global layers (`ZIndexBehavior` Global) must be looked at in real Studio** (2026-12-24, the Crash Course's blank
  paper): the hidden running copy orders two things on one layer differently, so it showed words that Roblox hid under their paper. Give paper a
  lower ZIndex than its words, and never call such a screen checked from the hidden copy alone.
- **A step that ends by its own safety timer looks like a pass** (2026-12-24): the Range said 3/3 with no shot fired. Read the shots and hits too.
- **Overlapping UI pieces need ZIndex set** (2026-11-18): Roblox draws siblings with equal ZIndex in no fixed order, so
  a card picture drew over its own words and squares in Play though it was made first. Paper 0, words 1, marks above.
  **Removing one piece shuffles the others** (2027-01-01, the duel's end card came up as an empty gold sheet for Alan): the card's scraps
  were destroyed, its gold backing moved last in the list and covered the result. A still right after building looks fine. Check: in Edit,
  clone the finished screen with every frame's children put back in the opposite order, and compare the two pictures; they must match.
- **A scene test that sets its own table hides what the game lacks** (2027-01-01, Toy Pilot on the duel's roof): the film script put a plane in the room
  for the winner, so 16 emotes looked right while in a real duel the plane was gone at that moment. Film once with only what the server sends.
- **A plane copied the moment it is built wears no skin yet** (same day): a printed skin takes a moment, a whole-shape one 0.2 to 3 seconds, and only
  on a plane with a parent that is kept (a Folder nobody holds is thrown away with it). `DuelRoof.ready` makes them ahead.
- **Roblox shrinks and squashes pictures without smoothing** (2026-11-18): torn paper edges go jagged when a picture
  is drawn much smaller or squashed (an 866-wide tab drawn 220 wide; a 1000 x 236 strip drawn 1069 x 164). Draw
  pieces near the size they are stored at; a bigger master picture makes it worse.
- **Every place file on disk has the old town (2026-12-14, marketing lane).** `FlyFightPaper-WORKING.rbxlx` (Nov 18)
  and every test copy built from it predate the Nov 30 town rebuild: the rebuilt town lives only in the online place.
  Check before filming or judging looks in a copy (`sweet-shop/1-ground-floor-front-left` as a MeshPart = old town).
  Downloading the saved place needs the `legacy-asset:manage` scope (Open Cloud key or Assistant MCP Permissions);
  neither had it. A sleeping screen also slowed a Play's clock to a crawl (a 100 s recording took several minutes);
  Studio's `video_capture` stops at 30 s.

## Working with Alan
- **A dark-edged word on a dark plate reads badly even when its contrast number passes (2026-12-13, the buy note).** Yellow letters on the dark label plate measured 11:1, fill against plate, and Alan still found the name "incredibly difficult to see": the house letters' black edge measured 1.4:1 against the plate, so the edge vanished and the letter shapes went soft. Measure the edge against the backing too (3:1 or better), or put loud words on a middle-bright paper (the blue strip: white 3.8:1, edge 5.4:1). And run the design pass before showing, not after he points.
- **Words on printed paper are written on it, and a screen is checked on an enlarged crop (2026-12-12, the beta
  welcome):** the first build put words across the notebook sheet's red margin line and numbers against its torn
  edge, and passed my look because the whole-screen capture is shrunk. Measure the paper's picture first (the red
  line, each ruled line's own height: the unlock sheet's 20 lines run 40 apart at the top and 45 at the bottom,
  the real paper edges), break the lines by hand and stand each on a ruled line; then cut each card out of the
  capture, enlarge it and read it before Alan sees it. The rule is in the `design-theory` skill's house rules.
- **A screen claim names the sizes it was checked at (2026-12-06):** a ruling was made "phones only" because we had said
  the vote cards sat clear of the stats sheet on a computer; Play at 1366 x 768 and 1920 x 1080 showed them on top. Before
  telling Alan a screen is fine "on a computer", check those two sizes (Device Simulator `average_windows`, `hd_1080`).
- **A Codex "model is not supported with a ChatGPT account" error means an old Codex program, not his account**
  (2026-11-18, GPT-6.2 Sol): the Codex plugin runs the `codex` on PATH (`D:
pm-global`), which was 0.159.2 while his
  Codex app was newer. Fix: `npm i -g @openai/codex@latest`, then shut the plugin's running helper the plugin's own way
  (send `broker/shutdown` to its pipe, named in its `app-server-broker.mjs` command line) so the next job starts fresh.
- **A Play report: ask how he did it before diagnosing, and answer his own suspicion first** (2026-11-16, Dragon). He
  said shots that looked like misses hit him; Claude blamed the "Dev: skin" button ("I was equipping it in the hangar"),
  then asked about a side cause ("has nothing to do with what I said"). He suspected the collision: check that first,
  with evidence (the server's hit shape against the drawn one), then raise other causes in one sentence each.
- **Quote sizes from the shapes the game uses** (2026-11-16): plane outlines from default collision boxes told Alan the
  Dragon would be 1.3-1.45x the plane; on the exact hit shapes it was 0.96-1.48x. Measure on PreciseConvexDecomposition
  copies (as `tools/skin_sizes.lua` does) before giving a number.
- **No little cardboard tabs as buttons** (Alan, told twice; 2026-11-13 on the Skins tab's Cancel): buttons are paper
  and tape (`Art.buttonGreen`, `Art.buttonRed` and the main menu's taped strips), never `Art.tab`.
- **A row under a card stays inside the card's edges** (Alan 2026-11-12, report card jar row, four looks): line pieces
  up with the card's left edge, middle and right edge; a piece hanging past an edge reads as "uncentred". Measure it in
  page pixels before showing (card 0..680 wide; middle 340).
- **"Make the words bigger" means clearly bigger** (Alan 2026-11-12: "I just told you to make that text larger"):
  on a selling piece the main lines (heading, amounts, price, time left) at least 30 px at 1080p (Alan OK'd 32-44;
  21-26 was "too small to read"; the 18 px floor is for reading, not for selling), and
  grow the paper rather than shrink a line. Same for buttons: a buy button gets its own look and movement.
- **Screen grabs only when there is no other way** (Alan 2026-11-12): read layouts as numbers first (`AbsolutePosition`,
  `GetGuiObjectsAtPosition`, `ScreenCheck`), prints, rays. A grab is allowed only when it is truly blocking.
- **To catch something in Alan's own Play, put a temporary print in the code before he starts** (2026-11-12): Rojo
  syncs it, Studio's Output keeps the line after Play stops, and `studio_cli.py get_console_output` reads it from
  Edit. A watcher started by hand once Play is running misses moments (Alan: "You're not that fast"). Remove it after.
- **A behaviour fix isn't fixed until it's seen in Play** (2026-10-19): three Combat School fixes made by reading the
  code alone (the red dot, the eraser during the freeze, step 8's Pal) were wrong, and each cost Alan a playtest.
  One logged Play run found each real cause in minutes (BotIntent, Held, distances each second). For aim, read where
  the shots went (`DevShotLog`), not just which way the guns pointed.
- **Scripted doc edits: never `replace` a slice cut between two markers without checking it** (2026-10-18): if the
  end marker sits before the start marker the slice is empty, and `s.replace("", text)` puts the text between every
  character (the shop plan note went out garbled and pushed). Assert the old text is non-empty and found exactly once.
- **Plane meshes before the paper retexture have no UV layout** (2026-10-18): no material, texture or skin can show on
  them; a textured part means a new mesh upload (with UVs) plus its maps, swapped in by MeshId.
- **No desktop control** (mouse and keyboard) unless truly necessary or Alan asks; say why first. Anything that
  needs a real click (Rojo Connect, Ctrl+S) goes to Alan as a request. "You have my permission to do it yourself"
  (2026-11-28, for an upload and a Studio restart) is not a yes to desktop control: I asked for the screen grant, which
  hid his open windows while he worked (Alan: "dont take control of my computer while im on it"). While he is at the
  PC: the command line and Studio's own link only, and no mouse nudge (his screen is awake).
- **Commands for Alan are PowerShell:** `cd D:\FlyFightPaper; ...` with `;`, never `&&`.
- **Show layouts before uploading.** Town layouts get a preview picture and Alan's OK first
  ([decision](../decisions/2026-10-09-town-planning-rules.md)).
- **Touch up before showing.** Nothing is shown to Alan until its close-ups are clean.
- **Roblox's own emotes are free to play in any game** (2026-10-18): search the catalog by script
  (`AvatarEditorService:SearchCatalog`, asset type EmoteAnimation, creator "Roblox"), then
  `game:GetObjects("rbxassetid://<catalog id>")` gives the Animation inside with its real animation id. All 24 tried
  played on our big avatars; Hero Landing and Break Dance dip below the desk.
- **Play started right after a save can miss it (2026-11-06):** a run reported 454 tests when the new test made 455. Check the
  test count went up, or read the script's Source in Edit, before trusting a run started just after an edit.
- **Rojo is not on the shell's path** (2026-11-21): start it as `"C:/Users/gutie/AppData/Local/Rojo/bin/rojo.exe" serve serve.project.json` (plain `rojo` exits 127 in Git Bash). After a restart the Studio plugin stays disconnected until Alan clicks Connect; until then check a script's `Source` in Edit before trusting that Studio has new code, and compile-check a file by sending its text to `loadstring` in Edit.
- **Rojo can die with a Studio reconnect** (2026-10-18): when the Studio tools come back under a new id, check that
  `rojo serve` still answers on port 34872 before trusting a test; Alan reconnects the plugin.
- **Check a collision change by outcome before Alan plays it** (2026-10-18): the first train fix made wing touches
  kill (cars' joints counted as the next car's front). Run the scenarios (alongside, at a joint, roof, nose-first,
  in front of the train) with a real plane's `Colliders` corners through the hit rule and `Rules.collisionDamage`,
  and read off scrape or crash, before handing it over.
- **Wide shots in a tall room:** a 16:9 shot wide enough for three desks is very tall at their depth; pick where the
  spare height goes (wall above or floor below) and fade what hangs from the ceiling in front of the lens.
- **Emotes on scaled-up avatars** (2026-10-17): Roblox scales an animation's hip ("Root" joint) movement twice on an
  avatar made big with `ScaleTo` (27 x 27 instead of 27), so emotes throw the body far from its root; other joints
  are fine. Fix: each `PreSimulation`, divide that joint's `Transform.Position` by the model's scale
  (`src/client/WinnersCutscene.luau`). Test a new animation on a big avatar by measuring head-to-root drift.
- **Animations without Studio clicks (2026-10-18):** build a KeyframeSequence by script, preview it in Play with
  `AnimationClipProvider:RegisterAnimationClip` (a temporary id, Studio only, register it on the client for client-side
  playback), export it with `SerializationService:SerializeInstancesAsync` + `EncodingService:Base64Encode`, then upload
  the .rbxm through Open Cloud as assetType Animation (`tools/upload_texture.py --animation`). Free.
- **Focus blur range (2026-10-18):** `DepthOfFieldEffect.FocusDistance` and `InFocusRadius` clamp at 500 studs; our
  room is huge, so a shot that uses the blur keeps the camera within ~480 studs of its subject (wider lens if needed).
- **Fading town pieces for a camera shot:** fade a whole building (all CityToys "name/piece" pieces) when any piece
  blocks; fading only the blocking pieces shows the building's dark inside.
- **Starting a round in place:** planes carried over keep their old team; clear it and join them to the new round
  before bots fill desks, or the roster rejects them (`invalid_actor_team` / `unexpected_actor_team`).
- **Codex picture jobs in a scratch folder** need `codex exec --skip-git-repo-check`, or Codex refuses to run outside a git folder.
- **Real-player looks for bots (2026-10-18):** `GetHumanoidDescriptionFromUserIdAsync` allows 300 lookups a minute per
  server, so never search at runtime. Random user ids are mostly quitters in Roblox's free starter outfits (layered,
  so a "2+ layered items" filter lets them through and bots look alike); require one item not made by Roblox
  (`GetProductInfoAsync` creator id 1). Random saved-outfit ids (`GetHumanoidDescriptionFromOutfitIdAsync`, 1e8-1.2e10)
  find about 10x more good looks than user ids.
- **Meshy text-to-motion clips (2026-10-18):** standalone FBX on an SMPL skeleton (T-pose rest, 30 fps, 2-10 s, 10
  credits). `tools/meshy_to_r15.py` maps them onto R15 by world-space bone turns; check by comparing knee/elbow bend
  angles before and after (they matched to 0.1°). `AnimationClipProvider:RegisterAnimationClip` returns a plain hash
  string that works as an AnimationId as is (`rbxtemp://` in front is refused).
- **A Sound inside an Attachment plays at that attachment's place, even outside the room** (2026-10-18: "flat" UI
  sounds sat in an attachment under SoundService, so they played from the room's middle and faded with distance).
  Sounds meant to be heard the same everywhere go straight in SoundService.
- **Moving a GUI piece to another ScreenGui breaks every `FindFirstChild` path to it** (2026-10-22: the kill feed moved to
  FlightHUD's MatchInfo layer and CombatEffects, which looked in FlightHUD, stopped filling it). Grep the piece's name
  across `src/` before moving it.
- **The Range runs as the tutorial's "range" room** (`TutorialOpen` true, `TutorialLesson` "range"): "not in a lesson"
  checks must exclude it, or they also hide things in the Range (2026-10-22 sticky notes). And `x ~= nil` is true for
  `false`: write `if show then f() else nil`, not `show and f()`, when nil means "hide".
- **`Sound:Play()` inside that sound's own `Ended` is ignored** (2026-10-22: the playlist stopped after one song; the
  next id loaded but stayed at 0:00). Start the next track a moment later (`task.delay(.3, ...)`); tested both ways.
- **A comment in a packed Luau line switches off everything after it** (2026-10-18: `-- note` in the middle of a
  `;`-joined line hid the tutorial note for a whole playtest). Comments go at the end of the line or above it.
- **Tutorial UI traps (2026-10-18):** the Kalam font has no arrow or tick signs (▼ ➤ ✓ draw as empty boxes): use
  the crayon arrow picture (`UIAssets.hud.arrow`, points right). ScreenGuis report `AbsolutePosition` (0,-58) under the
  top bar: to place one GUI over another, subtract this layer's `gui.AbsolutePosition`. Screen captures drop
  see-through frames (dims look missing): check by making them solid for one capture. `execute_luau` gets its own
  copy of a ModuleScript, so it can't read or change a running module's state; drive the game through remotes and
  attributes instead. Loading changed modules with `require` in Edit catches typing mistakes without starting Play.
- **A lead ring can't guess a curving path (2026-10-20):** speed + turn (second-order) prediction misses by tens of
  studs once a shot flies over ~1 s at a target that swoops (pencil, Range Veteran long: 0% hits even with exact
  motion). Simulate the miss before blaming the guns; for scripted targets read the real path instead.
- **Same path, same clock (2026-10-20):** a scripted target drawn "a smoothing delay ago" but judged with the
  general rewind (two trips + smoothing) is off by the difference, about 150 studs/s x a few hundredths of a second:
  enough to miss a 13-stud card going up. Draw it on `GetServerTimeNow()` and rewind only the message's own trip.
- **A shapecast never hits a part it starts touching (2026-10-20):** a moving target can step onto a shot between
  server steps, and Blockcast/Spherecast then skip it. For a plain box use `CombatRules.segmentBox`, which counts a
  start inside. For mesh shapes check `GetPartsInPart` with the shot's box at the start first (HitShapes does).
- **GUI positions start below the top bar:** compare a crosshair's viewport point with a button's
  `AbsolutePosition` minus its ScreenGui's `AbsolutePosition` (an IgnoreGuiInset gui's corner is the window's).
- **Studio Play takes Alan's mouse (2026-10-18):** a flying plane locks the mouse to the centre. Run Play only when
  Alan says go or is away, in one short batch, and stop it right after.
## Store and advert pictures (2026-12-15, the Roblox page's icon and five pictures)
- **The Creator Dashboard's Thumbnails page ignores files from a browser tool** (2026-12-20; the icon page takes them). For the game's own page use Open Cloud: upload each as an Image (`tools/upload_texture.py`), then PATCH the place with `updateMask=previews`, the whole list each time. It makes no new place version. After clicking through a form with sections that open by themselves, read every answer back: one click in the rating form had landed on Yes instead of No.
- **Ask what a picture says about how the game is played before drawing it.** The first eight were paper planes and skins with no
  fight, and one (a plain plane turning into the Dragon) said something untrue; Alan refused the lot. Sixteen Codex
  pictures and a review were spent on them.
- **Start from our own footage.** Frames from `.planning/clips-out/` and `.planning/launch-throw/` showed how a plane really tears,
  how the launch and the winners' moment really look. My memory was wrong twice (the launch isn't first-person; the
  winners' confetti was taken out in November).
- **Codex can't draw our plane from words.** Render it from its real pieces in the exact pose and attach that
  (`.planning/store-page/make/plane_pose.py`): fins at the nose, swapped colours and extra guns stopped. Check: nose toward the
  lower left seen from above = blue wing up, red wing down; the circle is on blue, the square on red.
- **Sizes come from the game, before drawing.** A pencil twice a plane's length was refused at sight. The plane in a winner's
  hand is 0.3 of their height (`PLANE_LENGTH` in `src/client/WinnersCutscene.luau`).
- **An arm must be seen joining its shoulder.** A hand at one edge and a head at the other reads as a cut-off arm; so
  does a square crop of a wide picture. Redraw square instead.
- **"Keep everything, fix only this" holds well**, but each pass can break a hand or a face: look at every part again.
- **Test at real size among real tiles** (250 x 141, icon 150 x 150) before the reviewer and before Alan.

Back to [HOME](../HOME.md)
- **An "on target" sign must use what the shot uses (2026-10-21):** the Range's green dot showed the nose and turned
  red by the nose, but shots went to the crosshair, which the nose trails by 1-2 degrees while tracking. Close targets
  hid it; the long row hit 2%. A test that fires from the ideal aim can't see this: simulate the player's real loop
  (aim, turning, what the client sends) when an indicator and the shots could disagree.
- **A shooting test must aim like a good player, or it measures the test (Alan, 2026-10-21):** a plane steered at the
  ring chased bots through buildings and its dot trailed the ring, so 21-30% hits said nothing about the game. Fire
  only while the HUD's own "on target" test passes and keep clear air (DevAimLead), or better, record real flight and
  fire simulated shots at it offline with the real hit shapes (thousands of shots, no aiming noise).
- **Esc belongs to Roblox first (2026-10-22):** every Esc opens or closes Roblox's own menu, and the press that closes
  it never reaches `InputBegan`. So "Esc again goes back" needs a third press; give the screen a button for it.
- **A shot with a target is an eraser (2026-10-22):** CombatService steers any shot that has `target` and raises
  INCOMING! on it. Placed pellets (step 8's ambush) pass the target only for aiming, and need a lead to hit.
- **Count the trigger's travel time once (2026-10-21):** the screen showing bots 0.19 s late looked like a gap against
  the server's 0.1 s rewind, but the rewind also adds twice the trigger message's age; end-to-end shots showed no lag.
- **Adding a part to a flying plane takes it off its pilot (2026-10-23):** welding the team stickers on (Aircraft.paint,
  when a team round starts) reset the plane's network owner to the server. The pilot's mouse still turned the aim but
  nothing moved the plane: it flew straight into a wall until it folded (no pointer, control back only on a new life).
  After changing a client-flown plane's parts on the server, call `SetNetworkOwner(pilot)` again.

- **Reading a live save (2026-11-05).** Studio in edit mode can list save stores but opening one says "Access forbidden". From a running Play server (`execute_luau` with `Server`) `GetAsync` on `Player_<id>` works, read-only; Play itself still uses the throwaway profile.
- **Before judging aim from hits, record whether the shot was on the ring (2026-11-06).** A hit count mixes the game's
  accuracy with the pilot's aim. `DevShotLog` now marks RING or free; only RING shots test the game. To measure screen
  delay, record server positions and compare them on the client against the drawn positions at each delay: it gave one
  clean answer (0.18 s) and no pilot was involved.
- **Edit-mode `require` keeps old code (2026-11-06).** Studio's Edit VM caches a module for good, so a fresh change looks
  missing. Clone the code and tests into a temp folder in ServerStorage, point their paths at it, run, delete it: most
  tests run with no Play and no mouse grab. Three suites need a real server and two need plane models.
- **Stacked see-through layers can make a hard edge (2026-11-07).** Same-width layers at 1-2% strength all round to
  nothing at the same spot. Give each a different width. A faint overlay also has to be judged over the bright town,
  not a dark road; `screen_capture` doesn't show a StarterGui overlay from a moved camera, so judge it in Play.

- **Words must sit inside what they're on** (2026-11-08, Alan, more than once): check text against the art under it, not
  just that it reads. Centre the letters, not the line: Kalam Bold's letters fill only 0.16-0.66 of a line (to 0.83
  with a p or g), and a torn-paper picture's visible part is smaller than the picture (the stat label's: 2-98% across,
  7-88% down; measure the PNG's alpha). The Hangar's stat names show the method (`LABEL_INK` in `Hangar.luau`). Then
  measure the gaps in a Play screenshot. Roblox caps TextSize at 100.
- **Never `git stash` while Rojo or Studio has the repo open (2026-11-08):** on Windows it stopped half-way ("unable to
  unlink ... Invalid argument"), leaving 4 files changed and 8 reverted. Recovered with `git checkout stash@{0} -- <files>`
  and `git diff stash@{0}` (empty = same). To see an old version use `git show HEAD:<path>` instead.
- **A quality fix keeps the pictures (2026-11-09, Alan rejected a try):** "make it crisp" means the same art, sharper.
  Scrubbing painted tacks/tape off a picture leaves marks and loses their shadows, and code-drawn replacements look
  generic. Fix how a picture is drawn (its box's shape), never what it shows; show one piece before changing many.
- **9-slice bends anything that crosses a slice line (2026-11-09):** a painted tack across the line became a teardrop at
  every SliceScale tried. SliceCenter counts from the ImageRect cut (works with the menu sheets). Under a UIScale the
  corners did not come out at the size SliceScale x pixels predicts, so check by eye.
- **Preview a picture in Studio without uploading (2026-11-09):** copy the PNG into the running Studio's
  `%LOCALAPPDATA%\Roblox\Versions\<version>\content\textures\<folder>\` and use `rbxasset://textures/<folder>/<file>.png`
  (loads in Play; Studio only; delete the folder after). Find the version from the RobloxStudioBeta process path.
- **Studio keeps a local preview picture once loaded** (2026-12-02, Gift Calendar): a changed PNG copied over the same
  `content	extures\...` name still showed the old one; copy each new version under a new name. In an Edit preview,
  `require` caches UIAssets too: clone it into the preview copy and `gsub` its ids to the local paths.
- **A paper screen built from cut pieces looks drawn-on until each piece casts a shadow** (2026-12-02, Alan: "layers
  on top of layers"): a black copy of the piece one layer down, offset a few pixels, at about 0.7 transparency (two
  copies for a softer edge), plus packing pieces at 1.5x with a little contrast and sharpening, matched the concept.
- **An overlay screen must catch every tap** (2026-12-02, Gift Calendar): a see-through cover lets taps reach the menu's
  buttons behind it (Alan hit Settings and Training). A full-screen transparent `TextButton` at the cover's bottom
  ZIndex eats them; the overlay's own buttons sit above it. Give the overlay's ScreenGui a higher `DisplayOrder`.
- **Never stretch torn paper** (2026-12-02): a 9-slice plate stretched sideways turns its torn edge into a straight
  line ("like an index tab"). Draw plates at their own shape; `.planning/daily-gift/build/roughen.py` tears a
  Codex plate's too-even edge into an irregular one with a light fibrous rim (keep the tear small: 2.5-5 px).
- **Measure stretch (2026-11-09):** in Play, for every shown ImageLabel/ImageButton compare its AbsoluteSize shape with its
  ImageRectSize shape (the menu sheets set it): `(w/h) / (rectW/rectH)` off by more than 10% is a stretched picture.
  Open screens with the `DevScreen` player attribute. 2026-11-09 menus: 60 of 151 off; worst the Customize part cards
  (0.40), the Ask note's X (0.26), both Back strips (about 0.5), Customize stats paper, shop strips (1.6).
- **The crayon words draw copies, so a size cap must reach them (2026-11-09):** `PaperUI.crayon` hides a label's own
  letters and draws three copies. A `UITextSizeConstraint` on the label capped only the hidden letters, so every scaled
  label (stat numbers, cubby names, gear names) drew at its whole box's size. `crayon` now copies the cap. A cloned label
  (`card:Clone()`) loses the link to its copies and keeps showing its old words: draw the look again on the clone.
  The copies must take the label's ZIndex too: in a ScreenGui with `ZIndexBehavior` Global (TouchControls, FlightHUD)
  copies left at 1 draw under whatever the label sits over (FIRE's crayon fill on Alan's phone, 2026-11-11).
- **A picture at its own shape is smaller than its box (2026-11-09):** with `ScaleType.Fit` the paper no longer fills a
  box of another shape, so words placed in the box land off the paper. Give every box the picture's own shape and place
  words inside the paper's measured area (sticky notes: paper 16-95% down, tape 42-67% across down to 30%).
## Printed-sheet skins (2026-11-16, the eight Commons)
- **A steep face takes the SIDE picture, not TOP.** Every body's raised middle ridge (crest y 1.40, slim 1.24; side walls
  stop at 0.95 to 1.0) is painted from SIDE, so a stripe drawn only in TOP is cut in half by it (Racing Stripe). Anything
  that must cross the ridge is also painted in SIDE from y 0.97 up. Measure before guessing:
  `.planning/skins/tests/faces/faces.py` lists every sheet-copy face with its view and position.
- **FRONT is shared by the blunt nose's flat face and every back-facing edge** (nose_2: |x| < 1.3, y -0.85 to 1.4, 7 square
  studs; wing, booster and tail ends). A design's nose colour goes in that box only (Flame Decal's dark cap).
- **Preview a skin on the blunt nose and the tube body too**, not only the starter: `MORE=1 ONLY=starter,blunt,heavy2`
  with `tools/art/skin_preview.py`.
- **Random patterns: spread them evenly and count the share.** 8-Bit took three passes (39% bright in clumps: "too much
  purple", none on the nose; 75%: "like rainbow"; 50% in four colours: good). Offer two options side by side on the redo.
- **Random blocks get the hooked-cross scan** built into `skin_sheets.py` (`eight_bit`), as well as a look.
- **Changing the skin list touches all of these** (2026-12-06, the eight new Commons): `config/looks.json`;
  `config/commerce.json` (one `look_<id>` product each, its Roblox number from `tools/make_products.py --only look_<id>`,
  Alan's go); the product picture (the skin's crop in `cards.py` `SKIN_PRINTS`, then `product_icons.py`'s
  `pictures()["look_<id>"]` saved alone, so other lanes' pictures stay untouched); the fold cam's card sheets (cells go
  in list order, so a new skin moves every card after it: `cards.py pack`, upload, ids in `src/first/UIAssets.luau`
  `foldCards`); `tools/art/skin_looks.py` (the made-ahead looks); `tools/generate_config.py`; the counts in `Looks.spec`
  and `CommerceService.spec`. The Skins tab scrolls, so it needs nothing. With Rojo off, `tools/studio_push.py` copies
  each changed script into Studio and the new SkinLooks folders can be cloned from an old Common's in Edit.
- **Code-drawn surfaces read as flat vector art; painted ones pass** (2026-12-06). Alan: "it totally looks like you used
  SVG". Denim and Notebook Doodles failed twice drawn in code and passed once Codex painted the surface as one square
  picture (`assets/models/planes/skins/source/`), laid on by `page()` in `skin_sheets.py` (about 72 picture pixels a
  stud; TOP takes the whole picture, SIDE and FRONT other strips). Leopard went the same way. Start a skin's surface
  painted; keep code for exact geometry (seams, pockets, patches) and for movement. Brief: flat, straight down, evenly lit,
  edge to edge, the subject's size stated as a share of the picture.
- **Square-block camouflage needs the hooked-cross scan too** (Digital Camo, 2026-12-06): the first draw had four 5 x 5
  block groups at 21 of 25; `digital_camo` now scans and fills them like `eight_bit`.
- **A moving Rare from Codex paintings** (2026-12-06 redo): one square surface (`page()`) plus one see-through sheet of
  the pieces; `cut()` in `rare_sheets.py` splits a sheet by its see-through gaps (spray specks need `join` of about 14 px,
  or nearby items merge), and pieces are picked by shape (tallest = needle, smallest = spark), never by order. `stamp()`
  lays a piece at exact plane studs (the map's X and rose must sit where the motion expects them); `scatter()` fills a
  repeating layer with painted petals or drips. About 16-33k Codex tokens a picture.
- **A painted Rare can be too busy at plane size** (2026-12-06): Treasure Map, Chrome and Cherry Blossom painted with
  "detail at many sizes" passed a reviewer and were turned down by Alan: "now there is too much detail". Brief a skin
  surface with a few big shapes that read from a chase-camera distance, and judge it on the small builds in the video.
- **A placed layer can land in two places: wings sit shifted or resized on some bodies** (2026-12-06, Graffiti letters):
  the sheet has every piece where its template sits, but `Aircraft.build` moves the wings out 1.35 studs on
  `body_heavy_mk2` and resizes them on `body_heavy`. A letter at one sheet spot then showed on the body and again on the
  wing ("Paper" read "Palpper"). Anything placed per plane goes through `SkinMotion.fit`: a spot is given in the body's
  studs and a wing piece works it back to its own sheet spot (`graffiti_fit.py` measures all 36 pairs).
- **A Top Decal leaves steep faces bare, so nothing readable can cross a body's middle fold** (2026-12-06, a ring drawn on
  real planes in Edit, `.planning/skins/rares-redo/decal-on-ridge-test.png`): every body has a raised fold down its middle
  and slanted sides; the Decal paints only faces that look up (about 45 degrees or flatter), so a letter over the fold
  gets a bare band through it. Words sit whole on one wing (leaning along a swept one) or on a fat body's flat top.
  `graffiti_fit.py` builds its paintable mask from the topmost face of each cell and grows every bare strip before
  testing, because a thin strip slips between a letter's sample points (the slim body's fold did).
- **A per-plane preview sheet a frame is slow unless only the changed patch is blended** (2026-12-06): 2,880 full sheets
  took 40 minutes; cropping each layer to the box its picture covers (`skin_motion.py` `sheet`) took it to about two.
- **Real metal cannot make a mirror in this game** (2026-12-06, tried on planes in the town in Edit,
  `.planning/skins/rares-redo/chrome-real-metal-test.jpg`): Roblox reflects only the sky picture, never the room, and a
  paper plane is flat panels, so each panel shows one flat colour: full mirror = pale sky blue, metal = plain grey.
- **Cut a painted sheet by each item's own pixels, not its box** (2026-12-06): slanted letters' boxes overlap, so a box
  crop carried a slice of the next letter. `cut()` now keeps only the item's own group.
- **Codex "bubble letters" come out as balloons** (2026-12-06, Alan: "they look like balloons"): for graffiti words, brief
  "classic graffiti block letters, slanted, sharp corners, sprayed fill, offset 3D shadow, no gloss or puffy look".
- **Chrome from the chase camera needs contrast, not colour** (2026-12-06): a calm neutral painting with one soft light
  band read as grey plastic on the plane; hard straight light strips over near-black, as much dark as bright, read as a
  mirror. Colour only as thin fringes ("those colors are light reflections").
- **Real metal shine won't make Chrome a mirror here** (2026-12-06): the game's Lighting keeps Roblox's default Sky
  (`EnvironmentSpecularScale` 0.5), so a metal SurfaceAppearance would reflect blue sky and clouds, which Alan turned
  down. A mirror is painted: liquid chrome reflecting a warped room.
- **Judge a painted sheet flat, as Roblox's reviewers see it, not only on the plane** (2026-12-06, Graffiti's wall):
  Codex painted two overlapping round orange discs beside an arrow pointing into a ring. On planes they crop away;
  on the flat sheet that gets uploaded they could be read as a rude drawing (my look and an independent one both
  flagged it). Brief sprayed shapes with "no pair of round shapes, no arrows", and fix before Alan's video, so he
  OKs the picture that is uploaded. The fix was one Codex repaint with the old picture attached (about 26k tokens).
- **A picture-only change to Graffiti needs no word fit:** `FIT=saved python tools/art/rare_sheets.py graffiti` reuses
  `config/graffiti-fit.json` and finishes in seconds (the fit takes 7 minutes and comes out the same). Two walls can be
  filmed at once: save one wall's sheet, start `TAG=wall-a python tools/art/skin_motion.py graffiti`, wait until it has
  loaded, save the other and start `TAG=wall-b ...` (about 7 minutes for both).
- **"Calmer and darker than the words" gave a concrete skin** (2026-12-06, Alan on Graffiti's wall: "the paint isn't
  very bright. It looks more like a concrete skin than it does a graffiti skin"). A surface under moving words still
  has to be the skin's own look at full strength: paint covering the whole wall, concrete only in small gaps. The
  words are kept readable on their side instead: a dark sprayed shadow round each letter (in `graffiti()`), and
  the wall avoids the words' three colours for big areas.
- **Painted rings of blobs (leopard rosettes): look at a full-size crop** for blobs all curling one way round a middle
  (a pinwheel). Broken rings of plain arcs passed.

## Moving skin layers (2026-11-16, Studio Edit test on the Lava plane)
- **A Decal draws over a SurfaceAppearance on a MeshPart, but it ignores the mesh's own picture layout.** It stretches its
  picture over each piece's own box, seen from the Decal's `Face`, and only on the sides that face that way (`Top`: the
  up-facing sides; body sides and undersides show nothing). Seen from above with the piece unturned, the picture comes out
  half a turn round: its top-left corner is at the box's +X, +Z corner. I first read a tie-dye test as "it follows the
  sheet" and built the Rares' layers on that; on real planes Lava's cracks came out about four times too small. Put a
  picture with words on real pieces before trusting a layout. `SkinMotion.decal` corrects each piece from its template's
  place and size in `Assets.AircraftPieces`.
- **Where a Decal's picture lands:** turn(`UVScale` x (box spot - middle)) + `UVScale` x middle + `UVOffset`, the turn
  being `Rotation` degrees clockwise about the middle. The scale comes before the turn, so a turned picture keeps its
  shape only if its patch is square: pad placed pictures to squares.
- **Scripts can change a Decal while the game runs:** `UVOffset` (slide), `UVScale` (size), `Rotation` (turn),
  `Transparency`, `EmissiveStrength` and `EmissiveTint`, and the pictures themselves. A SurfaceAppearance only lets a
  script change `Color`, `EmissiveStrength` and `EmissiveTint`: its pictures cannot slide.
- **A Decal's picture does not repeat past its edge: the edge pixels smear.** To loop a slide, draw the pattern twice in
  the picture, zoom in (`UVScale` 0.5) and slide half a picture, then start again. A small picture with a see-through
  border can be placed anywhere (`UVScale` above 1): the smear is see-through.
- **Try a placed picture on real planes before building a preview for it, with no upload** (2026-12-06): in Edit, clone
  pieces from `Assets.AircraftPieces`, draw a stand-in into an `AssetService:CreateEditableImage`, set it as a Decal's
  `ColorMapContent` (`Content.fromObject`), and place it with `SkinMotion.piece` and `SkinMotion.decal`. Ten minutes of
  this would have shown the bare middle fold and the shifted wings before three rounds of Graffiti layouts. Name the
  model `ClaudeTemp...` and destroy it by that name.
- **Decals stack by `ZIndex`**, and a new Decal can take a few seconds to appear in Edit: wait before the screen grab.
- **A Decal's glow keeps the picture's own colours** (colour x glow picture x tint x strength), and see-through pixels in
  the picture work. With no glow picture, use the colour picture itself: it then glows by its red.
- **A layer Decal also sits on a shape skin** (Edit test on the Dragon's one mesh, 2026-11-16): `Face` Top covers every up-facing
  surface of the whole model's box, a second Decal with `Face` Bottom covers the underside, its glow works, upright sides keep the
  skin's own paint. So a Legendary can carry Rare-style moving layers. Not yet run as the game's own code in Play.
- **Movement on a Legendary, from five preview rounds** (2026-11-17, `.planning/skins/motion/preview.py`): at the chase camera's size a
  subtle change is invisible (thin pulses, blue-on-blue glints: make one big clear thing); paint that moves on flat wings is edge-on
  from behind, so give the back of the plane something (nozzle fire); a burst must go outward and back, never up into the view ahead;
  wet is darker, not paler; a shine that goes with spray moves at the spray's speed (Alan: "its lagging behind it"); uneven
  frame-to-frame change reads as a bug, steady drift reads as movement. Eevee's first frame differs: render one warm-up frame.
- **Movement that follows the paint is a flipbook** (2026-11-17, `.planning/skins/motion/layers.py`): a Decal cannot be masked by
  another picture, so "only the painted flames roll" or "a comet runs down the lines" cannot be one sliding picture. Draw 16 frames
  of the whole box seen from above in one 4 x 4 picture (4 px of see-through edge inside each 256 px cell); the Decal zooms to one
  cell and a second Decal fades the next frame in. Movement that ignores the paint (a shine streak, a water line) stays one sliding
  picture. Layer pictures are drawn tail at the top, nose at the bottom, wing tip to wing tip across: no quarter turn needed.
- **Check a rebuilt effect against the approved video frame by frame, same moment, side by side:** the Shark's water line came out
  twice as wide because the mock-up's line only fades behind itself (a wrapped "seconds since" is never negative).
- **Never type a `#` note in the middle of a line of several statements** (second time, 2026-11-17): everything after it on that
  line is switched off. Notes go on their own line.
- **Pure-logic tests run in Studio Edit without Play:** copy the spec into a fresh ModuleScript beside the others and
  `require` it from `execute_luau`; copy any module that changed since Studio last loaded it (an old copy stays cached).
- **Rojo's file watcher can hold a `src/` file for a moment:** a script's write fails with "Invalid argument"; retry.
- A `Texture` (the repeating kind) did not show on the same MeshPart.
- **Drawing for movement (the Rares' preview videos):** shapes in a sliding picture lie across the slide, not along it (a
  streak sliding along itself looks still: Lava's first flow). A round thing that crosses the body's step is cut in two
  (Galaxy's first big orbit): keep placed things on one wing. When the moving part is the skin's main look (Slime's goo),
  make that layer solid, paper included, so the still sheet under it never shows through as a second copy.
- **Stills say nothing about movement to Alan** ("I would need like a GIF or a video"): `tools/art/skin_motion.py` makes
  the video on real planes with no upload.
- Build a test plane in Edit from `Assets.AircraftPieces` (pieces sit in plane space), the sheet copies
  (`Generated.SkinPieces`, `CreateMeshPartAsync`) and `Assets.SkinLooks`; give the test folder `Archivable = false` so a
  save never keeps it, and delete it after.
- **Never `git add -A <folder>`**: it swept an old untracked file (`tools/art/hero.py.old`) into a pushed commit. Name the
  files.
- **A game script may not set a Decal's glow picture (found in Play 2026-11-16).** `Decal.EmissiveMaskContent` needs plugin
  rights; `ColorMapContent`, `UVOffset`, `UVScale`, `Rotation`, `EmissiveStrength` and `EmissiveTint` can be written, and a
  clone of a ready-made Decal keeps its glow picture. Every Edit test and preview ran with plugin rights (the Studio
  link's code does), so all eight Rares passed there and none moved in real Play. Anything a look sets that is new to
  Roblox gets proved from a real LocalScript in Play before it counts as working: the Studio link can make one
  (`Instance.new("LocalScript")`, set `Source`, parent it to `PlayerScripts`), and it runs with a game script's rights.
- **A Decal's `Rotation` holds nothing below 0 (found in Play 2026-12-07).** Set to -10 it reads back 0; above 360 it
  reads 360. `atan2` gives -180 to 180, so half of every turn was drawn unturned at an offset worked out for the turned
  picture: Treasure Map's needle left its compass for half of each round, and the same fault sat under every turned
  layer since 2026-11-16 (planets, comet, bolt, POW, Graffiti's leaning words: the "patch of cloud apart from the rest").
  `SkinMotion.decal` now gives the turn as 0 to 360. Nobody saw it in stills; reading the Decal's own numbers over one
  round (turn, scale, offset, and where the picture's middle lands by the formula above) showed it in one call.
- **A down-facing Decal runs the other way across, not along (measured 2026-12-07).** Eight dark tiles in the air in
  Play, each with a four-colour test picture (an `EditableImage` with a see-through edge) on its `Bottom` face under a
  different setting, shot from straight below: the bottom face's box has u growing toward +X where the top's grows
  toward -X; v is the same. The placing formula above holds on the bottom face too, and a negative `UVScale` works
  and is linear. So the twin of a top layer is scale (-x, y), offset (x + scale x, y), the same turn. The first
  Holographic twin flipped v instead: on each piece that draws the top's picture turned half round about the piece's
  middle, which nobody notices on a sliding rainbow and which throws a placed picture across the wing.
- **A test hook cannot override values the game sets every frame:** a signal runs its newest listener first, so the
  game's own `RenderStepped` pass ran after mine and won. Test a new placing on extra Decals of your own (clone the
  top layer, face it down, remove the game's twin) and read the result from them.

## Trails (2026-11-16, the first three as 3D videos)
- On Shark Jet, two rows of floating teeth were hard to read as a bite. Keep the teeth attached to upper and lower jaws with one hinge, and keep the closing motion inside the first part of the wake visible to the pilot.
- **Four rounds of videos for three trails; start the next ten where these ended.** Alan turned down, in order: flat
  pictures seen from above ("bad ... We need to make them 3D"), a turning ribbon ("a 2D banner that's rotating"), cotton
  balls ("purple bubbles"), wound cords ("a bunch of streamers attached to a plane") and thin scattered pieces ("more
  body"). He OK'd a dense cloud of 3D pieces with small filler round them (Gold Stars) and thick soft smoke (Storm
  Sparks, Holo Rainbow). Build each new trail as one thick body first.
- **Check the player's own seat before sending.** The chase camera sits 24 studs behind the plane and the trail is about
  105 studs long, so the player sees only the newest quarter. A colour change that runs once along the whole trail shows
  one colour from the seat (Holo Rainbow was all pink): repeat it (`rainbow`: 3 in `config/trails.json`).
- **More pieces do not make a body.** Foil crystals at 170 a second still read as scattered bits from alongside; soft
  smoke cards at 90 a second read as a solid plume.
- **Look for a picture Roblox already ships before drawing one.** The soft smoke and the sparkle glint are
  `rbxasset://textures/particles/smoke_main.dds` and `sparkles_main.dds` (the game already used both): no drawing, no
  safety sheet, no upload. A piece under half a stud (the foil flake) is a plain block. Three trails needed two uploads.
- **Desktop control hides Alan's other windows and cannot see Studio (2026-11-16).** The computer-use grant for "Roblox
  Studio" does not cover the running window (`robloxstudiobeta.exe` on D:), and its first screenshot hid every other
  open app. Alan declined the second request. When Studio will not draw (viewport 1 x 1, no frames), stop Play, clear
  DevMute and hand him a what-to-look-at list; do not reach for desktop control.
- **Judge a new trail against an approved one at the same moments.** Two stills (frames 36 and 126: your own seat, then
  alongside) of the new trail beside the same two of Gold Stars show at once whether it is as full; stills alone made
  the piece trails look too thin when they matched what Alan had OK'd. Ten trails' stills take about two minutes,
  three at a time; fix what they show before any full video.
- **A glow colour clips.** The glow look multiplies the colour by 9, so any channel over about 40 of 255 goes to full:
  a green needs its red and blue under 40 or it turns cyan.
- **Twinkling glints read as glitter, whatever their colour.** Dragon Embers with orange sparkle dust: "just looks like
  orange glitter". Fire is flame shapes that rise and taper (bright core, orange, red, then smoke) and embers are round
  dots that cool as they rise; keep star glints for stars and sparkle.
- **A cloud must not drown the theme.** Circuit Trace on a smoke core was "mainly cloud": when the idea is an object
  (a circuit, a flock), build the body out of that object and leave the smoke out or faint.
- **An almond shape with a crease can be misread as a body shape.** The first petal was one; it was reshaped as a
  teardrop before the safety sheet went to Alan. Look at every new model's flat view for this.
- **A dismissed question is not a yes.** Alan closed the upload question without answering: nothing was uploaded and
  the question went into the handoff.
- **Read a new model's way up from its vertices, not from a picture.** A model uploaded from these Blender tools arrives
  lying flat with Blender's up as +Z and Blender's +X as -X (`CreateEditableMeshAsync` on the note: its head, the heavy
  end, sat at -Z). `PlaneTrails.STAND` carries that for `upright` pieces; anything that must fly nose-first needs the
  same check.
- **A bare zigzag line can be read as a rune.** The circuit's bent trace (straight, a 45-degree step, straight) got a
  short branch and a third pad before upload, so its flat view is plainly a circuit.
- **A flat card in Blender needs Object coordinates** for a round fading patch (Generated gives nothing on a flat quad),
  and Eevee's "Shadow buffer full" lines are harmless: send the output to a log and read only the last lines.

- **A look approved in a tool-run preview may be one the game cannot draw (2026-12-10, Spirit Wake).** Codex's live
  preview ran through `execute_luau`, which has plugin rights; the port into `MythicalTrailEffects` set
  `SurfaceAppearance.ColorMapContent` from a game script, which is refused ("lacking capability Plugin"), and its
  `pcall` quietly drew the fallback: a lime ball in a dark green ball, repeated (Alan: "really poor ... just a bunch of
  continuous puffs"). Looks with pictures are made ahead and cloned (`assets/models/trails/spirit-looks.rbxmx`, as
  `tools/art/skin_looks.py` does for skins). After porting a previewed effect, fly it in the real game and read the
  output for its fallback warning before calling it done. For live editing use
  `.planning/skins/trails/mythical-review/live/hot.py`: it swaps the game's own code, run with a game script's rights.
- **A part made from an EditableMesh throws no shadow, whatever `CastShadow` says
  (2026-12-16, Alan saw it on film; fixed the same day).** Roblox staff call it
  [by design](https://devforum.roblox.com/t/meshparts-created-from-editablemeshes-suddenly-dont-have-shadows/3849866).
  It took the shadow off Race Car and Shark Jet (`src/client/HullMotion.luau` swaps their hull for one); only their
  guns' shadows were left. **The way out: a copy of the normal mesh in the same place, material ForceField, black,
  transparency .7.** It is all but unseen and throws a full shadow. Measured: .7 casts, .75 and up casts nothing, and
  `LocalTransparencyModifier` 1 casts nothing (so it hides with the plane). Keep it full size: shrunk to .99 its wings
  rise above the real ones and shade the paint. Keep it .06 studs away from the sun, set every frame, for the same
  reason. Hold it with a `Weld` (a `WeldConstraint` made in flight drifted) and beside `Appearance`, not in it: deaths
  and throws copy every part in there. Not covered (read in the code, not looked at): the loose copy in the launch throw.
- **Ask a flying plane where it is at the moment you attach to it, never before a wait (2026-12-16).** `SkinShapes.wear`
  noted the plane's place, then waited for the skin's mesh to load; a plane that flew on meanwhile wore its skin that
  far behind for good (13 studs on a Shark Jet, its guns out in front). A `WeldConstraint` keeps whatever gap it finds.
  Read `Root.CFrame` in the same breath as the part's `CFrame` and the weld. It only shows when the mesh is not loaded
  yet, so test with a skin nobody has worn in that Play. Checked in the PC version with the mesh load slowed by a
  second: seven shape skins on a circling plane, up to 78 studs off before, 0.00 after; not yet looked at in Studio.
- **The client holds about seven growable editable meshes (measured 2026-12-10 in Studio Play: 7 from
  `CreateEditableMesh()`, about 76 MB of editable memory in all; 3000+ small fixed-size ones fit, 95 fixed copies of one
  Spirit Wake layer).** Spirit Wake takes four, Tie-Dye, the doodle outlines and Rocket Smoke take more, so in a room of
  bots a later trail or a skin's cloth can get none and draw its fallback ("No editable memory for cloth"). Not fixed
  yet: build, then swap for a fixed-size copy (`CreateEditableMeshAsync(Content.fromObject(mesh), {FixedSize=true})`;
  vertex ids and positions carry over, UV and colour ids do not: read them back per face), as `AccessoryPrint` does.
  A two-triangle test in Edit (2026-12-10, later) kept every id, UV and colour ids too, with no merging of equal
  colours, and the fixed copy took `SetPosition`, `SetUV` and `SetColorAlpha`.
  **Fixed 2026-12-10 (`src/client/CompactMesh.luau`):** every trail builder swaps its finished mesh for a fixed-size
  copy just before `CreateMeshPartAsync` (a part stays tied to the mesh it was made from); the helper checks the first
  and last face's ids and keeps the growable mesh if they ever differ. Proven in Play with a full room and one trail
  on every plane (`DevTrail`): 12 of 12 planes drew the real Spirit Wake plume (48 layers; one or two planes before),
  and Tie-Dye, doodles, Rocket Smoke, Pollen, the map and the Dragon's ash all drew, with no fallback warning in the
  log. Free growable meshes, counted by making them until refused: 8 in the menu, 5 in a match (something else in a
  match takes three; not found), 3 with twelve Spirit Wakes, 2 with ten ash plumes.
- **A pale mesh on a Neon part glows out to white (Spirit Wake's souls, 2026-12-10).** Blender vertex colours do
  show on Neon (the dark eyes and mouth read), but a mint-white head with the part left white drew as a white blob.
  Tint the part (`Color` multiplies the mesh's own colours; the souls use 96, 240, 128) and judge faintness in
  flight, not on a render. An uploaded FBX's mesh came in mirrored front to back (the face built at -X looks along
  +X): read the facing off the mesh in Studio before writing the code that aims it.
- **A piece drawn about one stud tall gets one outside review, then the game (the soul, 2026-12-10).** Two reviewers
  on the Blender page (about 240,000 tokens) both asked for a rounder side profile; in flight the soul is 1.1 studs,
  a third solid and always face-on, and Alan's notes were all about pace, swirl, size and faintness, none about the
  shape. For a trail piece: one review for faults a player could see at that size, then judge it flying.
- **A second session may own the running Play (2026-12-10).** A Play that was already running was a side session's
  test, not Alan's; list the sessions before touching a Play you did not start. A batch of jobs from another project
  (14 `luau.exe`, all 16 cores) left the Play client 30 to 90 s behind its server: check `Get-Process luau` and the
  frame rate before judging anything on screen.

## Scripted Play tests (2026-11-16, the skins and trails check)
- **A server refold sends the empty box first and its parts after** (2026-12-30): client code that reads a plane's `Appearance` the moment it changes finds
  nothing and never looks again. The booster stood still and silent, and the old one's looping sound had no one left to stop it. Listen on `ChildAdded`.
- **Test a lesson with a button held down across the change of step** (same day): every step alone was right; Alan found the endless boost sound on his first try.
- **After a change to one lesson step, fly every step that shares its plane or its state** (2026-12-30): a rule tied to the runaway's mode `"away"` made the ending's plane unbeatable, for it turns to the same mode later; the unit test only knew the mode I had thought of.
- **`LocalTransparencyModifier` hides a part, not its `SurfaceGui`s nor its shadow** (same day): switch both off too.
- **Slow mode is only seen at `QualityLevel.Level01`** (same day): the bright flash at the match end isn't there at full quality, even with the plain town on.
  `settings().Rendering.QualityLevel` in the Client; put it back to Level21.
- **Timing a screen across MCP calls (2026-12-13, the fold cam hold).** Each tool call takes 2-5 s, so a stopwatch
  started in the next `execute_luau` after a click is seconds late (the fold cam looked to close 4.8 s after Back; it
  was 9.7). Connect listeners first that stamp `os.clock()` into player attributes (`OverlayOpen` turning false, the
  screen's `Enabled` turning false, an untaken `MouseButton1`), then click, then read the stamps. Before a test tap on
  "open space", check `PlayerGui:GetGuiObjectsAtPosition`: (300, 200) is the chat window, which takes the click.
- **A render step with early returns must set what it hides on every branch (2026-12-13).** FoldCam hid its box under
  a menu in the main path only; the "folder landed or folded" branch returns early, so after the Hangar the cards
  stayed hidden over a frozen camera. Seen only by staying in the Hangar until the bot landed (80 s).
- **A client module `require`d from the Studio link is a second copy with its own state** (2026-11-30, ranks): calling
  `Loading.town(...)` from `execute_luau` showed a fresh loading screen that never heard the town was ready, so Play
  looked stuck and Alan stopped it. To join a match from a script, fire `RoundAction:FireServer("join")` directly.
- **The same holds for server modules** (2026-12-05, telemetry): a server module `require`d from the Studio link's
  Server VM is its own copy, so its tables never see the game's records. Read the game's state through an instance
  (an attribute, as `Telemetry` mirrors its Studio records to ServerStorage's `TelemetryRecent`). The unit tests run in
  the link's VM too: they test the module, not the running game.
- **`user_mouse_input` x, y are GUI points, not screenshot pixels** (2026-12-05): take a button's `AbsolutePosition`
  + half its `AbsoluteSize` (its ScreenGui ignores the inset), or give `instance_path` when the button's name is unique.
  Screenshot pixels missed every click.
- **A Script made from the Studio link during Play runs inside the game** (2026-12-22, ram measuring and the lost kills):
  `Instance.new("Script")` with its `Source` set, parented to ServerScriptService (a LocalScript to PlayerScripts on the
  client), gets the game's own modules from `require`. So it can wrap a real function (`Flight.ram = function ...`) and
  read `FlightService.active`, which `execute_luau` can't. It is gone when Play stops. Results out through attributes.
- **Long text out of Studio comes back cut** (2026-12-22): a StringValue refuses more than 200,000 characters and the link
  returns at most 100,000 a call. A two-minute recording was lost to it: save in pieces of 90,000 and check they parse.
- **The match engine's public rows are frozen** (`MatchService:publicSnapshot`, 2026-11-30): writing a field into one
  errors on every server step and the round news never reaches players (stuck on loading). Decorate `table.clone`s.
  The unit tests passed (their stand-in flight has no records), so a server change to the round loop needs a Play join.
- **Edit keeps a module's old copy after Rojo syncs it** (2026-11-30): a spec run in Edit saw `UIAssets.ranks` as nil.
  Check with `require(module:Clone())`, and run specs in Play on the Server.
- **Words with `AutomaticSize` X do not shrink back after their `TextSize` drops** (2026-11-30, kill feed with
  badges): long lines kept gaps. Measure each piece with `TextService:GetTextBoundsAsync` and set its width
  (`src/client/NameLine.luau`).
- **A bot match's "crashes" include rams** (2026-11-25): every collision death counts, and the rammer quirk flies into
  hurt planes on purpose. Read the CRASHES line (each crash says RAM or the part hit, with the bot's skill, style and
  plane) before blaming the town: of 27 crashes in five matches, 20 were rams.
- **Watch one bot on camera before trusting a bot change's numbers** (2026-11-25): three matches looked fine (12% of the time in holes), but the first filmed street run climbed 400 studs to a ceiling ring and was shot down. `tools/follow_bot.luau` films the next bot that starts a mode.
- **How long a bot mode lasts can't be read from `BotIntent` samples alone** (2026-11-25): a street run paused by `unstuck`, `hole` or `fan` and then resumed shows up as a new, short run. Log why a mode ends with a temporary Studio-only attribute instead, and pick films by a fresh start (from chase, patrol or evade).
- **`git checkout -- <file>` can fail with "unable to unlink" on a file Rojo is serving** (Windows, 2026-11-25); write it in place with `git show HEAD:<file> > <file>`.
- **Change the bot match tool's Luau, then prove it with a one-minute match first** (2026-11-25): a real line break
  slipped into a Luau string in `tools/run_bot_matches.py` (a `\\n` written through a Python script) and three
  matches, 25 minutes, came back with no report. `python tools/run_bot_matches.py 1 60` shows the report in 2 minutes.
- **The Studio link's video capture stops by itself at 30 seconds** (2026-11-22, the pipeline's recordings): one
  capture for each end of a match, started just before `endMatch`; several takes fit in one Play (wait about 6 s after
  a scene for the next match's planes). **A different winner each take** (2026-11-24): with no points scored, a fresh Play's first match always
  places the same bot 1st; `endMatch` sent again during the vote that follows ends the next match as it starts, with
  another order (start the capture just before it).
- **A fault that lasts a frame or two in stills is a question, not a verdict** (2026-11-24, Fold It Up's ninth run): stills at 12 a second showed the hand cut by the lens for about a third of a second and I called the moment broken; Alan watched the video and approved it ("that looks good, upload it"). Report such a fault as "seen in stills for N frames; judge it in motion", and keep "broken" for what the video itself shows.
- **The recording helpers are kept** (2026-11-24; twice lost with the temp folder): `tools/keep_screen_awake.ps1` and `tools/emote_lay_sound.py` ([tools](tools.md)).
- **Read a Play's errors from `LogService:GetLogHistory()` in the Client**, keeping errors and warnings and dropping
  the "ContentId ... failed" lines: the whole console is a hundred lines of those.
- **Find 1st's light in a recording by brightness:** the mean brightness of a small box on 1st (`signalstats` on
  `crop=120:260:968:300` of a 2032 x 800 capture) jumps from about 17 to over 90 within two frames, after the dark.
- **Several sessions in one folder: the commit check only looks at files git knows** (`tools/check_docs.py`,
  2026-11-22). Before that, one session's unfinished new file stopped every other session's commit. A session commits
  with its paths named after `--`; a plain `git commit` once swept three other sessions' staged pages into its own.
- **A script with a backslash in it goes through the Write tool, never a bash heredoc** (twice on 2026-11-22: `\\n`
  inside a quoted heredoc reached Python as a real line break and left `tools/check_docs.py` unable to run for a
  minute, which stops every session's commit).
- **A sleeping screen stops Studio drawing.** Alan's PC turns the screen off after 60 idle seconds: the view reads 1 x 1,
  `RenderStepped` gives 0 frames, and trails and skins freeze while the server plays on. Asking Windows to keep the
  screen on (`SetThreadExecutionState`) did not hold from a background PowerShell; a one-pixel mouse nudge every 20
  seconds did (user32 `mouse_event`, there and back). Alan, 2026-11-16: "you are going to have to keep it awake while you
  need the screen drawing": start the nudge before every Play that must draw, and stop it after.
  Count `RenderStepped` frames before every measurement, not only at the start.
- **A video with sound: check the finished file plays, not only its loudness** (2026-11-22, Magician's second sound try): a mix built in one ffmpeg filter chain (trim, fade, delay, mix) came out with a sound track starting at 1.9e14 s; `volumedetect` still read a healthy peak and Alan heard nothing. Build the track as a WAV first (pieces placed by sample), join it to the picture, then read the sound stream's `start_time` and `duration` with ffprobe and decode the file once.
- **A minimised Studio records only the flat layer** (2026-11-22, Magician's first recording): `RenderStepped` ran at
  60 a second, the view read 2046 x 801 and the script found the kid's head on the screen, yet the video held the name
  plates and the report card on an empty dark picture (colour 23, 27, 30), from its first frame on. The frame count
  does not catch it. Before a recording, ask Windows whether Studio's window is minimised (user32 `IsIconic` on the
  process's main window: a question, not a screen grab), and look at the first second of the video before reading
  anything else from the run. Bringing the window up is desktop control: Alan's go, or he clicks it.
- **The `loop` autopilot keeps its place in the route through a respawn**, so a new plane steers from its desk at a far
  corner and flies into the town two seconds after takeoff, every life. Clear `DevAutopilot` on TAKEOFF and set it again
  once flying (the looks check's client half does).
- **Compare looks inside one flight.** Where the plane happens to be moves the frame rate more than a trail does: one
  short run read 51 with Confetti and four later ones read 60. Switch the looks on and off every 13 seconds, several
  times round (`ClaudePart` = `ab`), and add the runs up.
- **The Studio link's own code keeps old copies of modules it has `require`d** for as long as Studio stays open: an Edit
  read showed 3 trails when the game had 13. Clone the module (and what it requires) and require the clone.
- **Looks forced through a plane's `Skin` and `Trail` attributes reach the drawing only**: the server's hit shapes for a
  shape skin follow its own record, and a respawn puts the plane's own looks back until they are set again.
- **One error printed hundreds of times fills the log the Studio link can read** (about 300 lines): quieter warnings
  behind it are lost. Fix the loud one, then read the log again.
- **Studio hands out frames of 0 seconds** (2026-11-18: four in 19 s with Studio behind other windows). Anything divided
  by `dt` turns infinite: every plane taking off got an infinite speed, Roblox deleted it, and the pilot left behind
  broke FlightService's loop every frame (bots vanished, the player's plane stuck on the runway). Every step loop
  skips `dt<=0`.
- **Getting a scripted plane through a speed pickup:** moving the plane trips the anti-teleport check ("came
  unfolded") or a crash; move the invisible pickup box onto the plane for a quarter second instead (server, on
  `Stepped`), then put it back. A bot-flown human plane rarely qualifies a match (2 minutes active and hits on 3
  planes), so end-of-match saving can't be checked that way.
- **All 12 planes boosting, for a frame-rate run (2026-12-07; throwaway, not kept).** (1) In Studio's own copy of
  `BotBuilds.pick`, for that Play only: `loadout.utility="boost_twin"` while a workspace attribute is set; take the
  line out in the first call after the Play stops. (2) Client: each frame and on its changed signal, set `Boosting`
  on every plane but your own (a client's own write holds until the server next changes the value); hold the real
  boost on your own plane so the airstream shows. (3) Server: write each plane's `Boost` (the tank) five times a
  second: full = at rest; a 5 s saw from full down to a tenth = held; emptied for a quarter second every 1.2 s = the
  opening burst again and again. (4) `tools/looks_check/client_sampler.lua` counts the frames; name each step in
  the workspace attribute `ClaudeSeg` as its server half does.
- **The app's permission guard refuses the mouse nudge and bringing a window forward (2026-12-07), and answering a
  question puts the Claude app in front.** For a run that must draw while Alan is at the PC: he runs
  `tools/keep_screen_awake.ps1` himself, sends "go", then clicks the Studio window; ask Windows which window is in
  front before starting the Play. The same day Windows' virus guard refused a new PowerShell script whose `Add-Type`
  held only `GetForegroundWindow` and `GetLastInputInfo` ("contains a virus"): use a script that already runs.
- **Take a skin copy out at its source (2026-12-07, the old boosters' 15).** `upload_paper.py sheet meshes` writes
  `config/skin-pieces.json` afresh from `planes/skin-sheet/uploads.json`, and `upload_paper.py sheet` uploads every
  name in that folder's `manifest.json` or with an `.fbx` there that has no record. So a copy removed only from the
  config comes back, or is uploaded again. Remove its record, its manifest entry and its files, then run
  `tools/generate_config.py` and `tools/art/skin_looks.py` (the stored looks follow the config).

## Cosmetic releases (2026-11-18)
- For a completed skin, check its card, the textured plane in Customize, the current acquisition path, Wear, and the plane after launch. Shark Jet had a working catalog row and could grant Water Spray before its body existed. For a trail, check its saved ID against the renderer and its route from a normal player account. The Studio selector draws effects that players can have no way to acquire.

- To check a reported menu flash, count removal of the book, stats sheet and card under the pointer while selecting. The previous Hangar destroyed all three on every click even when the camera's per-frame probe caught no empty frame. Hold a press across a profile refresh as well as checking quick clicks.

- Check preview orientation against the paper and the actual nose and exhaust on a screenshot. A camera looking downward verified the previous angle but missed that the plane pointed to the bottom of the page.

## Lighting one thing in a dark room (winners' spotlights, 2026-11-19)
- **Real lamps don't work at this game's size.** A Roblox light reaches 60 studs; a winner stands 140 tall and the group shot is hundreds of studs away. From there the lamps were not drawn at all, came on seconds late as the camera closed in, and burnt out white close up. Turning the room's 300 other lamps off changed nothing.
- **A dark overlay on the whole room (one Highlight on the Arena) looks muddy and cost a quarter of the frame rate.**
- **What works: darken the room with its own Lighting and draw the lit thing in its own layer.** A full-screen ViewportFrame whose camera copies the scene's camera each frame; avatars (layered clothing too) and their animations show in it, lit by the layer's own Ambient and LightColor. Dark-then-lit is the layer's ImageColor3 (dark Ambient alone left pale ghosts). A layer shows through everything, so fade it out before the camera turns away.
- **Put the avatar back to scale 1 inside the layer** and bring the layer's camera in by the same factor about the avatar's feet: the picture is the same and Roblox no longer doubles the hip movement of a scaled-up avatar (no per-frame hip fix needed).
- **Haze turns far dark walls into bright sky**, and `Options.applyQuality` puts the Atmosphere's density back every few seconds (the menu re-reads the profile). Take the Atmosphere out of Lighting while dark; put it back after.
- **A full-screen layer is pixelated (Alan in Play, 2026-11-20: "low resolution, pixely").** A ViewportFrame draws into its own picture, which developers report is capped at 1024 pixels on its longer side, drawn at the screen's logical size and smoothed only at the top graphics levels ([cap](https://devforum.roblox.com/t/viewportframe-rendering-shouldnt-have-a-resolution-limit-should-not-have-a-white-outline/305898), [quality](https://devforum.roblox.com/t/viewport-shows-low-quality/294154)); stretched over a 1920-wide screen, a winner gets about half the pixels across. **The way out (Alan's OK 2026-11-20; built, not yet run in Play): no layers.** The scale-1 winners, books and plane stand in the real room right in front of the camera, each point moved towards the camera by the avatar's scale: the same picture as the big ones far away, drawn at full sharpness, and lit by real spotlights, which do reach a 5-stud avatar. For a small winner standing at the big one's desk spot that move is one slide, `(camera - spot) * (1 - 1 / scale)`, done again every frame. **First Play run (2026-11-20): it works and is sharp** (real models, books, black shapes, the plane's flight; no errors), with one fault: **the real spotlights all came on together about 3.5 s after the camera arrived**, whatever their own time (3rd's 3 s late, 2nd's 2 s, 1st's 1 s; the shafts and name plates were on time). **Not fixed by `Camera.Focus` (same day).** The scene now sets the Focus to the winners' shot as the camera sets off (a scripted camera should; it was already following 20 studs ahead of the camera by itself). In the next Play session the FIRST winners' moment after joining was never seen (the recording caught another window) and the SECOND one was in sync, which I wrongly reported as the fix. **The first winners' moment of a fresh Play still lags** (run 3: 3rd black at their click, lit about a second later) and Alan saw the light **pulse between lit and too dim**; at brightness 5 he called them unlit, at 15 a pale avatar burns out and a black-clothed one stays dark. **Test the first moment after joining, never a later one.** **Alan's way out (2026-11-20): no real lights at all. It works** (first winners' moment after joining, muted Play run: each winner lit at their click by construction, steady, in their true colours, the black-clothed one readable; shaft and pool show in front of the sheet; the dark comes down and lifts smoothly; no errors). With 0.08 of the room showing the room was pitch black, so it is 0.15 now (not yet seen): a see-through GUI sheet darkens more than the same number in lighting. **Two follow-ups from Alan's look, both seen fixed in the next run:** (1) a black Highlight does not hide a model that is being faded in: half see-through, the winners showed lit for half a second (it only showed once the recording was brightened: brighten dark recordings before calling them clean); they now appear all at once as solid black shapes. (2) A flat Beam behind the winner read as a bad 2D strip; the spotlight is now a real cone: Roblox's classic cone mesh (asset 1033714, loaded on the client with `AssetService:CreateMeshPartAsync`, which works in a running Studio game; a live server is unproven), Neon, 24 nested layers from full width to nothing at 0.99 see-through each. One layer looks like a glass tube, four show stripes, 24 are smooth; no frame-rate cost seen. Options were built and pictured in Edit mode (temporary parts, `screen_capture` from the scene's own camera spot) before any Play. The haze also lay over the winner (milky; a white avatar glowed): see the next lines. The room's lighting is left alone; the dark is one nearly black, slightly see-through sheet (a SurfaceGui frame on an unseen part) that fills the view just behind the small winners, who stand in the room's ordinary light; unlit, each wears a solid black Highlight that comes off at their click; shaft and pool stand in the small winner's world, in front of the sheet. The lamps without shadows were never run.
- **To keep a see-through effect off a model, stand the effect further away, bigger (2026-11-20).** The winners are placed by scaling the real scene about the camera; the spotlight is the same scene scaled 1.8 times less, so it lands on the same pixels but behind the winner: no haze over them, and they hide it like a far wall would. Move the curtain back to make room.
- **Don't guess which way round a SurfaceGui lies on a part's top (2026-11-20).** A pool of light drawn on a copy of the desk top landed beside and behind the books: the picture ran a quarter-turn round from the guess. One Edit-mode picture would have settled it. Here the plain Neon disc, sized to fit the desk, was enough.
- **A cloned plane brings the HUD's outline Highlight with it,** and a Highlight on a part of a model beats the black cover on the whole model: strip Highlights from clones.
- **Judge only the first winners' moment after joining, and brighten dark recordings before calling them clean.** A second moment in one Play was in sync when the first was not; a half-second lit flash only showed once the frames were brightened (ffmpeg `eq=gamma=3.5`). Record with `-offset_x 0 -offset_y 0 -video_size 2560x1080` after bringing Studio to the front: the whole desktop is two screens and Chrome was on top.
- **A scripted cut from one marker to another can swallow code in between** (the scene's helper functions went missing and it still compiled: a missing local function is only a nil at run time). After a scripted cut, list the file's functions and compare.
- **A named move needs a reference before it is built (2026-11-20).** I guessed what a "slow clap" is, twice, and Alan
  rejected both; his reference and then his own count ("1, 2, 3", a second apart, never waiting) settled it. Ask for or
  find the reference and read its timing off stills first ([emote making](emote-making.md)).
- **Hands that must meet: pull one onto the other with Roblox's IKControl** at the moment they meet, by the clip's own
  time; one set of joint turns leaves a different gap on every avatar. **A stance under another clip: a clip of ours
  that holds only hips and legs, one priority higher.** Both on the [emote making](emote-making.md) page.
- **A counted allowance counts failed calls too (2026-11-20).** Alan allowed three generator tries; one failed without
  an upload and the fourth call was refused. Ask for the number of calls, and say a failure uses one.
- **A sitting clip does not sit every body (2026-11-20).** An animation lowers the hips by the same distance on every
  avatar, so long legs float over the seat and short ones sink in (0.34 studs up to 0.38 down on three test bodies;
  Alan saw the floating in Play). Move the kid each frame until the lowest point of hips and legs is on the seat
  (`sit` in `WinnersCutscene`). **A sleeping kid hides the face:** a face that shows reads as awake, since we cannot
  close the eyes; hang the head 70 degrees and check it against where the camera is.
- **IKControl is not safe for a hand that must stay on a moving body (2026-11-20, Nap).** Measured in Play: it left
  the hand 0.09 to 0.75 studs off its target depending on the avatar and, with a far target, flipped one body's arm
  right over several times a second. Bend the arm yourself after the animation (`bendArm` and `rig` in
  `WinnersCutscene`): exact on every body measured. Test bodies made in Edit miss far less than real avatars do
  (0.04 to 0.12 against 0.5 to 0.7 studs): measure joint work in Play, on the avatars the game really shows.
- **An avatar's two hands only meet close to the chest (2026-11-20, Next One).** The shoulder joints are about half
  a body height apart and an arm reaches about a quarter. Anything one hand holds for the other to work on must be
  small (about 1 stud) and held in front of the belly; work out both arms' reach as a number before sizing a prop.
- **A hand move that changes nothing reads as fiddling (2026-11-20, Next One).** The first build moved the hand
  eight times for three folds (an arc, a run along the crease, a trip to the next flap); Alan: "they run their
  hands over it more than the paper changes". One move of the hand per change the viewer can see, a still
  moment between: approved.

## Body moves from a reference video (Toy Pilot, 2026-11-21)
- Three rejected looks before one honest comparison. What it taught is on the
  [emote-making page](emote-making.md): get a Gemini reference video first, trace it, and record the scene in Play
  beside the reference before Alan looks; numbers on the blocky test kid do not show a real avatar.

## Sound for a scene (winners' moment, 2026-11-21)
- **I cannot hear, and the library's search does not know mood or pace.** Three guesses at "dramatic" music missed
  (drum marches: "no dramatic melody"; classical: "too slow pace"; trailer cuts) before Alan named the genre
  ("techno or pop, high upbeat") and picked four of six by ear in one go. Ask for the genre and the pace, or a
  reference, before the first search; then bring candidates and let his ears decide.
- **Search by the library's own words.** Pro Sound Effects files are named for what was recorded ("Switch Impact On
  Flip Up Large Metal", "Briefcase Falls"), not for what they will be used as: "stage spotlight clunk" found oil
  drums, "light switch" and "breaker switch" found the switches. A scene word that fails gets one retry as the
  object's name; "paper fold" and "hand clap" found nothing at all, so those came from sounds already in the game.
- **Picking in the moment works every time:** candidates behind one Dev button that steps through them, he says a
  number, the rest and the button are deleted the same hour (click, Camera Flick's set, snore, fold).
- **Effects go over the music, not under it.** At equal loudness he "could hardly tell" the effects were there:
  music at 0.2, effects at 1.4 to 2.
- **Sounds tied to a picture are fired by the picture** (the scene, at the moment itself), not by a clock beside
  it; only the scene-wide parts (music, spotlight switches) run on the scene's clock.
- **A changed script does not reach a running Play**: say "restart Play" with every sound change.

## Fixes Alan checks in his own Play (the winners' emotes, 2026-11-24)
- **A report straight after a fix may be about the old code.** A match keeps the code it started with. Before
  explaining what he saw, ask whether Play was restarted after the fix reached Studio; say "restart Play" with every
  fix, not only sound changes.
- **No compile check while Studio is in his Play** (the Edit side is not there, and a call into a running Play can
  reset the scene's camera). This PC has no other Luau checker: read the diff by eye, say so plainly, and run the
  check the next time Studio is in Edit.
- **Big letters on a part are drawn as pen strokes** (Path2D): a TextLabel on a SurfaceGui is drawn at 100 points at
  most and a UIScale did not grow it (A+'s card back, Edit preview). A font also takes a moment to load: the first
  screenshot can show no letters at all.
- **Two orders of one list drift apart.** The stand and the report card each sorted the results themselves and
  differed on equal points. One order (the server's) and everything else keeps it.
- **A clip's hands land somewhere else on every body**: any pose where the hands must be at a place (together, on a
  prop, at the chest) is finished in the game with `bendArm` from the body's own chest, not in the clip.

## Runner-up emotes built four at once (2026-11-24)
- **The Dev button and the clips go in the moment a side session says "ready".** Holding them back for one recording
  of all four made Alan look for a button that was not there. His own Play is the first look; a recording only if he
  asks.
- **A held-still pose reads as no feeling.** Sore Loser's card said "almost nothing moves"; in Play he saw a statue.
  A sulk is acted out: the turn away and the arm cross happen on screen, a stamp, a huff, the look back with the
  whole upper body. The reference video already showed it; the build had lost it.
- **A prop is the size the same prop has in the other emotes.** Test Flight's plane was a tenth of the kid's height
  (the card's own number); `holdPlane`'s default is about three times that. Measure the existing one first.
- **A flying prop's roll never comes from the path's bend** (it jumps at every path point: thousands of degrees a
  second, read as flapping wings). Carry the top along with the nose.
- **Anything shown on a seated kid is measured against that body's own legs, on every cast body.** Doodler's page
  sat 0.13 to 0.21 of the height inside the crossed legs on all twelve; the plain test kid had hidden it.
- **Put a runner-up's key moment in the first 3 s after 1st's light**, or shorten by `kit.seenFor()`: the runner-ups
  are seen 10.4 s at most and 3.05 s under Fold It Up.
- **One Studio, one `_G.EMOTE`.** Two sessions running `tools/emote_preview.py` at once wipe each other's test kids
  and clip lists: set `_G.EMOTE_CLIPS` right before the run and expect a rerun.
- **A Play copy of a clip serialises 15 bytes longer than Edit's.** Compare an upload with what Alan saw by keys,
  poses and pose sum (`KeyframeSequenceProvider:GetKeyframeSequenceAsync` works on Play's server), not by bytes.

## A 3D picture inside a menu (the emote shop's TV, 2026-11-24)
- **A menu's own 3D window (a ViewportFrame) draws no paper made in code and no blur.** Tested in Edit with three
  parts side by side: the one with a SurfaceGui came out blank, the Decal and the see-through part drew. A+'s card,
  Doodler's drawing, Fold It Up's picture and Book Kicker's pages are SurfaceGuis. Check what an effect is made of
  (`grep SurfaceGui`, `BlurEffect`, lights) before promising it in such a window.
- **The way round it: a hole in the menu and the real picture behind it.** The hole has to sit in the middle of the
  screen, because the game's picture cannot be shifted sideways; the real camera's lens is widened so the hole shows
  the lens angle the scene was tuned for. That fixed the page's layout (the TV in the middle), so find it out before
  agreeing a layout with Alan: his note had the TV on the right.
- **Roblox files hair and shoes as "layered clothing" too.** `HumanoidDescription:GetAccessories(false)` returned
  Alan's jacket, both shoes and his hair; clearing the list took his hair off. Filter by `AccessoryType` and read a
  real avatar's list first (`Players:GetHumanoidDescriptionFromUserIdAsync`, also from the Server side of a running
  Play).
- **A flat-colour page reads as unfinished to Alan even as a first build** ("You kind of just did it in like SVG").
  Line up the pictures before the first look of a new page, or tell him before he opens it that it is shapes only.

## Phone loading (Alan's phone joins, 2026-11-29)
- **Read the phone's own log before quoting a load time.** `LoadTimes` in the DataStore (read from Studio Edit with
  `GetDataStore("LoadTimes"):GetAsync("recent")`, no Play needed) keeps the newest 50 joins; `place` is the server's
  version (0 = Studio). A join that shows the old version ran on a server started before the publish: publish, then
  Restart servers. "Up to 3 minutes" was the loading screen's limit, not a measurement.
- **`ContentProvider:GetAssetFetchStatus` says `None` for assets the engine fetched by itself** (613 of 747 town
  shapes Studio was drawing). Only what you asked for with `PreloadAsync` is tracked: ask for it yourself.
- **`PreloadAsync` on groups of 40 stalled 12 s each in Studio; one item per call never did.** On a phone 3 of 747
  single calls never came back at all: finish at 98% once nothing has come back for 5 s.
- **A picture's average colour must skip its black padding** (30-88% of a town colour map is black atlas padding):
  count only pixels with R+G+B >= 24, or every building comes out far too dark.
- **Anything that loads behind an open menu must not draw into the loading screen's holder after it is destroyed**
  (Studio Play: "Parent property of Board is locked" killed the loaders). And a recorder that reports only at the end
  of a long load misses short phone visits: report at the moment you can play, then again at the end.
- **Before a plan points players at a screen, check that live players can open it** (2026-12-01): the come-back
  reminders note promised "your gift is ready", but the daily gift lives only in the Shop, whose button is Studio-only
  (`RunService:IsStudio()` in `MenuController.luau`). Grep the screen's open path for `IsStudio` first.
- **When a number changes, delete the old one everywhere in the same edit** (2026-12-01). STATE kept "still ~45 s on a
  phone" from 11-29 next to Alan's later "it loads really fast now" (no number), and Claude quoted the old 45 s to
  him; his phone loads in 3-4 s. Record the new number when it's said, and read `LoadTimes` before quoting one.
- **A picture drawn squashed goes soft** (2026-12-04, the phone's match strip): the GPU picks a smaller copy of the file
  for the more-shrunk side, so the other side loses detail too (984x124 notebook drawn 440x76: ruled lines smeared).
  Draw paper at its file's own shape; for a strip that must be shorter, `PaperUI.keepShape` slices it so the two
  torn ends keep their shape and meet in the middle. A sharp file is not enough: check what shape it is drawn.

## Rebuilding a building from parts (bell tower pilot, 2026-11-30)
- **A MaterialVariant shows only uploaded pictures.** In Studio, `rbxasset://` local files and EditableImages
  (`ColorMapContent`) both left the part grey or flat cream; a Decal with a local `rbxasset://` file does show. So a
  material preview needs its pictures uploaded (contact sheet + Alan's go first). Freshly uploaded pictures still
  "Reviewing" already drew in Studio; read the final verdict before relying on them.
- **Norton antivirus breaks Python's HTTPS to Roblox on the new PC** ("CERTIFICATE_VERIFY_FAILED"): Norton re-signs
  the traffic with `C:\ProgramData\Norton\Antivirus\wscert.pem`. For the one command, point `REQUESTS_CA_BUNDLE` at a
  file holding certifi's bundle plus that certificate; change no setting.
- **Measure today's building in Studio, not from its Blender report**: Alan hand-arranged the in-game bell tower (a
  second clock box, 529 tall instead of 430). Piece bounds plus horizontal rays every stud (`workspace:Raycast` on a
  copy) give every ledge, band and joint height.
- **Reuse a symmetric shape turned four times** (the arch quarter x4 = one file) and give a kept shape a shared
  material instead of its own pictures: a MeshPart wears a MaterialVariant fine.
- **WedgePart is high at +Z; CornerWedgePart's peak is its (+X, -Z) top corner.** A flat-topped roof = centre block +
  4 wedges + 4 corner wedges.
- **Match colours by measuring on screen in town, kind by kind** (abacus pilot): today's painted pictures read much
  darker and richer in the classroom light than plain parts in the same paint (walls 30-60% darker per channel),
  though outdoors they matched. Sample the same spots in same-camera shots of old and new, scale each part colour by
  old/new, measure again and solve once more (screen = a * colour^g per channel): two steps landed within ~5%.
- **Preview a new shape before uploading it:** `AssetService:CreateEditableMesh` + `CreateMeshPartAsync(Content.fromObject(em))`
  makes a working MeshPart in Studio Edit from vertices alone; Alan saw the whole cup tower before any upload.
- **Never run Blender's "Recalculate Outside" on a shape made of separate pieces** (cup shape: lip, wall and caps on
  their own vertices for hard edges): it turned the walls inside out and the first upload showed the cup's inside.
  Wind the faces outward yourself and check: re-import the FBX and count side faces whose normal points away from the
  axis.
- **A building can own pieces not named after it** (town rebuild step 0): the bell tower's clock faces and hands are
  `clock-face`/`clock-hour`/`clock-minute`, so swapping only `bell-tower/...` left the old faces 1 stud in front of
  the new ones and two sets of hands. `tools/art/town_swap.luau` takes such kinds in `ALSO`, and keeps names code
  looks up (`KEEP`: TowerClock turns parts named exactly `clock-hour`/`clock-minute`).
- **A part's top level with another part's top flickers** (abacus toy step on the plinth): lift one by 0.05-0.1.
- **Judge colours in town, not under the open sky**: the old roof read navy outdoors and bright blue in the
  classroom; darkening it to match outdoors made it wrong in town. Thin dark joints between parts read as dotted
  lines from far away: use fewer, taller bricks with a soft joint colour.
- **Helpers in parallel (overnight run, 2026-11-30):** five helper agents at once, one building each, share one Studio
  through a screenshot turn (an atomic `mkdir` lock); execute_luau runs side by side fine. ~300k tokens a building plus
  ~50k a review-fix round; 43 buildings in ~6 hours. Each helper gets its own compare spot, its own
  `TownPreview-<name>` model, and puts the town back to "old" before giving the turn back.
- **Studio stops drawing when Windows sleeps the display** (screenshots time out). A display-required hold did not
  bring it back once off; a one-pixel mouse nudge while a turn is held did. Alan: nudge only while a picture is taken,
  screen off otherwise. `screen_capture` wants a `capture_id` of letters, digits and underscores (hyphens timed out).
- **The town's brightness swings between turns** (same camera, 2x): compare old and new only from shots taken back
  to back in one turn, checking a neighbouring building reads the same in both.
- **SmoothPlastic mirrors the cream classroom on up-facing faces** (a blue step read lavender, a red tab salmon):
  `Enum.Material.Plastic` fixes it.
- **The kit's corrugated edge pictures read as a dark band from afar**: a white strip at Transparency 0.45 over pale
  card, or plain light kraft where even that reads dark.
- **Preview a MaterialVariant's colour picture without uploading** (cardboard look, 2026-11-30): a `Texture` per face
  with the local `rbxasset://` file, `StudsPerTileU/V` as the variant's and `Color3` = the part's colour multiplies
  exactly as the variant does (bumps can't be previewed). A Texture or Decal draws over glass set flush in the wall
  (the cereal box's panes vanished): judge glass on the uploaded material. Keep a new shared picture's average equal
  to the old one's (203 of 255) and every colour already matched in town stays matched (measured within 3%).
- **Metal that reads as metal** (binder rings, sharpener, 2026-11-30): a pale grey (200) on the shared metal looked
  like white plastic; Roblox's own `Metal` material in steel grey (160) shows a highlight along curves. On flat faces
  it reads satin, and `Reflectance` 0.3 made no visible change at the compare spot.
- **A kept MeshPart must not keep today's piece name**: `FlightService` repaints MeshParts by name from TownColours.
  Scripts that clone a kept piece from the town must read it from `ServerStorage.TownOld` after the swap.
- **Ray scans see collision hulls, not the look**: hollows (a cutter, a back dip) read filled; take those from the
  piece's vertices or pictures. Openings players fly through are proved with a ray grid, new vs old.

- **Rule tests in Edit, 2026-12-01:** `SkinFit.spec` never finishes in Edit (the run hangs and leaves the real folders renamed `FlyFightPaper_real`: rename them back by hand), so skip it there along with ProfileRuntime, RewardQueue, RoundRuntime, ProfilePersistence and ShopSave (Play only). Write the current suite's name to a workspace attribute before each `require` so a hang names itself. `tools/studio_push.py` wants the full path with `game.` and brackets for spec names: `game.ServerStorage.FlyFightPaperTests.unit["Playtime.spec"]`; it cannot create a new script (make the ModuleScript first). `Schema.integer` rejects negatives: a "never" day of -1 needs `x==-1 or integer(x)`.

## Play pictures of flying hints (first-match hints, 2026-12-03)
- **Teleporting a flying plane doesn't stick:** the server's movement check snaps it back to its last legal spot. Steer
  instead: the player attribute `DevAim` (a direction) or `DevAutopilot` "loop" (a clear loop above the town). Start the
  loop from its corner (-1000, 320, 650): the straight line from the desk to its first point hits a hanging tube.
- **Bots fold a test plane in seconds.** A Server-VM `Heartbeat` loop that keeps the human plane's Health and Lift at a
  set share (workspace attributes) holds it in the air and makes "low Lift" and "badly torn" on demand.
- **"No enemy seen for 10 s"** can be made on the test client only: set each on-screen enemy plane's `State` attribute
  to something else locally (with a wide cone, from `BindToRenderStep` at First), put it back when it leaves the view.
- **A Studio place can hold two copies of one script** after Rojo reconnects (FirstVisit, LaunchThrow on 2026-12-03),
  and Play may run the stale one. When Rojo has stopped syncing, `tools/studio_push.py` copies a file in; check for
  same-name siblings first and remove the extra copy.
- A hint's flight route through a fan counts as "done" and retires the hint for the session: toggle `DevTipsAgain`.

## Testing aim help with a pretend thumb (the one-plane hook, 2026-12-15)
- **Test letting go as hard as holding on, and in Play.** A chase test outside Studio passed both (switching planes in 1.8 s); in the
  game the same rules held the plane but let go only 2 times in 10. Its rings move smoothly; real ones jitter from frame to frame, and any rule that
  reads a direction from the tiny gap between nose and ring gets noise.
- **The controlled scene:** clone a flying bot's plane four times in the Client, anchor the roots, set `State` FLYING, and place them each frame
  220 studs ahead along your own plane's path with a weave; hold your plane's Health and Lift from the Server; fly a circle at height 370 (the
  ceiling fans are above it, towers below). `DevTouch` plus `DevStick` is the thumb.
- **A late pilot remembers a direction, not a spot on the screen:** the camera turns, so a 0.2 s old screen position is wrong by several degrees.

## Reading a running module from the MCP (aim watch, 2026-12-07)
- **`execute_luau` in the Server or Client VM has its own `require` cache:** `require(module)` there gives a fresh copy,
  not the one the game's scripts hold (`CombatService.active` read back nil mid-match). To read live state, have the
  module make a `BindableFunction` in ServerStorage in Studio only and `:Invoke()` it; return a list with string keys
  (a table mixing number and string keys doesn't cross a bindable cleanly).

## Filming a camera move in Play (the fold cam, 2026-12-03)
- **Studio's own recorder (`video_capture`) stops at 30 s and films about 10 frames a second** at 2177 x 824: fine
  for framing and timing, useless for smoothness. Time the moment inside the 30 s: hold the test plane's Health full
  (Server-VM loop on a workspace attribute), start recording when an enemy is within about 200 studs, then drop Health
  to 2; the fold comes in 5 to 20 s. A crash with nobody credited gives no fold cam: try again.
- **Tune a client module without restarting Play:** Studio's MCP runs in its own Lua VM (no `loadstring` there), so send
  the module's whole source as the command, wrapped in a function, with `script.Parent.` swapped for the PlayerScripts
  path; unbind the game's own render step of the same name first (`UnbindFromRenderStep`) and start the fresh copy.
  Each take then costs seconds. The last takes must still come from a fresh Play on the pushed files.
- **Camera numbers in plane lengths, not studs:** planes are 14 to 23 studs across and 16 to 24 long (`LaunchThrow.planeCopy`
  returns the size); a shot framed in studs crops the big skins. Check the widest moment (wings upright mid-roll)
  against the top strips.
- **A reviewer on stills catches framing, not motion.** Its useful finds here: wingtips under the top strips mid-roll,
  "Folded by" under 18 px, streamers reading as slabs on big planes, a leftover hint note over the shot.
- **Studio MCP mouse clicks cannot reach Roblox's top bar band** (2026-12-04): `user_mouse_input` works in the space under the
  bar, so a button docked in the top bar (the Menu strip, a sheet's X up there) cannot be tapped in a test; check its wiring
  in code and have Alan tap it. A phone button's `Hit` tap area takes the taps: its action must be the button's callback,
  not a separate `Activated` hookup (the phone Menu strip "just gave feedback").

## Planes where they are now (dead reckoning, 2026-12-04)
- **Roblox draws other players' and bots' planes late:** with the 4G network preset, 24 studs on average (worst 41)
  behind where the server had them; with no lag 0.18 s (weapons page). Server checks of anything that touches another
  plane disagree with screens by that much unless every side uses the same present-time pose (shared/PlaneSync).
- **Measure the gap on the client, not by eye:** record each frame where a plane is drawn (a BindToRenderStep at
  priority Last+1) and compare with the server's stamped samples at their own times. Reading `Root.Position` "before"
  our draw (priority -1) shows our last write, not Roblox's copy: unbind the drawing to measure the old way.
- **Moving another player's plane on a client breaks its velocity there:** once a client sets the CFrame of a plane it
  doesn't own, that plane's `AssemblyLinearVelocity` reads wrong on that client (sideways speed 0, often pointing the
  wrong way). The aim ring leads planes by it and was off (Alan 2026-12-04). Set the velocity and turn with the CFrame.
- **Compare a new pose with the drawn plane at the moment it was drawn**, not at the event's time: at 15 frames a second
  the plane moves 7 studs between frames, and easing that "gap" in pulled every plane back 3-4 studs.
- **Studio throttles an unfocused window** (about 15 frames a second, positions updating in bursts): readings taken
  then are wrong. Run `tools/keep_screen_awake.ps1` and measure in a Play Claude started.

## Building a menu piece from a concept (quick profile card, 2026-12-04)
- **A paper clip is two layers:** split the clip picture down the middle of its top bend; the half that would grip the
  back of the paper goes behind the back-most sheet (the card), the rest in front of the photo. Shown whole on top it
  holds nothing (Alan, three rounds). Change only the layering; keep its place and size unless asked.
- **A shadow baked under a thin wire doubles it:** no baked shadow on paper clips or other thin metal.
- **A fill bar is uncovered, not scaled:** the green crayon picture stays full size and a clipping frame shows its share;
  the black outline is its own layer on top (cream inside, fill, outline), so the green never shows over the line.
- **Names on cut paper:** a word "cut out" of paper is a thick, blocky, torn cream outline hugging the letters (gaps
  between letters filled), not a plate behind them; it must work for any name.
- **A reviewer brief never states the expected answer:** telling the reviewer "the clip should be behind the photo" made it
  pass a wrong clip. Give it the concept, the build and Alan's words; let it judge.
- **Match the concept's colour when Alan says "change the colour":** it means to the concept's, not a new pick.
- **Roblox sizes Kalam by its whole line:** a preview drawn with Kalam-Bold.ttf at size N needs TextSize N x 1.594 in the
  game ("Pilotkid" 207 wide at 100 vs 330). The first build came out a third too small.
- **Shorten a torn paper with two ImageRect crops, not a 9-slice:** a Slice with SliceCenter spanning the full width drew the
  profile card narrower (the photo and stats hung off it). Top crop down to a seam in plain paper, bottom crop from below.
- **"Make it 20% bigger" on the board = grow from the corner facing empty space** (down-right for the profile card); never
  move an approved neighbour (the paper plane) to make room.
- **A new client module into Studio without Rojo:** create the ModuleScript first (execute_luau), then
  `tools/studio_push.py`; it only sets Source on a path that exists. `src/first/UIAssets.luau` in Studio was stale this
  session (no `profile`): push it too when a new picture id is used.
- **`studio_push.py` on a name with a dot** (2026-12-07): the target is pasted into Luau as written, so a test spec is
  `'game.ServerStorage.FlyFightPaperTests.unit["RoundRuntime.spec"]'`.
- **Alan watches moments in Studio, not films** (2026-12-07, welcome chest: "we dont need the film just make it in the
  game and add a dev button"): a film has no sound (Studio films none; Open Cloud's asset delivery answered 403 for the
  Roblox library sounds) and stops short of what follows. Build it, give him a dev button that plays all of it, the
  prize or payoff included.

## Building a menu from cut pieces (the Mission Planner, 2026-12-04)
- **A hand-drawn piece is never given both a width and a height.** Squashing the days grid, a cream note, the X box
  and the Thu circle to fit a box made them look "stretched and stupid" (Alan). Scale by width only; to make a torn
  paper shorter, leave out a band across its middle and keep both torn edges (`cut_middle` in
  `.planning/missions/planner/preview.py`, the two-part `piece()` in `MissionsScreen`).
- **A Slice ImageLabel with ImageRectOffset drew the wrong rows of the sheet** (the profile bar came out as an empty
  bracket). Build a long bar from three labels instead: two ends at their own shape, the middle stretched.
- **Studio Edit can draw a screen without Play:** clone `StarterPlayerScripts.FlyFightPaper` into Workspace, require
  the screen from the clone with `StarterGui` as its PlayerGui and pretend data, `screen_capture`, then delete the
  clone, the screen and `StarterGui.SafeArea`. Edit's require cache keeps an old `UIAssets`: copy the fresh one's keys
  in (`for k, v in require(UIAssets:Clone()) do cached[k] = v end`). A shared rules spec runs the same way on a
  cloned `ReplicatedStorage.FlyFightPaper` with the spec's path rewritten. Looks still need Alan's Play.
- **A dimmer sized to the sheet shows as a dark box** (the chest note over the planner, 2026-12-04, Alan: "What is this
  black translucent square"): `PaperUI.screen`'s sheet is 1920 x 1080 and wide screens show past it. Dim the cover, or
  a frame three sheets big (HangarChests' `ChestCover`), or don't dim at all; a see-through button still catches taps.
- **"paper" means two things in rewards:** a mission reward's `paper` is Paper, a chest stock's `paper` is the Paper
  chest. A notice that read every chest key off a mission reward said "2,200 Paper chests" (RewardNotice keeps its own
  mission-chest list). Check the words on a render, not the code.
- **The Hangar can't be drawn in Edit** (it needs `LocalPlayer` from its first line); the main menu board, the planner,
  RewardNotice and notes can (clone + `StarterGui`, a `playerGui` stand-in where a module asks for one).
- **Torn pieces carry a few clear pixels round their paper:** placed "at" a margin line, they left a visible gap.
  Check the edge on a zoomed screenshot and close it there.

## The first match's end (first fold and "What next?", 2026-12-05)
- **The report card outlives the results time:** the tally help holds it on screen into the vote, so anything keyed
  to "card read" must not be set only inside RoundEnd's RESULTS branch (the held Gift Calendar and "What next?" never
  came). `CardRead` is now also set when the help is put away.
- **Studio's MCP video stops at 30 s:** start recording right before the moment (fold, card), not at join.
- **`ContentProvider:PreloadAsync` reports Failure in Studio for every asset**, live ones too: it can't tell whether a
  fresh upload has passed review. Look at it on screen instead.
- **Each new Studio Play run of mine needs Alan's go for that run:** a second run on the same go was refused by the
  auto-mode check.


## Unit tests in Edit and prices against other games (the skip price and pacing test, 2026-12-05)
- **Edit mode keeps old modules:** after `tools/studio_push.py` copies a script, a `require` in Edit still returns the
  copy loaded earlier. To run a spec in Edit on fresh code, parent a clone of the changed module in the original's place
  for the run (and put the original back), and clone the spec into its own folder (its `script.Parent` paths).
- **Luau passes every answer of a call only when it is last in the list:** `check(f(), 1, 2)` gets one value from `f`.
  Put the call last (`check(1, 2, f())`).
- **studio_push.py's target is a Luau expression:** start it with `game.` (`game.StarterPlayer...`).
- **Comparing earn rates needs both sides of the other game:** what an hour of play earns *and* what that currency costs
  in Robux. Daily-task rewards alone (Rivals' Keys) are not an earn rate; Alan's own Voxel Wars numbers were
  (`docs/research/VOXEL-WARS-SHOP-2026-12-05.md`).

## Halving the Paper earning (2026-12-05)
- **Earn rates keep three decimals:** `paper_per_point` 0.1815 made every Paper grant fail with `invalid_economy_rate`
  (the Paper maths works in thousandths). Round a halved rate to three places (0.182).
- **Prices hide in messages:** the refold price (120) and the jar's minimum (3,000) were typed into eight player
  messages; they now read `gameplay.service.full_refold_paper` and `paper_jar.min_break_paper`. Grep `src/` for the old
  number after any price change. The real refold price is `gameplay.json`'s; `economy.json`'s copy is unused.
- **Tests in Edit:** swapping in clones of `Generated`, `Shared`, the server folder and the tests folder for one run gives
  fresh requires for the whole suite; ProfilePersistence's ProfileStore case, ProfileRuntime, RewardQueue, RoundRuntime
  and ShopSave still can't load in Edit (`BindToClose can only be called on the server`): they need a Play run.

## Lines on tape and Studio links (2026-12-05)
- **The big names' outline smears small words:** `PaperUI.loud` on text that `TextScaled` shrinks to about 22 turns
  into a black smudge. Small text on light tape gets plain ink (`words` without `loud`); the paper is the contrast.
- **Words inside the visible paper:** the Weapons tape's words were boxed to the picture (698-1238 x 860-976) and the
  last line hung off the torn bottom edge on the Spitball Straw. Now the tape is 540 x 126 and the words' box 480 x 86
  inset inside it, scaling down to fit; checked on the three longest texts (design-theory skill, house rules).
- **One line on the parts tape holds about 37 letters at full size** (534 x 80 tape, 28 lettering). Two sentences
  wrap and shrink; cut the line rather than shrink it. `tapeLabel` keeps its own shape unless `ScaleType.Stretch`.
- **Look at the screen before showing it:** the skin buy row went to Alan with two loose lines because the Play check
  was waiting on a go; checking my own change in Play needs no go (Alan, 2026-12-05).
- **Studio tools gone mid-session (no Codex running):** `tools/studio_cli.py` still reaches Studio; a bash script of
  `user_mouse_input` clicks by `instance_path` plus `screen_capture ... out.png` drives a whole menu check.
- **`tools/studio_push.py` only works in Edit:** in Play it fails ("Edit datamodel is not available"), so stop Play,
  push, start again. Python edits of a CRLF file: normalise line endings before matching, or use the Edit tool.

## Product pictures for the buy box (2026-12-06)
- **Studio's `video_capture` stops at 30 s** even when it reports "completed": record at most three 8-second emotes per
  recording. Its MP4 lands in `%LOCALAPPDATA%\Roblox	mp-capture-storage\mcp\<id>\` and is never put in context, so
  pull frames with ffmpeg and look at one contact sheet.
- **The Emotes page's card stills and TV show the player's own avatar** (in Studio: Alan's). Never use them as a public
  picture; on the TV the kid is also too small to draw from. Emote pictures need a close-up of a plain avatar.
- **Plane parts as drawn pictures:** the paper-set renders (`assets/models/planes/paper-set/renders/<part>-blue.png`, a
  blue-team plane) are the reference; Codex drew five per sheet matching the approved weapon pictures in one try each,
  cut out with `scipy.ndimage.label` on the alpha. Codex reports a "dark halo" that is only its brown crayon outline.
- **Emote pictures from a plain avatar (2026-12-06):** in a muted Play, `require` the client's `WinnersCutscene` from the
  Studio link (its own copy, so its TV is yours), set `TV.source` to a model from a fresh `HumanoidDescription`
  (colours set, scaled as `TV.avatar` does), give `TV.play` a full-screen glass, and bind a render step after its
  camera (`Camera + 6`) that aims at the kid from the same spot with a narrower view: props stay right because the
  camera never moves. Menus only, so the mouse is never locked; Studio drew at 60 frames behind Alan's Chrome. Two
  emotes per 30 s recording; Codex then drew each chosen frame (`.planning/products/emotes/make_briefs.py`, ~23,000
  tokens a picture), all 14 in one try.
- **Concept art is the unlock picture, not the model reference** (Alan 2026-12-06, boosters): once a concept is picked,
  brief orthographic model sheets (concept-to-blender skill, "Briefing a new sheet"). Codex's first sheets (~27,000 tokens
  each) drew the front and back views 0.7-0.85x smaller, turned a propeller sideways in the top view, stacked side-by-side
  sticks in the end views and put fins under the middle like table legs: name each piece's direction in every view.
- **Judge a small detail at 110 px** (2026-12-06, the streak chain): a tear and cream tape on a yellow link vanished (1.1:1);
  cream tape on a dark red link (11:1) reads. Links in strict rainbow order can read as a pride symbol: mix the colours.
  Long thin diagonal pictures fill the circle poorly: fewer, fatter pieces.
- **Look-alike shop art needs a word in the buy box:** skin and trail chests differ by a small sticker, and three Paper
  packs share one stack picture. A charcoal house plate ("Skin", "Trail", the amount, "2x") fixed it (independent review).

## Making the shop's products on Roblox (2026-12-06)
- **Use the `ROBLOX_API` key, not Studio's Open Cloud link:** the key needed `developer-product` read and write (Alan added
  them 2026-12-06; `game-pass` was already on). Studio's `open_cloud_invoke` can list products but refuses to upload a
  picture from the project folder (only folders approved in Assistant Settings), and 350 calls through it would cost
  far more than one script (`tools/make_products.py`).
- **Products and passes can't be deleted**, so make them off sale and look for the name first; names must be unique
  in a game (Roblox's `DuplicateProductName`), hence "(Skin)" / "(Trail)" on chests and "Skin" / "Trail" on looks.
- **An off-sale product shows no price to the game:** `GetProductInfoAsync` gives its name and picture but no
  `PriceInRobux`; Open Cloud's creator read still shows the default price. The shop's per-player price can only be
  seen once a product is on sale.
- **Roblox's text filter hides a product name it dislikes** (2026-12-06): "Skeet Shoot Emote" came back as
  "#################" (the product is made anyway; `make_products.py` stops on the read-back, so save its id by hand).
  Rename with `PATCH .../developer-products/<id>` as multipart (`files={"name": (None, ...)}`; plain form data gets 415).
- **Two lanes writing `config/commerce.json` at once** (2026-12-06): `generate_config.py` rewrites every generated module,
  so restore the other lane's generated files, and commit only your rows by staging a scripted copy of HEAD plus your
  edits (`git hash-object -w` + `git update-index --cacheinfo`); `git add -p` can't run here.
- **A Codex edit can drop what it was told to keep:** Nap's redraw lost its sleep Z's. Name the key pieces to keep in an
  edit brief, and look at every edit beside its earlier version.
- **`studio_push.py` and a dotted script name:** pass `unit["Commerce.spec"]`, not `unit.Commerce.spec`.
- **A new product picture sits "InReview"** for a while: the product thumbnails list is empty until then; the picture
  asset's own thumbnail (`thumbnails.roblox.com/v1/assets`) shows the state.

## Codex pictures and Tripo models for the lab (2026-12-06)
- **One style picture copies its details onto everything:** 18 Codex briefs that all attached the same lit cardboard
  beaker tower and said "cut-out lit windows" came back with the same window and door on every piece (684,000 tokens
  thrown away). Attach the town's approved picture as the look only, give each piece its own idea and its own details
  in words, and test 3 fronts before drawing the rest (`.planning/second-map/views/run_views.py --front-only`).
- **Front first, then the back drawn from that front, one Codex job each** (Alan's method): all 15 pairs agreed in size
  and mirrored sides (left fin on the front = right fin on the back). About 5,000-34,000 Codex tokens a picture.
- **A gun's or add-on's spot comes from Alan's words, not from a builder's preview page (2026-12-09):** the Dragon's
  hatchlings were first placed where Codex's approved page drew them (a row by the tail; its notes called the
  formation "a Blender preview only"). Alan had said "under the wing"; he corrected it on first sight. Before placing,
  find his sentence about where it goes; if there is none, ask.
- **For a still of a shot effect, stage it at the desk (2026-12-09):** autopilot flights crash or cool the gun just as
  the picture is taken. At the desk, `require` the effect's module from the client `execute_luau`, hold a few shots
  frozen along the gun's line each frame, bind a camera after the game's, then capture. Close any open menu first.
- **Uploads from Claude's shell work with the antivirus certificate (2026-12-09):** Python's `requests` failed on
  `apis.roblox.com` with "certificate verify failed" because Norton inspects secure traffic with its own root
  certificate, which Windows trusts and Python's bundle lacks (curl worked). Join `certifi`'s bundle and
  `C:/ProgramData/Norton/Antivirus/wscert.pem` into one file in the scratchpad and run the upload with
  `REQUESTS_CA_BUNDLE` pointing at it. Checking stays on; never turn verification off.
- **Search the Creator Store without Studio:** `apis.roblox.com/toolbox-service/v2/assets:search` (no key) gives price,
  script count and triangles; `thumbnails.roblox.com/v1/assets` gives pictures for a contact sheet to judge by eye.
- **Tripo Studio runs at most 10 models at once;** an eleventh opens an "Upgrade your plan" pop-up and is not charged.
  The Export panel only opens once the model has loaded (wait ~7 s after opening it); type the file name in the panel
  so the download is named. Tripo makes no see-through plastic (clear tubes come out solid) and fills holes it cannot
  see from the front and back (the cage's tube hole became a shallow dish).
- **Blender in the background resolves a relative output path against `C:\`:** pass absolute paths to `blender -b -P`.

## Notifications and free rewards on Roblox (2026-12-07)
- **A game server sends an experience notification with no API key:** `OpenCloudService:InvokeAsync("v2", "userNotification", {user = id, userNotification = {payload = {messageId, type = "MOMENT", parameters = {name = {stringValue}}, analyticsData = {category}}}})` returns `{StatusCode, Body}`; retry while it errors "Open Cloud not loaded.". That is all Roblox's own "Open Cloud" package (asset 16584168800) does; we call it directly (`src/server/ComebackNotes.luau`).
- **Roblox never tells a game whether the player said yes to its notification box:** `PromptOptIn` returns nothing, `OptInPromptClosed` carries nothing. Whether `CanPromptOptInAsync` counts the 30-day pause is undocumented, so the live game records it after each box (`NotifyBox` telemetry). Alan: no reward for the box unless a yes can be told.
- **Group joins can be checked:** `GroupService:PromptJoinAsync` returns the status and the server checks `IsInGroupAsync`. Likes can't be asked or checked; Roblox's favorite box is for avatar items only.
- **Sounds don't play in Edit** (`PlaybackLoudness` stays 0): measure a sound's loud part in Play with a muted `SoundGroup`.
- **A Sound given a new SoundId loads again before it plays (2026-12-10).** `IsLoaded` goes false, the sound starts late, and a stop timed from the call cuts it to a click: heard as weapons that sometimes make no sound. Reuse a Sound only for the recording it last played, and time its length from `Loaded`. When Alan says a sound is quiet or missing, count loud frames per play before touching any volume.
- **Group membership is cached per server session** (2026-12-07): `Player:IsInGroupAsync` keeps its first answer on the
  server for the whole visit (Roblox clears it only on the client that showed `PromptJoinAsync`), so a player who joins
  mid-visit reads "not a member" and the join reward never came (tested on a real phone). Ask `GroupService:GetGroupsAsync(userId)`
  when the cached answer is "no". Studio can't test a join (the owner is always a member): test live on another account.
- **A reward given outside a match must still be sent** (2026-12-07): `RoundRuntime`'s reward queue was only stepped
  from `earnings()`, which needs a running round, so the group chest (given at the main menu) sat unsent and Alan's
  sister got nothing. It is now stepped every server step. Check that any new reward path is delivered with no match
  running: in Studio, read the profile at the main menu after it should have arrived.
- **Check which way a bone turns from a level view before filming it** (2026-12-09, the Dragon's wing flap): a Blender
  bone lying along the wing has its own axes, and "turn about z" swept the wings fore and aft instead of up and down.
  Seen from the chase camera's height a sweep and a flap look alike, so two films went to Alan wrong and a reviewer
  passed the first. Turn about the world axis you mean (the chord), converted into the bone's frame, and look at one
  up frame and one down frame from straight behind, level, before anything is shown.
- **Anything drawn where a shot starts must start at the gun and move with the plane (2026-12-09).** The plane flies
  about 2 studs a frame and a pellet 25. A tracer streak given its full 24 studs on the first frame reached back
  through the plane; a pooled picture parented before its first CFrame showed for a frame where it was last used; a
  particle left standing was behind the plane a tenth of a second later. Measure it, do not eyeball it: a render-step
  probe that counts frames with any `ShotVisual` (or its `StreakEnd`) behind the plane's Root found 36 in 237 before
  and 0 after. Roblox also drops every particle an emitter is asked for in a frame at the emitter's last spot of that
  frame, so a fast shot's trail needs a pool of emitters, each used once a frame.
- **Getting a lane's work into the First Fold place when it has not arrived by itself (2026-12-09).** The main place
  had every script current except the nine this lane had changed over two sessions, plus the two `SkinLooks/<id>/Gun`
  looks: check it before telling Alan work is "in the game" (list each script's byte count in Studio, compare with the
  repo, line ends as LF). The quick local fetch used on the test copy is refused there ("not in the Assistant HTTP
  allowlist": leave that setting alone); `tools/studio_push.py` copies one script at a time (make a new module first;
  push an LF copy). Ask Alan to click Connect in the Rojo plugin first: one click of his beats nine pushes, and he
  said so. He may be in Play there: ask before stopping it, and say "leave it in Edit until I say saved". After the
  copy, six tests failed there that pass in the test copy (the Legendaries' and the Ninja's precise hit hulls, and
  CombatRules' wing-corner shot): none is a file this lane touched; not looked into.
- **A themed shot at flight speed (2026-12-09, the Crane's petals).** A shot crosses the screen in a few frames, so
  its own shape cannot be followed by eye: what reads is the line of specks it sheds. Tiny unlit specks vanish; big lit
  white ones read as "snowballs" (Alan); slivers a third of a stud long in the skin's own colours read. Give every beat
  the skin's colours, the muzzle flash included: a neon ball reads as "a burst of energy" on any skin.
- **Checking a shot on film (2026-12-09).** `video_capture` starts seconds before the plane flies: cut a strip at two
  frames a second first, find the frames where the ammo bar drops, then cut the close frames from there. Frames from
  after the firing stopped look like "nothing is drawn".
- **Size steps under a fifth cannot be seen (2026-12-09).** The Crane's flower at 0.7, 0.85 and 1 by weapon weight:
  "it doesn't make the flower bigger". 0.5, 0.75 and 1 was a yes. Measure the parts before guessing at a bug: the sizes
  were changing all along.
- **The FlightTest copy after a full Rojo sync (2026-12-09).** Hand-pushed scripts fall behind as soon as another lane
  adds a skin: ask Alan for Stop and Rojo's Connect in that window instead (one sync brings code, generated config and
  the made-ahead looks). An unpublished copy has no data stores: a script that asks for one as it loads stops every
  script that requires it (`LoadLog.luau` stopped the whole match server; it now skips recording there). Claude's
  Stop and Play of that copy can be refused by the app's permission check: then each restart is Alan's click.
- **A themed shot's look can be checked with no match running (2026-12-09).** In Play's Client, require the player's
  own `FireShot` and call `new`, `place` along a slow path in front of the camera, `release` and `smoke`: every beat
  draws, slowed down enough to see. It proves the look, not the speed: in flight only the shed specks' line reads.
- **Before moving the camera or hiding screens in a shared Play, read the plane's `State` (2026-12-09).** Alan pressed
  Launch while Claude was setting up a close-up; `FLYING` with no `DevFire` set means he is at the controls: film
  passively (`video_capture`) and touch nothing.
- **Launching by remote call leaves the test screen out of step (2026-12-09, the UFO's ray gun).** Firing
  `FlightAction` "launch" from `execute_luau` put the plane in the air on the server while this client still showed
  it on the desk: no shots drew and `DevFire` did nothing. The Launch button runs the client's own throw first
  (`Bootstrap.client.luau`). For a firing check, press Launch through the client's path or let Alan fly; a themed
  shot's look can still be forced onto the bots with `DevShot`.
  **How (same night):** the Studio tools can press keys and click buttons in Play (`user_keyboard_input`,
  `user_mouse_input`): close the pop-ups by their buttons, click Play, press Return on the desk, then `DevAutopilot`
  "loop" and `DevFire`. To see a shot as Alan does but larger, set the player's `DevCamera` behind the plane each
  frame and bind the camera's FieldOfView to about 22 one step after DevTools' own bind. Close cameras on the UFO's
  guns ended inside its hull five times (the guns sit in the hollow of its front edge): not worth the calls.
- **A test pilot that aims must point from the camera, not from the plane (2026-12-22).** `FlightController.state.aimOverride` gives the aim circle's
  direction, and the circle is drawn from the camera above and behind: a direction worked out from the plane keeps the nose about 5 degrees off, and three
  Plays fired 4 shots. With `(goal - camera position).Unit` the same pilot fired 360 and hit with 168.
- **"Can't reach" means the furthest the shot can really go, and a sum that finds an aim point must also say when there is none (2026-12-22).** The aim mark was
  first cut off where the pellet stops flying true (341 studs), and Alan missed a circle on planes he could hit (it reaches about 750). Solving the whole arc then gave a
  random point just past the furthest distance; only a test that flew the shot at every distance showed it.
- **A themed gun's shot that reads as "paper" (2026-12-09, the UFO).** Thin dashes half a stud wide vanish at flight
  speed, and the player's own muzzle flash (`CombatEffects.luau`, `shoot`) is a pale orange block at the plane's real
  gun spot for every skin: with a themed gun it shows away from the gun. Check both from Alan's seat before calling
  a themed shot done.
- **Check the other lanes right before an upload (2026-12-09).** Claude uploaded its own copy of the Pixel Invader
  minutes after another lane had put the skin in the game: `git log --oneline -5` and the skin's entry in
  `config/skin-shapes.json` first. Uploads from Claude's shell need
  `REQUESTS_CA_BUNDLE=C:/ProgramData/Norton/Antivirus/wscert.pem` (the antivirus re-signs web traffic; checking stays on).
- **Seeing a themed shot without a dogfight (2026-12-10, shard and wisp).** In the Client VM require `FireShot` and
  call `new`, `place` and `smoke` from a `RenderStepped` loop at points in front of the camera: still and close for
  its shape, then moving away at 1,500 studs a second (a pellet's speed) for what a pilot sees. At that speed only the
  path marks show, so judge their colour there. The test plane crashes seconds after Return unless `DevAutopilot` is
  set to nil and then "loop" straight away; the autopilot drives `DevFire` itself.
- **Particles at full glow go white over the town (2026-12-10).** Cyan and green specks with `LightEmission` 1 read
  as white and pale yellow against the warm room; 0.25 kept their colour. A pale neon ball does the same: use the
  theme's mid colour for a flash's middle.
- **The Studio tools seem to get their own copy of a client module (2026-12-10).** `MythicalMotion.fired(plane, 1)`
  called from `execute_luau` changed nothing on the plane (its glow stayed at rest), while real fire did: a module
  that keeps state in a local table is tested by the game's own event (`DevFire`), not by calling it from the tool.
  Modules with no kept state (`FireShot`) can be driven from the tool.
- **The hangar window draws less than a flight (2026-12-11).** The Customize page shows trails in a ViewportFrame: no BillboardGuis, particles, glow or lights. A trail whose flight look is made of those (Shard Dust mist and glitter, the glow round Spirit Wake) shows as a stub or a grey smudge there unless it has its own hangar drawing: thin parts with the picture on the front turned to the window camera (`effect.previewEye`), lit Neon parts for white glints. White glitter cannot read on the pale page without a saturated body behind it. Approving a trail in flight is not approving its hangar picture: look at both. Tune it live with `.planning/skins/trails/mythical-review/live/hot_hangar.py`.
- **A film of a moving piece without a Play run (2026-12-11, the Noob Blade's rider).** Give the motion module one
  function that places every part for a given time (`NoobRider.show(rider, blend, t)`), build the piece in Edit from a
  fresh clone of the module, then step the time and take one `screen_capture` a frame through a single Studio MCP
  connection (so no picture passes through the chat) and join them with ffmpeg at the same frame rate. 196 frames took
  about 4 minutes. It shows the real code's motion frame by frame; it is not a check of real speed or of flight.
  Scripts: `.planning/secret-skins/build/noob_look.lua`, `noob_shoot.py`. The screen must be awake (`tools/keep_screen_awake.ps1`).
- **`git status --short | grep -v '^??' && next` skips `next` when nothing is modified (2026-12-11).** grep exits 1 on no
  match, so the chained edit never ran and nothing said so. Never put a filter that may print nothing in front of `&&`.
- **A loose copy of a plane must keep the meshes inside its parts (2026-12-11, the Noob Blade).** The launch throw, the fold and the desk photo each clone the plane's parts and strip their children; a `SpecialMesh` went with them, so the noob's round head was a block and the old tool guns were 0.2-stud cubes. Keep `DataModelMesh` children in any such copy.
- **Old Roblox sounds and items still load, checked first (2026-12-11).** Most `rbxasset://sounds/*.wav` from the 2008 tools still ship; the Slingshot's is `Rubber band sling shot.mp3` now. Probe a `Sound`'s `IsLoaded` and `TimeLength` before using one. Roblox-made hats and gear load in Edit with `InsertService:LoadAsset(id)`; use the handle's mesh and picture ids, destroy the scripts unread-run.
- **Before telling Alan "no asset exists", search free community 3D models by the plain word (2026-12-11, Tix).** Claude searched pictures and Roblox's own account and said there was no Tix; Alan typed "tix" in the Creator Store's 3D Assets and found ticket models at once (`toolbox-service/v2/assets:search?searchCategoryType=Model`).
- **Checking a drawn shot from the Studio tool (2026-12-11).** The tool's own copy of `FireShot` makes a second `FireShots` folder: scan every folder of that name. Dev menu rows are all named `TextButton`: click them by `AbsolutePosition + AbsoluteSize / 2` with no inset added (adding the 58-pixel inset hit the row below).
- **A trail's recognisable pieces must ride along behind the plane (2026-12-12, the Noob Blade).** A piece left where it was dropped is behind the chase camera in a fifth of a second (the plane does 105 studs a second): fine for sparks, unreadable for a ticket or a hard hat. Give the row `travel` (it follows the recorded flight path, as the Pirate's coins do); a trail with no drawn effect of its own gets `"effect": "path"`, which only records the path. `swirl` (turns a second) circles such a piece round the path. A piece with a word on it must not spin in its own plane: upside down it reads as another word ("XIT").
- **Filming for Alan from Studio (2026-12-12).** `video_capture` gives a 2176x800 file of about 2 MB a second: shrink it with ffmpeg (`scale=1632:-2,fps=30`, `-crf 24`, no sound) before sending. The clip starts seconds before the script that runs the action: find the moment on a one-frame-a-second sheet before cutting. Studio draws 15 frames a second while another window is in front (measure `RenderStepped` first) and nothing when the screen sleeps. On a fold the game's own camera leaves the folded plane after about a second: to show a fold's pieces, hold a camera on them from a client script.
- **A Python patch in a bash heredoc writes nothing if any one replacement fails (2026-12-12).** The command after `&&` still ran on the old file and looked like a success. Patch scripts go through the Write tool, or the Edit tool edits the file directly.
- **Small props as plain parts in an `.rbxmx` (2026-12-12, the time capsule).** A Python list of parts written out as XML (`.planning/secret-skins/capsule/build_box.py`) gives a model Rojo can sync with no Blender and no upload; a `SpecialMesh` child with an `rbxasset://fonts/*.mesh` id carries a real old Roblox shape (the Linked Sword). The same list written as Luau makes the preview. Judge its size and place from the game's own camera in Play, not from Edit: the desk view is 24 studs behind the plane and the plane is drawn 2.26 times its flying size there.
- **Roblox badges can be made through the API, and "legacy" is only the name (2026-12-12).** The Creator Dashboard guide shows only the dashboard, and Claude told Alan "you make it"; the Cloud reference (`docs/cloud/reference/features/badges.md`) has `POST /legacy-badges/v1/universes/{id}/badges` (multipart: name, description, `files`, `expectedCost=0` so a fee fails instead of charging, `isActive`). Before saying "only the dashboard can", read the feature page under `docs/cloud/llms.txt`. The key needs the badge API added in the dashboard; a 403 "Scope not authorized" means it is missing. `.env` lines are written `NAME = value` with spaces: a `grep '^NAME='` finds nothing.
- **A progress display must show on the page as it rests, not behind a tap (2026-12-12, the Secret page).** The goals sheet only appeared after tapping the "???" card, so after "All goals done" Alan saw no change. Put the count on the resting piece (the card), and check it by pressing the Dev button and looking at the page without touching it.
- **After Studio is closed and reopened, Rojo serve may be gone (2026-12-12).** The place kept the earlier code, so a quick look said "synced"; the newest edit never arrived. Before a Play check: `curl http://127.0.0.1:34872/api/rojo` answers, and the script in Edit contains the newest edit. Then Alan clicks Connect.
- **Phone checks in Play: click first, then switch to the phone (2026-12-12).** With the device simulator on, the Studio tool's mouse clicks do not land (the game takes touches only), so walk to the screen at the PC size, then `SetDeviceAsync` from the Client; set `SetScalingModeAsync(ActualResolution)` or the capture comes back shrunk, and put the mode back after. A piece that reads `PaperUI.isPhone()` once when it is made (the goal note, the desk's box) needs the ReplicatedStorage attribute `DevPhone` set before it is made. Rojo's Connect and Accept can be clicked through the tool (`plugin_gui_id` of the Rojo widget), no mouse taken.
- **Nothing in a pop-up scrolls, and a phone's smallest writing is the skins' names (Alan 2026-12-12, on his phone).** The welcome scrolled to its button on a phone and the goals sheet's writing was 7 px. A pop-up fits the screen whole; when a paper cannot be read at its place, write less on it and grow it (move its neighbours), measured in pixels against the skin cards' names (14 px on an iPhone size).

## Checking screens and sounds without Alan's mouse (2026-12-12)
- **A screen's own code runs when its cover is shown from the Studio tool.** Setting `PlayerGui.<Screen>.Cover.Visible = true` from the Client datamodel fires the screen's own `Visible` handler (the Emotes page switched its TV on); the player attribute `DevScreen` ("playtime", "gift", "missions", "chests", "hangar:customize") opens a page through `Menu.show`. No click needed.
- **The main menu's `DevScreen` name is "home".** An unknown name ("main") hides every menu and shows the bare town.
- **A fetched picture is not a ready picture (2026-12-12, measured in Play).** `PreloadAsync` on a label nothing draws
  leaves the picture needing about 0.3 s the first time it is drawn (cold 17-19 frames, drawn once before 2 frames,
  also 2 s after the first label was destroyed). So loading ahead means drawing ahead: small and 99% see-through is
  enough on a PC (`PaperUI.warm`). On a phone a picture is fetched only as sharp as it is drawn, so expect soft, then
  sharp, there.
- **`IsLoaded` is per label, and only once it is drawn.** A new label says false for a frame or two even when its
  picture is ready, and stays false while hidden, scaled to 0 (the Treasure Map's pop-in pieces) or scrolled out of
  view (117 shop labels). Never use it to decide "this screen is still loading": that held every open back half a
  second. Count pictures by id instead (`PaperUI.arrived`).
- **"Asset content representation is being generated"** in the output names pictures Roblox is still preparing; they
  load slowly however they were asked for (2026-12-12: the settings Back strip, a chest picture).
- **At the desk, the note and LAUNCH cover everything below the plane's wings (2026-12-12, the refold sheet).** The
  camera sits 8 up and 24 behind the plane. A flat thing at the plane's belly shows its far third; on the hangar
  floor, a sliver. Alan saw it as "clipping into the hangar". Lay a desk effect at about +1 in the plane's own frame
  and look at it with the desk menu on, never with it hidden.
- **Rays pass through the desk hangar** (`CanQuery` off): a ray down from the plane lands on the desk. The hangar's
  floor top is 0.4 to 0.5 above the desk, and a plain plane's belly hangs 1.4 above that floor. Found with coloured
  strips at stepped heights and one screenshot.
- **A look change in the Hangar reaches the real plane on the click, before Save & fly**, while the menu covers the
  desk. Anything the desk shows about a change waits for the shared folder's `OverlayOpen` to clear, and keeps its
  own copy of the plane as it stood (a swapped plane's model is gone by then).
- **Before the first launch, picking a class or saving a build swaps the plane at once** (a new model, no refold),
  so a scripted "refold" test at a fresh desk tests nothing. Set the plane's `ServiceBusy` and `Service` on the Server
  datamodel, or use Dev > Room > "Refold show".
- **Motion checks without Alan's eyes:** `video_capture` round the action, then
  `ffmpeg -i x.mp4 -vf "fps=5,crop=...,scale=560:-1,tile=4x4" -frames:v 1 strip.jpg` gives one picture of the frames.
- **A stand-in plane sets the client's own plane.** A bare `Model` named with the player's UserId, parented to `workspace.Planes` from the Client datamodel, becomes `plane` in `Bootstrap` (it waits for a `Root` that never comes, harmlessly); with `State` and the player's `InMatch` set locally, code that reads the plane's state can be proven at the main menu (the folded muffle).
- **Did a sound play? Look for its player.** `Audio.play` keeps a pooled `Sound` with the recording's id in `SoundService` after it has played, so a `Sound` with that `SoundId` there is proof, even muted and after it ended.
- **While Alan's own Play runs** the Edit datamodel is closed to the tool and a Play of mine would end his: measure in his Play only through a `SoundGroup` of my own at `Volume = 0`, change nothing he can see or hear, and say plainly which changes have not been run. New code loads on his next Play, not the one running.
- **A read-only search agent over 25 screens cost about 296,000 tokens** (the greyed-buttons audit). Name the cost before sending one; a narrower list of files would have done.

## A stand-in picture in Studio's own folder does not last (2026-12-12)
- **`rbxasset://textures/<ours>/...` is a file inside Studio's install folder.** A Studio update replaces that folder, and
  the published game never had the file: the chest prize lost its cream sheet and the welcome chest its banner, and
  Alan found it ("it's just free spinning"). Use it for a same-day preview only; when the piece is approved, ask for the
  upload go in the same sitting and put the id in `UIAssets`. `grep -rn "rbxasset://textures" src/first` should list
  none of ours before a publish.
- **Uploads from the new PC need no certificate setting** (the Norton file is not there).
- **Clicking a phone-size screen from the Studio tool (2026-12-12).** With the Device Simulator on (iPhone 17 Pro, set in
  Edit before Play), `user_mouse_input` arrives as a touch, and its x/y are not the screen's: send a button's
  `AbsolutePosition + AbsoluteSize / 2 + (62, 20)` (the notch and the top bar); `instance_path` lands about 40 px high.
  A probe on `UserInputService.InputBegan` in the Client datamodel shows where each click really landed.
- **The phone HUD can be proven at the main menu** with the stand-in plane above: give it `State = "FLYING"`, `Mounts`,
  `PrimaryHasHeat`, `PrimaryCooling`, `MountReady2`, `BoostMax`, `Boost`, and the real `FlightHUD` and `TouchControls`
  draw from it. Read the console after: a nil plane error there was mine and showed nowhere else.
- **Do not change a server sentence to make it "new"** (a space on the end broke 15 tests that check the exact words).
  A screen that waits for an answer watches `MenuAnswer` (a count, then the words; `HangarService:message`).
- **A shape nobody has drawn yet shows late (2026-12-13, the refold's pop).** A pattern skin swaps each piece for a
  new mesh (`PlaneLooks.dressPart`, `CreateMeshPartAsync`). The real plane was hidden when the skin went on, so the
  first thing to draw those meshes was the refold's copy: it showed three to nine frames late and half at a time.
  The second pattern skin (same meshes) was fine. Fix: put the copy in the workspace early, tiny and behind
  something, and move it in when wanted. Hidden (`LocalTransparencyModifier` 1) does not count as drawn.
- **Check a test object is where the camera is before reading the film.** Three side-by-side probes at
  `plane.Root.CFrame` showed nothing: the desk's safe time had run out and the plane's root was at the far end of
  the runway. `Camera:WorldToViewportPoint` on the probe first.
- **A thing that grows about its own middle at the desk is behind the note.** The small plane has to stand at the
  sheet's height (the refold's `RAISED`) to be seen at all.
- **Flat triangles are two WedgeParts** split at the foot of the triangle's height (`RefoldShow` `tri`): enough to
  fold paper along any crease without a mesh or an upload.
- **A game script cannot read which picture a SurfaceAppearance wears** ("The current thread cannot read 'ColorMap'
  (lacking capability Plugin)", Play 2026-12-13). In Edit the same line works. Its `Color` can be read. Take
  picture ids from the config modules (`Generated.Looks` `picture`, `Generated.SkinShapes` `pictures.color`).
- **One picture over many flat pieces, wedges included (the refold's printed sheet).** Give every piece a Decal on
  its up-facing flat side (a Part's Top; a WedgePart's Right or Left, whichever X side points up) with
  `UVScale` = the side's width and height over the sheet's length, `UVOffset` = the piece's middle on the picture
  minus half the scale, `Rotation` = minus the angle of the side's across direction on the sheet (a Part's -X, a
  wedge's -Z on its Right side and +Z on its Left). Right first time, checked from above in Edit.
- **A Decal still shows on a part with Transparency 1**: hide the Decal too. And a picture first asked for when its
  sheet appears comes late (the sheet grew blank, then printed): `ContentProvider:PreloadAsync` on the Decal as soon
  as it is known, keep the thing drawn as a speck meanwhile, and wait for it.

## Shop pieces, dev buttons and uploads (2026-12-13)
- **`catalog.weapons` (and the other `Catalog` indexes) are not keyed by id:** iterate the values and use `w.id`. A dev
  button that used the key as the id stopped with "attempt to index nil with 'min_level'" and did nothing at all; the
  error shows only in the Play session's output, so read `get_console_output` before guessing.
- **`tools/ui_pieces.py <screen> --upload` uploads EVERY piece in that folder without an `uploads/` record**, not only the
  new one (the shop folder holds an unapproved `icon-streak-chain`). To upload only approved pieces, run
  `tools/upload_texture.py <ready png> --creator 52064999 --name "FlyFightPaper <screen> <piece>" --output <record>` per
  piece. Its plain prepare step also rewrites some already-uploaded `ready/` PNGs: `git checkout` them back.
- **The Shop redraws only when the profile arrives** (a key of profile values): to see a change while it is open, fire
  `RoundAction` "profile". A spinning `Art.rays` stretched wide sweeps over the next card; use "twist" (flicker in place).
- **A piece from a concept is built from its layers even when small** (Alan, the chest badge): Codex draws each paper
  layer alone on a see-through sheet; the game lays each on the one under it with its own soft shadow.
- **A `ScreenGui` made with `Instance.new` uses Global layering** (2026-12-13, the fold cam's buy card): giving one card
  a higher `ZIndex` to stand over its neighbours drew its paper over its own words, picture and button. Set
  `ZIndexBehavior = Sibling` on the screen (children always draw on their parent, siblings by `ZIndex`).
- **A strip wider than its picture's shape looks stretched and blurry even with 9-slice ends** (same day, Alan: "awful"):
  every green strip file is about 4 to 1; keep that shape, or get a wider picture drawn and uploaded.
- **Timing over the Studio link is seconds, not frames:** each `execute_luau` / input call takes a second or more, so "the
  desk came early" after a scripted tap was only the usual 10 s fold cam ending. Log the server's remote events
  (`OnServerEvent` from the Server VM) before calling something a bug.
- **`PaperUI.keepShape` distorts a strip packed in a UI sheet** (2026-12-13, the fold cam's small Buy now): the
  main-menu strips live on sheets (`UISheets`, an `ImageRectOffset`), and the 9-slice came out with the pins
  stretched into tall ovals and a flat-cut top. Draw a sheet strip at its own picture's shape (yellow 539 x 140, green
  499 x 125) and size the words to fit; the pins sit only in the top corners, so words may use about 84% of the width.
- **Scripted clicks can't hit a 10-second screen:** `user_mouse_input` clicks land seconds late and
  `VirtualInputManager` needs RobloxScript. Hovering works (a `moveTo` jiggle every second fires `MouseEnter`), and so
  does starting the click sequence before the screen appears when something holds it open.
- **The shop is live (config/commerce.json), so a Robux button in Studio opens Roblox's test purchase box, not the
  practice buy.** `screen_capture` does not show that box and its buttons are not readable from the MCP, so I cannot
  press Cancel: Alan checks anything that needs the box closed.
- **`git add <path>` after `git rm <path>` fails the WHOLE add** (pathspec did not match): the next commit then holds
  only the deletion. Leave removed files out of the later `git add` list.
- **Measuring phone writing (2026-12-14).** Size in points = `TextSize` x every `UIScale` above the label; for a
  `TextScaled` label read `TextBounds.Y` instead (its `TextSize` is ignored). The first phone check used `TextSize` only
  and missed the desk's loadout names at 6 points. Device Simulator: set `SetScalingModeAsync(ActualResolution)` from
  the Client or the capture comes back 627 wide; put it back to `ScaleToPhysicalSize` after.
- **Kalam's bold weight steps down under TextSize 40 (`PaperUI.crayon`'s heavy stroke: 0.03 at 40+, 0.018 below).**
  A loud word that `fitWords` shrinks under 40 draws lighter than its neighbours (Emotes' "Camera Flick" on a phone):
  give a row of names one size, the longest's.
- **Two `TextSize` listeners on one `UIStroke`:** `PaperUI.ink` already makes its stroke follow `TextSize` (thin); a
  screen that sets its own thickness on the same signal loses the race (the Gift Calendar's white words lost their
  dark edge on a phone). Set yours in `task.defer`.
- **Studio's pane at 2177x812: the Emotes page's X sits under Roblox's top bar** (centre y -2), so the tool's clicks
  can't reach it; leave that page by stopping Play.
- **A paper screen's drawn background and its sheet scale differently on a phone (2026-12-14).** `PaperUI.screen` fills
  the screen with the backdrop (scale = the larger of width/1920 and height/1080, cropped from the bottom on phones) but
  fits the sheet inside the safe area (the smaller): on a 20:9 phone the backdrop is ~1.3x the sheet, so pieces placed
  on the sheet miss the paper drawn in the backdrop. Pieces that must sit on drawn paper go in the backdrop's own
  coordinates (Settings' booklet: `cover.Backdrop`).
- **The masking tape label (`ingame.tapeLabel`, 984 x 134) keeps its shape, so its width sets its height** (214 wide =
  29 tall). Words can use a box taller than the tape: Kalam's letters are ~55% of the line, so a 44 line fits a 29 tape.
- **Studio tool scripts can't call the game's modules:** `require` from `execute_luau` in the Client returns a separate
  copy (`MenuController.show` is nil there). Reach screens by clicks (`user_mouse_input` with `instance_path`; plain
  x/y are viewport points, while `AbsolutePosition` in a safe-inset ScreenGui starts below the top bar).
- **Concept pictures drawn with PIL need TextSize = 1.594 x the PIL size in Roblox** (2026-12-14, Settings binder):
  Roblox's TextSize is Kalam's whole line, PIL's size its em; the first build's words came out ~62% of the concept's.
  `MissionsScreen`'s `T()` and `SettingsScreen`'s `T()` do it. Box for a baseline at `line`: top `line - 1.07 s`,
  height `1.61 s`. The game's loud style (`PaperUI.loud`) is visibly fatter than plain white-with-dark-edge words; match
  the concept's lettering (`blackOutline` without Loud; `PaperUI.ink` for words written on paper).
- **Studio Play profiles start fresh every Play** (`Matchmaking`: `mock = Run:IsStudio()`, ProfileStore.Mock): a fault
  Alan sees once cannot come from an earlier test run's saved settings.
- **A Python write to a `src/` file can fail with `OSError 22` while Studio/Rojo hold it** (2026-12-14): the Edit tool
  still works; retry with it rather than a loop.
- **`execute_luau` puts the camera back when a call ends if the game changed its type during the call** (2026-12-14):
  launching inside a call (Fixed at the desk, Scriptable in flight) left the camera Fixed afterwards and the plane flew
  into a wall seconds later. Launch with a key press (`user_keyboard_input` Return), then run the long check in ONE
  call that starts once the plane is FLYING. A server loop that refills the plane's `Health` keeps bots from folding
  the test plane (crashes still kill it).
- **Studio's own Esc menu swallows every tool click and never shows in `screen_capture`** (2026-12-14): Esc in a match
  opens it as well as the pause clipboard; `GuiService.MenuIsOpen` tells; Esc again closes it.
- **Edit-mode `require` keeps old modules after Rojo syncs** (2026-12-14): new `config/*.json` numbers read as nil in
  Edit; run tests on the Server in Play.
- **Flight test kit, second round** (2026-12-14): planes in `workspace.Planes` are named by user id, not name. The
  surest launch is `Root.FlightAction:FireServer("launch")` from the Client (Return and MCP clicks on LAUNCH often did
  nothing). `Life` counts planes, not health: a test pilot flown by script crashes into the town every few seconds, so
  relaunch inside the measuring loop. Match-to-match noise swamps 60-second guide-on/off samples (the same setup read
  34/9 and 2/16). The Device Simulator switches from a Client `execute_luau` (`StudioDeviceSimulatorService`).
- **A shot's part faces backward** (2026-12-14): `EffectRotation` turns the pellet model 180 degrees, so a ShotVisual's
  LookVector points back; measure a shot's way by its movement between frames.
- **Scripted pilots, third round** (2026-12-14, nose guide check): a pilot that only steers while the lead ring shows
  flies straight into the town between chases (1,500 chase frames in 90 s); steer toward the nearest flying enemy when
  no ring shows and only measure ring frames. A `RenderStepped` loop started from a Client `execute_luau` keeps running
  after the call; report through an attribute and poll. Take 15-s turns between pilots (interleaved) for 10 minutes:
  match noise is large. A "mouse" made from `DevStick` (faster, steadier hand) scores no better than a skilled thumb,
  because the nose lagging the aim limits every pilot more than hand speed.
- **Scripted thumbs, fourth round** (2026-12-14): a gentle thumb (stick in proportion to the miss) hid the fault Alan hit
  on his phone (a real thumb pushes the stick to the edge, so just after a turn it reads as pushing away); always run a
  hard-push thumb too (`stick.Unit` once past 0.2). Count "on the marker" as the nose dot within 3 degrees of the marker
  on screen: the ring's red/yellow also needs the target inside the weapon's range. A Play match ends after about 8
  minutes: a longer scripted run loses its plane at the winners' moment (no plane, camera on its side); keep runs
  under one match or restart Play, telling the other lane first.
- **A scripted pilot that steers at the drawn ring cannot test a change to WHICH plane gets the ring** (2026-12-14):
  the phone sticky pick passed 10 minutes of scripted runs, then broke the guide on Alan's phone with one weapon type,
  because a real pilot steers at the plane he wants, whose ring is not drawn. For pick changes, script a pilot that
  chooses its own plane (nearest on screen) and count how often the ring is on that plane.
- **Testing a slow phone in Studio** (2026-12-15): `settings().Network` (3G: 150/70 ms in, 180/90 out, 0.5% loss; put it
  back to 0) plus a busy-wait each RenderStepped in a temporary LocalScript inside `StarterPlayerScripts.FlyFightPaper`
  (there it shares the game's own modules, unlike `execute_luau`). A long client freeze cuts off `execute_luau`: have
  the script `print` its log and read the console. Remove the script and zero the network before anything is saved.
- **Never hand a moving plane from the server to a phone** (2026-12-15): the phone's copy can be a second behind. Give it
  the plane while it stands still and let it fly the path itself.
- **Grep for a feature before designing it** (2026-12-14): a phone "Standings" button was mocked and offered while a tap
  on the score strip already opened the standings (`FlightHUD`, "Phones have no Tab"); Alan found it himself.

## The Steam port's own programs (2026-12-15)
- **Windows can block a program we build ourselves.** Smart App Control is on on Alan's PC; it stopped our unsigned tester
  (`flyfight.exe`) after hours of letting it run. Leave the protection on. Unity's built game is not blocked, so tests run in that
  (`D:\FlyFightSteam\tools\run_tests.py`). Before release: find out whether players' Windows would stop our game, and what signing costs.
- **Luau swaps in its own `typeof`** even through a local copy (`local typeof = typeof`), and it calls a position "vector". On the port every
  `typeof(x) == "Vector3"` was false until the rule tests ran there. Run the real tests on a new engine on day one.
- **Roblox mixes see-through things in screen numbers, not in light** (measured in Studio, 2026-12-15), and a lamp lights nothing more than it
  does at four studs. An engine that mixes in light (Unity by default) makes curtains, smoke and spotlight beams look wrong until it copies this.
- **A group that moves every frame drifts by rounding** (2026-12-15): on the port, planes held in a hand vanished after a minute because each move
  built on the last one's rounding. Put the lead part exactly on its target and straighten its turn every time.
- **How Roblox draws a mesh part with its own picture** (measured in Studio, 2026-12-15): the part's colour is not shown and Neon does not glow;
  clear areas of the picture, and how see-through each point is, count only when the part itself is a little see-through (0.02 is enough).
- **How Roblox draws signs in the room** (measured in Studio, 2026-12-15): they count for the camera's blur, each as sharp as its own distance;
  the room's colour settings change them too; a light beam behind one is hidden; signs on the same part are stacked by `ZOffset`.
- **A server `Destroy()` does not destroy what the player's side hung inside** (tried in Play, 2026-12-15): those pieces lose their parent and can be
  used again. The lesson's guide line counts on it.
- **`LocalTransparencyModifier` is not copied by `Clone()`** (tried in Studio, 2026-12-15): a copy of a hidden part is visible. The desk's plane photo counts on it.
- **The two sides must tell the same time** (2026-12-15): on the port the player's clock ran seconds ahead of the server's, so the server turned down every
  shot and nothing looked broken except that nobody got hurt. Compare `GetServerTimeNow` on both sides first when shots do nothing.
- **How Roblox lays a MaterialVariant's picture** (measured in Studio, 2026-12-15): on each side of a part by itself, from that side's top left
  corner, one picture every `StudsPerTile` studs, multiplied by the part's colour. Same for wedges, balls and cylinders.
- **A `ColorGradingEffect` changes the picture even with its own settings untouched** (measured in Studio, 2026-12-15): it bends every colour along a
  film-like curve, darker darks and softer whites. Two places with the same Lighting numbers look different when only one of them has it.
- **Studio's Edit view leaves out depth of field** (2026-12-15). Compare a port or a film with a picture taken in Play, never with one taken in Edit.
- **Pure metal in Roblox still catches the room's soft light** (measured in Studio, 2026-12-15): all of `Ambient`, about half of the sun's. In engines that only
  let metal mirror, the same part comes out nearly black.
- **Check the real window, not only pictures the program takes of itself** (2026-12-15): the port's window had been upside down for hours while every test
  picture was right, because the last step onto the screen was never in a picture.
- **A new object's name counts** (2026-12-15): Roblox names a new SpecialMesh "Mesh", a BoolValue "Value", a WedgePart "Wedge". Our code finds some by that name, so on the port
  the balloon booster's plane vanished on every boost until new objects got Roblox's own names.
- **Flying must be measured in Play, not read from the numbers** (2026-12-15): the constraint's `Responsiveness` of 35 closes a turn at about 13 a second, not 35, and the push on a plane is limited
  by its force. Record a step and a steady turn in Roblox, repeat them on the other engine, compare.
- **Look for buttons that do nothing** after something is switched off (2026-12-15): with Robux and friends gone, the friends' tag and the shop's Featured tab still lit up and did nothing. A test that presses
  everything finds errors, not dead buttons; those take a look at every screen.
- **A picture cut in tiles shows hairlines where they meet** (2026-12-15) when the engine lets a picture carry on from its other edge. Screen pictures must stop at their edge.
- **The player's side must hear of changes in the order they were made** (2026-12-15): our chalk cloud reads `CloudAt` when `CloudUntil` changes. On the port the two came in any order, so the cloud
  was often a few wisps and no test failed. Same for anything that sets a place first and a time after.
- **A picture kept at 1% to hold it in memory is still drawn** (2026-12-15): 22 of them on top of each other left a faint ghost in a corner of the port's screen. An engine that keeps pictures loaded
  anyway should skip them.
- **A test that never moves on can be the test's own pilot** (2026-12-15): Combat School "stuck" at its 13th step was a pilot that flew into walls and never dodged. Print where it is and what the note
  says twice a second before blaming the game.
- **Compare what the game sets with what the other engine reads** (2026-12-15): a script listed every property our code changes and struck out the ones the port looks at. What was left was the glow on
  763 surfaces and the moving layers of 12 skins, which had been "looked at" and passed. Looking finds what is wrong; only a list finds what is missing.
- **One broken thing in a loop must not stop the rest** (2026-12-15): a shape that had been thrown away stopped the list behind it every frame, so Shark Jet and Race Car lost their body about one time in
  five. Take each thing off the list before handling it. The engine had said so in its log, but my test only searched for the word "error".
- **Check that Windows let the whole game load before trusting a speed test** (2026-12-15, corrected the same evening): Smart App Control, Windows' guard against unsigned programs, sometimes blocks Unity's
  fast-maths library (`lib_burst_generated.dll`) in a fresh build. The game still runs, but drawing takes 5.5 thousandths of a second instead of 2.3. I first blamed Unity's development build, then the lamps'
  shadows; it was this. Look in the event log (CodeIntegrity, event 3077) for the time of the run. And time each part with a clock: a tool that only peeks now and then blamed the wrong functions.
- **Work that only makes sense on Roblox is dropped on the port, not sped up** (2026-12-15): building every skin out of sight and asking ahead for every sound are there because Roblox has to download
  them. Where the files are already on the computer they cost time and give nothing.
- **Tell Unity only what changed** (2026-12-15): setting every colour and lamp again each frame is work for nothing. Compare first, then set, and measure after every addition, also one that "nobody sees".
- **Never hide a build's own message** (2026-12-15): a failed build left the old program in place, and the next measurement was of that one. Print the last lines of every build.
- **For a fault that comes and goes, make it happen on demand first** (2026-12-15), then print each step of the hand-over. My first repair was a guess about the graphics card; six runs showed it was wrong.
- **Never give a second thing in one function the same name** (2026-12-15): in `MenuBoard` a number and, later, a function were both called `waiting`. The menu's refresh then wrote the number over the
  function: the free chest no longer opened by itself and the chest stopped hopping, for three days, with only a red line in the log. Luau gives no warning. After adding a button's action, tap it in Play
  a few seconds after the menu appeared, not at once: the fault came only after the first refresh.
- **Measure an effect's sizes before copying it** (2026-12-15): Roblox's puff "size" is from the middle to the edge, not the whole width, so every puff, spark and scrap in the Steam version was half as big as it
  should be, and nobody had noticed in fifty pictures. One scene with known sizes beside a block of 10 studs (`tests/play/puffs.luau`) showed it at once.
- **A picture sheet's numbers belong to one size of it** (2026-12-15): Studio shrinks a picture from its own folder to 1024 dots on the long
  side, and code that cuts a piece out of it counts in those dots. The Steam version read the full-size sheet and cut the Pilot album's
  papers in the wrong place. Keep the sharp picture, but tell the code the size it counts in.
- **The first map is drawn at random in Update 1** (2026-12-15): a test that thinks it stands in the Science Lab may be in the town. I
  worked out the lab's light in the wrong room that way. A test asks for its room first, then checks it is there.
- **A setting that changes nothing is not being read** (2026-12-15): Unity's soft shading looked switched on, but this version takes its numbers from another place, so it had done nothing all day. After turning
  a setting up, measure the same picture before and after; if the average moves less than 1 of 255, find out who reads it.
- **Know which light a comparison picture was taken in** (2026-12-15): the port's test joined before the game had loaded, so a whole set of "match" pictures showed the main menu's light. The test now tries until
  the player is in a match and prints the light's name with the pictures.
- **One surface per material beats one picture per object** (2026-12-15): the town's 8,000 pieces use eight named materials. A close-up picture for each material, laid on by size in studs, plus block edges rounded in the
  shading, made the whole town look real in an evening, without touching a model. Flat, evenly lit "texture photographs" from Codex work for this after the large light and dark patches are taken out (`make_surfaces.py`).
- **No long `_comment` in `config/looks.json`** (2026-12-15): `LooksRules` refuses any text over 512 characters, so a long note stopped everything that reads looks (26 tests and the menus). Explain the rule in `LooksRules` and the decision page.
- **`HangarService:message()` also sends the fresh profile** (2026-12-15): I removed a chest's "X is yours!" line and every chest then waited up to 1.4 s for the routine update. A reply that loses its words still needs `self.onAnswer(player)`.
- **`UISizeConstraint` counts in drawn units, before the sheet's `UIScale`** (2026-12-15): a cap taken from `AbsoluteSize` made a phone's tap area 14 points tall instead of 39. Use `Size.Y.Offset`.
- **On a simulated phone, ask the game where a button is** (2026-12-15): `user_mouse_input` takes `AbsolutePosition`, which is not the capture's pixels divided by its scale (there is an offset too). Print the button's `AbsolutePosition` and tap that; a missed tap looks like a broken button.
- **Testing a save partway through** (2026-12-15): push a temporary `ProfileSchema` with the wanted starting values into Studio only, play, then push the repo's file back and search Studio for the marker before leaving.
- **Cut a menu picture from its packed sheet** (2026-12-16): `first/LoadingFirst` points every label at the packed copy and resets `ImageRectOffset`/`ImageRectSize`, so a cut set on the picture is lost and the whole picture is squeezed in. Look the picture up in `first/UISheets` and cut from that sheet (`Scoreboard.dress`). A cut with a negative width mirrors it.
- **Look in `assets/ui/*/ready` on one contact sheet before asking for new art** (2026-12-16): the desk menu's strips have no pins, the Hangar's white label takes any tint, and the pins are pictures of their own.
- **Unity's editor leaves a picture unpacked when its sides aren't 2, 4, 8 ...** (2026-12-21): asked for a packed picture with smaller copies, it kept every other size plain, four times as big, and said nothing. That cost
  1.5 GB. The Steam game's picture maker now packs each smaller copy by itself and widens a side by 1 to 3 dots so it divides by 4. Add up the finished files by size and kind after making them.
- **Play the new parts by hand even when every test is green** (2026-12-21, Steam): the button test had pressed everything in the Pilot album and found nothing wrong, while your own card was missing from the page made to show it, because
  a 3D window was drawn over it. A test sees that a button does something, not that the picture is right: open each page and say what it is for, then look for that thing.
- **Heavy jobs beside a timing test make its failures worthless** (2026-12-21): three of my own jobs plus another project's took all 16 cores, the games ran at a third of their speed, and shop, keys and lessons all "failed". Look at the
  processor first, run one track, and count only what fails alone.
- **A test place's settings come along with its scripts** (2026-12-21, Steam): Codex's Update 1 place has buying switched off (`mode` "mock" in its Commerce settings). Joined into the Steam game, the shop took the payment and gave
  nothing. A whole day of rule tests stayed green; the shop test that buys one of everything caught it. After joining a test place, compare its settings files with the real game's, and let the pack maker refuse what must never ship.
  The next evening the place file itself turned out to carry one too: `DevMute` (mute for tests) was saved in it, so Alan's copy had no music and few sounds. All my tests run muted, so none could notice.
  Switches that start with Dev are now dropped when the place is made. After a joining, play once with the sound on and list what is really heard.
- **A picture built from the last few frames hides whatever is quick** (2026-12-22, Steam): with upscaling on, shots that stand in one place for one frame were nearly averaged away, for every skin (Alan saw it on the Crystal Jet).
  Look at fast things in the setting players really have, beside the same thing with that setting off.
- **A test that presses a button by its name is not a click** (2026-12-22, Steam): the mechanic, the chest and the goals board had never answered the mouse,
  and weeks of green tests missed it, because they told the button it was pressed. Every thing a player clicks gets one check with the real pointer at the
  place where it is seen; on Steam that is `tests/play/desk.ps1` for the hangar.
- **Prove an alarm rings before trusting its silence** (2026-12-21): 1,779 pictures nothing names were taken out of the Steam game, and the game writes a line when it asks for one of them. One used picture was put aside on
  purpose first: the line came, but the script that counts errors did not count it. Fixed, then all the tests were run.
- **Make every sentence the game can build, don't wait to press on it** (2026-12-21): the button test in Russian met one weapon whose description was still English. Putting together every "name: description" from the
  catalog showed 29 of 36 were, in all four languages: the sentence was cut at its comma before it was looked up whole. A few lines of script tried them all in a second.
- **A search for missing words must say what it skips** (2026-12-21): mine left out single words, because most are names of parts, and so it never listed FOLD, STREAK, REVENGE and BOUNTY, the biggest words of every match.
  Pictures of a match in Russian showed it. Beside any list, look at the real screens, the moments that come only sometimes too.
- **Real plane pictures without a Play** (2026-12-17): in Edit, `Aircraft.build` each loadout into a temporary folder 8,000
  studs up (a schoolyard model sits near 3,000), move it with `PivotTo(GetPivot() + offset)` (a bare `CFrame.new(pos)` turns
  the plane round), stand a part behind it with a SurfaceGui frame of pure green at `LightInfluence = 0`, and `screen_capture`
  from the desk photo's camera angles; key the green out with PIL. Delete the folder after: nothing to save.

- **After taking in a newer version, look at every old edit again, not only at those that no longer fit** (2026-12-21). An edit from
  the week before cut the painted light off the ceiling ("if this piece is the Ceiling, do nothing"). In the newer script the same
  line collected the ceiling's pieces for its new panels, so the edit still fitted and the panels never came. No error, no failed
  test; the pictures beside Roblox's showed it. The second check that finds such things: every screen and effect the newer version
  brought gets its picture taken and laid beside Roblox's (`tests/play/folds.sh` and `trails.sh` in the Steam project).
- **A little 3D window on a thing in the room is still in the room** (2026-12-21): the pilots' heads on the chalkboard fell through
  the floor, because the moving world and the room's drawing both took them for pieces of the classroom. Everything inside a
  ViewportFrame has to be left out of both.

## Astra builds in the real game through the command-line Studio tool (2026-12-18)
- **Codex's own Studio link stays off; it sees Studio through `tools/studio_cli.py`.** Each call opens its own short
  link, so Claude's Studio tools keep working beside it. `.planning/hangar-look/ingame/look.py` wraps it for one
  Studio window: build the editor preview and save a picture, a free-camera picture, or read-only Luau. With Rojo
  connected, a saved code file is in Studio a second later, so Astra edits, looks and corrects in the real light.
  Three such passes cost 15 to 20 minutes each; the blind pass from Blender renders had cost 25 and was refused.
- **Keep one Codex conversation:** note the `session id` from the first run's log and continue with
  `codex exec resume <id> ... - < next-order.md` (add `-i picture.png` for Alan's marked screenshots). Stopping a run
  early and resuming kept its reading.
- **The editor preview needs Edit mode and leaves stand-ins in the workspace:** run its `clean` before anyone starts a
  Play, and ask Alan to hold his Play while Astra works.
- **Look from outside before showing a room.** The first workshop was only seen from the desk; from the room Alan saw
  behind the walls and over the hangar's edge in his first minute.
- **A list redrawn whenever its data table arrives will flicker.** The server re-sends the whole profile about once a
  second; compare what is shown (the words and numbers), never the table itself.
- **Test clicks cannot be trusted while the real pointer moves.** Roblox reads the real cursor again a moment after an
  injected move, and Alan may be playing in the Play he told me to start: check `GetMouseLocation` twice before
  driving the mouse, and stop if it moves by itself.

## A chest in the hangar, and cut pieces that were cut wrongly (2026-12-18)
- **Finished work goes into First Fold at once; pictures for Alan come from his real game.** A side copy plus a
  hidden-PC-version picture read to him as "not our version of the game".
- **Cut mesh pieces: prove the cut with colours.** Put the pieces back closed, colour each one, hide everything else
  and look straight on. The launch's two door pieces had shared a triangle since they were made; nobody saw it until
  the workshop put a seam and tabs on the doors.
- **Know which gui a HUD piece lives in before measuring against it.** The match strip is `MatchInfo.Round`, not in
  `FlightHUD`: a search in the wrong gui finds nothing and the fallback silently never fires.
- **Search the Steam pack maker before changing a line the Steam version patches** (2026-12-19): `D:\FlyFightSteam\tools\make_pack.py`
  rewrites some of our scripts by their exact wording; a rule that no longer finds its line stops `run_tests.py` on
  today's code. Message the Steam lane before touching that file (I removed a rule first and told it after).
- **Read the viewport size at the start of every Play** (2026-12-19): Alan switches Studio's device himself, and clicks
  placed for the PC window miss on a phone (62 points across to add on iPhone 17 Pro, 59 on iPhone 16).
- **A camera point is not a screen point on a notched phone:** `WorldToViewportPoint` counts from the notch's inner
  side, a `ScreenGui` with `ScreenInsets = None` from the glass's edge (62 points apart on Studio's iPhone 17 Pro).
  Take `GuiService:GetGuiInset()` plus the screen's own `AbsolutePosition` off the point (`FirstVisit`, 2026-12-18:
  the mechanic's arrow sat beside him; the hidden PC version could not show it).
- **One Highlight can do two jobs:** `HangarWalls`' `glow` lights a thing under the pointer and returns a blink for
  "something waits here"; the blink owns the light while it runs, then hands it back as the pointer left it.

## A menu as a 3D room: the Hangar showroom (2026-12-19)
- **A drag is followed from `UserInputService`, never from the button it began on:** a button hears the pointer only while it is over it, so a wheel grabbed at its edge stopped at once (Alan: "you can't grab the side of it"). Begin on the button, follow and end on the whole screen.
- **Agree the idea in words before any concept picture of a new screen.** Five pictures (three takes, two closed-hangar
  ones) and four reviewer passes went on layouts of an idea Alan had not agreed: each kept the flat menu's pieces and
  stood them in a room, and he refused them all. One page of numbered beats got "I like the idea" at once.
- **Block the room in from plain parts in the real place, photograph it, then have the picture painted over that.** A
  concept over a real screenshot still cheats when the new pieces have no real size; real blocks, real planes and the
  real mechanic at the menu's camera gave a picture that was then built almost as drawn.
- **In Studio's editor, aim the camera through `screen_capture`'s own `camera_position` and `look_at_position`.**
  Setting `CurrentCamera.CFrame` there keeps the place and quietly changes the aim.
- **A plane you turn every frame is built as a flying plane** (`Aircraft.build(..., false)` on an anchored `Root`):
  its pieces ride on welds, so a skin's own movement plays as in a match. The photo way (every piece anchored) is for
  planes that stay put.
- **A floating thing that can be turned over needs its height worked out from how it is turned** (its box's reach
  downward), or its nose goes through the stand.
- **Astra with a fixed function shape and its own preview tool** (`.planning/hangar-scene/build/`: `ORDER.md`,
  `look.py`, `preview.lua`) built the room's look in two rounds while the logic was written beside it; neither waited
  on the other, and the two halves met on the first Play.
- **A tap sent right after closing an overlay is lost** (the Gift Calendar's X, then the menu's Hangar button): wait
  for the overlay to go, or tap twice, before reading the miss as a fault.
- **`MouseLeave` never comes for a button that hides under the mouse** (2026-12-19): the fold cam kept its "mouse on it"
  after React hid itself, and held the desk for minutes. Ask whether the remembered button is still `Visible`.
- **A page that stops drawing a kept picture must take it out of its parent first** (2026-12-19): the Hangar's first
  page cleared the binder with the plane's picture still in it, and every later Customize stopped halfway. After a
  redesign, open each page twice: there, back, there again.
- **Size a plane first, dress it after** (2026-12-19): moving parts keep the places they had when the skin went on, so a
  `ScaleTo` afterwards pulls them apart. Give every part a skin makes its place before it joins the model: one left at the
  world's middle counts in `GetBoundingBox`.
- **A replicated part can arrive before its own children** (2026-12-19): with the skin's mesh already loaded, the client
  dressed the part first and its plain `SurfaceAppearance` came in on top. Watch `DescendantAdded`, not only the part.

## The new shop (2026-12-19)
- **Roblox's nine-slice loses the far edges of a piece cut from a bigger picture** (`ScaleType.Slice` with `ImageRectOffset`): torn bottoms came out flat and corners jumped. Lay the nine pieces by hand (`PaperPieces` `torn`), or give the piece a picture of its own.
- **Ask the Steam lane's folder first:** its shop's drawings and page layout were made the same afternoon (`D:/FlyFightSteam/looks/shop`, `steam/Shop.luau`); two pictures ordered from Codex here were not needed.
- **A Studio-only picture folder:** `robocopy` through the Terminal panel into the running Studio's own `content/textures/<folder>` (find it with `Get-Process RobloxStudioBeta`; the copy in Program Files is another install and can't be written).
- **Never click a Robux button, a Studio practice buy included** (Alan's standing rule; tried once by mistake here, stopped). The buying code is checked by `CommerceService.spec`; the press is Alan's.
- **Studio saves First Fold to Roblox by itself, about every four minutes while the window is in Edit** (found 2026-12-19: 18 versions that afternoon under Alan's account, none pressed by us). So "nothing saved" in older notes is wrong; what does not happen by itself is a **publish**. Ask `python tools/place_versions.py`, never guess. It also means a test switch or a preview folder left in Edit is in the saved place.
- **First Fold holds whatever is half done** (2026-12-19): Rojo puts every edited file in the open place at once, so a publish pressed in the middle of a build ships half of it (18:03: the new boost saving without its page). Tell Alan "don't publish until I say it's whole" at the start of a change to the save or the server, and run `tools/place_versions.py` at the end.
- **`WorldToViewportPoint`'s second answer is "on the screen", not "in front of the camera"** (2026-12-19): the desk's launch area gave up when one corner of the plane was off the
  screen, so the Toilet Roll couldn't be launched. For "in front" use the point's `Z > 0`. Try anything placed round a plane with the biggest one (the Bomber) on a fresh join:
  after a small plane the old place is still there and looks right.
- **Clicks that do nothing after a few test matches** (2026-12-19): Roblox's own "Turn on Notifications" box, which our screenshots can't show. Look in `CoreGui.NotificationModals`, press Cancel.
- **A cut-off search is not "it isn't there" (2026-12-19).** Claude told Alan no line in the game said "wobbled"; the search had stopped at its first 60 results and the line was further on. Before saying something doesn't exist, check the search wasn't cut short, and search the file that holds all the words (`Lines.luau`).
- **A drawing on the underside of a part is turned sideways (2026-12-19).** A `SurfaceGui` on the Bottom face starts at the part's +X +Z corner: its width runs along -Z, its height along -X. On long narrow ceiling pieces it didn't draw at all in places, and it draws over parts less than about a stud in front of it: the ceiling tiles are real strips 3 studs thick.
- **Esc in a Studio test opens Roblox's own menu too (2026-12-19),** which then eats every click: press Esc again before clicking.
- **Look again before repeating a to-do to Alan (2026-12-19).** Claude told him his key could still delete saves; he had already switched that off, and the check was an hour old. Read the live state in the same turn, then say it.

## Phones, and things that belong to the room (2026-12-19)
- **The top 58 points of a phone belong to Roblox's buttons**, about 208 points across with the chat's, more with the mic's. They take the tap, so a Back drawn there can't be pressed, and Studio's pictures
  don't show them. Read `GuiService.TopbarInset`; `ScreenCheck` lists what lies under them.
- **An unseen tap area that grows past its button covers the next button**, and the later one wins. `PaperUI.tapArea` stops half way to its neighbour.
- **Size what belongs to the classroom by its desks: one foot is 43 studs.** A ceiling tile sized by the paper plane read as bathroom tile.
- **A `Texture` on a part's underside** starts at the -X +Z corner (width along +X, height along -Z), adds its offsets, and a `Color3` above 1 lifts it out of the shade. Emissive and bump pictures don't show local files.

## Telemetry and the live game's tools (2026-12-20)
- **The Studio tool's `require` is its own copy (2026-12-20).** `execute_luau` in a Play's Server or Client gets fresh module
  instances: reading a module's state (`Balance.latest`, `Generated.Catalog` after a live change) shows the shipped values, not
  the game's. Prove a change through something the game writes to the place (an attribute, a plane's `RefoldAt`).
- **Luau's `cond and nil or x` is always `x` (2026-12-20).** An `UpdateAsync` callback meant to leave a key alone wrote it
  every time; write `if cond then return nil end return x`. The unit test caught it.
- **Roblox's analytics silently drops an event whose label holds a comma or a quote** (Studio's Output says "Event field CustomField03 is invalid"; nothing errors). `Telemetry.event` now strips `,` `"` `'` from every label: keep any new record going through it.
- **A full-screen blocker behind a page is a `TextButton`**, so "did a button take this tap" (`gameProcessedEvent`, or the first `GuiButton` under the finger) says yes to taps on empty paper. `Report.taps` counts a button that covers 90% of the screen as no button.
- **A comment added in the middle of a Luau line swallows the rest of the line**, and Rojo puts the broken file into Studio at once, where Alan may publish any minute (he published 40 s after the fix). Put a comment at the end of the line, and run the tests before moving on.
- **Opening a lesson on a brand-new Studio account turns on Studio's stand-in tutorial room**, which runs no match: a test match after it sits at ENDING with no players. Start a fresh Play for the match.
- **Roblox's guide is behind its dashboard:** Server management (with Restart Servers) is under Monitoring > Observability, not Configurations. Look at the real page before giving Alan click steps.

## Reading the MicroProfiler from a script (2026-12-21)
- **In Play it records nothing until its window has been shown once:** `LibMP.Control:ShowUI(true)`, a moment, `ShowUI(false)`.
  Without it every recording comes back whole-sized with 0 frames. The editor does not need it.
- **It cannot name our scripts** ("Script_Bootstrap" for all of them). `ScriptProfilerService` can, function by function.
- **Switching a thing off on thousands of pieces to see what it costs measures the switching.** Frames got slower with shadows off.
  A small bench in the editor, or the recording itself, gives the answer.
- **"A normal room" depends on who plays:** bots dress by skill, so test with `ClaudePart` = `tiers`.
- Scripts: `.planning/engine-research/` (`mpcap.lua` records, `mpread.lua` prints, `sprof.lua` ranks our scripts).

- **A thin part in the Fabric material draws almost black, whatever its colour** (2026-12-21: cream strings on the ceiling). Use
  SmoothPlastic, and look at what is in the picture before showing it: Alan saw the black lines first.

## Finding what makes the frame rate dip (2026-12-21)
- **Averages hide it. Log the match in half seconds, in time order** (`.planning/engine-research/halves.lua`), and look for
  blocks: a jump that lasts the same few seconds each time is a job of ours switching on and off, not the fight.
- **A 3D picture in the UI (ViewportFrame) with something moving in it is drawn anew every frame: 4 to 6 ms**, however faint
  or small it is. One that stands still costs next to nothing. Mark the preview `Still` (`PlaneLooks`). Not a
  `:Clone()`: hidden parts come back, and a skin with an editable mesh turns into a box once the original goes.
- **A stand-in test can clear the guilty one:** a still copy of the hidden skin cost 0.1 ms, so the skin drawing was wrongly
  ruled out for ten minutes. Test the real thing, switched on and off in the same match (`hidden-skins.lua`: the ms while it is
  there against the second and a half on each side).
- **A bench is not the match.** Parking spent shots far away beat taking them out of the world six to one in a bench; switched
  on and off within one match it showed nothing sure (8.13 against 8.65 ms, then 8.02 against 7.98). Not kept.
- **Before trusting a run, log what else the PC does.** Another session's nine-core job made a clean scene look three times
  slower; the numbers looked perfectly believable.

## Letting unseen things rest (2026-12-21)
- **Ask `InView` before moving something every frame**, and hide a loose copy before you let it rest: a piece left where its
  plane was hangs in the air when you turn round.
- **A cheaper drawing must carry the same amount of ink.** Plain letters read a fifth too faint and plain lines half too
  strong until each was measured on a capture against the full one; after that the swap could not be seen.
- **`Weld.C0` against `Motor6D.Transform`:** 2 against 0.2 millionths of a second a write, and the same for the engine. With
  our few moving joints that is nothing. Measure before you rebuild.
- **To compare two versions of the code in a real match**, fly the same plan twice, old and new sources put into Studio in
  turn, with nothing else running on the PC. A run beside another game read a quarter slower.

## A freeze when something joins the room (2026-12-30)
- **The server adds, moves or removes nothing inside `workspace.Arena` while people play.** It is one always-loaded model (`PersistentPerPlayer`) of 26,000 pieces, and each such change froze the server 90 to 137 ms.
  Put it in a folder beside the room (`workspace.Planes`, `workspace.DeskKids`, `workspace.SmallTowns`): that costs nothing. Rays that Include the room need the new folder in their list too (`Rooms.solid`, `FlightService`).
- **In Studio the server and the player share one program,** so a server freeze looks like a slow frame on the player's side. Log both sides' frames with what was added in each before blaming the drawing.

## Making an effect faster (2026-12-20)
- **Photograph old and new flying together before believing "it looks the same".** Both versions run side by side in Studio's
  editor (`.planning/trail-bench/`, no Play). It caught two faults no number showed: a trail that lost its colours, and one
  drawn as solid black squares. A difference that stays put when the two are swapped over is the camera, not the change.
- **A mesh with a see-through picture needs its part's `Transparency` at 0.03 or more**; at 0.01 it is drawn as solid.
- **"Do it 30 times a second" saves nothing when the game runs under 30**: everything is due every frame, just when it hurts.
  Share a fixed number of redraws a frame instead (`Effects.due`).
- **A bench with planes spread wide flatters.** Pixel Burst read 105 frames a second spread out and 25 in a close dogfight.
- **Look at the processor before a frame-rate run:** the Steam lane's own test games took a third off every number, and the
  normal-looks steps in the same Play showed it.

## Shapes that touch, tested by the engine (2026-12-22)
- **`Shapecast` hits its own part, whatever the filter lists:** from another spot (`cframeOverride`), and even from its own when
  the part is a precise mesh, whose shapes hit each other. 239 "rams" were called for 50 real ones. Cast a copy parked far
  away, posed with `cframeOverride`: 64 of 64 sweeps right. A test with plain boxes passed all along; use a real plane's parts.
- **It never reports what it starts inside**, so ask `GetPartsInPart` first.
- **`WallsSafe` also turns the ramming off** (between rounds nothing hurts): a measuring script that wants safe walls gives the
  plane an endless `spawnProtectionUntil` instead.
- **A Play of mine makes Alan's own game stutter** (same day: "it's so choppy"): with my test running in a second Studio his
  window froze up to 306 ms at a time; stopped, 123 frames a second and none over 18 ms. Read `list_roblox_studios` for a
  window in Play before starting one, and wait.
- **A test click in Play counts from under Roblox's top bar, in the window's real pixels** (2026-12-22): `user_mouse_input` takes a
  button's `AbsolutePosition`, not the screenshot's place (that picture is scaled to 1,920 wide and starts 58 higher). Two of my clicks
  pressed the row below. `instance_path` avoids it.
- **`git diff-tree <merge>` prints nothing:** name the first parent (`<merge>^1 <merge>`), or a script that copies commits drops all a
  merge brought. GitHub's copy missed 30 files for six weeks. After such a script, compare the two trees once.
- **Check a simulator by the step in between, not only its end result (2026-12-22):** `tools/balance_sim.py` gave the right folds a match (55, real 55) for the wrong reasons: its bots repaired 16 times too often. Damage per fold (309 there, 150 live) showed it in one run. Compare two or three such numbers with `match-records/` before believing it on something new.
- **What Roblox draws far away, measured (2026-12-23, Studio Edit, test pieces):**
  - A thing is drawn while its **nearest edge** is within 500 studs at graphics level 1, 800 at 2, 1,000 at 3, 1,500 at 4 to 10. So many small pieces vanish far away and one merged piece does not.
  - **A piece hidden with `LocalTransparencyModifier` 1 still has its Decals drawn:** 2,000 extra draw calls for the town. Hide the Decals too.
  - **A `Highlight` that is off but still in a model has the model drawn piece by piece, hidden or not** (2026-12-26: 61 of them, 917 draw calls). Parent it only while it shines.
  - **A MeshPart made from an EditableMesh is Roblox's default grey, and that darkens its corner colours:** set `Color` to white; then a wall matched the real one to the last digit.
  - `CreateEditableMeshAsync` refuses other people's meshes (the classroom's planets, pencils, plants). One mesh is at most 2,048 studs a side.
  - **It measures to the piece's upright box, so a mesh turned 45 degrees counts as near from further away:** 2,040 studs a side becomes 2,890. That is how one copy of the room stays drawn from every corner.
  - **`AssetService:CreateAssetAsync` uploads a mesh or picture made in Edit straight from the Studio link** (2026-12-23): corner colours, size and the specks that hold a box open all came back the same. About 2 seconds each.
  - **A thing under about a pixel is not drawn at all**, so a probe or a stand-in needs a box of a few dozen studs.
- **Hiding thousands of pieces at once is a freeze, and most of it is Roblox's own work after ours (2026-12-23):** 23,000 `LocalTransparencyModifier` writes took our script 33 ms and the picture stood still 177 ms. Spread by time, 8% of each frame: worst frame 7 to 11 ms.
- **What a plane costs when it comes back into the world is what our scripts rebuild, not its parts (2026-12-23):** putting 28 parts back was 0.4 ms; its big trail built from nothing up to 27. Take a thing out of the world and keep it; never destroy what comes back in a minute.
- **`Clone()` of a thing with `Archivable` off gives nil** (2026-12-23), with no error until the nil is used.
- **Look at the processor before every Play that measures, also the second one the same hour (2026-12-23):** the first ran on a quiet PC; for the second another session had started 48 `node` programs, and two freezes of 1.4 and 2 s could not be told from its load.
- **A freeze in Studio is not yet a freeze in the game (2026-12-23):** log the server's steps beside the player's frames (both stopped = the whole program), and look at the live match records' worst second (`low`) before hunting it in our code.
- **To measure a close fight, hold the planes there (2026-12-23):** bots spread out, so on their own 0 to 1 is near. `light-server.lua` flies them in rings round one spot, the same every time, with their real looks and shots.
- **A long thin line made of many sticks is cheaper as one bending shape, and looks the same (2026-12-23, Doodle Line):** 144 sticks to one four-sided tube of 73 rings: 0.83 to 0.20 ms. Two traps: a two-sided see-through shape fades half as much as asked (both sides are drawn), so leave
  `DoubleSided` off; and a ring cut straight across is too thin where the line runs aslant, so stretch it there.
- **A cloud of many balls is cheaper as joined clumps, and looks the same (2026-12-23, Rocket Smoke):** eight balls to one shape that swells and fades as a whole: 2.95 to 0.29 ms. Three traps: a see-through shape
  draws its own balls in the order they were built, near or not, so a far ball paints over a near one (it looked like stacked plates, and only in flight): build them in a row, turn the last one toward the camera, and keep
  the shape fully solid while it is nearly solid; a shape is drawn round its own zero, not its middle; a joined shape must have as many triangles a ball as Roblox's own (144), no more.
- **An effect that always moves the same way can be a flipbook of ready-made shapes (2026-12-23, Pixel Burst):** 90 small joined shapes, built in code one a frame (under 1 ms each on Alan's PC), one taking the last one's place 30 times a second:
  2.98 to 0.25 ms. Colours painted on a shape are dimmed by the part's own colour, which starts grey: make it white. Neon glows and fades the same either way.
- **Old against new in the Edit window works for Alan's eyes (2026-12-23):** both fly loops side by side, no Play, his mouse stays his (`trail-compare.py`). Name them by left and right: signs parented to the Edit camera don't show.
- **Time the whole thing through the game's own code before naming "the dearest" (2026-12-23):** the first list timed only the trails with their own effect code, without their loose pieces; through `PlaneTrails` six others cost more, Coin Spray four times as much as any on the list. And check
  that a test holds what it is meant to test: the "heavy" fight had one of the three trails made lighter.
- **Moving a part costs about 7 millionths of a second on Alan's PC, even in the one bulk call,** so count the moves: `trail-all-cost.lua` with 240 balls a plane spent as long on the moves as on our own sums. Joined in clumps of 12 to 30 and flown as a flipbook at 24 shapes a second: 2,644 moves a frame to 265.
- **Compare costs at a fixed 60 steps a second,** not flat out: work that is done so many times a second looks smaller the faster the empty frame is.
- **Roblox's smoke picture is mostly see-through, also in its middle:** on a square of a few pixels it is gone (Shard Dust's sparkles). Small specks want a plain shape without a picture; Neon ones about a fifth as solid as the picture card was asked to be.
- **A mesh in Neon glares where a `Beam` was faint** (Leaf Flutter's wind): SmoothPlastic, a quarter more solid, matched.
- **A photo of two moving versions needs one frozen moment:** `screen_capture` moves on a few frames after the script; stop the steps, set the emitters' `TimeScale` to 0, and give the tool the camera (`trail-pairs.lua`, TrailPairHold).
- **Edit keeps the first version of a module it ever ran:** a bench must `require` fresh clones, their neighbours too.
- **A shape made in code that never bends again should not stay an `EditableMesh` (2026-12-23):** hand it over with `AssetService:CreateDataModelContentAsync`, make the part from what comes back, destroy the mesh (`FinishedShape.luau` on the light-mode branch). It draws and clones the same and leaves the client's small room free; about 260 fixed-size copies
  had filled it. It takes two frames a shape, so build them one after the other. Edit has no limit: only a Play shows it ("memory budget limits" in the log), so read the log after every Play that times something.
- **A mesh opened only to be read is opened with `FixedSize = true` (2026-12-26):** it takes the room of its own faces. One that may grow takes a whole share, and a client had room for about seven: the Mech, 13 pieces open at once, never tore in Play and
  always in Edit, which has no limit. And never keep an answer read from a plane whose skin is still going on: the empty one stays for the whole visit.
- **In a test of old against new, fly the new first (2026-12-23):** the old copies used up what the new ones needed, and the new looked slower than it is.
- **`studio_cli.py screen_capture` writes `shot.png` in the current folder, each over the last:** move it after every photo.
- **A look tested on a posed plane is not tested (2026-12-24, torn skins):** in Edit the bites sat right on all 16 skins; in Alan's first match the skins were put on again after every hit, because `PlaneLooks`, not running in my test, saw a new part. Run the plane's whole live crew on the stand-in in Edit (`PlaneLooks`, `PlaneDeaths` and the motion modules, from a fresh clone of the client folder), then check that the skin's own parts are still the same ones 4 seconds later and that nothing shows after a fold. Welded parts only follow `Root` once the plane is in the workspace.
- **Two surfaces in the same place are decided by the device (2026-12-24, white planes):** a PC picture proves nothing. Never leave a second copy facing the camera where the first one is; to test, make the copy 0.6% bigger and see if it shows.
- **A first visit starts from a real press (2026-12-26):** launching a new test account by script skips `FirstVisit.launched`, so the report card, the chest and the gift button don't come and it looks like a bug. Click the plane.
- **A new script file must be made in Studio before it can be pushed (2026-12-24).** `tools/studio_push.py` only fills scripts that exist; for a new one it prints "is not a valid member" and goes on, and the comparison
  counts only files git knows. Make an empty ModuleScript with that name first, push, and look for "same true" on every line.

## A drag needs a forgiving end (2026-12-25)
- **Test a drag the sloppy way, not along its path.** The backpack zip opened at 96% of a curved path; straight across stopped at 95.8% and looked done. Finish a drag by itself once it is clearly meant (80%), and never open a full-screen pop-up without a way out from its first moment.

## Other planes over a gap in the connection (2026-12-27)
- **Never write the CFrame of a body Roblox moves for you, not even now and then:** each write makes the client drop about a quarter second of its updates, so a plane written every frame never gets
  word again (it stuck until the writing stopped). Joint a second body to Roblox's with a `Weld`, hang the pieces on it, and bend the joint's `C0`: that
  disturbs nothing and costs nothing while the joint is straight. (An anchored second body moved every frame worked too, at seven times the price.)
- **After a gap Roblox plays what it missed first too slowly, then too fast, with a speed of 0 all the while.** A place that comes with speed 0 is no word of the plane.
- **To test a gap in Studio:** `settings().Network.InboundNetworkMinDelayMs = 500` for a second, then 0. Log ours and Roblox's place in the same frame: that is a fair before and after. Put it back to 0; it stays set.
- **`require` from the MCP gives another copy of a module,** so its tables are empty there: check through the instances.

## A text box on a phone (2026-12-30)
- Never write a `TextBox`'s `Text` while a phone's keyboard is open: the keyboard keeps its own copy of the word, and letters
  came out twice (the Codes box made each letter a capital as it was typed). Change it when the box is left. Other makers
  report the same: [Roblox forum](https://devforum.roblox.com/t/textboxes-typing-problem/40717). Studio's phone view has no such keyboard, so only a real phone shows it.

## Copies and claims (2026-12-30)
- **A copied piece brings its tags along, and whatever listens to the tag builds on it.** The small map's chalkboard built the whole Top Pilots board (2,800 pieces in one frame). Before copying a town piece, look at its tags.
- **"Fixed" needs the same measurement again.** The small map's long frame was called fixed after the change, without measuring; it was still 60 to 148 ms.
- **When one number gets a second meaning, look at every place that reads it.** With the slow heal `MaxHealth` became "what the air can still give back"; `OriginalHealth` is the whole plane. Lesson enemies set only the first and looked shot down.
- **Clearing `DevLesson` starts Flight School** (every change starts a lesson): set it straight to the next lesson.
- **Open every page of a shared screen after changing it.** A local named `now` hid the file's `now()`, and the whole Shop was blank in FFP Test for a day. The tests and the code check said nothing.
- **Two clocks in the server (2026-12-30, found by a reviewer, never public):** since lessons run in the room, the match's own clock (`roundNow`) stops while one runs and stays
  behind `os.clock()` for good; the boost clock never stops. A reward's moment told on the match's clock was looked up on the boost clock: whoever came in after a lesson got no pay at all
  until they left, and a boost started after one paid minutes late. `Runtime:reward` turns the moment over once, and `producerCapture` never refuses a moment it can't tell about. Anything new that
  hands a match time to something outside the match must do the same.
