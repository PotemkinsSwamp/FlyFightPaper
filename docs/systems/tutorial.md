# Tutorial

## What the player sees
A new player's first join goes straight into a guided lesson in an empty copy of the classroom: flying (steer, Lift,
fans, landing), shooting paper targets, then a fight with one enemy, then what every part of the HUD means, the
hangar, each weapon, and how building a plane works. It can be skipped and replayed; each lesson pays once.

## Where it stands (2026-12-13: the fold cam's buy moment, below)
**Crash Course: two short halves in a small room of its own, in every beginner's own server (built 2026-12-30, in the test Studio, not published; [decision](../decisions/2026-12-30-the-crash-course-in-fan-circle.md)).**
Flown start to chest in real Studio by Claude at PC and iPhone 13 size ([what was played](../playtests/2026-12-30-the-crash-course-in-fan-circle.md)); not by Alan, not on a real phone, not with two real people. The public game still has the older course of sixteen steps.
- **The offer** (`CrashOffer.show`): after the first match's report card and welcome chest: "Crash Course", 2 minutes, or "Halfway there!", 1 minute, for whoever flew the quick lesson; the Sticker chest and its real Robux price, **Play** and **Keep fighting**. Any answer is saved (`tipCrash`) and it never comes back by itself; a round starting over it is no answer, and it comes again after the next match (first three matches). After a no: a small tag beside Tutorials on the main menu. It is always on the Training board.
- **At the very first desk** (`FirstVisit`, `CrashOffer.start`; [decision](../decisions/2026-12-29-the-first-desk-asks-lesson-or-play.md)) a pop-up asks half of the new players: "Finish the whole Crash Course and win this chest!", then over **Quick lesson**: "Now: its first part, under 1 minute.", and over **Play now**: "Play first. The whole course later: 2 minutes."
- **It happens in [Fan Circle](../world/small-maps.md)**, a small copy of a piece of the town that stands far outside the classroom on the same server and is sent only to its pilot (`RoundRuntime:courseMap`, `course`; `Crash.town`). The match beside it goes on for everybody else; alone in the room, its clock waits. It is put up while the pop-up is being read.
- **The quick lesson** (`quick`, about 50 s): 1 steer, then three balloons; 2 the fan, with Lift nearly empty; 3 hold Boost and catch a plane that runs from you (`BotService` "away"); 4 aim until it locks, then right click: the Guided Eraser, boom (only an eraser that is locked on can fold this plane, pellets just tear it, and held early the eraser waits for the lock; `CombatService`); 5 torn, home: touching the hangar's ring is enough, the plane is steered gently, and the desk mends it by itself, as in a match. Then straight to the desk of the match.
- **The second half** (`crash2` at the desk and in the hangar, `crash3` in the air, about a minute): at the desk of the small map the toy mechanic is ringed ("Tap the mechanic!"), then Customize on his Pit stop sheet; nothing else at the desk works then (`LessonDesk`). In the hangar: your gun, a Rubber Band Repeater in its place; Wings, any other wings; "Also in the menu: Hangar." Then a plane is on your tail: brake and turn, it flies past, take it down with the new gun. Then your desk, and the chest.
- **Who flies what:** the first desk offers the quick lesson; after a match the offer is the half that is left, or both in a row (`Tutorial.begin("crash")` starts at `crash2` when `quick` is done). Nobody flies the quick lesson twice. The chest is for the whole course only.
- **At most five words at a time.** The chest is shown when the course is offered and at its end, not during it (Alan 2026-12-30).
- **Balloons keep ahead** (`TrainingCourse.floatOff`, `CombatService`): they appear far off, hold their place across the view, drift away as you come, and swing toward the middle of the room near a wall. In the test the nearest was popped from 150 studs.
- **The nudge (every lesson, `Tutorial`, `FlightRules.herd`; [decision](../decisions/2026-12-24-home-sign-auto-graphics-and-the-pipe.md)):** a pilot counts as lost after 3.5 s pointing more than 50 degrees off, or 9 s without getting nearer something that stands still; not within 45 studs of it (110 for something that moves). Then the nose is turned toward the way at 50 degrees a second at most, 15 while their own hand steers (a full thumb turns 110), until it is within 12 degrees of it; after that they fly alone until they are lost again. A speed bolt stays the same target until it is taken, and a corner within 80 studs is passed once the next one is in sight.
  A step with nowhere to go turns a plane back only when it leaves the middle of the room. Combat School's "break away" step has none.
- **Never stuck:** nothing can fold you, Lift is topped up when it runs low, balloons and the running plane come closer when it takes long, the plane on your tail passes by itself after a while, Skip skips a step (held: the whole course, no chest).
- **The chest** comes once per player (`crashChest` in `ProfileService`), skipped steps or not; the server only checks that the last part was being flown and that the course wasn't started seconds ago. Counted: `crash course` seen / tapped / no, each step reached, finished.
- **To try it:** Tutorials > Crash Course, Dev > Rewards > "Crash Course offer", or `DevLesson` = "quick" or "crash".

**Each lesson pays 1,000 Paper the first time (2026-12-24, not published):** Flight School, Combat School and the Hangar Tour (`PAID_LESSONS`, [the amount](economy-and-shop.md#economy-details)). A gold tag on the lesson's card says so until it is done, and the end card says it was paid.
The server pays only for the lesson being flown, 30 s in at the soonest, once per player; whoever had the tick already gets nothing. Skipping its steps still counts as finishing.
The spotlight's dark layer is a screen of its own (`TutorialDim`): on a phone with a notch the bright window came out far too wide.

**Lessons checked against the new desk and showroom (2026-12-19, [what was played](../playtests/2026-12-19-training-lessons-check.md)):** Flight School's last step lights the toy mechanic in his own shape (`LessonMechanic`, handed on by `FirstVisit` to his call light); in a lesson Space is only the note's "Got it", Enter and a click fly (`DeskHangar`); the note's words on a PC fill the room from its title to its hint line and shrink only when they still don't fit; an end card's words always end above its buttons. Combat School's steps 3 to 15 and phone sizes were not replayed.
**First visit: straight to the desk (built 2026-12-23, [decision](../decisions/2026-12-23-the-first-sixty-seconds.md); played by Claude at PC and
iPhone 16 size in Studio, not yet by Alan).** A save with no finished match (the player's `NewPilot` attribute, set by `ProfileRuntime:update`) sees no
welcome pages and no main menu: the one loading screen stays until the plane is on the desk in a running match (`Menu.straight`, `Loading.straight`;
never stuck: 20 s without a desk and the menu shows after all).
- **The first desk** (`FirstDesk`): the crayon frame round the plane and one big note, "Click your plane to fly!" ("Tap" on a phone). A tap anywhere
  flies. The wall boards are written as ever (blank for a day: Alan, "no reason"), the mechanic's sign says "Good luck, pilot!", and the Menu button, the plate under the plane, Invite friends and the match strip are hidden.
- **In the air, one line at a time** (`MatchTips`): how to steer, then "Hold left click to shoot." (phones: "Hold FIRE to shoot."), then "Enemy planes are
  this way!" when none has been in plain sight for 1.5 s. **From 2026-12-29 (built, not published; rehearsed in the hidden PC version, not yet in Studio):** until the first takedown a bold orange arrow points at the nearest
  enemy from the first 0.3 s that none is in plain sight (`FlightHUD`: not behind a wall, within 800 studs; over the plane itself when it is in the view), and with Lift under three quarters and nobody about (under half anyway) the bar glows, an arrow goes to the
  nearest fan and one line says "Lift keeps you up. Fly through a fan to fill it." (`liftFirst`). One arrow at a time. Everything else waits for a first takedown. The goal note says "Take a plane down", then "Finish the match".
- **The Crash Course's hand (same day, branch):** whatever has to be pressed is tapped, held or moved by the hand first, on the thing itself; the three guns are tapped in turn. With a mouse and keys a slip at the left end of the note shows it: a hand moving a mouse, holding a mouse button, or holding a key beside a picture of what it does (`Tutorial`'s `showHow`, `Hand.lesson`).
- **The hand (2026-12-26, branch, in FFP Test 196, not in the public game, seen in real Play: [the big test](../playtests/2026-12-26-the-big-test.md)):** on the first desk it taps the plane, and a copy of the plane hops at each tap (`DeskCare`'s `hop`; the real one never moves). First flight, with a mouse: the note shows a hand moving a mouse and a little plane leaning with it, then a finger held on the left button; the second gun's hint holds the right one. On a touch screen the hand is on the real stick and moves its knob; with guns that shoot by themselves it stays there, otherwise it holds FIRE.
- **Build your plane (2026-12-29, built, not published; rehearsed in the hidden PC version, not yet in Studio or at phone size).** After the chest and the Crash Course's card, whoever said "Keep fighting" is walked through a real build on their own Customize board; only the lit thing works (`BuildLesson`, a lesson that runs at the desk: `here` in `Tutorial`):
  1. "Pick a shape!": all six bodies, a tap puts one on; "Keep it" goes on.
  2. "Here's 200 Paper. Use it to upgrade any part!": the server gives it once (`lesson_gift.build_paper`, `lessons.build`).
  3. "Click any part." Only Body, Nose, Wings and Tail are on the board meanwhile.
  4. "Pick one: more Speed and Turning, or more Health and Lift." (the words come from what the buttons add; a Classic part has one button: "Click to make it better!"). Never lit without the Paper for it.
  5. "Every 3 upgrades your part gets a new look and more power."; the plane turns once, then stands lit at the desk with Launch.
  - Skip shows after 25 s on one step. Once per save, in the first three breaks, not for whoever did the Crash Course. Launch pressed first: next break. Counted: `build plane` seen, shape, paper, part, upgraded, done, launched. Dev menu: "Build your plane".
- **One thing at a time in the hangar (same day; the furniture seen in Studio through three match ends, 2026-12-30):** until two matches are finished there is no treasure chest, no Invite friends, no mechanic's sign and nothing on the workbench; until three no shop stall (`FirstVisit.finished`, `HangarWalls` `tidy`).
- **From 2026-12-29 (built, not published; rehearsed as above) the first chest opens by itself again:** the report card goes, the chest is carried in, then the Crash Course's card; somebody who pressed Launch first gets both in the next break (`MenuController`, the `HangarBreak` handler). Counted: `first gift` seen / tapped. [Why](../plan/AFTER-THE-FIRST-MATCH-PLAN.md). What it replaces, live since 2515:
- **From 2026-12-26 nothing pops up after a first match:** its chest waits as "Your gift" beside Launch in the Hangar, then the Crash Course asks with its card (a button beside Launch in 196, which Alan never saw), and the new gun on the workbench ([why](../decisions/2026-12-26-the-break-in-your-hangar.md)). The "You unlocked" card (`UnlockCard`) opens from the Dev menu only; what follows is the version that is live.
- **After the first match, one lit thing at a time and no arrows** (Alan 2026-12-24, not published, [decision](../decisions/2026-12-24-one-lit-thing.md)): the report card, the welcome chest (never sooner;
  its skin goes straight on the plane they fly: `WearPicker`), then `UnlockCard` ("You unlocked the ...!", **Equip it**), which brings a flying plane home (`FlightService:home`, between rounds only).
  In the hangar the weapon stands on the workbench (`HangarBench`, in every hangar as furniture; `Unlock.prize` picks the weapon) in a round light, the room dimmed (`FirstVisit`, steps "bench" and
  "plane"; `ReplicatedStorage`'s `OneLitThing` holds back tips, news and Invite). A tap: the mechanic bolts it on (`savePreset` with `bolt`), then the plane is lit. On a later visit a ready-made plane
  (Fighter, Striker, Scout in turn) stands there until one is taken, in a save's first three matches (`tipMechanic`). For any player, a new free weapon waits on the bench the same way. A finished first match always reaches level 2 (`RoundRuntime:queueSettlement`). The
  tally marks' help note waits for the second match. Studio: Dev > Rewards > "Unlock card", "Bench: gun", "Bench: plane".
- **At the first main menu:** the beta's welcome. The Gift Calendar comes the next day.
- **Exception:** a beginner with a friend already in a players' room is asked where to play first (`BeginnerMatch`); the answer leads to the desk.
- **To try it:** Dev > Account > **Brand-new player (test)** at the main menu ([testing](../workshop/testing.md)).

It replaces the arrow at Play and the presets walk before the first flight ([2026-12-02](../decisions/2026-12-02-first-visit-guided.md)).
**Steering note and the end of forgiving walls (built 2026-12-22, [decision](../decisions/2026-12-22-beginner-rooms-forgive-walls.md);
seen in Play at 2177 x 871, also with the phone layout on; not at a phone's size):** the first flight of a save with no
match says "Move the mouse to steer." (phones: "Push the stick to steer.", the arrow at a faint stick, `Touch.restStick`);
past the beginner rooms "Walls fold you now. Turn early.", once a match until 5 matches (`MatchTips` `steer`, `realWalls`).
**Four tips for a player who seems lost at the desk** (`MatchTips`, `LOST`; a save's first three matches, each once a
match, never saved; my words, Alan's to change): parked 12 s ("Click or flick your plane to fly.", arrow at the
plane); three clicks on nothing in 10 s ("Click your plane to fly. Click the mechanic to change it."); folded twice
in a row in the same plane ("Folded again? The mechanic has other planes to try."); parked 8 s with a hurt plane
(the line about Repair is gone since 2026-12-30: the desk mends by itself). "Click" is "Tap" on a phone. Seen in Play:
the first three; the hurt one is not.
**First fold and "What next?" (built 2026-12-04/05, pieces 6c and 7, [decision](../decisions/2026-12-05-first-fold-and-what-next.md); both seen in Play, "What next?" OK'd by Alan; not yet at phone size).** A player's first fold ever (`FirstFold`; Studio: every Play's first, dev **Match > Fold a bot (first fold)**): the shreds burst twice over at quarter speed for 0.5 s (`PlaneDeaths.firstFold`), the camera drifts in and knocks (`ChaseCamera`, the player's `FirstFoldAt`), a red-ink FIRST FOLD! stamp 40% of the screen wide slams down with light rays and an ink-and-paper burst, wobbles, and a "+100 Paper" slip flies into a Paper tab beside the match strip; the points pop-ups hide meanwhile. The server pays 100 Paper once (`firstFoldGift`, saved as the `firstFold` lesson; `economy.json first_fold_gift`). Better look: backlog A9. At the end of the first match (marked at the first visit's LAUNCH, or a held Gift Calendar), once the report card is read (its tally help put away) the welcome chest flies in ([economy and shop](economy-and-shop.md#where-it-stands-2026-11-18-daily-gift-screens-2026-12-02-earning-halved-2026-12-05-products-on-roblox-2026-12-06); the Gift Calendar waits for the next visit; with no chest, the held gift shows). The "What next?" card that followed was taken out 2026-12-24.
**The rival's board (2026-12-16):** when the pilot who folded you is your rival, the fold cam shows the count between you up top ([Most Wanted and rivals](modes-and-scoring.md)).
**Quick launch (built 2026-12-23, [plan](../plan/HITS-AND-UPRIGHT-PLAN.md), section 3; played by Claude at PC and iPhone 16 size in Studio, not yet by
Alan).** One second after your plane goes down, folded or crashed, in every room, two buttons stand at the bottom middle (`QuickLaunch`): **Launch** (Space,
Enter, A) puts the same plane at the end of its runway, already flying, about 0.15 s after the press; **Hangar** (B) brings your desk at once. Nothing
pressed: the desk, as before (4 s; 10 s on the fold cam). Only a new press counts, so a held brake launches nothing. Both show from the first match on (Alan 2026-12-23);
in the first three Hangar wears a "More planes" tag. Not in Training, the Range or the winners' moment. Server: `FlightService` (`LaunchFrom`, "again", "hangar",
`Service:again`), `combat.quick_launch_after_seconds`; the match record counts them (`again`). "Tap to refold" and its tap anywhere are gone.
**The fold cam (built 2026-12-03, piece 6b; second version the same night to Alan's rulings, [decision](../decisions/2026-12-03-fold-cam-no-roll-tap-to-refold-and-the-card.md); filmed on real folds in Claude's Play runs at 2177 x 824, [video](../../.planning/first-minutes/fold-cam-v2.mp4); one reviewer pass each version, its must-fixes done; not seen at phone size; waiting on Alan's look).** Folded by another pilot who is still flying, you watch your own plane tear for 0.9 s, then the camera whips over (0.5 to 0.8 s by distance, rising over the rooftops) to that plane and films a fly-by (2.6 s: it comes at the camera and passes), then settles behind it and to one side, out of its trail, and follows. Over the shot (Alan's layout, redone 2026-12-04 so it covers less of the shot): three of the Hangar's rarity cards, their **skin**, the **weapon** that folded you (also when you were hit and then crashed, the folder credited: it was missing then, fixed 2026-12-04 in `CombatService`; the part turning at its left; the wider card), their **trail**, in a row at the bottom on a computer and in a column at the left on a phone (`ScreenFit.kind`); the skin's and trail's cards are printed with a picture standing for the look, the words on two small charcoal plates ([decision](../decisions/2026-12-04-fold-cam-cards-printed-pictures.md); all 41 pictures OK'd and uploaded 2026-12-04). Under the row (bottom middle on a phone; Alan tried them swapped 2026-12-04 and kept this): one line with the rank badge, rank name and the folder's name, and **"Tap to refold"** on a paper that darkens from light to deep green over the wait (no numbers; deeper than the Buy's green). Only the match strip and kill feed stay up; Lift, Health, weapons, the news note and Loading's faint kept-drawn pictures hide. A skin's or trail's card that isn't yours has **two buttons** along its bottom (Alan 2026-12-13, built the same day): yellow **Find in Hangar** opens the Hangar's Customize over the fold cam on that look, trying it on (`Hangar.open`'s `part`); the fold cam hides and waits behind it, and Back comes back to it (Alan 2026-12-13), and green **Buy now** opens Roblox's purchase box over the fold cam (as the Hangar's Robux button: the practice buy only while the shop is in mock mode), so a cancel on one leaves the other; both strips at their pictures' own shapes, on the card's outer side (the skin's at its left), and while the weapon's card sells the side cards move 48 apart so it never covers them; a look not sold for Robux (a trail that comes with its skin, a beta capsule skin) has Find in Hangar only, and the Hangar says how to get it. Yours: a plate saying "Yours" ("Soon" for a trail whose skin isn't out; on the weapon's card, "Level N" for free gear), and a look bought from the card turns to "Yours" there and then. Counted: `Report.offer` "fold skin" / "fold trail" (seen, find in hangar, buy now, bought). **Folded by a paid gun you don't own** (built 2026-12-13 to Alan's pick B, [decision](../decisions/2026-12-04-fold-cam-cards-printed-pictures.md)): the weapon's card pops in plain-sized, then (Alan's beats, same day) swells past its size, slams down to 1.3x with a knock, jolting its neighbours, grown from its own middle over both alike; the chest badge's red sticker (its two uploaded layers; one of "Want it?", "Payback time!", "Check it out!" a showing, at random and never the last one, the short one bigger: Alan 2026-12-13) slams onto its top-left corner with a second knock (the FIRST FOLD! stamp's slam) and wobbles; a wide **Buy now** strip pops in last along its bottom, breathing, and opens the buy note (`PartBuyNote`) at once, the fold cam running on behind it; counted (`Report.offer` "fold weapon": seen, tapped, bought); Dev > Match > "Fold cam, paid gun (Buy now)" shows it. A weapon's card words end above the strip and shrink to fit. Skins and trails cannot be bought in the Hangar yet (it says to find them in chests). Not yet seen in Play. **The wait:** the desk never comes sooner than today's 4 s; from then a tap, a click, Space, Enter or the gamepad's A (anywhere but a button) brings it, and an early press is remembered; with no press you watch for up to 10 s (`combat.fold_cam_seconds`; server: `FlightService:watch`, action `refold`). **Looking at a buy keeps it** (Alan 2026-12-13): while the mouse is on one of the box's buttons, or the buy note, Roblox's purchase box opened from it, a bought look's unlock paper (until Done; Alan 2026-12-13: it had closed the fold cam behind it), or a menu (Find in Hangar's Hangar) is up, the client sends `foldHold` every half second and the server holds the desk a whole fold cam past the last one (`combat.fold_cam_seconds`, 10 s: "the timer resets", Alan 2026-12-13; a tap off the buttons still refolds at once), with no limit (Alan 2026-12-13: a minute's cap brought his desk behind the Hangar); only a Roblox box the client never hears close stops counting after 60 s (`combat.fold_cam_hold_max_seconds`); taps meanwhile are not refolds. The old desk fold card (`FoldOffer`, for a fold with no fold cam) was removed the same day: no fold cam, no card. If the folder lands or is folded the camera holds and your desk comes 1.5 s later. Bots, practice, lessons, a crash nobody is credited for, a Fresh plane and a fold by a pilot already down keep the plain 4 s and no fold cam (then the old "Folded by X's" card still shows at the desk, [menus and HUD](menus-and-hud.md)). The plane stays sharp and the room goes soft (Roblox's camera blur, as the winners' cutscene); the camera keeps its distance in plane lengths (15% farther since 2026-12-04, Alan: a little too close), picks the side with more open air and pulls in when a wall or prop comes between; the folder's own small name tag and the match tips hide meanwhile; a hint's arrow goes the moment your plane stops flying. No victory roll (Alan: "dont add the twist"; fold cam emotes may come later). In Studio: **Dev: fold cam** (F8 column) shows it on the nearest flying plane with the first paid weapon standing in (the button itself not yet pressed in Play; a real tap or key on "Tap to refold" not yet tried, the request was sent by script). No sound yet.
**Hints while flying and one goal (built 2026-12-03, pieces 4-5; seen in Claude's Play run at 2177 x 824,
[hints](../../.planning/first-minutes/hints-play.jpg), [goal note](../../.planning/first-minutes/goal-note-play.jpg); not
seen at phone size; reviewed twice; Alan OK'd them from the pictures 2026-12-03: "Looks good").** Three hints use the match tip's note plus the lessons' crayon
arrow (the first visit's size, with a soft dark edge so it shows on light walls), nudging the way it points: on screen it
points at the thing and the lessons' crayon ring breathes round it; off screen it sits at the screen's edge the way to
turn, kept out of the HUD's corners (the sides' middle band, the bottom's middle third, under the tip note for "up"): Lift under a quarter with a fan nearer than your desk, "Fly through the fan for Lift."
(`tipFan`); badly torn (under 30%, the HUD's red edge) or low Lift with the desk nearer, "Land at your desk to refill and
repair." (`tipRefill`, the arrow at where your plane sat before LAUNCH); no enemy on screen for 10 s, "Enemy planes are
this way!" (`tipEnemy`, the nearest flying enemy); on phones, 4 s chasing with the orange ring in the aim guide's reach
and no thumb on the stick, or 3 hard pushes away from one plane in 10 s, "Steer toward the orange ring. Get close and it pulls your aim
on." (`tipThumb1` to `tipThumb3`, the arrow at the stick's corner; at most once a match; learned once it has
shown and the guide was then used for 3 s, in three matches; 2026-12-15,
[decision](../decisions/2026-12-15-aim-guide-hooks-one-plane.md). The first version, `tipThumb`, ticked itself off in ordinary
steering; kept in saves). A plain tip
beside them, on phones with two weapon types: "Tap 2 and your aim locks onto the blue diamond. FIRE switches it back.",
in three matches, once each, while the guide is at work (`tipLock1` to `tipLock3`; 2026-12-15). **Two kinds of gun aboard, on any
device (Alan 2026-12-24: on PC people "might not know that you can hold the right click to fire"):** after 5 s of flying without using
the second, "Hold right click to fire the Point Popper." (phones: "Hold 2 to fire ..."), the arrow at that gun's row or button, again every
20 s until it has been fired once, then never again (`tipSecond`). Also plain, once: "Tap the score at the top to see the standings.", the arrow at
the score strip (`tipStandings`, touch screens; 2026-12-15). Each hint goes after 8 s or once done, comes back at most every 20 s (not
held back by other tips) and is saved only when done: through a fan, landing, a first fold. They replace the low-Lift
tip (`tipLift`, kept in saves) and are skipped after Flight School (fan and desk). In the first match (no match
finished; Studio: after the dev button's LAUNCH) a sticky note in the top left (`FirstVisit.goal`, white letters, its tape
kept whole by the slice) says "Goal: Fold a plane", then "Finish the match"; the green crayon tick pops on as each is
done and the words slide left to make room (a round that ends first ticks "Finish the match"), and the last tick shows
over the start of the winners' "Pencils down!". **Match tips restyled 2026-12-03**
([decision](../decisions/2026-12-03-match-tip-note-restyle.md)): white letters with a dark edge, centred, one size with
the paper growing round them, no Got it button.
**Rooms: the matchmaking mix (built 2026-12-20, only testable published;
[decision](../decisions/2026-12-20-matchmaking-mix.md); replaced the beginners' rooms of
[2026-12-03](../decisions/2026-12-03-beginners-rooms-and-friends-first.md)).** Every public room is a players' room
(`regular`), filled by Roblox's custom matchmaking with Alan's weights (set on Creator Hub, his go), so anyone past
beginner never moves. Once a save loads (`Matchmaking:arrived`), a beginner who came alone goes to a friend's beginner's
room if one is in one (the player's device sends its friends playing this game, `friendsPlaying`
from `Bootstrap`, as only it may ask Roblox; the server checks each is a friend and reads where they are), else to a
beginner room (`rookie`) where other beginners are flying: at most 6 people, counting those on their way, bots in the other seats; nobody there: a new one, which the next beginner comes into
(built 2026-12-30, not published; `MatchmakingAdapter:openRoom`, [decision](../decisions/2026-12-29-beginners-face-each-other.md); the public game still gives each their own),
while their first loading screen is still up, and Roblox shows the same screen through the move (`Loading.moving`): one longer loading
screen, never the menu in between. A beginner with a friend in a players' room (the one they followed or were invited
by, or any friend there) who hasn't yet had a counted match is asked instead: "We recommend playing one beginner match"
(player attribute `BeginnerOffer`, client `BeginnerMatch`): **Join friend** keeps them, **Play beginner match** moves them
to their own room straight onto the desk, carrying the friend in the teleport data; once that match counts, the next
round or Play takes them back to the friend. A regular in a beginner's room with no friend there goes back to a public
room, Roblox's matchmaking picking which. Graduation: 3 matches with 15 takedowns, or 5 matches (`BeginnerRules.graduated`; 2 matches until 2026-12-22). **Fixed 2026-12-14:** on Alan's phone (v1958, every join) the menu showed, then the move's screen came back:
the move waited for the client's `mapReady`, sent only after the menu was up, and a fast phone reaches the menu in
1.3 s. Now the server decides the room as the save loads (`RoundRuntime`'s join, then the player's `RoomSettled`
attribute), and `Loading.run` keeps the first screen until `RoomSettled` or `Routing` (at most 15 s). A player with a friend in the room stays, whatever either one's level; one who followed a friend in (Roblox's
Join) or came by a beginner's invite goes to that friend. Play still checks (`admit`) as the back-up; a move from Play
lands at the desk in the next room (teleport data `{play=true}`). Roblox's matchmaking only picks among public rooms; reserved
rooms (beginners', practice) stay ours.
**Phone-size check 2026-11-05 (Device Simulator, 733 x 392), steps skipped one by one, not played through:** every note in Flight School,
Combat School, the Hangar Tour and the Range fits and says phone words; the eraser plane starts about 1,080 studs off. Fixed: the Range's
notes stopped after note 2 (notes 3, 4 and 7 looked for the wrong or edge-touching button); they also wait for the Hangar Tour's end card.
Note 7 sits over the Menu's title, above Keep flying (seen in Play, tapped Got it: 2026-11-06). A lesson's Pal leaving no longer reaches the kill feed.
**Rewrite for young players (Alan 2026-10-29, [playtest](../playtests/2026-10-29-young-testers-tutorial.md) notes
3-6; words OK'd in chat): built, not yet seen in Play.** Every note says what to do, where (by the colour of what's
on screen: the yellow line, the green dot, the orange ring, the pink circle), how many or how long, and which button;
steps with a marker say "Follow the yellow line". The hoops step flies at 80% speed (Alan: so you can't just miss
them). Landing is two steps: line up at LINE UP HERE, then at half speed with the desk's paper ring glowing, "fly
straight into the glowing circle" (wander off the approach: full speed and the line-up sign again). The desk step
keeps Full refold and Fresh plane (Alan). Every Pal flies straight and turns 90 degrees only at a wall or building,
the same way when it can, so it flies a square between the buildings (Alan: a circling Pal is very hard to hit on a
phone). Flight School has 8 steps. **After Alan's phone try (2026-10-29):** phones don't auto-fire in lessons (the
Range keeps it): the steps teach firing when the dot turns red; the eraser Pal starts 800-1100 studs away, any way
round (in a corner it had appeared right in front of him).
**Room moves (Alan's phone runs, v413, 2026-10-28):** the private tutorial room does know it is one (every join and
move there logs `RoomClass` tutorial). The failure was the way out: the tutorial sent him to the public room he had
just left (its list entry was still fresh, under 45 s), which had closed, so the move failed twice ("GameEnded").
Fix then: a closing room crossed itself off its list. Since 2026-12-20 there are no room lists to scan: reserved rooms
are always made fresh and public rooms are Roblox's to pick.
Each join's log entry carries `RoomClass` (public, tutorial, rookie, regular or the error) and every room move.
**Phone fixes from Alan's run (2026-10-28):** a step that points at a HUD weapon or Boost row frames the round touch
button instead (FIRE, 2, BOOST; they show during a lesson's read pause); the note waits while the player moves to the
tutorial room (it showed "Tap LAUNCH" on the menu for 3 s); the Hangar's mount numbers are twice the size on a phone. Round buttons get the round crayon ring; the first shot
step frames FIRE and the eraser card frames 2; Skip reads just "Skip" (its "(hold: all)" hung off the strip; holding still skips the lesson, 2026-12-26); the naming step shows no
key on a phone. A note that dodges to a side now sits under Health and Lift (it sat 58 points high: ScreenFit mixed
two ways of counting from the top). Seen in Studio at a phone's size (2026-10-28); not yet on Alan's phone.
**Second phone run (Alan, 2026-10-28 night), fixed:** the tutorial room opens the lesson at once (teleport data;
no menu or menu song; the menu shows after 20 s if the lesson never starts); the desk step ends on any desk service;
Slow Motion tag small (on a phone under Health and Lift); notes on touch screens dodge only to the right; the tour's
try-on and Select are two steps; its end card has a green Close. Walls: the contact normal must face the plane (a
slide along a thin wall found the outer face and pushed planes through, `FlightRules.contact`); Flight School planes
outside the room go back to the desk after 2 s. Range: a row plate counts however it is shot (`RangeRows`), FIRE
and 2 shoot strips on a phone, a 7th note points at "Leave Range" in the open Menu. On a phone the Range Menu and
Hangar strips hang right of the score card (moved on the phone's own screen, `RangeBoard`; Alan 2026-10-28: top left they
sat under Roblox's buttons). A skipped lesson in the air now holds still like a finished one, so "Next: ..." opens the
next lesson (it used to go straight to a match). The end card's Close shows its word (the card stacks by global layers). Range notes hide while the Range menu is
down (on a phone they covered half its strips).
**Phones (Alan 2026-10-28):** the lesson note was too small and covered the middle of the view; on a phone it is now
860 x 200 (before scaling) up in Roblox's top bar right of Health and Lift (Alan: "moved up"), words about 20 points
(were 15), Got it and Skip beside the words with no key names; a tip takes the title's line. **Out of the way (Alan
2026-10-28, all screens):** lesson notes, match tips and Range notes stay home unless they keep covering what matters
(the step's target or highlight, its labels, the aim marks, enemies within 300 studs) for 0.4 s; then they slide to the
right side, left side (tilted 3 degrees) or bottom middle until the step or tip changes (`ScreenFit.dodger`). Never at
the desk. On a phone the lesson note turns 560 x 400 at a side. Seen in Studio at phone size (bottom and right spots,
both shapes); match tips and Range notes not yet seen (an account that has seen them all doesn't get them). Not yet
seen by Alan.
**Upgrades in the lessons (FFP Test only, 2026-12-26; [his words](../decisions/2026-12-25-every-part-free-and-upgraded.md)).** A lesson's Hangar has upgrades of its own:
every part Crumpled and 600 practice Paper (one bar) (`practise` in `Hangar.luau`), so a lesson never spends the player's own and works again on a replay; nothing of it reaches the
server, no Robux shows, and the player's own upgrades are back when it ends or is skipped. The Crash Course has one step for it, before the wing swap, because the starter wings are the ones
with bent looks: "They're Crumpled! Click the green button to smooth them out." The Hangar Tour has four after the wing swap: what Paper does, filling the three boxes, Stronger or Steadier (or Better), the levels that open Crisp and
Mint, and what a token skips and Unfold gives back. The Range's own Hangar shows the real Paper and tokens. The token version was played through on PC and iPhone size; the Paper one (2026-12-26) not yet.

**The Hangar Tour's Customize steps are on the new board (built 2026-12-24, not published; [pictures](../../.planning/crash-course/hangar-tour-2026-12-24.jpg)).** Thirteen steps (seventeen in FFP Test, with the upgrade steps): the shelf, name and stat sheet as before, then Customize, the Wings tab, tap any wings (one tap puts them on),
the Guns tab, tap a gun spot's ring, tap a gun, the Weight row, Test in Range (it saves by itself, so the Select and Save steps are gone), three targets. Clicked through from Customize to the Range in the hidden copy at PC and phone sizes; the first four steps were skipped and the last one's shooting wasn't played in that run.

**The Hangar Tour's first steps point at the showroom since 2026-12-19 (not yet played):** "This is your Hangar. Your planes hang on the board.", "Click the glowing plane to pick it." (hint: "Click the plane in the bright frame."); the name step lights the easel's name and pencil. The words are Claude's, replacing the cubby ones; Alan's to change.

**Flight School, Combat School, the Hangar Tour and the Training board approved by Alan 2026-10-22**
([decision](../decisions/2026-10-22-tutorials-approved.md)). **Match Tips built 2026-10-23, not yet seen by Alan**:
nine one-line tips in real matches, each once (saved), a small sticky note under the match strip, gone after 6 s or
Space, 20 s apart, only while a round is on (never in the break, over a menu or the tutorial's question; the vote-lap
tip was dropped 2026-10-23: the vote card says it); tips a finished lesson taught are skipped (Flight
School: Lift, desk; Combat School: being folded); Settings > Match tips: On/Off. Seen working in a bots match: desk,
take-off (free-for-all), folded, low Lift (arrow at the bar), edge, your first fold (the last three faked); the team,
Airspace and scrape tips are untested; Alan: "they work" (2026-10-23). **The Range's first-visit
sticky notes work: Alan approved them** (2026-10-23, after two rounds of his notes): the tutorial's own note, top middle, five
notes one at a time, each with the lessons' crayon arrow just outside what it explains (an up row plate, Reset, Range
Menu, Hangar; over the Hangar, its Back button, note bottom right; the Menu button), then the last note, "The Range is
yours... to leave, press Menu, then Leave", at the Menu button (six in all); a note goes when you use its thing or press Space ("Got it"), K ("Skip all") ends them,
no timer, no shooting; never during a lesson or under a menu; seen once (saved as
`lessons.rangeNotes`, no tick on the board). **Its own room works:** (until 2026-12-03 a brand-new player was asked
"Welcome, pilot! Want a quick tutorial?"; now led by the first visit's arrows, above.) The Training button (named Tutorial until Alan 2026-10-20; it first asks "Which lesson?": Flight School or
Combat School), opens a fresh private server of the same place that nobody else can join, carrying the lesson picked. The room has no match, no clock, no bots and no rewards; the lesson starts by itself.
Finishing or skipping sends the player to a normal room for their level, tagged "tutorial seen" so that room doesn't
send them straight back. A player who leaves before playing a match sees it again on their next visit.
Studio stands in for the room: set the `DevTutorialRoom` attribute on `ReplicatedStorage.FlyFightPaper` during
Play; Skip turns the room back into a normal match. The live room move needs a private publish to test (Alan's go).
Lessons follow the agreed [tutorial plan](../plan/TUTORIAL-PLAN.md). **Flight School is approved by Alan (2026-10-18,
[decision](../decisions/2026-10-18-flight-school-approved.md)). Combat School is approved by Alan (2026-10-19,
[decision](../decisions/2026-10-19-combat-school-approved.md)) after sixteen rounds of notes.** **The Training board** (2026-10-19, built, not yet seen in Play): the Training button
(main menu and pause menu) opens its own cork board (art in `assets/ui/trainingboard/`, concept
`training-board-c.png`): Flight School, Combat School, Hangar Tour and the Range, each a pinned sheet with a Play strip;
a lesson gets a tick and Replay once finished (saved on the account: the end card sends `lessonDone`, the server
ticks it only in the tutorial room). From a match, Play first asks "Leave this match?"
(the lesson runs on another server). The
Training Room has no time limit (Alan 2026-10-19: people leave, or Roblox kicks them for being idle).
**The Hangar Range** (built 2026-10-19; Alan has played each step; last layout not yet seen in Play;
decisions: [stage and picker](../decisions/2026-10-19-range-row-picker-and-aim-pick.md),
[controls and menu](../decisions/2026-10-19-range-controls-and-menu.md)). A **room, not a lesson** (`room=true`: no note,
no skipping; Menu > Leave ends it). Your build hangs still and level on a puppet-theatre stage (`Pinned`) seen from a
still camera; everything is painted flats from `assets/ui/range/` (UIAssets `range`). The crosshair moves over the
screen within `RANGE.yaw`/`up`/`down`; the plane points at the spot under it (a control or cut-out, else the aim-help
target's lead ring, else the far row), and the green dot is drawn at that spot's range so it sits on the circle once
the plane has turned. **Shots go where the green dot (the nose) points**, at that range (CombatEffects.aim; Alan
2026-10-21): the nose trails the crosshair while tracking, so the dot, not the crosshair, says where shots land. **Targets:**
two per row, painted cut-outs on long sticks (`RangeTarget`) sweeping wide and high over most of the stage, tearing in
4 pictures, splitting and rising again. **The card is the target itself** ([decision](../decisions/2026-10-21-range-targets-are-the-cards.md);
built 2026-10-21, not yet played): no plane behind it. It holds its own Health, is hit as the flat card you see
(`HitShapes.card`) on its set path (`DrillPath`), and an eraser locks onto it (`CombatService:addCard`, in
`workspace.RangeCards`). The lead ring picks it like a plane, but it gets no enemy diamond or arrow. Combat School's
targets stay real paper planes.
**Difficulty** (`Course.DIFFICULTY`): Noob 0.6x, Challenge 1x, Veteran 1.4x, Maneuvers 1x plus a weave.
**Controls, clicked with the crosshair** (RangeBoard; the guns still fire): the row plates on the floor (Close, Medium,
Long range, All; sticks stand on their hinges), the score card + Reset hanging top right (`RangeShots`/`RangeHits`,
start over on any change), Range Menu and Hangar strips hanging top left, level with the score card (Alan 2026-10-20; the game's Menu
button, which the crosshair can click too, is above them), and the Range Menu, which drops on strings on a spring: Loadouts 1-5 (also keys 1-5; swap
the plane in the air) and Difficulty plus Edit in Hangar (saving there swaps the plane). The loadouts are the Range's own
five builds (saved as `rangePresets`, any part allowed, never used in matches; you start on the one you last flew
there). The Hangar opened in the Range edits them ("Range only" on parts you don't own); built 2026-10-19, not yet played.
Flight School's end card has "Next: Combat School", and Combat School's "Next: Hangar Tour" (Alan 2026-10-22). Finishing in the air freezes everything (targets, Pal, your plane) and frees the mouse for the card's buttons; either button lets go first (Alan 2026-10-22). The Hangar Tour's card has no buttons: a click on it or Space closes it, or it goes after 7 s. A Pal kept from another step is refolded when it carries the wrong weapon (only the eraser Pal has an eraser). Flight School: the step engine
(goal note with key picture, tick and ding, hint after 10 s, Skip: tap K = step, hold K = lesson) and its 7 steps are
written; lessons fly the fixed training plane (pellets, eraser, booster); the news note and kill feed are hidden during
lessons (Alan). In Studio the Training button turns the room into the tutorial world (match paused, bots gone) since
Studio can't move players between servers; the match resumes after.
**"Grabbing attention" pass (2026-10-18, built, not yet seen in Play):** one focus look for every step, in the
art of Alan's approved concept (`assets/references/ui-concepts/attention-*.png`; pieces in `assets/ui/tutorial/`,
ids in UIAssets `tutorial`). The screen dims except a hole on the target (**not in the Crash Course and Build your plane since 2026-12-29**, Alan: "way too strong ... the highlighting is good enough"; there only the glowing frame shows; one frame with a screen-wide outline, so
the hole is round for 3D targets and a rounded box for buttons); a crayon frame (9-slice box, or ring) breathes and
wobbles on it with six "look here" marks pulsing out; a 3D target glows through walls (Highlight) and gets a taped
tag under it ("FLY HERE 120": what to do and how far). A dashed crayon guide line crawls from the plane to the
target along a path you can really fly: straight when clear, else along the bots' air routes
(`src/shared/AirRoutes.luau`, built on the client once per lesson, 0.1 s; re-planned every second), drawn as a bold (4.5 studs) smooth
curve. Only when you fly the wrong way (the way to go more than 75 degrees off the nose), a see-through paper arrow
by the aim circle points where to turn, backward-ish if it's behind you. Hoops are a fixed course of three
in clear air ahead of DeskSouth3 (hand-checked in Studio: 50 studs of empty air round each, legs clear), ending
heading north with the west fan 90 degrees to the left (time to read the Lift note before the fan), all shown at once, red and white like the concept, the current one bright. A HUD bar the step talks about gets its own breathing frame
all step, beside the 3D target's focus; the Lift step instead spotlights the Lift bar (the rest dimmed) while the fan
keeps its glow, line and turn arrow. Sound: one quiet looped song ("Daisy Fresh"), and the same soft ding for each hoop
and, a beat later, each finished step. Alan's first look: [playtest](../playtests/2026-10-18-flight-school-attention.md).
**Combat School** (Alan 2026-10-18/19, [decision](../decisions/2026-10-19-aiming-and-combat-lessons.md)), part 1,
aiming: in slow motion first (your plane at 6% speed, almost still, Lift kept full; turning, shots and targets at full speed; colours
soften, the music slows, a whoosh and a "SLOW MOTION" tag): the circle vs the dot (a star), three still targets
(the dot turns red = it will hit; the dot is always green/red, whatever crosshair colour is set), two that sweep left and right across in front of you at a real plane's speed (crossing your view is what shows
the lead): first a look step on the orange ring ("AIM HERE", "that's called leading"), then shoot them (260 studs away, crossing at 45 studs/s; until 2026-12-22 350 and 60, past the Pellet's new reach: measured in Play, faster
crossings left the nose trailing the ring so the dot never sat in it); then one crossing twice as fast (89
studs/s), still in slow motion (Alan 2026-10-19: at full speed you just caught up with it and felt no lead). HUD
pieces it points at (crosshair, lead ring, eraser circle) get a soft frame: thin, half see-through, no dim.
Until part 3 the plane has two pellet guns and no eraser (Alan 2026-10-19: its circle, sounds and lock-on distract
from aiming and suggest every plane has one).
**Targets are real paper planes** placed in clear air just ahead of where you are when the step starts (checked
against the room's exact shapes; the course points are the fallback), held still or sweeping
(`src/shared/TrainingCourse.luau`), so every aim help works on them as in a match. Part 2, fighting: one "Paper Pal"
at a time, at full speed again, appearing in the air 400-700 studs ahead (within 40 degrees of the nose, hidden behind
a building when it can be; never out of a hangar or off to the side: Alan 2026-10-19, "coming out of nowhere";
BotService:placePal), facing away, your speed when you're near and 85% while you're over 250 studs off (Alan 2026-10-21: chasing one took a minute; 2026-10-22: 70%/95% was too easy, no chase), turning at 80%, flying straight and turning 90 degrees only when a wall or building is 250 studs ahead (2026-10-29: a square between the buildings),
never a stunt and never away from you (Alan 2026-10-19/21: noob-level, "in a straight line"; turning away from you made you both circle): one that never shoots, and one that starts behind you, off to one side, 400-500 studs back, flying away
(always placed afresh when the step starts or restarts; Alan 2026-10-21: it kept appearing ahead). Its "shots" are fakes (BotService:palAmbush; Alan 2026-10-21/22): from the moment the note lets you go, pellets appear 70 studs from you on its side (closer if a wall is in the way), out of sight, and hit,
only while it is over 60 degrees off your nose, until your Health is down to half (its hits can't fold you; Alan: "whittle your health down"; measured in Play: hits from 0.5 s after the note, about 8 Health a second); once you've been hit the note says "It's shooting you from behind!" while it's back there. You turn round, see it running, and chase it down. Neither carries an eraser. Part 3, the eraser:
the plane refolds in the air with an eraser on right click (`eraser=true`), then in slow motion the big lock circle and
lock (holding right click fires one at full lock) on one target, its reload (the card comes while it fills, before
the next shot; a second slow-motion lock was cut as redundant), one lock at full speed, then a Pal whose erasers appear on their own 300 studs ahead
of you, toward the Pal, already chasing you, never while the note holds you still nor in a step's first second (before its freeze
reaches the server, an eraser used to slip out and hit the frozen player) (BotService:palEraser; 80% speed, 10% slower after each hit, never under 60%)
until you dodge one, then your eraser on it. Lessons have the same 3-degree aim assist as matches ([decision](../decisions/2026-10-19-less-aim-assist.md)).
Pals have half a normal plane's Health (Alan 2026-10-19: full Health was frustrating).
Folded by a crash: a countdown note, the plane takes off by itself, the step carries on and the Pal holds fire until
you've flown 2 seconds; after 3 crashes on a step, a tip.

**The Hangar Tour** (lesson 3, built 2026-10-21; Alan's first play the same day, then fixed and played through by
Claude: step 4 walks the stat sheet row by row in kid words, step 11 is three pages (Weight, the click line, and a
red X only when a card really has one), the last step counts 3 different targets, the name is selected on click;
the note sits bottom right over the Hangar; the screen is covered in cork until the Hangar is open, so the Range
never flashes first; its ding is 20% softer (`softDing`) and comes with the click; a step with a visible change
lingers 2.3 s with the light off (`step.linger`); [plan](../plan/TUTORIAL-PLAN.md) "Lesson 3"): the
Training board's card moves you to the Range on the Range builds (the server treats lesson `hangar` like `range`),
`lesson.ready` puts the plane on the stage and opens the Range's Hangar (again if it gets closed, never over the game
menu) on the step's page, then the 14 steps run on the real screens. A menu lesson (`lesson.screen`) shows its note
over that menu, finds buttons only on it, has no read pause, moves the note out of the spotlight's way, and puts
see-through walls round the spotlight so only the lit button can be clicked (a look step: only Got it). A look step
can have pages (`step.pages`): Got it turns the page. Steps watch the
Hangar's own state (`Hangar.tour`: page, tab, picked build, spot, draft), not clicks, since most clicks redraw the
Hangar. The tick is saved as `hangar`; the end card (no buttons, gone after 7 s) hands over to the Range
(`lesson.stay`), and skipping keeps you there too.

## Rules
See "Tutorial (built last)" in [Milestones](../plan/MILESTONES.md). Practice is never reward-eligible.
Flight School can't be lost (Alan 2026-10-18): its plane (`p.gentle`, set when the client asks for practice with the
lesson "flight"; its model carries `Gentle` so the pilot's client doesn't crumple it either) only bounces off walls,
the floor, duct fans and the room's edge; its Lift stops at 1 second and its Boost at 0.01.
Combat School's Lift stays full the whole lesson (`p.keepLift`; Alan 2026-10-19: Lift isn't what it teaches).
Its aiming part can't be lost either (the step asks for gentle); its fights keep normal crashes, but a Pal can never fold you
(its hits stop at 1 Health) and Pals and targets never ram you. A respawned practice plane is the same training plane
(it used to come back as the player's own build, often with no booster: the "no boost" report).
Read, then act (Alan 2026-10-19): every step that starts in the air holds the player's plane, targets and Pal still
(FlightService:freeze, the same hold as the winners' moment) with its note up for 2.5 seconds (a look step's longer note 5), a bar draining along its Go button (Alan 2026-10-19: 5 s and
the 5-4-3-2-1 countdown were too long; Space goes early; Alan: nobody should have to press anything); nothing
counts while frozen; a look step's Got it unfreezes and finishes it; Flight School too. While held (model attribute
`Held`) the pilot's aim stays on the nose, the mouse is free to click Go, and nothing fires (the aim used to drift
with the mouse, so the plane pointed somewhere else when it let go).
A lesson step asks the server for what it needs with `RoundAction("lesson", {freeze, slow, gentle, repair, eraser, drill, pal})`; the
server keeps counts on the player (`DrillDown`, `PalFolds`, `PalEraserMisses`, `PalEraserHits`, `EraserHits`).
Studio: set `DevLesson` (flight / combat) on `ReplicatedStorage.FlyFightPaper` on the client to open a lesson. To test
aiming, the player attribute `DevAimLead` (DevTools.luau) steers at the HUD's orange ring when there's clear air to it
(else it flies the loop above the city) and holds the trigger (`DevFire`, CombatController) only while the dot is on
the ring; `DevAim` steers at a direction.
Every player's last 40 shots are recorded in Studio on the player attribute `DevShotLog` (CombatService): the weapon, RING if the shot left on the lead ring (free if not; only RING shots test the game, the rest test the pilot), hit, wall or
air, the gun range sent, and how far and where each passed the nearest enemy's centre, so a playtest's misses can be read.

## Code
| File | What it does |
|---|---|
| `src/client/Tutorial.luau` | Lesson step engine: goal note, markers, spotlight, ticks, hints, Skip |
| `src/client/TutorialLessons.luau` | Each lesson's steps: Flight School, Combat School (aiming, then fighting), the Hangar Tour |
| `src/client/BuildLesson.luau` | Build your plane: the first break's walk through a shape and a first upgrade |
| `src/client/CrashCourse.luau` | The Crash Course's two halves: the flight steps, the gun and wings swap, the plane on your tail |
| `src/client/CrashOffer.luau` | The Crash Course's pop-up at the first desk and its offer after a match (chest, worth, two buttons) |
| `src/shared/TrainingCourse.luau` | The Training Room's course points, practice targets, slow-motion share and the Range's spot and targets |
| `src/client/RangeTargets.luau` | The Range's targets drawn as painted cut-outs on sticks that turn over, tear, split and sink |
| `src/server/RangeStage.luau` | The Range's puppet-theatre stage built from the painted pieces, measured from the concept; its controls (row plates, score card, Reset, Menu note, the menu on strings) |
| `tests/unit/RangeAccuracy.spec.luau` | Fires ~3,700 shots dead on the lead ring at every Range target, row, difficulty and steady weapon; all must hit |
| `src/client/RangeNotes.luau` | The Range's first-visit sticky notes and their arrows |
| `src/client/Hand.luau` | The hand that shows how: tap, hold and drag, on the real thing or on a picture of a mouse ([why](../decisions/2026-12-26-learnable-with-the-words-covered.md)) |
| `src/client/MatchTips.luau` | Match Tips: the one-line notes in your first real matches, each shown once; the hints with an arrow to the nearest fan, your desk or an enemy, until done once |
| `src/client/FirstFold.luau` | A player's first fold ever: slowed bigger shreds, the camera drifts in and knocks, the FIRST FOLD! stamp, the +100 Paper slip into the Paper tab (`PaperNote`; the gift is the server's `firstFoldGift`) |
| `src/client/UnlockCard.luau` | "You unlocked the ...!" with the picture and **Equip it**, after a first match's chest |
| `src/client/BetaWelcome.luau` | The beta's welcome, once, at the first main menu after a first match: two notebook sheets (this is a beta; the time capsule, its photo and its goals) and "Got it", saved as `betaWelcome`. A phone scrolls down to the button. Studio: Dev > Time capsule > "Beta welcome". [Plan](../plan/BETA-TESTER-REWARD-PLAN.md#the-time-capsule-in-the-game). |
| `src/client/BeginnerMatch.luau` | The friend message: a beginner with a friend in a players' room is asked on the beta welcome's notebook sheet whether to play one beginner match first (Play beginner match / Join friend; the server's `BeginnerOffer` and `beginnerChoice`). Studio: Dev > Time capsule > "Friend message". |
| `src/client/HangarBench.luau` | The mechanic's workbench: the furniture, the weapon or plane turning on it, and the bolting |
| `src/client/QuickLaunch.luau` | Down: Launch and Hangar, for the fold cam and a plain crash alike; the break between matches: the big Launch, the first chest, the Crash Course |
| `src/client/GoingDown.luau` | Down: what the flight earned, slip by slip, into the level bar |
| `src/client/Guide.luau` | The sixteen crayon pictures that say things without words (`assets/ui/guide`) |
| `src/client/FoldCam.luau` | The fold cam: folded by a plane, the camera whips to it, films a fly-by and follows; the bottom box (skin, weapon with its Buy, trail, name, rank) and the buttons beside Launch and Hangar (Bounty, Challenge, React) |
| `src/client/FirstVisit.luau` | (2026-12-18: at the toy mechanic there is no crayon square; he lights up yellow in his own shape, a `Highlight` from `HangarWalls` switched by the `MechanicCall` attribute, and the note and arrow aim at his box on the screen read straight from the camera, `DeskHangar`'s `mechanicBox`.) A brand-new account's first visit: the crayon frame, arrow and one-line note at Play, then the one lit thing in the hangar (the workbench, then the plane); the first match's goal note |
| `src/client/RangeBoard.luau` | The Range's controls: the crosshair as cursor, the menu dropping and pulling up, score card, rings, keys 1-5 |
| `src/server/RoundRuntime.luau` | Tutorial room: no rounds or bots; first-join routing; practice flights |
| `src/server/Matchmaking.luau` | Rooms by level: moves a lone beginner out of a public (players') room on arrival, asks a beginner with a friend (`offer`, `beginnerChoice`), friends first; tutorial rooms and back |
| `src/server/MatchmakingAdapter.luau` | Reserves a fresh beginner's or tutorial room each time; a players' room is any public server (Roblox's matchmaking picks); carries the lesson picked, and says `tutorial=true`, which is how the arriving screen knows (every move's note carries your mutes) |
| `src/server/CombatService.luau` | Practice pilots are nobody's enemy except their lesson's; a Pal can't fold you; slow Pal erasers |
| `src/server/BotService.luau` | The Pals' brain: wandering, when they turn on you and shoot |
| `src/server/FlightService.luau` | Gentle planes, slow motion, flying the practice targets |

## Tuning numbers
`TrainingCourse.SLOW_MO` (.06), target health, sweep size and speed in `TrainingCourse.DRILLS`; Pal speed (1.0 of its plane's speed), turn share (.8, BotService) and first
eraser speed (.8) in `RoundRuntime:lesson`; the Crash Course's balloons in `TrainingCourse.BALLOONS`, its waits at the top of `CrashCourse.luau`, its chest in `economy.json` `crash_course`; the soft frame's `SOFT_SLICE`/`SOFT_SEE_THROUGH` in `Tutorial.luau`.

## Related
- [The tutorial is built last](../decisions/2026-10-13-tutorial-built-last.md)
- [Menus and HUD](menus-and-hud.md)

Back to [HOME](../HOME.md)
