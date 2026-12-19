# The hangar you can look around: today's goals and your plane's bars on its walls

**Decided:** 2026-12-18 (Alan)  
**Status:** hangars 25 studs longer with the camera inside, every pilot's hangar furnished for everyone, looking around with the mouse, a phone drag or the right stick (all built 2026-12-18; seen in the editor only, not in a Play, not saved in a place); the boards built like the picked picture and seen by Alan in Play: not OK'd, a hangar overhaul plan comes first (his notes at the end of the Decision list); the rest not built

## Decision
- The pit stop desk screen felt "extremely empty", and "we lost the goals, today's goals" when Missions left the desk.
  Alan's answer: fold three ideas into one ("take B and C and represent them in the hangar like A"): the hangar itself is
  dressed, and the dressing *is* the information.
- **You can look around the hangar** ("you're not locked at your plane ... drag your mouse around and it kind of focuses
  where the mouse is aiming"). The plan he agreed:
  1. PC: the view turns gently toward the mouse pointer, no click; pointer in the middle = the plane as today. About 40°
     left and right, 15° up and down, so the plane never leaves the screen. Phone: drag anywhere but the plane to look;
     the view drifts back 1.5 s after letting go. Controller: the right stick. A tap or flick that starts on the plane
     (and Space, Enter, A) still flies.
  2. Left wall, "Today's goals": a corkboard with the three daily goals on paper slips, crayon tallies for progress, a
     gold star when done; clicking or tapping it opens the Missions screen.
  3. Right wall, "Your plane": a clipboard with Health, Lift and Boost as the flying screen's crayon bars; missing health
     hatched in red (what Repair gives back); live during a repair or a pit stop.
  4. Classroom props we already have (crayon box, tape roll, pencil cup) along the walls, never near the plane.
  5. Pit stop, Repair and the plate under the plane stay on screen as they are.
  6. The boards' edges peek in at the screen's sides so players find them; no extra hint unless a playtest says so.
- **His picks from the three concept pictures** (`.planning/hangar-look/concept-1..3.png`, Codex over a desk screenshot):
  the goals on a **cork board** (concept 1: "shows off the goals the best ... you'll be able to read it"), your plane on a
  **pegboard** (concept 2: "I like the pegboards better"). Tapping the goals board opens the Missions pop-up, as the Menu
  does. **Rewards and Invite friends come back as buttons along the bottom** ("we did away with the whole thing, and that
  was kind of a mistake").
- **What the old desk had** (before 12136547c) and where it is now: Rewards (Treasure Map, red "!") and Invite friends:
  Menu board, coming back along the bottom; Missions: Menu board, coming back as the cork board; the plane's photo,
  name and short stats: the Pit stop sheet, coming back as the pegboard; the five loadout photos, Switch to presets,
  Customize and Fresh plane: the Pit stop sheet; Full refold and LAUNCH: gone (his rulings). **Lost with no home:** the
  Customize wiggle that taught new players where to change their plane, and the hangar note's "Repair leaves N max
  health" (Repair now says only "+45").
- **His answers on the lost pieces (same day):** the Customize wiggle moves to **Pit stop** (it wobbles gently until a new
  player has opened it once, so they find where to change their plane). The "Repair leaves N max health" line belongs
  **in the Pit stop sheet**, not on the desk (it isn't there yet: the sheet's hint shows the health share; add it there).
  **Invite friends and the friends tag fuse:** in the hangar the smiley tag (the invite bonus %) and Invite friends become
  one button; out flying it stays the faded tag that reminds you of the percentage. Rewards (the Treasure Map) comes back
  along the bottom. "I think that's kind of all we're missing."
- **After the first build (same day), Alan: "not right at all ... it looks very bad"**, "horrible in low resolution". The
  boards were flat pictures drawn on two free-standing boards turned to the camera (`HangarWalls`). His rulings: the
  boards are **3D objects made of Roblox assets** (free Creator Store models first), **attached to the hangar's side
  walls**; to make room, **the plane sits 15 studs further back in the hangar** (his pick of three: about 45 studs of
  hangar in front of it instead of about 30; the desk camera, 24 behind the plane, ends about 2 studs inside the back
  wall). At the normal view the boards' edges show at the sides; you read them by looking around (the camera step).
  The live goals, bars and tap-to-open-Missions from the first build carry over.
- **The picture to build (same day):** a rough with the free models on the walls was refused too ("atrocious", "more so the
  layout and placement of the text and items that contain text"). Concepts 1 to 3 were "very poorly done ... not
  realistic to how it could be done in the game", so a new picture was drawn over the real in-game screenshot:
  [boards-concept-on-screenshot.png](../../.planning/hangar-look/boards-concept-on-screenshot.png). Alan: **"that looks
  better build it like that"**. It replaces concepts 1 to 3 as the reference. His changes to it:
  - Where it says "Your plane", write **the name of the loadout or preset** being flown.
  - **Health and Lift show that plane's own stats**, not five full cells for every plane.
  - **Today's goals are the player's actual missions** and progress.
- **How the build differs from the picture, and why** (2026-12-18): the boards hang nearer the mouth and are smaller on
  screen, because from the desk a 16:9 screen shows only that stretch of side wall (the picture was a 2.7:1 window);
  they are taller (21 studs) so the words can be bigger; the middle slip's pin is purple (yellow vanished on golden
  cork); a booster's Boost row is left off, as in the picture; a very long goal ends "..." (Missions has it whole).
- **Flat on the walls, and the plane 10 more back (same day, after the first build picture):** Alan: "they need to move
  inwards they are hanging off of the hangar way too much" (I had swung each board's mouth end 10 degrees toward the
  camera, 9 studs off the wall). Now flat on the walls. Then, asked how far, he picked **10 more studs back for the
  plane** (25 behind the middle, 10 from the back wall): the camera follows, so the boards moved in by the same 10 and
  keep their size on screen. The town through the mouth is about 12% smaller.
- **After his first Play of the boards (same day, [notes](../playtests/2026-12-18-hangar-boards-first-play.md)): the
  hangar's things are real parts of the hangar.** This replaces "each player sees only their own hangar's boards": the
  boards, and Update 2's benches, posters and decorations, must show in the launch animation, when you fly back in and
  from outside, for everyone. The boards move forward to sit "barely behind" the red and white squares at the hangar's
  edge. The hangar's bottom back edge and the seated character's lap must not be seen (conceal them, or rebuild how the
  hangar is made). The look-around camera is required, not optional. **Next: a hangar overhaul plan for his OK before
  more building** (he asked for the plan; not written yet).
- **A toy mechanic in place of the Pit stop button (Alan, same evening; [plan](../plan/DESK-HANGAR-OVERHAUL-PLAN.md)).**
  "Buttons without actually having buttons": a little toy mechanic with a wrench by the loadout board, whose speech
  paper says what tapping him does. His rulings on the first pictures: a wooden peg doll; "made out of Roblox parts
  because we don't want to upload any more things"; "off to the side", turned like the pegboard "but still turned a
  little bit towards us"; "about 2.5 times the size" of the concept, "very visible on the phone". After the first
  fight everything dims except him: "click me to see your plane" (the first minutes get redone around him).
- **A workshop built inside a longer hangar: agreed (Alan, same evening).** "I think I would agree with the workshop
  built inside the hangar. Let's do that." The walls come in "a little closer to the plane, just a little bit. Not too
  much, or else it'll look weird, being very long and narrow. Not very much like a hangar." A narrower hangar alone he
  refused ("we need like 40" studs of room). The hangar gets longer ("we could definitely make the hangar longer"):
  done in the town data, 25 studs, camera inside.
- **Who does what (Alan, same evening):** "I want you to do the back end, and I want you to prompt Astra to do like the
  actual visual design." Astra 6.3 designs the workshop and the mechanic from plain parts; Claude wires them in.
- **The mechanic:** Astra's peg doll "looks good"; next he must "look like wood ... carved out of wood and then
  painted", scuffed, "a toy that's been chewed and thrown around", "older", and "move his arm up and down". He stands
  beside the loadout board, to its right; his sign "down by his waist".
- **What other players see in your hangar (Alan: "go ahead with other players seeing your hangar"; the details are
  Claude's pick, to review):** your three daily goals and your plane's Health and Lift, under your display name; the
  mechanic without his sign ("only yours talks"). A bot's cork board is bare.
- **Astra's workshop: "I think it looks good. The walls and whatnot. It's like a little workshop." And: Astra builds in
  the real game, not from its own renders (Alan, late 2026-12-18).** "Why didn't you have Astra actually just do it in
  the game? ... do it again, but now have it create it in the actual Roblox game ... work with it ... It's your
  partner ... This is why I want Astra to do it, because it has a little bit more visual coherence." Next: Claude and
  Astra recreate the whole hangar interior together in the Roblox project, Astra seeing the real camera and light.
- **The walls close the room in, and nothing passes the hangar's edge (Alan, 2026-12-18 night, looking from the room).**
  "The walls need to go all the way up and enclose, so it looks natural, so you're not seeing behind the walls or
  anything", and "they go over the edge of the hanger, which I don't like." Astra's pass in the real game: the card
  meets the roof and folds out to the sleeve at both ends; everything stops 11 studs inside the striped rim
  ([outside, before and after](../../.planning/hangar-look/ingame/before-after-outside.jpg)). Seen in the editor; his
  Play is still owed.
- **The view stays still unless you drag; the desk camera is 77 degrees, 22.8 back (Alan, 2026-12-18 night, his Play).**
  Camera: "yes to the camera." Looking around by pointer: "it's hard to grab the plane, click it, or fly it ... now
  buttons are moving around ... It kind of makes me feel nauseous ... It also is not entirely necessary right now ...
  if you hold left click, you can move it around. If not, it just stays static." Built: PC drags with the left button
  held, as a phone drags with a finger; it drifts back after letting go (my pick, the phone's rule).
- **The left side is not a mirror of the right (Alan, same Play).** "Move the today's goal board kind of closer in and
  then maybe put the little toolbox in the front ... Right now it's mirrored. Instead of having it mirrored, we kind of
  reverse it. So today's goals will be kind of closer up. And then the toy toolbox will be kind of at the end."
- **Looking around is scrapped; the Pit stop button goes; clickable things light up (Alan, 2026-12-18, his second Play).**
  "Whenever I try to flick the plane, it moves the camera on mobile ... I say we scrap the looking around. It's kind of
  unnecessary right now. Especially because everything fits in front ... We might bring it back later." "Get rid of the
  pit stop button. Because we have the mechanic guy now." "If your mouse hovers over something, it kind of highlights it
  slightly ... so that we can know that they're clickable. On mobile ... it's going to rely more on those match tips and
  reminders." Built: the view is fixed at the desk; the mechanic (Y on a controller) is the only way into the Pit stop
  sheet; the mechanic and the goals board light up under the pointer. His flickering goals were the slips being redrawn
  each time the profile arrived: fixed. Still to come from the same talk: the back of the hangar shown as two flaps,
  the tutorial and the first-visit notes brought up to date, tips for a player who seems lost (plan first).
- **The tutorial and tips plan is agreed; the desk gets two buttons back; a phone gets a sheen (Alan, 2026-12-18, last
  talk of the night).** "The tutorial and tips plan is alright": play every lesson and fix what is stale; the first
  visit becomes fly first, then, back at the desk after the first fight, everything dims except the mechanic ("Click me
  to see your plane"), then Presets, Fighter, Fly this, with a Skip; four tips in the first three matches, once a match
  each (parked 12 s without launching; three taps on empty hangar in 10 s; folded twice in the same plane; hurt and
  parked 8 s), numbers to tune. The friends tag: "overlapping with the match timer. Don't like that"; in the hangar it
  is a button, the same tape with the smiley and the percentage and "under it in like a blue tape, say invite
  friends", bottom right; Rewards bottom left; out of the hangar it is the plain strip again. A phone: "a gliding
  sheen" over each tappable thing "maybe like every like 10 seconds". And check every screen at an average window, not
  his wide one. My pick, for his review: Repair, when hurt, sits just above Invite friends, as a phone already has it.
  **The sheen is built (2026-12-18, late):** every 10 s a soft white light passes over the goals board, then the chest,
  then the mechanic ([how](../systems/desks-and-service.md)); it travels from thing to thing instead of sliding as a
  band inside each one, which Roblox's shape light cannot do. His look is owed.
  **The first visit's new order and the four tips are built too** ([how](../systems/tutorial.md)); the tips' words
  and the dim as a round light on the mechanic are my picks.
- **The Rewards strip is refused; the Treasure Map gets a toy chest; finished goals and the invite button say more
  (Alan, 2026-12-18, after seeing the two corner buttons in his Play).** "I don't like the rewards button. I'm fine with
  the invite friends button staying there." Instead: "a 3D model for the little treasure chest. Kind of by the today's
  goals. Kind of a little bit spaced behind it. So you still see it on a regular window. You still see it on mobile. And
  it kind of just like jumps and shakes a little bit every few seconds ... it highlights as well because you're able to
  click on it and pulls up the rewards", with "a little hovering exclamation point over it. Whenever you do have a
  reward to collect." The goals board: "something needs to happen on the board whenever one of them is completed. And
  especially if a weekly one is completed, because that doesn't show your weekly ones. So something needs to happen
  outside of the board." Invite friends: "it needs to follow like the main menu where it says bring a friend, see how it
  works ... it shows you the chests ... how many chests you've had. If you press invite a friend in the hangar, it
  should bring that up ... a condensed version of the other one that looks a little bit different. Maybe it just kind of
  pops up above it, above the button ... maybe you click on another button that's in that little pop-up, and then you
  invite your friends." How: "You create a concept image first, and then create a 3D model. Use Astra to create the 3D
  model from Roblox parts." His yes to the plan and the concept (same night), with three corrections: "the chest is on the opposite end of the
  toolbox. It's closer to the character, to the plane"; the "!" must not be the old red disc ("a really bad asset ...
  really ugly"): "above the treasure chest, I want it to be a 3D asset, like a 2.5D asset"; and on the goals board no
  "!" at all: "the board like does that like highlight thing, even if you're not looking at it, but it flashes green.
  Like it blinks one, blinks twice whenever you get to your hanger. And it does it like every 10 seconds ... which is a
  lot better." Built (seen in the editor's preview only; his Play is owed): Astra's chest and its chunky yellow "!"
  from plain parts at the near end of the cork ([desk](../../.planning/hangar-chest/wired-desk.png),
  [close](../../.planning/hangar-chest/v5-close.png)); two hops with the lid bumping every 10 s, every 3 s while a
  prize waits, when the "!" shows and bobs; a tap (X on a controller) opens the Treasure Map; the cork blinks green
  twice on arrival and every 10 s while a goal's reward waits; a finished weekly goal hangs a "Weekly goal done!" slip
  under the cork; Invite friends pops up a short "Bring a friend!" paper with its "How it works" page.
- **His Play of the chest night (2026-12-18, late): "overall, pretty good"; five things.** (1) "When you have a mission
  finished, if you hover over it, the highlight should be green as well": built. (2) "We need a claim all button for
  the missions ... that looks like the other claim buttons ... by this week, where it says this week. There's a portion
  up top": not built, a how-it-works note first (chest prizes ask Skin or Trail). (3) "The invite friends button works
  good." (4) The flying friends tag "is overlapping with the match timer ... Maybe above the lift, and if boost is
  added, it's above the boost": built, just above the bars' top paper on a PC. (5) In the launch "the left flap becomes
  like translucent, and the right flap has an extra flap attached": found, not fixed: the two uploaded door pieces
  (`LaunchThrow` `HANGAR_PIECES`) are cut wrongly, one door carries a triangle of the other's half
  ([the two pieces closed, one red, one blue](../../.planning/hangar-chest/doors-cut-wrong.png)); the fix is a re-cut
  and two uploads (his go) or doors from plain parts.
  **His rulings on the two open ones (same night): "re-cut the doors and upload, claim all skips the chests."** So: the two
  door pieces are re-cut in Blender so they split down the middle and uploaded (his go given for these two uploads);
  Claim all sits by "This week", looks like the other Claim buttons, claims every finished goal (today's, the week's,
  the week's 15-goal prize) and leaves a goal whose chest asks Skin or Trail its own Claim button.
  **Both built the same night.** The doors: [how they were re-cut and checked](../workshop/launch-throw.md). Claim all:
  one press takes every finished goal that pays Paper or XP and says the sum in one line; with today's rewards the two
  Sticker chest goals and the 15-goal prize (a Blue Ribbon chest) keep their own Claim!, since each asks Skin or Trail.
  Shown only while such a goal waits; counted seen and tapped ([menus](../systems/menus-and-hud.md)). Seen working in the
  hidden PC version only; his look in Play is open.
- Props in the place file need his save go.

- Order: concept pictures first (Alan, same day), then a desk-camera picture with the boards placed, then the camera, then
  the live boards. The camera is a camera moment: built on Fable (Alan switches the model).

## Why
The desk lost its only reason to look at goals, and a screen with one button reads as unfinished. Putting the goals and
the plane's state on the hangar's walls fills the room without covering the plane or the runway (his 2026-12-18 rule:
nothing near the plane) and makes the hangar a place, ready for Update 2's decorating.

## Affects
- [Desks and service](../systems/desks-and-service.md) · [Menus and HUD](../systems/menus-and-hud.md) ·
  [The desk becomes a pit stop](2026-12-17-desk-becomes-a-pit-stop.md)

All decisions: [decisions](README.md)
