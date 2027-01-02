local Root=game.ReplicatedStorage.FlyFightPaper
local Lines=require(Root:WaitForChild("Shared"):WaitForChild("Lines"))
local Sounds=game:GetService("SoundService")
local Audio={}
-- {sound, playback speed, volume, seconds to play (default .22), start = seconds into the recording to begin at}. A number is a Creator Store sound, mostly Pro
-- Sound Effects (licensed for Roblox): paperclip "Key Dings Metal Clinking 11", staple "Air Stapler Gun 2", pellet
-- "Blowgun Chuff", eraser "Magic Zoom Up Sharp Tubular Whoosh 8", near miss "Whooshes Fast Wipes 3", death "Paper
-- Packet Unfolding Crumpled Sheets 4", start a school bell, purchase "Coin Collect 2", finish "Pealess Whistle Fox 40 4",
-- fan "Drone And Whir Unbalanced Fan 1", land "Box Grab 25"; rubber and the lock beeps are Roblox's own classic
-- "Rubber band sling shot" and "electronicpingshort". Text = Roblox's built-in sounds. Added 2026-10-13 (Alan's
-- notes 8-13): paperclip charge "Electric Arcing 6", torn paper "Paper Tear Fast Harsh Rip 1", shots in flight
-- "Zip Bys Airy Rips 26". `after` = {sound, seconds later} plays a second sound (pencil: band thwap, then the pencil).
-- The newer weapons' own sounds (Alan's picks 2026-11-07, ProSoundEffects): Popper "Balloon Pops 2", Thumbtack "Nail Gun
-- Pneumatic Air Bursts 4", Crayon "Magic Poofs Thumpy Wheezy Exhale 2", Spitball "Cake Wet Splats 4".
-- Weapons' recordings are levelled to one loudness (WEAPON); missiles (eraser, pencil) are louder (MISSILE); the stapler
-- a touch quieter. On top of that a shot's loudness goes by the weapon's weight (LOUD, Audio.shot).
local WEAPON,MISSILE=.4,.7
local FAN_WHOOSH_SHARE=.25 -- how much of the speed whoosh plays inside a fan's updraft
local WEAPON_HEARING_STUDS=250 -- other planes' weapons are heard only this close (Alan's note 12)
local definitions={
 pellet={110204084658828,1.3,WEAPON},popper={9113263758,1.1,WEAPON,.35},staple={9113075143,1,WEAPON*.85},thumbtack={9117050945,1.2,WEAPON*.9,.35},crayon={9116406643,.9,WEAPON*1.3,.6},spitball={9113663566,1.1,WEAPON,.45},rubber={12222103,1.1,WEAPON},
 -- Paperclip (Alan 2026-10-19): the metal ting the instant it fires, louder, with a soft railgun zap under it (it
 -- used to be a quiet zap with the ting 0.15 s later, after the shot had gone).
 paperclip={9116163687,1.25,WEAPON*1.5,.6,after={"paperclipzap",0}},paperclipzap={9114237705,1.4,WEAPON*.7,.35},
 eraser={9125648149,1,MISSILE,.7},pencil={12222103,.75,WEAPON,.25,after={"pencilflight",.06}},pencilflight={"impact_explosion_03.mp3",1.8,MISSILE},
 -- The UFO's shot (Alan's pick of three by ear, 2026-12-09): Pro Sound Effects "Electronic Zing Pass By Fast Zaps
 -- Short Bursts", as loud as the pellet's recording (measured in Play).
 laser={9125543567,1,WEAPON*1.3,.2},
 -- The cardboard blimp's guns (Alan 2027-01-02: "large sounds ... so the whole event is kind of really cinematic"): each a real thing far bigger than ours,
 -- played low, over one deep thump (the boxing hit at under half speed). Pro Sound Effects "Nail Gun Single And Rapid Fire Nails 6", "Engine Abuse Metal Hits
 -- On Various Engine Parts 3", "Metal 50 Gallon Drum 4"; starts from their waveforms. Loudness is Claude's guess, Alan's to set by ear.
 blimp_staple={9117054014,.6,1.3,.3,start=.4,also="blimp_thump1"},blimp_paperclip={9125551264,.65,1.5,1.1,start=.04,also="blimp_thump2"},
 blimp_pencil={"impact_explosion_03.mp3",.8,2,1.6,also="blimp_drum"},blimp_drum={9116502787,.5,1.8,1.6,start=.24},
 -- Its motors, all match, louder at the end (BlimpWins): the booster's toy motor at half speed, far bigger.
 blimp_motor={9120213846,.5,.6,7,start=1.5,loop={1.5,6}},
 blimp_thump1={9113564868,.5,1.6,.35,start=.03},blimp_thump2={9113564868,.4,2,.4,start=.03},
 -- The other Mythicals' shots, the UFO's way: each begun at its loud part and set to the pellet's loudness (peaks
 -- read in Play with PlaybackLoudness; its volume is the pellet's peak over its own). Alan's picks by ear: the Dragon's
 -- and Pixel Invader's on 2026-12-10 (Pro Sound Effects "Fire Whoosh 2", "Toy Ray Gun 1"); the Crane's on 2026-12-11
 -- after flying the first pick on a fast gun ("too strong ... they are flower petals": Pro Sound Effects "Swish Paddle
 -- Swish Soft 14"); the Crystal Jet's and Phantom's the same day at the third and second tries, heard as a full held
 -- burst of the Paper Pellet ("Crystal 2, Phantom 1"). The Crystal Jet is two recordings at once (`also`, same weight
 -- and pitch), as he asked ("the combination of that glass tinging and ice shattering or glass shattering"): Pro Sound
 -- Effects "Glass Clinks 11" with "Glass Breaks 2" under it at about half. The Phantom is APM "Passing Breath" played
 -- 1.35 times faster with a slower start (it was "a little too deep ... a low bass ... extremely loud ... jarring").
 -- `soft` fades one in and out (seconds), so a fast gun's shots run together as one breath.
 fire={9114446183,1,WEAPON*2.1,.3,start=.28},pixel={9120221105,1,WEAPON*2.5,.3,start=.62},petal={9119703221,1,WEAPON*4.5,.15,soft={0,.06}},
 shard={9114596112,1,WEAPON*1.2,.2,start=.12,also="shardbreak"},shardbreak={9114591515,1,WEAPON*.12,.3,start=1.05,soft={0,.12}},
 wisp={1845391135,1.35,WEAPON*1.3,.3,start=.5,soft={.12,.12}},
 -- The Noob Blade's shots (FireShot's "old" looks; Alan's yes 2026-12-11: "each tool's own sound"): the sound the real
 -- old tool's script plays, from the files Roblox still ships (the Slingshot's is an .mp3 now). Pellet, Popper and
 -- Rubber Band are plain bricks with no tool of their own: the old fast click (the Timebomb's tick), at three pitches.
 -- Staple and Paperclip: the Hyperlaser's shot (Roblox's upload 130113322). Eraser and Pencil: the Rocket Launcher's
 -- whoosh, cut short; old_boom is its explosion, played where the Pencil hits (FireShot.smoke). `plain`: never
 -- pitched down by the gun's weight, it is the real sound. oof: Roblox's "Official OOF Sound Effect" (79348298352567),
 -- heard from a Noob Blade as it is folded (below); old_slash: the Linked Sword's slash, heard by a Noob Blade's pilot
 -- who folds someone (CombatEffects). Alan, 2026-12-11; first it was the oof on folding someone. Pitch and loudness are
 -- Claude's numbers, Alan's to set by ear.
 -- Alan, flying them (2026-12-11): the Staple's laser "substantially louder than everything else", the Paperclip's too
 -- (the same recording): both halved; the Thumbtack "10% more quiet". "No weapon should have the same exact two
 -- sounds": two weapons on one recording always differ in pitch (Staple 1.4 against Paperclip 0.7, the three clicks,
 -- the two whooshes).
 old_pellet={"clickfast.wav",1.2,WEAPON*1.5,.29,plain=true},old_popper={"clickfast.wav",.8,WEAPON*1.5,.29,plain=true},old_rubber={"clickfast.wav",1.5,WEAPON*1.5,.29,plain=true},
 old_staple={130113322,1.4,WEAPON*.6,.3,plain=true},old_paperclip={130113322,.7,WEAPON*.75,.74,plain=true},
 old_thumbtack={"Rubber band sling shot.mp3",1,WEAPON*1.35,.5,plain=true},old_spitball={"paintball.wav",1,WEAPON*1.5,.5,plain=true},
 old_crayon={"short spring sound.wav",1,WEAPON*1.5,.62,plain=true},
 old_eraser={"Rocket whoosh 01.wav",1.2,MISSILE,1.2,plain=true,soft={0,.4}},old_pencil={"Rocket whoosh 01.wav",1,MISSILE,1.6,plain=true,soft={0,.4}},
 old_boom={"collide.wav",1,MISSILE*1.4,1.2},oof={79348298352567,1,.6,.4},
 -- The sword's two hits (Alan 2026-12-11: one "is too short to recognize", "a little bit louder"): the Linked Sword's
 -- slash, then its lunge. It stands in for the explosion ("kill") when a Noob Blade folds someone (CombatEffects).
 old_slash={"swordslash.wav",1,.8,.65,after={"old_lunge",.3}},old_lunge={"swordlunge.wav",1,.8,.78},
 flight={9120989898,1,.3,1},tear={9125724621,1.2,.25,.35},
 lock={12221990,1.3,.5},lockbeep={12221990,1.8,.25},incoming={12221990,.8,.5},empty={"action_falling.ogg",1.4,.15},
 fan={9114185133,1.2,.15,1},land={9113563828,1,.5,.6},service={"volume_slider.ogg",1.9,.2},
 death={9125723704,1.1,.6,1},kill={"impact_explosion_03.mp3",2.4,.3},start={105176025193207,1,.35,3},finish={9117261163,1,.4,.8},purchase={1169806635,1,.4,.8},
 -- A shot landing in paper, a short tear and the long rip of a bite: three sets, one for each build of plane (HitFeel). Pro Sound Effects, licensed for
 -- Roblox: "Paper Impact" 10, 8, 7, 5 and 1, "Paper Tear Fast Harsh Rip", "Sleeve Rip 3", "Cloth Rip Zippy 1"; "Tissue Paper Impact" 9 and 1,
 -- "Newspaper Wadding Into A Ball" 1 and 6, "Plastic Sheet Impacts Rips Paper Tears" 1 to 3, "Paper Bag Rips 15"; "Cardboard Box" 8 and 11,
 -- "Canvas Rip 2". Starts and loudness from each one's measured peak, so they come out alike
 -- ("Cloth Rip Zippy 1" and "Plastic Sheet ... 1" are not measured: Claude's guess).
 crisp_land1={9117225875,1,.46,.22,start=.18},crisp_land2={9117225552,1,.57,.22,start=.18},crisp_land3={9117225438,1,.55,.22,start=.18},crisp_land4={9117225224,1,.45,.22,start=.2},
 crisp_tear1={9125724621,1.1,.5,.3,start=.08,soft={0,.04}},crisp_tear2={9119194497,1,.4,.3,start=.08,soft={0,.04}},crisp_tear3={9113836444,1,.75,.3,soft={0,.04}},
 crisp_rip={9125724939,1,.65,.75,start=.21,soft={0,.15}},
 crunch_land1={9120080336,1,.52,.22,start=.05},crunch_land2={9120079536,1,.54,.22,start=.28},crunch_land3={9117087210,1,.48,.25,start=.03},crunch_land4={9117087578,1,.65,.25,start=.1},
 crunch_tear1={9117624545,1,.55,.3,soft={0,.04}},crunch_tear2={9117624703,1,.55,.3,soft={0,.04}},crunch_tear3={9117203557,1,.4,.3,start=.33,soft={0,.04}},
 crunch_rip={9117203557,.95,.58,.6,start=.33,soft={0,.15}},
 card_land1={9113720101,1.1,.54,.22},card_land2={9113720183,1.1,.64,.22},card_land3={9117224751,1,.62,.22,start=.19},
 card_tear1={9113716572,1,.42,.3,start=.05,soft={0,.04}},card_tear2={9117624452,1,.7,.3,start=.11,soft={0,.04}},card_tear3={9117624545,.85,.55,.3,soft={0,.04}},
 card_rip={9125724895,.9,.8,.65,start=.17,soft={0,.15}},
 -- The tutorial's ding (a hoop, a finished step): the coin sound, soft (Alan: 30% quieter, the same ding every time).
 ding={1169806635,1,.28,.8},
 softDing={1169806635,1,.22,.8}, -- the Hangar Tour's: 20% quieter (Alan 2026-10-21)
 -- A gift on its rays (Alan's pick by ear 2026-11-13, "a radiating sound, something shiny, brand new"): Pro Sound
 -- Effects "Magic Tone Tonal Shimmer Shaking Rattle 1". Before it, a rummage in the box and a pop as the gift comes
 -- out (Alan: "you have to rustle and find it and pull it out"): Pro Sound Effects "Paper Tear Tear Heavy Paper Bag
 -- Slow Rustle 2" (his pick by ear), and the Popper's balloon pop, higher and soft.
 shine={9116420445,1,.5,5.2},rustle={9125724963,1,.45,.75},pop={9113263758,1.5,.35,.3},
 -- The treasure chest bursting open (PickOne; Alan 2026-11-29: "more like a wooden chest opening and metal coins
 -- being thrown out"): his picks of three each by ear in Play ("lid 2, coins 3"). Pro Sound Effects "Wooden Chest
 -- Open Close Cedar Box 1" and "Coin Throws 1" (several coins on concrete). The lid's recording is very quiet and
 -- its one knock comes 0.7 s in (measured with PlaybackLoudness: it peaks at 18 where the coin ding peaks at 200;
 -- Alan: "i cant even hear the chest"), so it plays from 0.55 s at volume 4.
 chestOpen={9120873380,1,4,.7,start=.55},
 -- The prize's lid popping: many newspaper sheets fluttering out (Alan's pick 2026-12-07, Pro Sound Effects).
 -- Measured (Play, muted): silent to 0.35 s, its burst at 0.4 s, fluttering to 2.5 s; about a fifth as loud as the
 -- chime it replaces, so louder here.
 chestPaper={9117079088,1,1.2,2.2,start=.33},
 -- A reaction's sheet folding up or opening, and its airplane passing (Reactions): the gift's paper rustle and the shots'
 -- zip-by, both quiet. Claude's numbers (2026-12-16), Alan's to set by ear.
 reactFold={9125724963,1.25,.4,.5},reactFly={9120989898,1.3,.35,.5},
 -- The winners' scene's crowd (WinnersCrowd): a clap (Good Game's hand clap, quieter: up to nine clap at once), a paper ball
 -- thrown, landing on a winner, and smacking the glass (Camera Flick's hand slap, softer). Claude's numbers (2026-12-16).
 crowdClap={9114772106,1,.55,.5},crowdThrow={9120989898,1.5,.3,.4},crowdHit={9125724963,1.8,.6,.22},crowdSmack={9114771792,.85,1.1,.6},coinBurst={9113849579,1,.6,2},
 -- The combo chain (ScorePopups; Alan's picks 2026-12-08): a slam for each fold of the chain (Pro Sound Effects "Boxing
 -- Hits 5", its smack at 0.02 s, loud; louder after "I didn't really hear it"), and paper money being counted under the
 -- count-up: a bill-counting machine's whirr (the metal ting was too high; Alan wants a real money counter). The licensed
 -- library has none: this is a member's upload ("点钞机音效", 111195643148545), source unknown, Alan's call before publishing.
 -- Measured: steady whirr 0.4-2.6 s, about 90 loud at volume 1. Stopped when the count-up ends. Volume .2: Alan's pick
 -- on the Dev slider (2026-12-08, "too loud" at 1.2).
 comboSlam={9113564868,1,1.5,.45},comboCount={111195643148545,1,.2,2.2,start=.4},
 -- The chest's rattle before it opens (Alan 2026-11-29: "make the rattle wood too", then of a long rattle recording
 -- "not in sync with the actual rattle movement"): one short wood knock, played by PickOne each time the lid bumps.
 -- The opening knock of Pro Sound Effects "Wood Lattice Hit Rattle Med Impact 1" (the loudest of those measured).
 -- Alan's picks by ear in Play: knock 1 of three, the opening hit of "Wood Lattice Hit Rattle Med Impact 1" (it peaks
 -- 0.1 s in, so it plays from 0.08 s: the hit lands on the bump), and with it, for the chest's metal latch ("its
 -- missing something, like the sound of metal"), "metal 1" of three: Pro Sound Effects "Metal Latches 1".
 chestKnock={9120924745,1,.5,.17,start=.08},chestMetal={9116728377,1,.35,.2},
 -- The Range's row-picker plate going down: the paperclip's metal ting, higher.
 plate={9116163687,1.6,.5,.5},
 -- The Aiming lesson's slow motion going on and off: the eraser's whoosh, low and slow, then high and quick.
 slowDown={9125648149,.45,.45,1.6},speedUp={9125648149,1.4,.45,.8},
 -- Camera Flick (WinnersCutscene; Alan 2026-11-21: "a smack on the camera lens and then ... a camera hitting the
 -- ground"): the throw is the shots' own zip-by; the smack is Pro Sound Effects "Hand Slap Claps 3" and the fall
 -- "Briefcase Falls 1" (his pick of three each, by ear in Play: "SFX 1 was good").
 -- Loud on purpose: they must stand over the winners' music (Alan 2026-11-21).
 flickThrow={9120989898,1.2,1,.5},flickSmack={9114771792,1,2,1},flickFall={9113589156,1,1.6,2.3},
 -- The runner-up emotes (WinnersCutscene), as loud. Good Game's clap: Pro Sound Effects "Hand Slap Claps 10". Nap:
 -- the bubble's pop is the Popper's balloon pop, high; the snore is Pro Sound Effects "Comic Snoring Female Vocals
 -- Snorting 6". Next One's fold: half a second of the gift's "Heavy Paper Bag Slow Rustle 2". (The snore and the fold
 -- are Alan's picks of three each, by ear in Play 2026-11-21.)
 -- Toy Pilot's whoosh (WinnersCutscene): Pro Sound Effects "Airy Pass By Windy Whoosh Howling And Whistling 4",
 -- Alan's pick of three by ear in Play (2026-11-21). Quiet on purpose, unlike the others here: "a subtle sound ...
 -- if it's loud, that's going to be stupid"; it is the emote's only sound.
 pilotWhoosh={9125356690,1,.6,2.3},
 -- Book Kicker (WinnersCutscene): our own two sounds, cut from a Gemini video's sound and uploaded 2026-11-21
 -- (assets/audio/emotes; Alan by ear: "B is right"). kickLand: the feet landing beside the stack, soft. kickThud:
 -- the foot on the books ("the most important sound ... I should hear a thud") and, .33 s later in the same sound,
 -- the open book hitting the lens; as loud as Camera Flick's smack so it stands over the winners' music.
 kickLand={111776144912962,1,.6,.3},kickThud={122025266957849,1,1.6,.7},
 -- Bubblegum (WinnersCutscene): our own three sounds, cut from a Gemini video's sound and uploaded 2026-11-22
 -- (assets/audio/emotes; Alan by ear on a recording: "That works"). gumSnap: the small bubble. gumPop: the big
 -- one bursting, with its tail as the gum lands on the lens; as loud as Book Kicker's thud. gumPeel: the gum torn
 -- off the lens. The loudness of each is Claude's number, not yet heard in the game.
 gumSnap={127183227295482,1,1,.35},gumPop={119339678129678,1,1.6,1.1},gumPeel={112289979766763,1,1.2,1.3},
 -- Magician (WinnersCutscene): our own three sounds, uploaded 2026-11-22 (assets/audio/emotes; Alan by ear on a
 -- recording). magicBass: a low swell made in Python (48 to 62 Hz), in as the kid leaves the books, held while they
 -- float, tapering as they land ("a bass, like a subwoofer, like a sci-fi kind of sound"; a sparkle was "too much
 -- like fantasy magic"). magicFlutter: faint paper flutter while the planes circle, cut from a Gemini video's sound.
 -- magicWhoosh: the line of planes going over the camera, from a second Gemini video ("only ... as it's flying over
 -- the camera"). Quiet on purpose: the winners' music plays under them. The loudness of each is Claude's number in
 -- the proportions he heard, not yet heard in the game.
 magicBass={117109807734655,1,.35,9.1},magicFlutter={133522767321699,1,.1,3.8},magicWhoosh={121243614242776,1,.8,2.15},
 -- So Close (src/client/emotes/SoClose.luau): the runner-up kid's sigh, cut from a Gemini video's sound and uploaded
 -- 2026-11-22 (assets/audio/emotes). Volume 1: the file itself is quiet (Alan on the recording: "its good").
 soCloseSigh={77036908941159,1,1,.86},
 -- Test Flight (src/client/emotes/TestFlight.luau): the little plane's whoosh at each of its three throws, cut from
 -- its Gemini video (Alan: "you can use the little whooshing sound of the plane") and uploaded 2026-11-24. Volume 1:
 -- the file itself is as quiet as the sigh above. Not yet heard by him in the game.
 testFlightWhoosh={96265768354635,1,1,1.8},
 -- A+ and Skeet Shoot (src/client/emotes): our own sounds, cut from Gemini videos' sound and uploaded 2026-11-24
 -- (assets/audio/emotes; Alan on the recordings: "its good upload it"). aPlusFlap: the card snapped up overhead.
 -- aPlusSlap: the card flat on the lens, the loudest (as loud as Book Kicker's thud). skeetShot: the straw's puff
 -- and the hit. The loudness of each is Claude's number, not yet heard in the game.
 aPlusFlap={99441125733451,1,1,.34},aPlusSlap={83907119716558,1,1.6,.34},skeetShot={138787804311745,1,1,.29},
 -- Fold It Up (src/client/emotes/FoldItUp.luau): five sounds cut from Alan's reference video, uploaded 2026-11-24
 -- (assets/audio/emotes; Alan on the recording: "that looks good, upload it"). Volume 1 each: Claude's number, not
 -- yet heard in the game (the toss's file is the loudest).
 foldPeel={89389178316383,1,1,1.26},foldFlap={120117285560264,1,1,.23},foldScrunch={77731942021002,1,1,1.17},
 foldToss={96887272012291,1,1,.24},foldDust={89242235637504,1,1,.23},
 -- The Emotes page's TV switching on and off (Alan 2026-11-25: "the sound of a TV turning on, turning off, the
 -- click"): Pro Sound Effects "Television Switch 11" (a channel knob's click) and, on switching on, a short soft
 -- burst of "Television Static On Change Stations Constant 1". His pick of three by ear in Play (2026-11-25).
 tvOn={9119973132,1,.6,.6,after={"tvStatic",.05}},tvOff={9119973132,1,.6,.6},tvStatic={9126097386,1,.2,.45},
 -- The launch throw (LaunchThrow; Alan 2026-12-02): the hangar's doors flapping open, the grab, a thump as the hand
 -- closes, a slam as the pull-back stops, the throw.
 -- Alan's own five (2026-12-03): made in Mirelo and cut to the picture by him, the slam a reversed door slam (Pixabay)
 -- with a bass thump under it, peaks together; uploads in assets/audio/launch-throw/. All at one loudness, as in his edit.
 throwDoors={81186567941047,1,1,.4},throwGrab={117586983950368,1,1,.4},throwThump={127327180429385,1,1,.4},
 throwSlam={122711230717873,1,1,.56},throwGo={136093407363531,1,1,3},
 -- The boosters' own sounds (Alan's picks from links, 2026-12-07; Pro Sound Effects), heard from the plane (Audio.ride):
 -- Balloon "Jet Boots Pneumatic Air Hisses 1" while its jet blows; Propeller "Toy Car Starts And Stops 2" from its
 -- start-up half a second in ("that startup"), which then runs the 7 s tank out; Twin Bottle Rockets the first half
 -- second of "Water Hose Gun 3" with each gush. Loudness: Claude's numbers from their measured loudness (peaks 184,
 -- 140 and 197 against the coin ding's 200), under the weapons (0.4 / 0.45 / 0.4), were too loud. Alan set them by ear in his Play with the dev panel (Audio.level,
 -- below), 2026-12-07: balloon 0.15, propeller 0.2, bottles 0.15.
 -- A boost's sound lasts as long as the boost (Alan, playing them, 2026-12-07), so the balloon's and the bottles' go
 -- round their recording's steady part (`loop`, measured in tenths of a second 2026-12-07). Bottles: a loud burst to
 -- 0.8 s, then an even spray to 3.2 s (it loops 1 to 3 s). Balloon: a hiss that dies away by 1.7 s, a quiet gap, a
 -- second burst; its steadiest stretch is 0.8 to 1.2 s, about a third as loud as its start.
 boostBalloon={9114887944,1,.15,3.9,start=.15,loop={.8,1.2}},boostPropeller={9120213846,1,.2,7,start=.5},boostBottles={9120560453,1,.15,.5,start=.1,loop={1,3}},
 -- Opening sounds (Alan 2026-12-12, from "one short opening sound on every reward screen" on his list): "everything
 -- that opens something else should have a transitionary sound ... depending on what it is" (Audio.opened). A thing
 -- of paper opens with a page turned (his "sound 1": Pro Sound Effects "Scrapbook Open And Turn Pages 5"); a thing on a
 -- board with a quick knock and crinkle ("sound 3", it "sounds more like a board": "Bag Grab Quick 6"); the Emotes page
 -- with its TV rolled in, "something heavy on a cart being rolled on a tile floor": Alan's pick of three by ear, Pro
 -- Sound Effects "Shopping Cart Roll By 7" (on linoleum), cut to half a second at its loudest ("you have this long
 -- cart sound and it's just a still frame ... for everything else it works because it's a quick transitionary sound
 -- ... make the sound shorter"; it was 1.3 s). Each begins at its loud part and fades at its end, never cut off
 -- (measured in Play: the page turn peaks 78 at 0.8 s, the bag 39 at 0.1 s, the cart 20 at 1.6 s, against the coin
 -- ding's 185). Loudness: Claude's numbers from those peaks; Alan heard them: "it overall sounds okay".
 pageOpen={9118835637,1,.8,.4,start=.75,soft={0,.12}},boardOpen={9113248978,1,1.5,.5,start=.05,soft={0,.12}},
 cartOpen={9119096273,1,2.5,.5,start=1.4,soft={.05,.15}},
 ggClap={9114772106,1,1.6,.9},napPop={9113263758,1.8,1.5,.3},napSnore={9113861981,1,1.4,2.2},fold={9125724963,1.4,1.4,.5},
}
-- Sounds with a position are heard from that spot in the room (3D: louder and on that side when it's near you);
-- the rest sit straight in SoundService, heard the same anywhere. (Until 2026-10-18 those sat in an attachment
-- outside the room, which put them at the room's middle: far away they faded out, e.g. the tutorial's chimes.)
local pool,available,busy,spots={},{},{},{}
-- Folded (Alan's list 2026-12-12, "sound muffled while folded"): every sound made here, the music too, plays through
-- one group. While your own plane is folded in a match that group loses all its high sound and most of its middle:
-- what is left is the low thump of things, as if heard through a wall. It fades back to clear over a second when you
-- are back at your desk (Audio.start). (First try: high -40, middle -8. Alan: "it just kind of fades out, and then you
-- can still hear it. It's supposed to be a muffling". Second: the music faded to nothing. Alan: "the music just
-- completely disappeared. It didn't muffle ... the muffle needs to fade back in".)
-- MUFFLE = decibels (below 400 Hz, 400 to 4000, above). Alan, hearing these: "the muffle's good now".
local MUFFLE={LowGain=3,MidGain=-20,HighGain=-80}
local CLEAR={LowGain=0,MidGain=0,HighGain=0}
local world=Instance.new("SoundGroup");world.Name="World";world.Parent=Sounds
local muffle=Instance.new("EqualizerSoundEffect");muffle.Name="Folded";muffle.LowGain,muffle.MidGain,muffle.HighGain=0,0,0;muffle.Parent=world
-- The match's sounds out in the room (shots, shots flying past, folds, boosters) are silent at the main menu (Alan
-- 2026-12-14: "I'm in the menu, not the game"); music and menu sounds stay. Inside World, so the muffle reaches them.
local match=Instance.new("SoundGroup");match.Name="Match";match.Parent=world
local function id(definition)
 return type(definition[1])=="number" and "rbxassetid://"..definition[1] or "rbxasset://sounds/"..definition[1]
end
-- A moment with its own sounds (a gift, the unlock backpack, a chest opening) turns the music right down while it is
-- up and lets it back after (Alan 2026-11-13, and 2026-11-29: "the music needs to dim out for all animations and come
-- back after"). `who` names the moment: the music stays down until every moment that asked has let go.
local quietBy={}
function Audio.quiet(who,on) quietBy[who]=on or nil;Root:SetAttribute("MusicQuiet",next(quietBy)~=nil) end
-- Something opens: its sound by what it is made of. what = "paper" (the default), "board" or "cart" (the Emotes TV).
function Audio.opened(what) return Audio.play(what=="cart" and "cartOpen" or what=="board" and "boardOpen" or "pageOpen") end
function Audio.seconds(name) local definition=definitions[name];return definition and (definition[4] or .22) or 0 end -- how long `name` plays
-- `group` (any table, optional): Audio.hush(group) stops its sounds early (the emote shop's TV, switched to another emote).
function Audio.hush(group) for sound,token in busy do if token.group==group then sound:Stop() end end end
-- A weapon's firing sound. Its loudness goes by its weight (Alan 2026-12-09: "the paper pellet gun is obnoxiously loud
-- because it shoots so fast ... a medium weapon should be louder than a light weapon, and a heavy weapon should be
-- louder than a medium"): light guns fire fast and their sounds pile up. A UFO's shots zap in place of the weapon's
-- own sound (plane: the one that fired); `zap` is that sound's own extra, on top of the weight.
-- Half for light guns left them under the music (pellet 26 against the music's 73, loudness times volume, measured in
-- Play; Alan: "so quiet that I can't hear it"). Light, medium and heavy are his numbers by ear from the Dev menu's
-- Sound rows (2026-12-10: 0.4, 0.8 and "0.1", read as 1: the row had no 0.1), kept by him after the cut-off fault
-- was fixed ("the UFO is good"); `zap` is Claude's 1.5, heard by him with them. Every Mythical's own shot sound is to
-- sit at the UFO zap's level (Alan 2026-12-10: "match ... the volume level", not how it sounds).
Audio.loud={light=.4,medium=.8,heavy=1,zap=1.5}
local Class,Weapon={},{};for _,weapon in require(Root:WaitForChild("Generated"):WaitForChild("Catalog")).weapons do Class[weapon.id]=weapon.class;Weapon[weapon.id]=weapon end
-- A Mythical's own shot sound has its shot's look for a name (FireShot.themed): it plays in place of the weapon's.
-- On a heavier gun that sound plays lower and so slower, a thud for the bigger shot (Alan 2026-12-11, of the Pixel
-- Invader and the UFO: "the sound should sound heavier ... we lower the pitch"). Claude's numbers, his to set by ear.
Audio.deep={medium=.85,heavy=.7}
-- One Mythical's own shot sound `own` fired from `weapon`: its weight's loudness and pitch, and the second recording
-- under it if it has one (`also`: the Crystal Jet's break under its ting).
local function ownShot(own,weapon,position,reach)
 local level=(Audio.loud[Class[weapon]] or 1)*Audio.loud.zap
 local deep=if definitions[own].plain then nil else Audio.deep[Class[weapon]]
 local sound=Audio.play(own,position,reach,nil,deep)
 if sound then sound.Volume*=level end
 local also=definitions[own].also
 local under=also and Audio.play(also,position,reach,nil,deep)
 if under then under.Volume*=level end
 return sound
end
-- Dev menu (Alan 2026-12-11: "shot for like a second ... with their rate of fire", from the menu, no match): the
-- skin's own shot sound `own` as if fire were held on `weapon` for `seconds`, at that gun's own rate (the Staple in
-- its bursts of three) and loudness. Waits until it is done; a new hold stops the one playing (then it returns false).
local holding
function Audio.hold(own,weapon,seconds)
 local gun=Weapon[weapon];local token={};holding=token
 local started=os.clock()
 while holding==token do
  for _=1,gun.burst_count or 1 do
   if holding~=token then return false end
   ownShot(own,weapon)
   if gun.burst_count then task.wait(gun.burst_spacing) end
  end
  local left=seconds-(os.clock()-started)
  if left<=0 then break end
  task.wait(math.min(gun.burst_period or gun.shot_interval,left))
  if os.clock()-started>=seconds then break end
 end
 return holding==token
end
-- The blimp's own shots: heard all over its side of the room, and full from well away (it is 400 long).
local BLIMP_HEARING,BLIMP_FULL=1100,200
function Audio.blimpShot(weapon,position)
 local name="blimp_"..weapon
 for _,each in {name,definitions[name].also} do
  local sound=Audio.play(each,position,BLIMP_HEARING);if sound then sound.RollOffMinDistance=BLIMP_FULL end
 end
end
-- Its motors, from `part` at its tail: how loud, 0 to 1 (again and again; the first time starts it).
function Audio.blimpMotor(part,level)
 local sound=part:FindFirstChild("Ride")
 if not sound then Audio.ride("blimp_motor",part);sound=part.Ride;sound.RollOffMinDistance,sound.RollOffMaxDistance=180,1400 end
 sound.Volume=definitions.blimp_motor[3]*level*(Root:GetAttribute("SoundVolume") or 1)
end
function Audio.shot(weapon,plane,position,reach)
 local own=require(script.Parent.FireShot).themed(plane,weapon)
 if definitions[own] then return ownShot(own,weapon,position,reach) end
 local sound=Audio.play(weapon,position,reach)
 if sound then sound.Volume*=Audio.loud[Class[weapon]] or 1 end
 return sound
end
-- `speed` (optional): plays it that much slower and lower, for as much of the recording. `length`: that many seconds of it instead.
function Audio.play(name,position,reach,group,speed,length)
 local definition=definitions[name];if not definition then return end
 if definition.after then task.delay(definition.after[2],Audio.play,definition.after[1],position,reach) end
 -- A player is reused only for the recording it last played, so it is loaded and starts at once. Given another
 -- recording it loads again first and starts late, and the stop below then cut it to a click or to nothing (Alan
 -- 2026-12-10: "sometimes it'll just be like a click ... very noticeable" on one-shot weapons like the Pencil).
 local recording=id(definition)
 local sound=available[recording] and table.remove(available[recording])
 if not sound then
  if #pool<24 then
   sound=Instance.new("Sound");sound.SoundGroup=world;sound.RollOffMinDistance=40
   spots[sound]=Instance.new("Attachment");spots[sound].Name="SoundSpot";table.insert(pool,sound)
  else -- all 24 made: take a free one that played something else (it loads again; the stop waits for it)
   for _,free in available do sound=table.remove(free);if sound then break end end
   if not sound then return end
  end
 end
 sound.RollOffMinDistance,sound.RollOffMaxDistance=40,reach or 450
 local spot=spots[sound]
 if position then spot.WorldPosition=position;spot.Parent=workspace.Terrain;sound.Parent=spot else sound.Parent=Sounds end
 sound.SoundGroup=position and match or world -- (a pooled player may have played the other kind last)
 if sound.SoundId~=recording then sound.SoundId=recording end
 speed=speed or 1
 local seconds=(length or definition[4] or .22)/speed
 sound.PlaybackSpeed=definition[2]*speed;sound.Volume=definition[3]*(Root:GetAttribute("SoundVolume") or 1)
 local token={group=group};busy[sound]=token;sound:Play()
 local function stop()
  if busy[sound]~=token then return end
  sound:Stop();busy[sound]=nil
  available[recording]=available[recording] or {};table.insert(available[recording],sound)
 end
 -- Its seconds are counted from when it sounds, not from the call: one still loading starts when it has loaded.
 local function sounding()
  if busy[sound]~=token then return end
  if definition.start then sound.TimePosition=definition.start end -- (a recording whose sound comes late)
  task.delay(seconds,stop)
  if definition.soft then -- fades in and out (after the caller has set its loudness: Audio.shot)
   task.defer(function()
    if busy[sound]~=token then return end
    local full,Tween=sound.Volume,game:GetService("TweenService")
    if definition.soft[1]>0 then sound.Volume=0;Tween:Create(sound,TweenInfo.new(definition.soft[1]),{Volume=full}):Play() end
    task.delay(seconds-definition.soft[2]-.02,function()
     if busy[sound]==token then Tween:Create(sound,TweenInfo.new(definition.soft[2]),{Volume=0}):Play() end
    end)
   end)
  end
 end
 if sound.IsLoaded then sounding() else
  sound.Loaded:Once(sounding)
  task.delay(5,stop) -- (a recording that never loads gives its player back)
 end
 return sound -- (to fade it early; it goes back in the pool by itself)
end
-- A shot heard as it flies: the sound rides on its visual, so it passes you (missiles louder).
function Audio.flight(part,weapon)
 local sound=part:FindFirstChild("Flight")
 if not sound then
  local definition=definitions.flight
  sound=Instance.new("Sound");sound.Name="Flight";sound.SoundGroup=match;sound.SoundId=id(definition);sound.PlaybackSpeed=definition[2]
  sound.RollOffMinDistance,sound.RollOffMaxDistance=15,WEAPON_HEARING_STUDS;sound.Parent=part
 end
 local missile=weapon=="eraser" or weapon=="pencil"
 sound.Volume=definitions.flight[3]*(missile and MISSILE/WEAPON or 1)*(Root:GetAttribute("SoundVolume") or 1)
 sound.TimePosition=0;sound:Play()
end
Audio.WEAPON_HEARING_STUDS=WEAPON_HEARING_STUDS
-- A booster's sound rides on its plane: heard from `part` by anyone as near as a weapon is heard, started over on each
-- call; it plays its seconds and fades out, or Audio.still(part) fades it out early (a sixth of a second). A definition
-- with `loop={from,to}` (seconds of its recording) plays from `start`, then goes round that steady part until
-- Audio.still: a boost held longer than the recording has no gap and no end.
local rides,fades=setmetatable({},{__mode="k"}),setmetatable({},{__mode="k"})
function Audio.ride(name,part)
 local definition=definitions[name];if not (definition and part) then return end
 local sound=part:FindFirstChild("Ride")
 if not sound then sound=Instance.new("Sound");sound.Name="Ride";sound.SoundGroup=match;sound.RollOffMinDistance,sound.RollOffMaxDistance=40,WEAPON_HEARING_STUDS;sound.Parent=part end
 if fades[sound] then fades[sound]:Cancel();fades[sound]=nil end
 sound.SoundId=id(definition);sound.PlaybackSpeed=definition[2];sound.Volume=definition[3]*(Root:GetAttribute("SoundVolume") or 1)
 local start,loop=definition.start or 0,definition.loop
 sound.Looped,sound.PlaybackRegionsEnabled=loop~=nil,loop~=nil
 if loop then sound.PlaybackRegion,sound.LoopRegion=NumberRange.new(start,1e4),NumberRange.new(loop[1],loop[2]) end
 local token={};rides[sound]=token;sound:Play()
 if loop then return end -- (it starts at its PlaybackRegion's start by itself)
 if sound.IsLoaded then sound.TimePosition=start else
  local loaded;loaded=sound.Loaded:Connect(function()loaded:Disconnect();if rides[sound]==token then sound.TimePosition=start end end)
 end
 task.delay(definition[4] or .22,function()if rides[sound]==token then Audio.still(part) end end)
end
function Audio.still(part)
 -- (`rides` forgets a sound nothing else holds, and a looping one has no timer holding it: it is stilled while it plays)
 local sound=part and part:FindFirstChild("Ride");if not (sound and (rides[sound] or sound.Looped and sound.Playing and not fades[sound])) then return end
 rides[sound]=nil
 local fade=game:GetService("TweenService"):Create(sound,TweenInfo.new(.15),{Volume=0});fades[sound]=fade;fade:Play()
 fade.Completed:Once(function(state)if state==Enum.PlaybackState.Completed and not rides[sound] then sound:Stop() end end)
end
-- Alan's dev panel "Booster loudness" (DevTools, 2026-12-07): Audio.audition(name) plays a booster's sound on a loop
-- the way its own pilot hears it (not from a spot in the room); nil stops it. Audio.level(name,value) reads or sets
-- how loud it is, for the loop and for every boost after. Studio keeps nothing: the numbers he settles on get written
-- into `definitions` by hand.
local audition
function Audio.level(name,value)
 local definition=definitions[name]
 if value then definition[3]=value;if audition and audition.Name==name then audition.Volume=value*(Root:GetAttribute("SoundVolume") or 1) end end
 return definition[3]
end
function Audio.audition(name)
 if audition then audition:Destroy();audition=nil end
 local definition=definitions[name];if not definition then return end
 local start=definition.start or 0;local loop=definition.loop or {start,start+definition[4]}
 audition=Instance.new("Sound");audition.Name=name;audition.SoundId=id(definition);audition.PlaybackSpeed=definition[2]
 audition.Volume=definition[3]*(Root:GetAttribute("SoundVolume") or 1);audition.Looped,audition.PlaybackRegionsEnabled=true,true
 audition.PlaybackRegion,audition.LoopRegion=NumberRange.new(start,1e4),NumberRange.new(loop[1],loop[2])
 audition.Parent=Sounds;audition:Play()
end
-- Slow motion (the Aiming lesson): the music slows and drops in pitch with it.
function Audio.slowMusic(on)
 local music=Sounds:FindFirstChild("Music")
 if music then game:GetService("TweenService"):Create(music,TweenInfo.new(.6),{PlaybackSpeed=on and .8 or 1}):Play() end
end
function Audio.start(getPlane)
 -- Classroom ambience: Pro Sound Effects "Kids Walla 2" (children in a school room), in the background but still heard
 -- under the music (Alan 2026-10-22: the music drowned it).
 local ambience=Instance.new("Sound");ambience.Name="ClassroomAmbience";ambience.SoundGroup=world;ambience.SoundId="rbxassetid://9112811182";ambience.Looped=true;ambience.Parent=Sounds;ambience:Play()
 -- Paper whoosh: airy wind (Pro Sound Effects "Plasma Trails Constant Airy Whooshing 2") that rises with speed.
 local whoosh=Instance.new("Sound");whoosh.Name="PaperWhoosh";whoosh.SoundGroup=world;whoosh.SoundId="rbxassetid://9125742262";whoosh.Looped=true;whoosh.Volume=0;whoosh.Parent=Sounds;whoosh:Play()
 -- Background music: a shuffled playlist of free APM tracks licensed for Roblox games. Add or remove ids here. The
 -- Music slider sets it; the classroom hum follows the Sound slider. 8-bit, lighthearted and some action: Alan's picks
 -- by ear 2026-12-21 (docs/decisions/2026-12-21-targets-in-the-vents-fans-give-lift-and-new-music.md).
 -- `from`: the second it starts at; `gain`: how loud beside the others, so none jumps out.
 local playlist={
  {id=1837768444}, -- Coin Bonus
  {id=1837768352}, -- Retro Gamer
  {id=1837768356,from=49.4}, -- High Score: only its second half (Alan), from the second of silence in its middle
  {id=1837768517}, -- Bossa Me
  {id=1836039989}, -- Bouncy Way
  {id=1837768494}, -- Battle Hero
  {id=1837768486}, -- Time Attack
  {id=1837768450}, -- Emerald Speed
  {id=1837351044,gain=.65}, -- Escape the Donjon
 }
 -- The Hangar Range has its own: "a little more lighthearted and slower BPM, but still 8-bit". Alan's picks by ear
 -- 2026-12-21, each as loud as the Range's song before them (Daisy Fresh, measured over the whole songs), as he asked.
 local rangeList={
  {id=9045965605,gain=.58}, -- Fun and Games
  {id=9045964747,gain=.62}, -- High-Class Hip
  {id=9045965223,gain=.58}, -- My Feisty Friend
 }
 for _,list in {playlist,rangeList} do for i=#list,2,-1 do local j=math.random(i);list[i],list[j]=list[j],list[i] end end
 -- Every sound loads, so the first play of each isn't cut short while it loads: once the join's own load is done (Loading
 -- sets AssetLoadFailures), so a phone's slow line serves the menu first. As Sounds: ids given as text are fetched as
 -- pictures and fail (2026-12-14: ~100 sounds failed three times each at every join, and none was preloaded).
 task.spawn(function()
  while workspace:GetAttribute("AssetLoadFailures")==nil do task.wait(1) end
  local sounds={};for _,definition in definitions do local s=Instance.new("Sound");s.SoundId=id(definition);table.insert(sounds,s) end
  pcall(game:GetService("ContentProvider").PreloadAsync,game:GetService("ContentProvider"),sounds)
  workspace:SetAttribute("SoundsLoaded",true) -- (the skins' warm-up waits for this: Hangar.warmSkins)
 end)
 -- Lessons carry on with the same playlist (Alan 2026-12-21), quieter and with no classroom chatter, so the step
 -- chimes stand out.
 local function inLesson() return Root:GetAttribute("TutorialOpen")==true end
 local function placeList() return inLesson() and Root:GetAttribute("TutorialLesson")=="range" and rangeList or playlist end
 local music=Instance.new("Sound");music.Name="Music";music.SoundGroup=world;music.PlaybackRegionsEnabled=true;music.Parent=Sounds
 local list,tracks=playlist,{[playlist]=0,[rangeList]=0} -- the list that plays, and how far each one has got
 local gain=1 -- (the song's own, see the playlist)
 local volumes
 local function nextTrack()
  list=placeList();tracks[list]=tracks[list]%#list+1
  local song=list[tracks[list]]
  music.SoundId="rbxassetid://"..song.id;gain=song.gain or 1
  music.PlaybackRegion=NumberRange.new(song.from or 0,1e4)
  volumes()
  music:Play()
 end
 -- The next song starts a moment later: a Play() inside Ended itself is ignored (measured 2026-10-22), which left the
 -- playlist silent after its first song.
 music.Ended:Connect(function() task.delay(.3,nextTrack) end)
 -- Volume glides to the slider's value (a quarter second), so a jump from 0 to 100% fades instead of blasting.
 local glide=TweenInfo.new(.25)
 -- The children are the classroom's own sound (Alan 2026-10-23): only while you're out flying in a match, never at
 -- the desk, in a menu, the Range or a lesson.
 local function inClassroom()
  local plane=getPlane()
  return plane~=nil and plane.Parent~=nil and game:GetService("Players").LocalPlayer:GetAttribute("InMatch")==true and plane:GetAttribute("State")~="DESK"
   and plane:GetAttribute("Pinned")==nil and not inLesson() and not Root:GetAttribute("OverlayOpen")
 end
 -- The winners' moment has its own sound (WinnersSound): the match music fades out over its banner and comes back after.
 local function folded()
  local plane=getPlane()
  return plane~=nil and plane.Parent~=nil and plane:GetAttribute("State")=="DESTROYED" and game:GetService("Players").LocalPlayer:GetAttribute("InMatch")==true
   and not inLesson() and Root:GetAttribute("WinnersMoment")~=true
 end
 local wasThrowing=false
 function volumes()
  local winners=Root:GetAttribute("WinnersMoment")==true
  -- The launch throw (LaunchThrow sets Cutscene): the music fades out in under half a second and swells back over
  -- two seconds after (Alan 2026-12-02: "we just don't want the music to be around when the animation happens";
  -- then, of a quarter-second cut both ways: "it feels like the music just turns on and off").
  local throwing=not winners and Root:GetAttribute("Cutscene")==true
  local back=wasThrowing and not throwing;wasThrowing=throwing
  game:GetService("TweenService"):Create(ambience,glide,{Volume=(inClassroom() and .08 or 0)*(Root:GetAttribute("SoundVolume") or 1)}):Play()
  -- A moment over the menu (a gift arriving, the unlock backpack) turns the music right down, like the dimmed board
  -- behind it (Alan 2026-11-13), so its own sounds are heard.
  local quiet=Root:GetAttribute("MusicQuiet")==true
  game:GetService("TweenService"):Create(music,throwing and TweenInfo.new(.4,Enum.EasingStyle.Sine,Enum.EasingDirection.Out) or back and TweenInfo.new(2,Enum.EasingStyle.Sine,Enum.EasingDirection.In) or winners and TweenInfo.new(1.2) or quiet and TweenInfo.new(.5) or glide,{Volume=((winners or throwing) and 0 or inLesson() and .067 or .175)*gain*(quiet and .1 or 1)*(Root:GetAttribute("MusicVolume") or 1)}):Play()
 end
 Root:GetAttributeChangedSignal("MusicQuiet"):Connect(volumes)
 Root:GetAttributeChangedSignal("MusicVolume"):Connect(volumes);Root:GetAttributeChangedSignal("SoundVolume"):Connect(volumes)
 Root:GetAttributeChangedSignal("WinnersMoment"):Connect(volumes);Root:GetAttributeChangedSignal("Cutscene"):Connect(volumes)
 Root:GetAttributeChangedSignal("TutorialOpen"):Connect(function() if placeList()~=list then nextTrack() else volumes() end end)
 nextTrack()
 -- Folded: the muffle goes on over half a second (your own fold's crumple is heard first) and fades off over one.
 task.spawn(function()
  local was,wasDown,wasMenu
  while true do
   -- At the main menu: not in a match and no plane of your own (a lesson or the Range has one).
   local plane=getPlane()
   local menu=game:GetService("Players").LocalPlayer:GetAttribute("InMatch")~=true and not (plane and plane.Parent)
   if menu~=wasMenu then wasMenu=menu;game:GetService("TweenService"):Create(match,glide,{Volume=menu and 0 or 1}):Play() end
   task.wait(.25)
   local now,down=inClassroom(),folded()
   if now~=was then was=now;volumes() end
   if down~=wasDown then wasDown=down;game:GetService("TweenService"):Create(muffle,TweenInfo.new(down and .5 or 1),down and MUFFLE or CLEAR):Play() end
  end
 end)
 local lastPhase
 local Players=game:GetService("Players")
 Players.LocalPlayer:GetAttributeChangedSignal("MenuMessage"):Connect(function()
  local value=Players.LocalPlayer:GetAttribute("MenuMessage") or ""
  if value:find("Purchased") or value:find("simulation complete") or value:find("Part unlocked") then Audio.play("purchase") end
 end)
 Root:WaitForChild("RoundView").OnClientEvent:Connect(function(s)
  local playing=Players.LocalPlayer:GetAttribute("InMatch")==true -- (the match's start and end jingles are the match's)
  if s.phase~=lastPhase then if playing and s.phase=="ACTIVE" then Audio.play("start") elseif playing and s.phase=="RESULTS" then Audio.play("finish") end;lastPhase=s.phase end
 end)
 -- replay: the Director's recorded or staged messages (Studio). While it replays, the live match is not heard.
 local function combat(events,replay)
  if not replay and Root:GetAttribute("DevReplaying") then return end
  for _,event in ipairs(events) do
   -- Own shots already played on the click frame (except erasers, which wait for the server).
   local own=event.owner==tostring(Players.LocalPlayer.UserId) and event.weapon~="eraser"
   if event.kind=="shot" and event.owner=="blimp" then Audio.blimpShot(event.weapon,event.position)
   elseif event.kind=="shot" and not own and (event.position-workspace.CurrentCamera.CFrame.Position).Magnitude<WEAPON_HEARING_STUDS then Audio.shot(event.weapon,workspace.Planes:FindFirstChild(event.owner),event.position,WEAPON_HEARING_STUDS)
   elseif event.kind=="death" and (event.position-workspace.CurrentCamera.CFrame.Position).Magnitude<450 then
    Audio.play("death",event.position)
    local folded=workspace.Planes:FindFirstChild(event.victimId) -- a folded Noob Blade oofs (Alan 2026-12-11)
    if folded and folded:GetAttribute("Skin")=="noob_blade" then Audio.play("oof",event.position) end
   end
  end
 end
 Audio.replay=function(events) combat(events,true) end
 Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events) combat(events) end)
 Root:WaitForChild("CombatCosmetics").OnClientEvent:Connect(function(events) combat(events) end)
 -- Being shot at: a soft paper tear when a shot passes close or hits you (Alan's note 13); at most one at a time,
 -- so a long scrape or a stream of pellets doesn't stack them.
 local tearAt=0
 local function tear() if os.clock()-tearAt>.3 then tearAt=os.clock();Audio.play("tear") end end
 Players.LocalPlayer:GetAttributeChangedSignal("NearMissAt"):Connect(tear)
 local state,life,lift,lock,incoming,message,beepAt,lockBeepAt,health,updraft
 game:GetService("RunService").Heartbeat:Connect(function()
  local p=getPlane()
  local body=p and p.Parent and p:FindFirstChild("Root")
  -- Whoosh only above the plane's own normal speed (dives, power-ups, boost), growing with how far above:
  -- normal flight is silent, and a slow plane's top dive whooshes less than a fast plane's (Alan's note 7).
  local phase=p and p:GetAttribute("State")
  local speed=body and (phase=="FLYING" or phase=="TAKEOFF") and body.AssemblyLinearVelocity.Magnitude or 0
  local rush=math.clamp((speed-(p and p:GetAttribute("Speed") or math.huge)-3)/80,0,1)
  -- A fan's push up isn't a dive: only a soft whoosh in one (Alan: it sounded like a wind tunnel).
  if p and (p:GetAttribute("Updraft") or 0)>0 then rush*=FAN_WHOOSH_SHARE end
  whoosh.Volume=whoosh.Volume+(rush*.35*(Root:GetAttribute("SoundVolume") or 1)-whoosh.Volume)*.1;whoosh.PlaybackSpeed=.8+rush*.6
  if not body then return end
  local nextState=p:GetAttribute("State");local nextLift=p:GetAttribute("Lift");local nextLock=p:GetAttribute("LockProgress");local nextIncoming=math.max(p:GetAttribute("IncomingLockUntil") or 0,p:GetAttribute("EraserIncomingUntil") or 0)>workspace:GetServerTimeNow()
  if life==p:GetAttribute("Life") then
   local nextUpdraft=(p:GetAttribute("Updraft") or 0)>0
   if nextState=="FLYING" and nextUpdraft and not updraft then Audio.play("fan") elseif lift and lift>0 and nextLift<=0 then Audio.play("empty") end
   updraft=nextUpdraft
   if health and (p:GetAttribute("Health") or 0)<health and nextState=="FLYING" then tear() end
   if state=="LANDING" and nextState=="DESK" then Audio.play("land") end
   if lock and lock<1 and nextLock and nextLock>=1 then Audio.play("lock") end
   -- Beeps while the eraser is locking, faster as it gets closer.
   if nextLock and nextLock>0 and nextLock<1 and os.clock()-(lockBeepAt or 0)>.3-.2*nextLock then Audio.play("lockbeep");lockBeepAt=os.clock() end
   -- A locked-on eraser warns with a repeating beep until the lock breaks.
   if nextIncoming and (not incoming or os.clock()-beepAt>.35) then Audio.play("incoming");beepAt=os.clock() end
   local nextMessage=p:GetAttribute("Message")
   if message~=nextMessage and nextMessage and (Lines.is("serviceDone",nextMessage) or Lines.is("refoldDone",nextMessage)) then Audio.play("service") end
   message=nextMessage
  end
  state,life,lift,lock,incoming,health=nextState,p:GetAttribute("Life"),nextLift,nextLock,nextIncoming,p:GetAttribute("Health")
 end)
end
return Audio
