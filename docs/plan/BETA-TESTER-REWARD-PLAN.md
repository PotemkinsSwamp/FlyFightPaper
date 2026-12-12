# Beta tester reward plan

**Status:** look chosen 2026-12-10 ([decision](../decisions/2026-12-10-beta-tester-reward-noob-blade.md)); the Blender build is next.
Nothing built. From the [beta roadmap](BETA-ROADMAP.md) list (item 3) and [backlog](RELEASE-BACKLOG.md) J2-J3.

## Settled (Alan, 2026-12-10)
- **A time capsule.** Earned in the beta, it cannot be opened until launch. At launch it opens and gives the skin.
- **Earned by a few simple goals, not one match** (for example fold 10 planes, win a match). The goals are chosen
  from what we need the beta's numbers for (anything but buying or Robux); players are never told that reason.
- **A new Secret category**, above Mythical: never sold, never in chests; only events and Easter eggs.
- **Unowned Secret skins are blacked out:** selectable, shown in 3D, but only the silhouette, no detail. Each has a
  cheeky line instead of a price; the beta one in the spirit of "You slept in that day and missed school" (only
  during the beta). Easter egg ones get a riddle that hints how to find them.
- **The skin: "old Roblox" (2008).** Being above Mythical, it only keeps the plane's rough shape: a flying contraption
  built from 2008 Roblox things, a classic "noob" pilot in it (Alan, 2026-12-10). A classic version of every weapon,
  its own trail. Guns (Alan OK'd the list 2026-12-10): Pellet: round bright balls; Popper: a burst of tiny studded
  1x1 bricks; Staple: three short red laser bolts; Thumbtack: slingshot pellets; Spitball: paintballs that splat and
  stick; Rubber Band: a stream of spinning flat plates; Paperclip: one long thin blue laser; Crayon: a big slow
  superball; Eraser: a small chasing rocket; Pencil: the classic big rocket with the old round explosion.
- **Sound:** the guns fire with a classic old gun click; **the oof plays when you fold someone** (Alan's pick C). Roblox brought the original "oof" back in July 2025 as its own
  "Official OOF Sound Effect" on the Creator Store, free for any game (to confirm the asset before use).

- **The look (Alan, 2026-12-10): "Noob Blade".** The classic Linked Sword is the craft (dark blade with a glowing
  edge as the nose, the gold crossguard swept back as studded wings, the glowing pommel as the engine, pink Sparkles
  trail) with the classic noob on it (`.planning/secret-skins/idea-4-noob-blade.png`). Earlier tries with props stuck
  on a plane shape were turned down: one idea must make the whole shape, like the Mythicals.
- **The noob moves between two poses:** flying normally he hangs on for dear life, holding on close up the handle (not stretched far
  back; Alan 2026-12-10 on the pose sheet `.planning/secret-skins/noob-blade-poses.png`); when an enemy has shot at him in the last 2 seconds (trigger A) he pulls himself up, turns to sit facing
  backwards and waves at the chaser; a few seconds after the chase ends he flips back. The hit area never changes.
  The hangar cycles both poses.

- **Next: the Blender build** (Alan 2026-12-10, no more concept pictures; next session on Fable). The craft is built from
  `idea-4-noob-blade.png` (not the pose sheet, whose crossguard drifted shorter); the poses from the pose sheet.

- **The Blender build (2026-12-10, waiting on Alan's look):** the sword-craft is built to the picture through a camera
  fitted to it (`.planning/secret-skins/build/`: `build.py` holds every size, `map.json` the pieces and the picture's
  impossible bits, `show.py` the sheet). About 2,200 triangles, ten kinds of piece; the glowing edges and the pommel's
  back face are their own pieces so they can really glow in the game. **Underside (Alan, 2026-12-10): "just mirror the
  top"**: the same two rows of eight studs under each wing. The handle and pommel are sized between the picture's two
  views, which disagree by perspective; the handle is straight (the picture bends it). Shown to Alan beside the
  picture, from the chase camera and from underneath: `.planning/secret-skins/noob-blade-model-for-alan.jpg`. Colour
  and shine are a Blender preview only; they get set in Studio. Not done: one mesh with its picture for Roblox, the
  real noob, the size rows.

- **Alan's look at the model (2026-12-10): the shape is OK; "only the color needs to change to look like the classic
  2008 roblox sword".** The colour target is now the real sword's own colours (`.planning/secret-skins/refs/ref-4-sword.jpg`,
  a Studio render of it), not the concept picture's shiny gold.

- **The recolour (2026-12-10; Alan OK'd the colours):** plain paint with no metal, measured against the real sword
  (dark / middle / light of each part): yellow guard with soft orange-brown streaks, a red-brown blade fading to
  blue-black edges, a dark grip with a thin light line in each groove. Shown beside the real sword from the same
  angle:
  `.planning/secret-skins/noob-blade-colours-for-alan.jpg`. The paint is made in Blender's material, so it still has
  to be baked into the one 1024 picture for Roblox. Also fixed: the blade's root no longer shows through the guard
  (top or underneath). **The blade's edge is a thin steel line** (Alan, 2026-12-10: the glow was not the problem, "the
  solid white stripe ... exists to make it look sharp but it just stands out too much"): half as wide, plain
  grey-blue paint, part of the main mesh; only the pommel's light still glows, softly (`GLOW` in `build.py`). Waiting
  on his look.

- **Roblox-ready and uploaded (2026-12-10, Alan's "yes upload it"):** `.planning/secret-skins/build/export.py` joins the
  craft into one mesh (2,190 triangles; 7.1 wide, 8.4 long, 1.4 tall in studs) wearing one 1024 picture
  (`.planning/secret-skins/roblox/noob-blade.png`: the paint with soft crevice shadows baked in, every gap between
  islands filled so nothing sits as a shape on black), and the pommel's light as a second mesh (44 triangles, no picture;
  its light is set in Studio). `check.png` there is the mesh wearing only that picture. The Blender noob is left out.
  **Uploaded:** records in `assets/models/skins/noob-blade*.json`; all three approved by Roblox. Read in Studio: the
  craft's mesh is `76475460044545` (box 7.1228 x 1.3514 x 8.4, middle at 0, 0.2162, 0; nose to -z), the pommel light's
  `72200085497276` (0.5489 x 0.5489 x 0.1036 at 0, 0, 4.2242), the picture `95487640247858`. Not yet seen in Studio
  wearing its picture (another lane was working live in the place).
- **One mesh, in the game (2026-12-11, Alan's go for the re-upload and the Secret level):** the pommel's light is now part
  of the one mesh with a glow picture, the Dragon's way (no new code; its strength is one number in
  `config/skin-shapes.json`, 0.6 for now). Uploaded again: mesh `94009962897084` (box 7.0589 x 1.3393 x 8.4), colour
  picture `107780197784736`, glow picture `113230406101422` (a single white dot on black); the three earlier assets are
  unused. Seen in Studio wearing its picture. Registered as `noob_blade` (it is its own hit shape, as the Dragon is),
  with its screen-size rows for all six bodies and its underside measured. No noob, no own guns and no trail yet: it
  flies with the plane's own guns under it.
- **The Secret level (2026-12-11):** rules and hangar as the
  [decision](../decisions/2026-12-10-beta-tester-reward-noob-blade.md) says; details on
  [planes and hangar](../systems/planes-and-hangar.md). The line is a stand-in ("You slept in that day and missed
  school.") until Alan words it. The crayon drawing is made by `.planning/secret-skins/build/shape.py` (Blender: the
  bare shape from a side-top angle) and `crayon.py` (details rubbed out, wobbly outline, fat strokes with bare paper
  between); shown to Alan on the real screen (`.planning/secret-skins/mystery/hangar-mock.jpg`); **not uploaded yet**, so
  the game shows a "?" on the sheet until its picture id is in `config/looks.json` (`mystery`).
- **The noob (2026-12-11; OK'd by Alan on the second film: "It looks good to me lets do the weapons now"):** Alan, on the first pictures: "the lack of the noob in
  the image and also on the model". Built in the game as six plain Roblox parts with the old face
  (`src/client/NoobRider.luau`; no upload): hanging on face down over the grip with his legs flapping, and sitting up
  facing backwards, waving, for 3 seconds after an enemy's shot passes within 12 studs (both numbers Claude's). His size
  is 0.45 studs a stud of his, between the Blender stand-in (0.35) and the pose sheet's chaser view (0.49). Shown to
  Alan: `.planning/secret-skins/noob-rider-poses.jpg` (six views), `noob-rider-flip.mp4` (the move), and
  `noob-rider-hangar.jpg` (in the hangar's photo). Seen in Studio's Edit and in the hangar in Play; **not yet seen in
  flight, and the shot-at trigger has not been run in a match.** **Alan's notes on the first film (2026-12-11):** "smooth
  animations between each pose", "make his whole body move when he's flapping barely holding on, right now it looks
  like he's swimming in the air", "his legs move too fast". Second build: his hands and shoulders stay fixed on the
  handle and the whole of him streams behind like a flag (the body swings about 1.7 times a second, a quarter of the
  old kick's speed, the legs a beat behind, a little fishtail, head held level); the move up takes 0.9 s and the drop
  0.75 s, eased at both ends, rising first and turning as he rises. Film redone at 24 pictures a second, with
  `noob-rider-frames.jpg` (one flap beat, the move, the wave). **Alan OK'd this build from the film** (he was away from
  the PC; not yet watched by him in flight). The hidden Secret's crayon drawing has no noob in it
  yet: it is redrawn with him once his poses are OK'd, then uploaded.
- **Gun plan OK'd (Alan, 2026-12-10):** the skin draws its own gun picked by the weapon itself (ten small 2008-style
  guns, one a weapon) in place of the three-by-weight models; each fires its shot from the list above; the classic
  click on every shot, the oof on a fold; damage, speed, where the shot starts and the hit shapes do not change.
- **The guns are the real old Roblox tools (Alan, 2026-12-11).** Claude first drew ten block guns in Blender; Alan: "I
  thought the guns didn't need to be built in blender? And if we are they need to look more like the 2008 models they
  are representing." The classic tools are Roblox's own models, free, and six use shapes built into Roblox
  (`rbxasset://fonts/rocketlauncher.mesh`, `slingshot.mesh`, `PaintballGun.mesh`, `trowel.mesh`, `timebomb.mesh`; the
  Superball is a plain ball): no Blender, no upload. Found in the free pack "Classic Brickbattle Weapons" (`17145671024`)
  and the Hyperlaser Guns (blue `130226880`, red `162707145`; mesh `130099641`); their scripts are stripped, only the
  handles are used. His rulings: "Pushing to 2013 is ok" (the lasers); the Eraser "cant use the same rocket launcher, it
  needs to look different it can use the rocket launcher partially but we can get creative with it"; "We don't have to
  use the exact modles just build with them or on top of them." First set shown to him built in Studio
  (`.planning/secret-skins/guns/guns-studio.jpg`, `guns-on-sword-studio.jpg`; `studio_sheet.py` rebuilds the sheets):
  Pencil = Rocket Launcher made fatter; Eraser = two small launcher tubes with the Timebomb as a seeker eye; Crayon =
  Superball in a brick socket; Paperclip = blue Hyperlaser with a long barrel; Staple = red Hyperlaser; Thumbtack =
  Slingshot hung fork down; Spitball = Paintball Gun; Popper = Trowel carrying tiny bricks; Pellet and Rubber Band =
  plain bricks (a tube of little superballs; a stack of flat plates). **Crayon ruling (Alan, 2026-12-11): the first ball (1.3 studs) was "way too large"; half size (0.65 studs) looked better, but he then asked whether the ball leaves with the shot: it does (every weapon's shot piece leaves and slides back on reload, `WeaponMotion.luau`), so the ball on the gun is the ball that flies and "does need to be large". The crayon's hit ball is 1.0 studs across (`projectile_radius` 0.5); three sizes shown (0.65 / 1.0 / 1.3, `.planning/secret-skins/guns/crayon-size.jpg`), **1.0 picked by Alan** (plate and collar scaled to match, factor 1/1.3 of the first build). **All ten looks OK'd by Alan 2026-12-11 ("The other nine are ok, build them")**.**
- **Shots and sounds built (Alan's yes to the table, 2026-12-11: "Yes build the shots and sounds").** Each weapon fires
  its old tool's own shot, as that tool's script makes it (colours and sizes read from the pack): `FireShot.luau`
  (`OLD`), picture `.planning/secret-skins/guns/shots-in-game.jpg`. **Sound changed from the plan above, his yes:** each
  real tool's own sound in place of one click for all (Paintball Gun, Slingshot, Superball's spring, the Rocket
  Launcher's whoosh and its explosion's boom, the Hyperlaser's shot for Staple and Paperclip); the three with no tool
  (Pellet, Popper, Rubber Band) keep the old fast click at three pitches. The oof is Roblox's `79348298352567`, heard
  by the Noob Blade's pilot on a fold. The shot piece leaves its gun and the next slides in on reload (`NoobGuns.fired`).
  Checked: 934 of 934 unit tests; all ten looks, the splat and the explosion staged in Play; the Crayon fired in a real
  flight (ball gone on the shot, back 1.7 s later, a 1-stud red ball drawn). **Not yet:** Alan's ear on any sound
  (pitch and loudness are Claude's numbers) and his look at the shots in flight; a paintball does not stay stuck to a
  plane (the game's own spit splatter does that), its splat only marks where it hit for a second.
- **Alan flew it (2026-12-11): "everything seems to be pretty okay", with notes, all done the same day.** The Staple's
  laser sound was "substantially louder than everything else" and the Paperclip's too (one recording): both halved, and
  pitched further apart (Staple 1.4, Paperclip 0.7): **"no weapon should have the same exact two sounds"**, so two
  weapons on one recording always differ in pitch. Thumbtack 10% quieter. The noob's head was a block all through the
  launch throw: the throw's copy of the plane dropped the mesh inside a part; fixed there and in the fold's and the
  desk photo's copies (`LaunchThrow`, `PlaneDeaths`, `DeskHangar`), which also keeps the old tools' shapes. **No bot may
  wear a Secret skin:** bots only draw from the four tiers in `config/looks.json` `bot_tiers`; a test now refuses
  "secret" there.
- **Trail (Alan, 2026-12-11):** mainly Tix and Roblox's sparkles, with a few old Roblox things floating in it now and
  then (Builderman's hat, classic gear): not constant, but about one in sight at a time. Real Roblox pieces found,
  all loading with no upload (`.planning/secret-skins/trail/real-items.jpg`): Builderman's hat is the Builders Club
  Hard Hat (`1080951`, mesh `1073659`, picture `112346870`); Bloxy Cola (`10472779`: mesh `10470609`, picture
  `10470600`); Gravity Coil (`16688968`: mesh `16606212`, picture `16606141`); Cheezburger (`16726030`: mesh `16646125`,
  picture `16432575`); Tix Bling (`382881521`: mesh `382877431`, picture `382877506`), Roblox's own Tix item, a jewelled
  TIX plate on a chain. Roblox made no plain Tix ticket model that Claude could find: the ticket itself is Alan's call.
  Beats sent to him for a yes; not built. **Concept pictures (Codex, at his ask, 2026-12-11):**
  `.planning/secret-skins/trail/trail-concept-behind.png` and `trail-concept-side.png` (brief: `prompt-trail.txt`;
  42,596 Codex tokens). They show yellow notched tickets printed "TIX", pink sparkles thick at the pommel, and one or
  two items floating (hard hat, coil, burger, cola). The craft and the noob in them are stand-ins, not our model.
  Waiting on his verdict.
- **Fold rulings (Alan, 2026-12-11, replacing "the oof when you fold someone"):** a Noob Blade that IS folded makes the
  oof; its pilot hears the old sword slash when they fold someone ("because you're flying a sword"). Both in the code
  (`Audio.luau`, `CombatEffects.luau`), not yet heard by him. **Not built:** on a fold "the paper plane folds up, but the
  noob on the plane breaks apart like the old Roblox ... he falls apart and then falls at the same speed as the paper
  ball", his parts seen with the ball. Beats to him first.
- **Trail concept OK'd (Alan, 2026-12-11: "that concept image looks fine ... make it look like that").** Items: a
  collection that rotates at random, never two of the same item in sight, 2 to 3 in the trail at a time; as one fades
  another comes out (not one a second). Tix asset, his question: Roblox made no Tix picture or ticket model for games
  (the icon lived on the website; nothing by the Roblox account on the Creator Store). Its own Tix art is on two
  avatar items: tiny printed tickets on the Tickets Tie, and the jewelled TIX plate of the Tix Bling (picture
  `382877506`, 256 px), which a `Texture` could show cut down to the plate on a flat part with no upload. A paper
  ticket printed TIX as in the concept needs one small upload. His pick pending.
- **Crayon drawing: A picked (Alan, 2026-12-11: "use drawing A"),** the same angle with the noob as a lump on the handle
  (`.planning/secret-skins/mystery/noob-blade-mystery-a.png`). **Uploaded on his go ("yes on the drawing"), 2026-12-11:**
  picture `84179323601717` (record `upload-a.json`), set as the Noob Blade's `mystery` in `config/looks.json`. In
  Roblox's review when uploaded; not yet seen on the hangar sheet in Play.
- **Noob breaks apart on a fold: beats OK'd (Alan, 2026-12-11: "yes on the noob"), not built.** (1) the oof; (2) the
  sword crumples into the paper ball as every plane does; (3) at the same moment the noob comes apart into his six
  pieces, popping a little apart and tumbling; (4) the pieces fall with the ball at its speed in a loose cluster and
  vanish when it does.
- **Tix for the trail: free Creator Store models exist (Alan found them, 2026-12-11; Claude had searched only pictures
  and Roblox's own account):** "TIX" `777737698` (a flat brown and gold ticket, by LeoGamer482, no scripts), "tix and
  robux" `110234253704865`, "Tix Pile" `8569466579`, "Box with Tix" `1811289304`. Next: insert, look at it and its
  picture, use it as the trail's ticket if it is clean. No upload needed.
- **Break-apart built (2026-12-11, late; seen by Claude in Play, not yet by Alan).** On any fold of a Noob Blade (a crash
  or shot down) the noob's six pieces leave the craft as it goes: they pop apart at 4 to 8 studs a second, tumble, fall
  with the paper ball's own start and gravity, bounce dully on the floor and fade with the ball (`PlaneDeaths.luau`
  `breakApart`; the pop and tumble are Claude's numbers). Shot down there is no ball (the craft tears as every plane
  does); the pieces drop the same way. Claude's call, for Alan to overrule.
- **Trail built: Tix Sparkles (`tix_sparkles`, 2026-12-11, late).** Out of the
  pommel: Roblox's own sparkle picture in pink, thick and short-lived at the pommel with a thinner long stream; Tix
  tickets fluttering (the free model "TIX" `777737698` read first: one yellow brick, the old Tix picture `53709155`
  on its front, no scripts; made thin here with the picture on both sides, nothing uploaded); and the collection of
  five old Roblox things (hard hat, Bloxy Cola, Gravity Coil, Cheezburger, Tix Bling, their own meshes and pictures),
  three in the trail at a time, never two the same, the next out as one fades. The hangar's trail picture draws the
  same pieces. **How it is owned (Claude's
  call, for Alan to overrule):** it comes with the Noob Blade as a Mythical's trail comes with its skin, so its owner
  may wear it on any plane; it is a Secret too, never sold, and is not on the Trails page at all until owned. Its
  name "Tix Sparkles" is a stand-in. To see both in Studio: Dev > Looks > "Noob Blade + its trail".
- **Trail's movement OK'd (Alan, 2026-12-11, on video: "i think its good").** His two notes on the way: "everything
  comes out too fast you cant tell what it is", then "they should swirl like they are stuck in a vortex". So the
  tickets and the old Roblox things ride along behind the sword (the trail's `effect` is `path`: nothing drawn, only
  the flight path; rows with `travel`, as the Pirate's coins), each in view about three and a half seconds, and circle
  the trail 0.6 turns a second in a funnel that widens to about the sword's length (`swirl`, in
  `PlaneTrails.piecePose`). A ticket only rocks, so its word reads. The pink sparkles stay where they are dropped.
  Not yet seen on screen since: the hangar's picture of the trail.
- **Break-apart OK'd (Alan, 2026-12-11, on video: "they're pretty good").** His one note was the sound of folding
  someone: "that explosion should be replaced with the sword sound", "a little bit louder", and "a double hit
  ... because it's too short to recognize". So a Noob Blade's pilot hears the Linked Sword's slash and then its
  lunge 0.3 s later (`old_slash`, `old_lunge` in `Audio.luau`, both files Roblox still ships) in place of the
  explosion (`kill`), at 0.8 against the slash's old 0.6; every other sound of a fold stays. To hear it: Dev > Sound >
  "Hear Noob sword (fold someone)". **Alan: "sounds good"** (2026-12-11); 937 of 937 unit tests after it.
- **The time capsule's rules are decided (Alan, 2026-12-12):** the five goals, the beta welcome at first join, progress
  on the hangar's crayon-drawing page, the sealed box in the desk's own hangar with the sword leaning on it, never
  obtainable again, a badge as well as the save, the opening built now:
  [decision](../decisions/2026-12-12-time-capsule.md). The number to watch: of players who finish 3 matches, the
  share who earn the capsule (not counted today; counting it is the first build step). **The box (his pick, "3 but with a lock"):** built as 39 plain Roblox parts, no Blender and no upload
  (`assets/models/capsule/time-capsule.rbxmx`, written by `.planning/secret-skins/capsule/build_box.py`, which holds
  every size): blue body, green lid with 16 studs, yellow ribbon and an open blocky bow, a grey padlock on a hasp at
  the front, a blank paper tag. Tried in the desk's own view in Play at the plane's scale (2.26), 24 studs right of
  the plane and 17 ahead of it, turned 15 degrees to the camera (`.planning/secret-skins/capsule/box-in-hangar-desk-view.jpg`; those placing
  numbers are Claude's). **Alan: "The box is good"**, but that picture's sword was the craft: "You have to actually
  put the actual Roblox sword. And lean it on the side of the box ... the flat part on the flat part of the box."
  So the model now carries the real Linked Sword (Roblox's own `rbxasset://fonts/sword.mesh` and
  `SwordTexture.png`, part `Sword`, 1.5 times its own size), tip on the floor, its flat against the box's side,
  leaning 22 degrees: `box-with-real-sword.jpg` (seen in Edit, and from the desk camera in Play: `box-real-sword-desk-view.jpg`; not yet seen by Alan there). The game now places it (below). Waiting on Alan's look,
  then the build (goals and save, the welcome, the hangar page, the box in the hangar, the opening, the badge).
  Still owed besides: Alan's own look at the skin in flight (size, the pommel light's strength, the
  noob at chase distance, the shot-at trigger in a real match); the line's wording. A place save is needed before any
  of it is in the published game.

## The goals (Alan, 2026-12-12)
Seven decided: open a chest (the free welcome chest counts); finish 10 matches; fold 25 planes; play on 3 different
days; fold a plane with 3 different weapons; finish in the top 4 once; find a hidden paper target. The eighth, by
his test (nothing else makes a player do it) and his yes the same day: save your own plane build in the hangar.
The box with the real sword and the welcome's reset wording have his yes too. Dropped by the same test: reach level 5, an assist, finish 3 missions (all happen while doing the others);
each mode once and scoring in the zone (the room's vote picks the mode, so a week may not offer it; the match
records already show modes). **To check when built:** every goal reachable in a week at the average playtime; a new
player owns three weapons early enough; what "top 4" means in the two team modes.

## The time capsule in the game
How it works, OK'd by Alan 2026-12-12 (his answers: [decision](../decisions/2026-12-12-time-capsule.md)).

| Goal | Counts when |
|---|---|
| Open a chest | any chest opens, the free welcome chest included |
| Finish 10 matches | a match that counted ends (the missions' rule: 2 minutes flown, 3 things done) |
| Fold 25 planes | that match's folds are added at its end; bots count |
| Play on 3 different days | a counted match is finished on that day (the game's day, as missions count it) |
| Fold a plane with 3 different weapons | at the match's end, each weapon that got a fold |
| Finish in the top half once | the top half of the end scoreboard, every mode, win or lose |
| Find a hidden paper target | one is hit in a counted match |
| Save your own plane build | the hangar saves a build that is not the starter plane |

Leaving mid-match loses that match's progress, as with missions. The numbers are `time_capsule` in
`config/economy.json`; the rules are `src/shared/Capsule.luau`. The save holds one small `capsule` record (missing =
nothing started); all eight done marks it earned for good. Counted for the dashboard as the custom event `Capsule`
(each goal done, "Earned", "Reached 3 matches"): the number to watch is users with Earned over users with Reached 3
matches.

**Built (2026-12-12):** the goals, their save and the count, 945 of 945 unit tests; the goal note on the main menu
(the yellow reward note: "Time capsule: 5 of 8 done!", the goal, where to see the rest; seen in Play). To try it in
Studio: Dev > Time capsule > "Next goal done", "All goals done", "Start over". **The welcome is built** (`src/client/BetaWelcome.luau`; Dev > Time
capsule > "Beta welcome"): two notebook sheets over the dimmed menu, the letter and the capsule's list with a taped
photo of the real box (the model, now in both project files as `Assets.TimeCapsule`), goals already done ticked, one
"Got it" button; a real save shows it once (`betaWelcome`), before the first-visit arrow. Seen in Play at PC size
and at a phone's size (that first build scrolled down to the button there; it no longer scrolls, see the phone check below). **Alan's look at the first build (2026-12-12): not passed.** "It needs to look like it was written on that
piece of paper": the words crossed the sheet's red margin line, the goal counts hugged the torn right edge, the box
sat off-centre in its photo. Rebuilt the same day: every line is broken by hand and stands on one of the sheet's 20
ruled lines (each measured on the picture; they are not evenly spaced), starts right of the red line and ends short
of the edge; tick boxes stay in their own rows; the photo's camera centres the box
(`.planning/secret-skins/capsule/welcome-on-the-lines.jpg`). Waiting on his second look. Still Claude's call: both
sheets are the same notebook picture. **Also from his look:** after "All goals done" no box stood in his hangar:
that piece is not built yet, and the note's "sealed in your hangar" line is ahead of it. **The box in the desk's hangar is built** (2026-12-12, `DeskHangar.luau` `showBox`): once the capsule is earned the
box with the sword stands right of the plane (24 studs) and ahead of it (17), on the floor, padlock to the desk
camera, at the plane's scale. Only its owner sees it (made on the player's own screen), nothing can hit it, and it
stays there while the plane is out. Dev "All goals done" puts it there at once, "Start over" takes it away (seen in
Play; the placing numbers are Claude's). **The goals on the hangar's Secret page are built** (`HangarCustomize.luau`
`capsuleSheet`): picking the "???" card shows the welcome's own capsule sheet in the stats paper's place (title,
the eight goals ticked with counts, the "stays locked" lines, the box's photo, then "3 of 8 done." or "All 8 done!
It's sealed in your hangar."), and the tape under the cards reads "Comes in your beta time capsule." in place of
the stand-in line (`secret-page-goals.jpg`; seen in Play). Claude's calls, Alan has not seen them: the sheet takes
the stats paper's place while that card is picked; the tape's wording.
**The phone check (2026-12-12, iPhone 17 Pro and Galaxy A06 sizes in Studio; pictures in `.planning/phone-check/`).**
Alan, on his own phone: the welcome "needs to fit on the entire screen. There should be no scrolling", and the
hangar's goals paper was too small to read ("make the note a lot bigger and move the save loadout button down";
the smallest writing is about the skins' names). So: the welcome never scrolls on any screen, both sheets show
whole and "Got it" is taped on the letter's empty last lines (writing 13 px on the iPhone size; the skins' names
are 14); on a phone the Secret page shows a short list on the same sheet (title, the eight goals with ticks and
counts on every second ruled line, "3 of 8 done." or "All 8 done!"; no intro lines, no photo) as big as the screen
has room for, with Save loadout moved under it (writing 16 px, was 7); the goal note at the menu is 1.4 times as
big on a phone (writing 24 px, was 17); the card's earned line reads "Earned!" on a phone (the long line shrank to
7 px); the box at the desk stands 16 studs right of the plane on a phone (24 put its padlock under the Repair
button). Two faults found on the way and fixed: the goals paper was drawn inside the binder's shrunk area (5%
small and left of its place, on a PC too), and the open hangar did not redraw when a goal was ticked.
**The welcome on a first visit, proven (2026-12-12; Alan: "make sure the beta note pops up on first visit").** A
Studio save never shows it, so in Play the game's own save was sent back to the menu marked as a real one that
had not read it: the welcome came up, "Got it" closed it, the server answered with it saved as read, and a second
never-read save in the same visit did not bring it back. It now shows only at the main menu (not over a match or
a lesson a player was sent straight into); such a player gets it at their next menu.
**The badge's giving is built, switched off** (`ProfileRuntime.luau` `update`): once `time_capsule.badge` in
`config/economy.json` holds the badge's id, a player whose capsule is earned is given it, asked again a minute
after a refusal and on every later visit (Roblox gives a badge only once). It cannot be tried before the badge
exists and the game is published. **A new game can read it:** Roblox's BadgeService page says a server can check
any badge for a player who is in that server. **Waiting on Alan:** he makes the badge in the Creator Dashboard
(free: 5 a day per game), or Claude makes it through Roblox's badge API on his go (the call exists; it needs the
"manage badges and spend Robux" permission, sent with expected cost 0). Tried 2026-12-12 on his go with the name
"First Fold Beta Tester": Roblox refused ("Scope not authorized"), the `.env` key has no badge permission, so
nothing was created. He then gave the key badge access and the same call went through: **the badge exists**,
"First Fold Beta Tester", id 3689029982141738, enabled, free, with the picked icon; its id is in
`config/economy.json`. Players get it only after a publish (his go). Its icon is his pick of three Codex concept
pictures ([decision](../decisions/2026-12-12-time-capsule.md)): the sealed box with a BETA TESTER banner, shrunk
onto more of its own blue paper so the banner sits inside Roblox's circle crop (`fit_badge.py`; the artwork is not
redrawn): `.planning/secret-skins/capsule/badge-icon-512.png`, as Roblox crops it `badge-icon-as-circle.png`.

## The beta welcome, draft 2 (2026-12-12; Alan: draft 1 "works", with the name and the reset line added)
Shown once, on a beta player's first visit, before the menu. Two papers and one button.

**Paper 1, "Welcome to First Fold!"** (under it, smaller: "The beta test of Fly Fight Paper")
> This game isn't finished. You are playing it early, and that helps us make it better.
>
> Things will change. Updates may change how weapons work, what things cost and how the game plays.
>
> We want you to keep your progress when the full game comes out. If the beta shows we need big changes, it may
> have to be reset. Your time capsule is yours either way.
>
> Thank you for testing it with us.

**Paper 2, "Your beta time capsule"** (the box's picture beside it)
> Finish these before the beta ends and the capsule is yours: (the goals, each with its tick box)
>
> It stays locked until the full game comes out. Then it opens: a secret skin and trail that will never be given
> out again.
>
> See your progress any time: Hangar > Customize > Skins > Secret.

**Button:** "Got it"

"Your time capsule is yours either way" is a promise: it is why the capsule is also a Roblox badge.

## More goals: the candidates Alan chose from (2026-12-12)
Each produces a number the beta is already set up to count. More goals means fewer players finish; the number to
watch (share of 3-match players who earn the capsule) shows if it is too many.
- Play each of the three modes once (which modes get voted in and finished).
- Save your own plane build in the hangar (do players use the builder).
- Finish 3 missions (do the daily and weekly missions get used).
- Reach level 5 (how many matches a level takes).
- Open a chest (do earned chests get opened).
- Help fold a plane, an assist (team play).
- Find a hidden paper target (do players find them at all).
- Score in Airspace Control's zone (does the zone mode make sense to players).

## Open
1. The skin's own gun per weapon: the game already swaps a skin's guns, but by weight (three models, light / medium /
   heavy; [planes and hangar](../systems/planes-and-hangar.md)); this skin needs one per weapon, and its own shots.
2. Which extra goals; the welcome's wording (draft above); the cheeky line's wording. Later, at the beta's end: the
   week's warning, the key, the click-to-open animation ([decision](../decisions/2026-12-12-time-capsule.md)).
3. The badge's icon and its making (Alan's go given 2026-12-12).

Back to [HOME](../HOME.md)
