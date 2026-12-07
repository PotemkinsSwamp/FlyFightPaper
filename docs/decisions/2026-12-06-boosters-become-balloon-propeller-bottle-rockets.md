# The three boosters become a balloon rocket, a rubber-band propeller and twin bottle rockets

**Decided:** 2026-12-06 (Alan, streak-save session)
**Status:** picked; concept art and model sheets drawn; how it works settled; propeller's measured plan OK'd; propeller built, painted, cut into its Roblox pieces and uploaded; in the game's files, spinning and swapping its band (no wind streaks, sound or new name yet); balloon's measured plan OK'd; balloon built and painted in Blender, cut into its Roblox pieces, preview OK'd and its nine files uploaded; in the game's files, shrinking with the tank, limp near empty, puffing on a top-up (Alan on the Play pictures and film, 2026-12-07: "the baloon looked good"; no air jet, sound or new name yet); bottles' measured plan OK'd; bottles built and painted in Blender, cut into their Roblox pieces, preview OK'd and their 13 files and 3 skin copies uploaded; in the game's files with their soda level since 2026-12-07 (no sound or new name yet); the caps' skin copy uploaded; the gush OK'd and in the game's files, seen in Play; since 2026-12-07 also in the game's files and seen in Play (tests 911): the balloon's air jet, the propeller's wind streaks, each booster's own sound and the three new names (Roblox products not renamed yet); Alan played them 2026-12-07: the old white streak removed on his word; the three OK'd changes are built and filmed in real flights the same day (tests 915): the bottles' spray and the balloon's jet and hiss for the whole hold, the airstream on the player's own screen; Alan on the three films: "yes to all three" (the spray, the jet, the airstream's numbers); Alan's answers 2026-12-07: loops, streaks, the propeller's sound and the caps under skins all right, the three sounds too loud: he set them by ear with a dev slider (balloon 0.15, propeller 0.2, bottles 0.15); frame rate with 12 planes not measured (Alan: "its good, i think we can move on"); the old models' 15 skin copies cleared from the game's files 2026-12-07

## Decision
- **Elastic Booster → Balloon Booster:** a balloon taped under the plane on a drinking straw (the school science trick);
  on Boost it shrinks and whooshes air out of the back.
- **Spool Booster → Propeller Booster:** a small plastic propeller at the back driven by a twisted rubber band, like a
  toy balsa plane; it spins for the whole boost, so the long boost shows.
- **Twin Elastic Booster → Twin Bottle Rockets:** two small soda bottles with paper fins strapped under the plane,
  spraying fizz on Boost; the biggest look for the strongest, heaviest boost.
- Speed, length, weight, price and level stay as they are (`config/catalog.json`); only the look and the name change.
  The new names go in with the new models (game and Roblox products, renamed in place), so a name never sits on the
  old picture.
- **Art and models (Alan, 2026-12-06):** the concept sheet (`.planning/boosters/concepts-2.png`) is art for the unlock
  pictures, not a model reference; the twin bottles sit side by side, not stacked. Models are built from orthographic
  model sheets (`.planning/boosters/sheet-balloon.png`, `sheet-propeller.png`, `sheet-bottles-2.png`) in Blender meshes
  (not Roblox parts: blocky, generic), concept-to-blender pipeline, propeller first, then balloon, then bottles.
- **The sheets' wrong views (Alan OK'd my calls):** the front and back views are drawn smaller, so sizes come from the
  side and top; the propeller's top view draws it sideways (built with its blades up and down, as side and back show);
  its front and back views stack the two sticks (built side by side, as the top shows); the bottles' fins lean forward
  in the side view (built swept back toward the caps, as in the concept).
- **The booster is the fuel gauge** (the tank: 4 / 7 / 5 seconds, full on spawn, drains while Boost is held, +0.5 s
  per speed bolt; every client animates every plane's booster from its `Boost`, `BoostMax` and `Boosting` attributes):
  - Balloon: shrinks smoothly as the tank empties and puffs up with each speed bolt; near empty it swaps to a limp,
    wrinkled balloon (Alan's pick); a straight air jet streams out of the back while boosting.
  - Propeller: really spins while boosting, then winds down; the orange rubber band swaps between tight, medium and
    slack with the tank; a speed bolt gives the propeller a quick backward wind-up twirl.
  - Bottles: soda sprays out of both necks while boosting even though the caps stay on (Alan: "it will use caps and
    will be just kind of unrealistic"); the soda level inside drops with the tank (see-through bottles; if Roblox's
    transparency sorting flickers, frosted bottles instead).
  - Sprays and jets are Roblox particle emitters, replacing today's plain boost trail; frame rate measured with 12 planes.
  - **The bottles' soda is a gush, not a trail (Alan, 2026-12-07, on the bottles' preview):** "a gush of soda coming out,
    not too much it shouldnt be like a trail"; "when the boost happens soda comes out in a gush". A short burst at the necks when a boost starts, small; nothing long streaming behind the
    plane. Its size and how long it lasts are not set: shown to Alan as a 3D preview with numbers before it is built.
  - Each booster gets its own boost sound: three licensed choices each for Alan.
- **Skins (Alan):** the skin's pattern goes on the balloon, the bottle labels, the propeller, the wooden stick and the
  blue strap; the straw, binder clip, rubber band, bottles, fins, tape and soda keep their own colours. **The bottles' caps wear the
  skin too (Alan, 2026-12-07, on the bottles in the game: "the caps should skin aswell");** before that they kept their green.
  **The balloon does not wear a skin (Alan, 2026-12-06, on a preview of it in Checkered Flag and Flame Decals: "the
  balloon shouldn't skin"):** the balloon, its limp twin and its neck stay red; the strap's two halves still wear the skin.
- **The propeller's measured plan (Alan OK'd, 2026-12-06;** piece map, cards and pictures in
  `.planning/boosters/propeller/`): 11 pieces built to the sheet's side and top views. At today's booster spot the top
  blade cut into the belly on four of six bodies, so (Alan's idea) the propeller sits **just behind the body's back
  end**; on the Standard Mk2 and the Heavy, whose deep bellies the stick would hit, as far back as the stick clears
  (0.33 and 0.77 studs short of the end). The strap is 0.06 studs (model scale) taller than drawn so tails 1-5 clear
  the top blade (gap 0.11 or more). The front and back views' wide flat band loops are ignored (built as the round rope
  the side and three-quarter views draw). Motion: 5 turns a second while boosting (faster strobes at 60 frames a
  second), winding down to a stop over 1.2 s; a speed bolt turns it one full turn backward in 0.3 s; the band is tight
  (as drawn, 9 coils) above two thirds of the tank, medium (5 coils, sags 0.06 studs) down to a third, slack (2
  coils, sags 0.15) below (Alan picked 9 / 5 / 2 after I found I'd miscounted the drawn coils as 15); short white wind streaks curl off the blade tips while it spins.
- **The painted propeller on the starter (Alan, 2026-12-06, on the Blender preview** `.planning/boosters/propeller/preview/for-alan.jpg`): "Soften
  the hard black lines. Because even on our paper airplanes, we don't have hard lines like that": no dark outlines on any
  booster, soft edge shading instead (the planes' own creases are about 10% darker than their paper). Size stays as
  planned ("I suppose the size is fine": 2.64 studs on the starter, about 25 px across from the chase camera). The wood
  is a paler craft-stick tan (230, 194, 136) than the sheet's gold, so it stands apart from the orange band. Stopped,
  the blades rest at 45 degrees (upright, the top blade hid against the stick from behind). He OK'd the updated
  preview the same day: "yes, go ahead with the Roblox pieces" (the upload itself still needs its own go).
- **The propeller's Roblox pieces (2026-12-06; Alan saw them assembled on five builds and said "yes, go ahead with the upload": 14 files, all approved):** nine pieces wearing the one
  picture: the two sticks, the tapes, the strap's left and right halves (they take the team colour: red left, blue
  right in free-for-all), the wire (hook and shaft), the propeller (bead and blades: the piece that turns) and the
  three bands. A skin's pattern goes on the sticks, strap halves and propeller (their skin copies). Its spot per body,
  measured against every tail and wing set (`booster_preview.py spots`; studs at game size): the propeller's middle
  0.15 behind the body's back end on the Classic Fold, 0.13 on the Swift and Racing Folds, 0.22 on the Toilet Roll
  Gunship; 1.22 ahead of it on the Cardboard Gunship (the planned 0.77 at that body's scale) and 0.77 ahead on the
  Courier Fold (the plan said 0.33: there the strap stood half under a step in the belly; now it is wholly under it).
  The strap's top is sunk into the belly until its back edge touches too where the turning blades keep 0.08 studs
  from the belly and every tail (0.18 and 0.23 on the Courier Fold and Cardboard Gunship, 0.07 on the Toilet Roll);
  on the Classic, Swift and Racing Folds the tails leave room for only 0.04, so a 0.10 to 0.12 gap stays at the
  strap's back edge, as in the preview Alan OK'd. Whole-shape skins are not checked yet: that needs the pieces in Studio.
- **Shots and crashes (Alan, 2026-12-06):** the Propeller Booster counts as part of the plane the way today's boosters
  do: its sticks, strap, tape, wire, the tight band and the propeller in its resting pose can be hit and can crash; the
  two bands that are not showing do not count.
- **How the bands swap (my method, 2026-12-06):** the plane itself carries only the tight band; the medium and slack
  bands wait in the booster model's spare folder and each player's screen will draw them in the tight one's place. So
  the server never has a hidden band to hit or crash into.
- **Shown to Alan 2026-12-06, who said "That looks good" and gave no ruling on these, so they stay as they are:** under a whole-shape skin the booster hangs by its strap from the skin's
  belly. Spinning, the blades would reach 0.11 to 0.13 studs into the Dragon's belly on the two gunships and just touch
  the Stealth's; hanging it lower there would leave the strap floating by as much. Under the Shark Jet no booster
  shows at all, old or new: that skin's belly line is wrong, a fault from before this change.
- **The balloon's measured plan (Alan OK'd all five points, 2026-12-06: "OK, go ahead and build it";** piece map and
  pictures in `.planning/boosters/balloon/`): seven pieces (balloon, neck, straw, two tapes, strap, clip body, one wire
  handle) built to the sheet's side and top views. The straw runs through the strap, whose two walls come down to the
  balloon (the side view draws it floating on the straw); its flat top stays where drawn, so the strap is 0.64 studs
  tall on the starter. Size as the sheet: 2.64 studs long and 1.51 wide on the starter, hanging 1.89 under the belly
  (today's Elastic Booster: 1.11), at today's booster spot on all six bodies with every tail and wing set. Motion: the
  balloon thins faster than it shortens, about its top-back point: length = the tank's share to the power 1/6, fatness
  to the power 5/12 (half tank 0.89 and 0.75; a quarter 0.79 and 0.56; 15% 0.73 and 0.45), then the limp balloon takes
  over; the knot and the clip ride up with its neck (0.18 studs at most) and stay up while it is limp; a speed bolt
  puffs it to its new size with a 10% overshoot over 0.25 s. Shots and crashes: the straw, strap, tape, neck and clip
  count as part of the plane; the balloon itself does not. The limp balloon has no sheet: built from the concept's
  lower-left drawing. My calls under "sizes from the side and top": balloon length from the side, tape length from the
  top, clip body length from the side; the clip has one handle lying flat (the side view draws its loop turned to face
  us, which I first read as two handles); the strap is 8 px wider than drawn with thinner paper (0.09 studs) so the
  straw fits between its walls.
- **The painted balloon (Alan, 2026-12-06, on the Blender preview** `.planning/boosters/balloon/preview/for-alan-1.jpg`
  and `for-alan-2.jpg`): "yes, go ahead with the upload". Its picture and eight pieces are uploaded (9 files, all
  approved; ids in `assets/models/planes/booster-balloon/uploads.json`): balloon, limp balloon, neck, clip (body and
  wire), straw, tape and the strap's two halves (team colours). A skin's pattern goes on the strap halves only (Alan's later ruling, under
  "Skins"): those two skin copies were uploaded on 2026-12-07 with the bottles'. One reviewer pass before he saw it
  ("fix first": the clip's wire floating, a plain box for the clip, no shine on the balloon); fixed, not reviewed
  again. Left as it is: seen from straight above, the strap shows two notches where the straw passes (hidden against
  the belly in play).
- **The bottles' measured plan (Alan OK'd all six points, 2026-12-06: "OK, build it";** piece map, cards, exceptions and the six questions
  in `.planning/boosters/bottles/map.json`, picture `piece-map.png`): nine pieces (two bottles, caps, soda, labels,
  two tape bands round both bottles, the strap, two tape tabs, two down fins, two side fins), 2.64 studs long on the
  starter like the other two, 1.24 across, hanging 0.88 under the belly. Decided as I recommended: the strap
  as the side and top views draw it (a block over the valley, taped front and back) against the front view's bridge;
  the bottles 0.63 across (top, front and back views) against the side view's 0.70; the soda full to the shoulder at a
  full tank, sloshing 10% high for a quarter second on a top-up; plain see-through bottles; side fins at mid height.
  **Built 2026-12-07** (`tools/art/bottle_booster.py`, 3,956 triangles, one picture; every piece matches its card): the
  fit is ray-tested and it sits at today's booster spot on all six bodies with 0.11 to 0.31 studs of room under
  every belly, tail and wing set. Cut into twelve Roblox pieces in `assets/models/planes/booster-bottles/` (bottles,
  soda under the body and under the shoulder, left and right, caps, bands, labels, tape, fins, strap halves; skin copies for the labels and the strap).
  My calls: bottles 0.61 studs across and 4 px into each other (the pair is the top view's 1.24 across); the label
  is one sleeve pair looping round both bottles; the soda is squashed toward the bottle's bottom as the tank
  empties and narrowed just enough to stay inside the plastic (geometry, not a new number). One reviewer pass
  (2026-12-07, "fix first": at low levels the soda came out through the plastic under the shoulder). Fixed, not
  reviewed again: the soda is two pieces a bottle and the shoulder's piece also draws back toward the body as the
  level falls; deeper blue soda under clearer plastic (65% see-through); softer base bumps (30 sides); the label
  meets the bands. Left as measured: the shoulder's line and the tape tabs' length (both within 2 px of the sheet's
  numbers), and "half" sits just under the bottle's middle (half of an 85% fill). Preview:
  `.planning/boosters/bottles/preview/for-alan-1.jpg`. **Alan on that preview (2026-12-07): "yes, go ahead with the
  uploads":** the picture and twelve pieces are uploaded (all approved; ids in
  `assets/models/planes/booster-bottles/uploads.json`), and five skin copies with them: the bottles' label and strap
  halves, and the Balloon's strap halves (`config/skin-pieces.json`, looks in `skin-looks.rbxmx`).
- **The bottles in the game (2026-12-07):** `plane_pieces.py` builds `boost_twin` from `booster-bottles/` (the old Twin's
  pieces left `pieces.rbxmx`); the bottles are plain green plastic, 65% see-through; `BoosterMotion` draws each soda piece
  squashed toward the bottle's bottom by the tank's share and narrowed to stay inside (`BoosterSpin.soda`), the
  shoulder's piece also drawn back toward the body; no soda shows at 2% and under. My call on the slosh: the level jumps
  to its new height and stands a tenth of the full height over it at the middle of the quarter second (never past full);
  easing up from the old level, as the balloon does, showed only 2% over. Checked in a muted Play: 904 tests, six bodies,
  six levels, both teams, three printed skins (label and strap wear them), the Hot Rod (the soda follows the booster
  where the skin puts it), and one real flight holding boost (soda 0.85, 0.67 ... 0.02 at the same tank readings, gone at
  empty). Pictures and film: `.planning/boosters/bottles/in-game/`. **Alan, seeing it: the caps wear the skin too.** Their
  skin copy is cut after the label so the label's wrap sets the pattern's size, with the end faces wrapped as well (laid
  flat, each cap's end showed as a dot of another colour); preview
  `.planning/boosters/bottles/preview/for-alan-2-caps-wear-the-skin.jpg`. Under a skin the caps lose their ridge lines
  (a skin copy carries the pattern only, like the label). **Alan (2026-12-07): "yes upload the caps":** uploaded, approved
  (ids in `skin-sheet/uploads.json`), added to `config/skin-pieces.json` and the 30 printed skins' looks.
- **The gush's beats (Alan, 2026-12-07: "yes to the gush beats"):** (1) boost starts: a short burst of soda shoots
  straight back from each cap, about one bottle long, strongest in the first quarter second; (2) over the next half
  second it thins, breaks into a few drops that fall away, and fades, never reaching past two bottle lengths; (3) while
  boost is held after that: nothing (a steady stream would read as the trail he ruled out); (4) boost stops: nothing;
  the next boost start gushes again unless the tank is empty. The caps stay on. **3D preview with numbers (2026-12-07):** the first one (14 balls a bottle at 13.5 studs a second, falling as they
  went) Alan turned down: **"the gush should come out more like a gush in a cone like theres pressure, yours is a
  drbble".** The second (waits for his OK; `.planning/boosters/bottles/gush/`: film at real speed and 4x slower from
  three views, stills, `numbers.json`), on the Classic Fold: 44 plain balls a bottle, about 45% white foam (more toward
  the cone's edge), at a steady rate for 0.28 s, then cut off; 36 studs a second out of the cap inside a cone 18
  degrees off straight back, stopped fast by the air (one bottle length out after a tenth of a second, nothing past
  1.6); each ball 0.24 studs wide at the cap and 3.5 times as long, so they run together into a jet, swelling to 0.36
  and shrinking to nothing in 0.12 to 0.22 s; almost no fall (6 studs a second squared); all gone half a second after
  boost starts. Beat 2 so becomes: the pressure cuts off after about a quarter second and the last drops are gone by
  half a second. The balls ride with the plane, so speed cannot string them into a trail. The white streak every
  faster-than-its-build plane already drew (`CombatEffects`, `BoostTrail`) was left as it was (removed later the same day on his word, below). **Alan on the second preview
  (2026-12-07): "yes build the gush".** Built to those numbers (`BoosterSpin.GUSH`, drawn by `BoosterMotion`): the balls
  are plain parts with Roblox's own ball mesh (nothing uploaded), taken from a pool shared by all planes, moved in the
  caps' own frame so they ride with the plane, the fall alone straight down; the same balls on every screen. A plane
  first seen mid-boost does not gush; letting go mid-gush lets it play out. **Seen in Play (2026-12-07, tests 907/907):** it starts with
  the boost, is gone in half a second, none while held or on an empty tank, straight out the back in a real flight;
  from the pilot's own view it is hard to see (small, under the plane, behind the white boost streak). The caps wear
  the printed skins there too. Pictures and film: `.planning/boosters/bottles/in-game/` (`for-alan-4`, `for-alan-5`,
  `gush-in-play.mp4`); Alan's verdict not in yet.
- **The balloon's air jet, beats (Alan, 2026-12-07: "yes to both beats, jet shrinks with the balloon"):** (1) boost
  starts: a thin, straight, pale jet of air shoots out of the back of the straw; (2) boost held: it stays on with a
  faint flicker and rides with the plane, never a trail left in the sky; (3) as the balloon shrinks the jet gets
  shorter and thinner with it; (4) boost let go or tank empty: it thins away in about a fifth of a second; no jet from
  the limp balloon. **3D preview with numbers (2026-12-07, waits for his OK;** `.planning/boosters/balloon/jet/`: film from
  three views, stills, `numbers.json`), on the Classic Fold: out of the balloon's neck under the clip (I had written
  "the straw" in the beats; the straw is not joined to the balloon, so the sheet shows both and he picks), 2.2 studs
  long at a full balloon (the balloon is 2.25), 0.2 studs wide at the neck widening to 0.5, half see-through white
  fading to nothing, made of 60 puffs a second lasting 0.16 s each (about 10 at once, each reaching 12% more or less:
  the flicker), at most 2 degrees off straight back; length and width times the balloon's fatness (2.1 studs at 85%
  of the tank, 1.6 at half, 1.1 at 18%); none at 15% and under.
- **The propeller's wind streaks, beats (Alan, same words):** (1) boost starts: once the propeller is up to speed a
  short white curved streak appears behind each of the two blade tips; (2) boost held: the two streaks stay, circling
  with the blades, faint, each a short arc; (3) boost let go: they fade as the propeller winds down, gone in about a
  third of a second; none on the last slow turn, none on a speed bolt's backward twirl. **3D preview with numbers
  (2026-12-07, waits for his OK;** `.planning/boosters/propeller/streaks/`): each streak trails its blade tip over 70
  degrees of the blades' circle (0.69 studs out), 0.07 studs thick at the tip tapering to 0.02, 45% solid white fading
  to nothing, its tail curling 0.25 studs behind the propeller; ten plain stretched balls a streak, turning with the
  propeller; they fade in above 72% of full speed (there 0.1 s after boost starts, gone 0.34 s after it stops).
- **Boost sounds, candidates measured in silence (2026-12-07; all Pro Sound Effects, free library; Alan has not picked):**
  balloon: Medium Pressure Air Release 4 (`9116495977`, 4.8 s, steady hiss, loudness 20-38), Air Release 6 (`9116496074`,
  5.0 s, 20-37), Jet Boots Pneumatic Air Hisses 1 (`9114887944`, 3.9 s, two uneven bursts, peak 184); bottles: Water Hose
  Gun 3 (`9120560453`, its first half second, about 130), Spray Propellant 1 (`9119526231`, 0.6 s, a 0.1 s spurt, peak
  147), Aerosol Spray 19 (`9113045240`, 0.5 s, peak 26); propeller (the library has no toy propeller; weak matches): Toy
  Car Starts And Stops 2 (`9120213846`, 8.3 s, loud from 1.0 s), Toy Car 5 (`9120214116`, loud from 2.5 s), Robot Servo 3
  (`9118399720`, 4.0 s, steady 36-55). The game's coin ding peaks at 200, so the quiet ones need their volume raised.
- **Alan on both previews, the names and the sounds (2026-12-07): "jet from the neck, yes to streaks and names. for sounds 3,
  1, that startup of 1".** Built to the previews' numbers (`BoosterSpin.JET`, `STREAKS`; drawn by `BoosterMotion` with
  the gush's pooled plain balls, made see-through; nothing uploaded). The jet's puffs come at a steady rate from the
  neck's back end while the plane boosts and the balloon is not limp, and play out for 0.16 s after. Each streak is
  ten balls fixed to the turning propeller. **Names in the game's files:** Balloon Booster, Propeller Booster, Twin
  Bottle Rockets (`config/catalog.json`); the Roblox products are renamed when the sale goes live (his go then).
  **Sounds** (`Audio.ride`: the sound sits on the plane, heard by anyone within 250 studs, fades out in a sixth of a
  second): balloon = Jet Boots Pneumatic Air Hisses 1 while the jet blows; bottles = the first half second of Water
  Hose Gun 3 with each gush; propeller = Toy Car Starts And Stops 2 from its start-up half a second in, running on
  while boost is held (my reading of "that startup of 1"; 7 s of it, as long as the tank). Loudness 0.4 / 0.4 / 0.45:
  my numbers, under the weapons; Alan has not heard them in the game. **Seen in Play (2026-12-07, tests 911/911):**
  jet at 100 / 50 / 20% of the tank and none when limp, on two bodies; streaks on two bodies, trailing the tips and
  0.21 studs behind the propeller, there by 0.1 s and gone by 0.6 s after; in real flights each sound started with
  its effect and stopped after it. From the pilot's own view the jet and the streaks are small, like the gush.
  Pictures and film: `.planning/boosters/balloon/in-game/for-alan-3-air-jet-in-play.jpg`,
  `propeller/in-game/for-alan-5-streaks-in-play.jpg`, `jet-and-streaks-in-play.mp4`.
- **A booster's effect and sound last as long as the boost works (Alan, playing them, 2026-12-07:** "the animation and
  the sound needs to keep going as long as the boost is held. It shouldn't be a burst"; the bottles' burst "gives the
  impression that the boost is no longer working"). This reverses the gush's beat 3 (nothing while held). Not built yet:
  the bottles need a spray for the whole hold, and the balloon's jet and sound stop at the limp point (15% of the
  tank) while the boost runs 0.6 s more; both are put to him as beats. The propeller already runs the whole hold.
- **The white streak behind a fast plane is gone (Alan, same play:** "we need to edit that away because it blocks you
  from being able to see the booster ... just an opaque white line"). It was `BoostTrail` in `CombatEffects`, older
  than these boosters; removed 2026-12-07 for every plane (boost, speed power-ups, dives), checked in a Play flight.
  In its place he wants something "more like an airstream", maybe "something with your camera to make it feel like
  you're moving faster ... airstream around": not designed; beats go to him first.
  [Playtest](../playtests/2026-12-07-boosters-in-play-effects-and-sounds.md).
- **Beats for the three changes (Alan, 2026-12-07: "yes to all three"); built the same day (next bullet).** *Bottles, a spray for the
  whole hold:* (1) boost starts: the same pressured cone bursts out of both caps, with the spray sound; (2) boost
  held: the spray keeps going in the same cone, about half as thick as the first burst, the sound running on; (3)
  boost let go or tank empty: it cuts off, the last drops gone in about a fifth of a second, the sound fades. Built
  straight in the game and shown to him on film (he knows the look). *Balloon:* a small jet and the hiss carry on from
  the limp balloon until the tank is empty; the hiss's steady part loops so it has no quiet gap. *Airstream (in the
  white streak's place, only on the player's own screen):* (1) boost starts: thin see-through wind lines start
  streaming past the edges of the screen, from ahead of the plane back past the camera; the middle, where the plane
  and its booster are, stays clear; (2) boost held: they keep streaming, more and faster the faster the plane goes,
  the view staying slightly widened as today; (3) boost stops: they thin out and are gone in about a third of a
  second. It also shows on speed power-ups and dives, and replaces `ChaseCamera`'s few faint speed lines; other
  players see only the booster's own effect. Its sizes and counts are not set: a film in the game with numbers goes
  to him before it is final.
- **The three changes built (2026-12-07, tests 915/915; films from real flights in `.planning/boosters/whole-hold/`).** *Bottles* (`BoosterSpin.GUSH`, `gush`): each cap sprays for as long as its plane boosts
  with soda in the tank: all 44 balls in the first 0.28 s as before, then the same balls at half that rate (about 13 a
  cap out at once, the burst peaks at 28); the last is gone 0.22 s after it stops. Read in a real flight: 56 balls at
  the burst, 21 to 30 for the whole 5 s hold, none 0.17 s after the tank ran dry or the boost was let go; a plane first
  seen mid-boost shows the held spray without the burst. *Balloon:* the jet no longer stops at the limp point; the
  limp balloon keeps the smallest jet (the size at 15% of the tank, about a stud long) to the end: 9 to 10 puffs from
  full to empty, gone 0.15 s after. *Sounds* (`Audio.ride`, a definition's `loop`): both go round their recording's
  steady part until the boost stops, then fade in a sixth of a second. Measured in tenths of a second: the bottles'
  recording is a loud burst to 0.8 s and an even spray to 3.2 s (it loops 1 to 3 s); the balloon's hiss dies away by
  1.7 s, has a quiet gap and a second burst, so its steadiest stretch (0.8 to 1.2 s, about a third as loud as its
  start) loops: a short loop that may be heard as a flutter. Checked by the recording's position each frame, not by
  ear (the runs were muted): Alan listens in his own Play. *Airstream* (`src/shared/Airstream.luau`, drawn by
  `ChaseCamera`; the old speed lines are gone, they were squeezed too thin to see): plain white see-through lines,
  each 4 studs long and 0.16 thick, 65% solid at its strongest, start 16 studs in front of the lens (nearer than the
  plane, so the town cannot hide them) and come straight at it at 40 to 64 studs a second, so on the screen each only
  moves outward; none starts in a box round the plane and its booster (measured in Play, with room). Up to 100 start a
  second at the top speed (about 22 out at once, about half of them inside a wide screen); the Balloon gets 87 a
  second, the Propeller 75, a dive at most 62; none under 6% over the build's speed. Each lasts 0.3 s at most. Letting
  go of the boost, or the tank running dry, ends them at once (gone 0.2 s after in the flights) although the plane
  coasts faster than its build for about three seconds more; a speed bolt or a dive blows them by speed alone. The
  airstream's numbers were mine, put to him with the film. Tried and dropped: Roblox's own particles
  (cannot be made long and thin), lines 40 studs out (hidden behind buildings), thinner or fainter lines (not seen
  against the cream walls), a glowing white (reads as a laser), pencil-grey lines (lost on dark buildings).
- **Alan on the three films (2026-12-07): "yes to all three".** Asked: are the bottles' spray and the balloon's jet
  right on film; is the airstream right as it is (its numbers kept until he has flown it); how do the two looping
  sounds sound in his own Play. His yes settles the first two: the spray, the jet to the empty tank and the
  airstream's sizes and counts stand. The third was not a yes-or-no question and he gave no notes on the sounds:
  whether he has heard them is not known, so the loops (the balloon's short one most of all) are still his to judge
  by ear, with the three sounds' loudness.
- **Alan's answers, asked once (2026-12-07):** the two looping sounds: "Both fine". The propeller's streaks and its
  sound (my reading of "that startup of 1"): "Both right". The caps under skins: "Fine". Loudness: "they need to
  come down just a slight bit they are a little too loud but only slightly", and he asked for a dev button with a
  slider, to hear each sound on a loop in the game and set it himself. Built the same day: Dev menu > Sound > Booster
  loudness (`DevTools`; `Audio.audition` loops a booster's sound as its own pilot hears it, `Audio.level` sets how
  loud, for the loop and every boost after; `[` and `]` move it while the mouse flies the plane). Checked in a muted
  Play: the loop goes round its steady part, the bar and the keys move the loudness, tests 915. **His numbers, set by ear in his own
  Play the same day: "balloon 15, prop 20, bottle 15"** = 0.15 / 0.2 / 0.15 (from 0.4 / 0.45 / 0.4), written into
  `Audio.luau`.
- **Frame rate with all 12 boosting: not measured (2026-12-07).** Alan: "ok its good, i think we can move on". The
  test was built and tried once with Studio behind other windows, so it gave no frame rate, only counts: all 12
  planes carried the Twin Bottle Rockets; about 310 soda balls out while held (26 a plane), up to 672 in the opening
  bursts; draw calls about 480 with no boosts, 810 held, 1,100 in bursts; triangles 375,000 / 685,000 / 830,000 (each
  ball is drawn on its own, about 1,000 triangles). Whether that costs frames is not known. How to build the test
  again: [lessons](../workshop/lessons.md) ("All 12 planes boosting").
- **The old boosters' skin copies are cleared (Alan, 2026-12-07: "Yeah, clear the booster leftovers").** The 15
  printed copies of the old models (accent, cardboard and paper pieces of each booster) are out of
  `planes/skin-sheet/` (files, `uploads.json`, the builder's list), `config/skin-pieces.json` (108 -> 93 pieces)
  and `planes/skin-looks.rbxmx` (450 looks fewer: 15 pieces x 30 printed skins), and out of the open Studio; the
  place was saved to Roblox with that the same day (version 1553, his go, not published); the working file on disk
  drops them with its next File > Save to File. Left alone: the old models' own
  source files in `planes/set/` and `planes/paper-set/` (not in the game), and their uploads on Roblox.
- **Order (Alan, 2026-12-06, with the propeller spinning in the game):** "next we need to make the other two boosters":
  the balloon and the bottles are built and put in the game before the propeller's sound, wind streaks and new name;
  those are then done for all three together.

## Why
Alan, on the product pictures: "what are those things? They do not look like something that gives boost"
([earlier decision](2026-12-06-shop-live-prices-and-beta-account.md)). Each pick is a real object that obviously pushes
something, and its size grows with its weight (Alan's rule: gear reads from the real object, weight shown too).
