# Modes and scoring

## What the player sees
Three modes that take turns: free-for-all (6 minutes), team deathmatch (6 minutes or 45 team folds) and Airspace Control (hold a moving zone; 6 minutes or first team to 180). In a beginner room every match is 3 minutes ([why](../decisions/2026-12-24-shorter-matches-and-the-cursor.md)). Every point you earn pops up above your plane ("+100 FOLD"). Hidden kid-drawn paper targets (eight on rooftops, two in the ceiling vents) pay extra.

## Where it stands (2026-10-17; the break 2026-12-26)
**The break in your Hangar, in every room ([why](../decisions/2026-12-26-the-break-in-your-hangar.md); built 2026-12-26 on the `part-upgrades`
branch, not published, seen in the hidden PC version only).** No vote and no flying lap. After the winners' moment (27 s) every plane stands at its own
desk (phase `HANGAR`, `FlightService:allHome`) under one big Launch. Alone, Launch starts the next match at once, and the match waits for you. With more
players it starts when all have pressed, or after `rounds.break_seconds` (30); whoever hasn't stays at the desk, whoever has a menu open keeps it
(`RoundRuntime:stepBreak`, `breakReady`; `QuickLaunch` on screen). The mode played longest ago comes next and the top strip names it. The report card
closes with its X or a press beside it (not in its first half second): you are in your Hangar at once, and when everybody has closed theirs the
winners' moment is over. A first match's chest waits beside Launch, then the Crash Course; its new gun stands on the workbench.
Counted: `BreakLaunch`, seconds from the match's end to a player's Launch.

Round end ([decision](../decisions/2026-10-17-rounds-never-stop.md)): nobody leaves the room; planes hold still for
the winners' moment (27 s; `rounds.winner_desks` is only the Emotes page's TV now), then the break above and
the next round starts in place. Through the break and the new round's first 2 s walls only bounce you off (your
screen doesn't play a crash either), and a plane carried into a team round keeps its pilot's control when it's
repainted (both fixed 2026-10-23, seen in a bots match). Cutscene and the Studio "end match" button (now "end: <song>" buttons, one per winners' song; pressed between rounds they skip the rest of the break and end the next round as it starts, so there is no wait: Alan's ask 2026-11-21; his verdict in Play: "it's actually pretty good") seen working in Play 2026-10-17. Fixed the
same day: a team round starting in place after a free-for-all (or the reverse) crashed seating the bots, leaving that
round without bots. Results card shows folds, assists, crashes and points per pilot, team totals in team rounds, and your Paper, XP
and level bar (seen 2026-10-17; the bar filling not yet seen, the test account is at max level). Alan's evening notes (same decision, "Revised again"): the cutscene films each winner close up and straight on in turn
(3rd, 2nd, then 1st with a slow push in), a little from below, the results card on the right; then the card goes and
it zooms out to all three emoting together, from just above the town's roofs with a wide lens. Only things that
would block a winner fade out on your screen (whole buildings, never half of one), and a Roblox focus blur keeps the
winners sharp (Alan 2026-10-18: closer, more cinematic). Rebuilt 2026-10-18 like the big games' winner screens
([decision](../decisions/2026-10-18-winners-shot-redesign.md)): close-ups as each hops up, then one steady group shot,
a little from above, of all three dancing with Roblox's own emotes, paper name plates (place, name, points) and
confetti; the two outside desks slide in next to 1st on your screen only (the real ones can't move: towers stand by
their landing paths). The results card comes up for the last 10 s, so the moment is 27 s. A tied team round has no
places, so its top 3 come in results order. Alan OK'd the group shot in Play 2026-10-18. The stand-up-and-hop animation is uploaded (Alan's go, 2026-10-18, free) and seen playing for all three winners in Play. Vote lap now 30 s. Vote rings: three giant hula hoops in front of
the window wall (plastic with glowing tape stripes, built from round parts as no free Creator Store hoop fit; seen 2026-10-18), with a white HUD arrow to the nearest one while none is on screen (seen pointing
the right way 2026-10-18; it stays hidden with a ring in view). Tests 328/0.
Zone moves and looks right. Paper targets stand on roofs; two (homework, the second broccoli) were buried inside
buildings placed later and moved to open roofs (2026-10-15). A hit tested in Play: the server pays 50 and tells the
shooter's screen; the board falling flat not yet seen (Studio wasn't drawing). Team deathmatch passed a full match by
numbers (2026-10-15: 6 v 6, no bot chased a teammate, results, vote and next round). Not yet seen: the ceiling zone
spot in a real match, the vote screen. Zone spots sized by building density, and the Studio "next spot" button
([decision](../decisions/2026-10-16-zones-follow-density.md)). **The five town zones reach the floor** (2026-11-25,
[Alan's rule](../decisions/2026-11-25-airspace-zones-reach-the-floor.md); before, their bottoms hung 70-105 studs up);
only the ceiling spot floats. Compiles; not yet seen in Play.

**The winners stand on the bell tower (built 2027-01-02; Alan's first look the same day, his fixes built, not yet seen by him;** [his five beats](../decisions/2027-01-02-winners-on-the-bell-tower.md)**).** "Pencils down!" over the room (2.2 s), the camera rushes up the tower from the street (1.8 s), then the real bell rings three times a second apart and 3rd drops on the left, 2nd on the right, 1st in the middle, each with a thud, dust and a knock of the camera, the biggest for 1st; then the camera circles slowly round them. The results card comes over the blurred tower, then the room is back. The kids stand on a cardboard deck level with the belfry's wall, shrunk to fit under the roof; planes are hidden meanwhile. The crowd's names and buttons are at the two sides, never over a winner. A slow phone sees its plain town's tower: its bell does not swing. After his first look they stand smaller, further in, 2nd and 3rd a little behind 1st. All eight winner emotes and all eight runner-up emotes ran in whole match ends in the hidden PC copy, picked as the Dev buttons pick them, with no errors. **Not checked:** how the bell sounds by ear, and a real Play in Studio or on a phone.

**The staging before that, until 2027-01-01 (desks in the dark, spotlights; kept here for the emotes' own history). Winners' moment restaged (built 2026-11-19, seen working in Claude's muted Play run, not yet by Alan;** [plan](../plan/WINNERS-CIRCLE-PLAN.md)**).** "Pencils down!" (0.5 s), the room's lights fade to near-dark (1.5 s), the camera glides to the desks in the dark (2 s) and holds on all three, who already stand there as dark shapes; spotlights come on over 3rd, 2nd and 1st a second apart (4.6, 5.6, 6.6 s), each with its name plate and emote, the song from 1st's (the falling confetti is out: Alan 2026-11-19); the camera stays on all three (the zoom in on 1st is out: Alan, they kept coming out of frame), and at 17 s the lights come up as it glides home under the results card. The stand-up-and-hop and the three close-ups are gone. The dark is a nearly black, slightly see-through curtain on this screen; the room's own lighting is never touched. **Rebuilt 2026-11-20 with Alan in Studio; he says "it's good now" and the framing is right ([his choices](../decisions/2026-11-20-winners-curtain-and-cone.md), [his notes](../playtests/2026-11-20-winners-curtain-and-cone.md), [what failed first](../workshop/lessons.md)):** the winners, their books and the plane are real models at normal small size standing right in front of the camera, placed every frame where they look like big ones on their desks (drawn in layers they came out pixelated). They stand in the middle of their desk (1st a touch forward), in the room's ordinary light, with no lamp on them, and are in place as solid black shapes (a black Highlight) just before the camera sets off; a winner's click takes the black cover off. The curtain hangs behind the winners while the camera holds; while the dark comes down and during both glides a dark sheet on the screen does it, two fifths see-through so the way there and home can be seen, and the camera comes back to your own desk: every player's plane is sent home 5 s in, in the dark (`RoundRuntime:finish`; Alan 2026-12-30). The slow phones' plain town leaves the shot building by building, never half see-through. Each spotlight is for show: a cone of light (24 very faint nested cones of Roblox's own cone shape, up to 1.4 times wider for a taller avatar) and a glowing disc on the desk no wider than the desk is deep; the whole spotlight stands 1.8 times further from the camera than its winner and that much bigger, so it sits behind them on the same spot of the picture and no haze lies over them. The camera comes as close as the screen allows, both ways (Alan 2026-11-20: scale to the screen): 1.25 winner heights of room beside the outside two, measured to the edge of the whole screen (a phone's notch strips included), and never closer than the distance where the name plates' bottoms reach the bottom of the screen; the outside plates slide in to stay whole on a phone. On Alan's own Studio pane (2.55 times wider than tall) that is the view he approved; seen by Claude in the simulator on an iPhone 17 Pro, HD 1080 and that pane (pictures `.planning/emotes/winners-phone-shot.jpg`, `winners-hd1080-shot.jpg`, `winners-laptop-shot.jpg`); Alan: "ok its good" (2026-11-20). 2nd and 3rd can play the first runner-up emote, Good Game (claps, a wave, a nod), instead of a random dance: Studio only, Dev panel "2nd/3rd"; Alan in Play, 2026-11-20: stiff and too fast; remade the same day from Roblox's own clap and wave (clap, wave, stand; no nod); the left hand is pulled onto the right at each clap (Alan: "yea that works"); it is now a dramatic slow clap, a steady one a second, three (Alan: "the slow clap is good now"), then the arms drop and the right forearm comes up into a low V, elbow down, for five lazy waves 0.8 s apart, standing with the weight on the right leg (Alan: "the stance is good. The clap is good", then "the wave is fine": Good Game is approved as it stands, Studio only until its two clips are uploaded on his go; faster clap timings, a bent-knee stance and Roblox's wave he rejected), to his word that feelings must show in the movement, not yet seen by him ([emote making](../workshop/emote-making.md)). Nap is built to Alan's own version (2026-11-20), Studio only, the third step of Dev "2nd/3rd", **approved by Alan in Play after the two fixes ("I think that's good. I think we move on"); one kid's arm glitched back and forth: Roblox's IKControl flipping it while awake, measured in Play and replaced by an arm bend of our own (`bendArm`), which he passed ("arms look fine now")**: the kid sits cross-legged asleep from the dark on, right elbow on the thigh and the head hanging face-down, held by the brow on the hand (after his first look: head more down, and every body moved each frame to rest on its books instead of floating), breathing, with paper Z's rising and a snore bubble at the mouth; when 1st's light clicks on they jolt awake (the bubble pops), look right, left, right and forward, and sink back onto the hand, which stayed in the air; then a new bubble grows (`nap` in `WinnersCutscene`; its two clips are in the open place and in `assets/animations/emotes/`). **Next One is built (2026-11-20), Studio only, the fourth step of Dev "2nd/3rd"; Alan's first look: "It's fine", but it read as fiddling with a flat sheet (the hand moved far more often than the paper changed); now four runs of the hand, one change each (flat, in half, the nose, the wings), approved by him in Play ("it looks good move on"):** the kid sits cross-legged, head down, a white sheet on the right hand in front of the belly; at their light the left hand runs over it four times, the paper really folding as ten hinged pieces, then the right hand lifts the finished plane to eye level and rocks it slowly while the kid looks at it (`nextOne` in `WinnersCutscene`, one clip; the plane is 1 stud long because avatars' arms are short: [emote making](../workshop/emote-making.md)). **The six clips of Camera Flick, Good Game, Nap and Next One are uploaded (2026-11-21, Alan's go) and the scene plays them from their ids in the config (`rounds.emote_clips`); Alan in Play, 2026-11-21: "they play the same". The emotes still show in Studio only, behind the Dev buttons, until who gets which one is decided.** Known: on the phone an outside winner's stretched-out arm can reach the camera island. Noted on phones and left alone (Alan: the zoom was the only problem): the big Menu button lies over 2nd's light, the name plates' words are about 10 points tall, and the report card afterwards covers the Menu button and the hangar papers. The copy of 1st's plane drops the HUD's coloured outline. Not yet confirmed by anyone: the wider cone on a tall avatar, and the outline fix on an outlined plane. Each winner stands on a stack of single books, 1st on six, 2nd on four thin ones, 3rd on two, in clear steps (Alan: on four, three and two 1st's did not look taller) (`Assets.WinnerBooks`, `assets/models/toys/winner-books/`: the eight books of the free Creator Store model 9749867161 by Ashbashthesmash, taken apart, no scripts, each its own model so one can be kicked later). The room is nearly black (Alan: only shapes) and the unlit winners are black shapes standing still. **Camera Flick is built in as 1st's emote, Studio only; Alan has run the first cut in Play, the admire beat is not yet seen** (2026-11-19): the Dev panel's "end: flick" button ends the match with it; 1st looks down and admires their plane, slowly turning it over (elbow tucked and the plane's bottom towards them, then the elbow out and forward and its top, held: Alan's order, picked from numbered stills 2026-11-20; smug means unrushed), looks up at the camera, winds back and pushes it at the lens 5.3 s after their light (Alan, in Play: the throw alone came too soon; then: the plane must sit fixed in the hand, and no baseball throw), the camera is knocked over, the plane slides down the lens and the scene leaves a little early (about 13.6 s instead of 17 s, so the results card is up for about 13 s). It plays from a clip registered for the Studio session ([how](../workshop/emote-making.md)); the real game needs one upload (Alan's go). ****Book Kicker** (1st jumps off the book stack and kicks it at the camera; 2026-11-21: lands close behind the stack by their own legs' reach; the open book's pages are fake handwriting and it ends tilted on the lens, blurrier the closer it comes; name plates and the "Menu" tag are hidden while it covers the lens. Alan called the dismount, the landing and the kick good on recordings and, in Play with its sound, "ok its good"; the clip and its two sounds are uploaded) sits behind "end: kicker", from its upload: [how it works](../workshop/emote-making.md). **Bubblegum** (1st, sassy on one leg, blows a small bubble that snaps and a big one that grows to the lens, pops and leaves gum over the picture; built 2026-11-22 from its draft clip; Alan on its first muted recording: the body is fine, the bubble must hide the face and the gum on the lens must be one sheet pulled off ([his notes](../playtests/2026-11-22-bubblegum-first-run.md)); both built the same day and recorded muted once more; Alan: it looks fine except the pull, which came off as a flat sheet and must stretch, uneven and broken up ([his notes](../playtests/2026-11-22-bubblegum-second-run.md)); the tear rebuilt to his OK'd plan (the gum hangs on at seven spots and is dragged into tents and threads as its edge comes away, left first); on the third recording: "it looks good, it needs sfx" ([his notes](../playtests/2026-11-22-bubblegum-third-run.md)); its three sounds approved by ear on a recording ("That works"); the clip and the sounds uploaded and wired in, not yet heard in Play) sits behind "end: gum": [how it works](../workshop/emote-making.md). **Magician** (1st; Alan's card 2026-11-22: Roblox's Godlike emote for the float, six paper planes from above circling the kid, Roblox's Curtsy coming down; built the same day; on its first muted recording Alan: "cooler if they followed in a line and flew past the camera but otherwise good stuff", and "Keep the curtsy"; the line built and recorded muted; on that recording he asked that the line fly over the camera, large on screen, with a slight camera shake: built to the plan he OK'd and checked in Edit, each plane about six tenths of the picture wide as it goes over; "Okay, it's good"; its three sounds, a low bass through the float, a faint paper flutter and a whoosh over the camera, uploaded and wired in; Alan: "alright its good") sits behind "end: magic": [how it works](../workshop/emote-making.md). **The plane stays in the hand on every body** (Alan 2026-11-21: on an oddly shaped avatar it may be hard to see, an accepted loss; [decision](../decisions/2026-11-21-plane-stays-in-the-hand.md)). **Toy Pilot**, the free 1st-place emote, plays the same way from its draft behind "end: pilot" (2026-11-21; two cuts rejected by Alan, the third, posed from his Gemini reference video and checked in a Play recording of mine, not yet seen by him: [the cut](../workshop/emote-making.md)). A plane emote now stands in its first pose from the dark on. Still to come: the spotlight's switch sound, sounds for the flick. The hop animation's config entry and tool stay until Alan has seen the new scene. **From 2026-11-22 a new emote lives in a module of its own** under `src/client/emotes/`, which the scene runs when a Dev attribute names it (ran in Play 2026-11-22 with A+ and So Close, no error): [emote pipeline](../workshop/emote-pipeline.md).

**Eight emotes for each slot (2026-11-24).** 1st: Toy Pilot (free), Camera Flick, Book Kicker, Bubblegum, Magician, A+, Skeet Shoot, Fold It Up. 2nd and 3rd: Good Game (free), Nap, Next One, So Close, Sneaky Toss, Sore Loser, Test Flight, Doodler ([the last four](../decisions/2026-11-24-four-more-runner-up-emotes.md); lists `FIRSTS` and `RUNNER_UPS` in `src/client/WinnersCutscene.luau`). A runner-up emote can ask how long it will be seen under 1st's emote (`kit.seenFor`, [the emote module](../workshop/emote-pipeline.md)); Doodler shortens itself by it.

**Who is on the stand, and which emote (2026-11-24).** A round with a winning team: that team's best three. A tied team round has no winning team: the best three of the best pilot's team, never a mix of both ([decision](../decisions/2026-11-24-a-tied-team-round-shows-one-team.md)). **The stand always matches the report card** (Alan, [his third look](../playtests/2026-11-24-the-stand-matches-the-report-card.md)): both go by place, and pilots without a place by the order the results came in (the server's: points, folds, assists, fewest crashes, then lots). A bot that places does [a random one of our emotes](../decisions/2026-11-24-bots-do-a-random-one-of-our-emotes.md), the same on every screen; a human does [the free one](../decisions/2026-11-24-a-human-winner-does-the-free-emote.md): Toy Pilot in 1st, Good Game in 2nd or 3rd. Roblox's dances are left only for a body that is not R15.

## Rules
*Moved word for word from the old rulebook (GAME_SPEC.md, version 1.0). Starting tuning, not tested balance.*

One match roster, at most twelve actors. FFA uses individual eliminations; TDM team eliminations; Airspace
Control earns a team one point per second while at least one eligible flying member occupies the zone and
no enemy does. First to `control_target` or the timer (both in `config/gameplay.json` `rounds`). Zone centered (0,165,0), radius45, halfheight35.
Protection/grounding/menu bodies cannot capture. Extra teammates do not multiply team tick rate. A contested
zone pays nobody until uncontested. Personal contribution every ten eligible seconds uses economy config.

End a round once. Stop new scoring before snapshot/results. Then the winners' moment and the break. The next mode is the
one played longest ago in this server; among modes never played, a seeded random pick.

TDM/control timer ties are draws: completion but no winning-team/podium win bonuses. FFA top elimination tie
at timer is shared victory for present participants. No forced sudden-death extension. Personal podium order
is contribution, eliminations, assists, fewer deaths, then stable seeded actor order (not human/bot priority).
FFA top-three bonuses use that result order. Team podium bonuses go only to top three on a winning team.
Bots can hold result positions but have no wallet; do not shift positions to manufacture human rewards.

**Going to the menu is not leaving (Alan, 2026-12-22; built 2026-12-23):** the plane leaves the sky, the player is still in the match, so nothing asks first ("Go to menu"). **The streak and the desk wait (Alan, 2026-12-23,
[decision](../decisions/2026-12-23-the-menu-keeps-your-desk-and-streak.md)):** back before the end they are at the same desk in the same hangar with the same streak (and MOST WANTED), as hurt as they left; full bonuses and a win included. One case ends the streak:
hit in the last 10 seconds and not at the desk, the trip counts as that enemy's takedown (`FlightService:away`, `giveBack`). Still at the menu when it ends: the match counts (finish bonus, missions, pilot rating, one more match played) for a player who flew enough (2 minutes and 3
real actions), but it can't be won and has no podium place. Leaving the game, from the sky or from the menu, forfeits the finish bonus, a rejoin included; kills and earned Paper stay (`Match:_depart`, `forfeited`).
Award recent-attacker credit as above. No trip wipes activity/graduation records. Historical team eliminations remain. New joiners start fresh,
not with a replaced bot's streak or damaged body. Partial participants qualify for final bonuses only under
the same active-time/event requirements; do not create a completion farm from instant joins.

### Personal points (Alan's points workshop, 2026-10-14)
A knockout is called a **fold**. Every point a pilot earns pops up on their screen as number + word
("+100 FOLD", "+35 FOLD ASSIST", "+20 ZONE", "+25 STREAK", "+25 REVENGE", "+100 FIRST FOLD", "+50 TARGET").
Points (contribution) rank the results in every mode. Win conditions: FFA ends only when time runs out (no fold cap,
Alan 2026-11-08: like other games), TDM at 45 team folds, Airspace at 180 team zone points (60 and 240 until matches went from 8 to 6 minutes, 2026-12-24).

| Earned for | Points |
|---|---|
| Fold (the credited killer, rules in section 4) | 100 |
| Fold assist (10%+ of the victim's max health in the 15 s window) | your share of all damage the victim took in that window x 100, rounded to 5, between 10 and 80 |
| Airspace only: a fold or fold assist where neither the folder nor the victim was inside the zone | 40% of the above (fold 40), so only pilots who play the zone top the board |
| Streak: each fold once the folder has 3+ folds in the current life (3rd, 4th, ...) | +25 |
| Revenge: folding the pilot who most recently folded you (once per such fold) | +25 |
| First fold of the match (one per match) | +100 |
| Airspace: every 5 eligible seconds inside the zone while your team holds it | 20 (personal cap = whole round) |
| Hidden paper target hit | 50 each (your own 10 = 500 max); other small props stay 2 (max 20) |
| Combo chain: folds in one life, each within 6 s of the last; paid on each fold after the first | +25 on the 2nd, +50 on the 3rd, +75, +100, +125, then +150 a fold at most (an x11 chain of plain folds totals 2,225, about double) ([decision](../decisions/2026-12-08-combo-chain-6s-doubling.md)) |
| **Built 2026-12-16, not yet played** (how each is judged: [plan](../plan/PLAYER-INTERACTION-PLAN.md)): RAMMED, CLUTCH, BODYGUARD, BEYOND THE BIN, TEACHER'S PET | +50 each |
| TURNED THE TABLES, WALLED OFF, AVENGED, CLEAN FOLD | +25 each |
| FINAL BELL | +100 |
| CLASS DISMISSED (once a match) | +200 |

**Most Wanted and rivals (built 2026-12-16; the outlines, words, feed and rival score seen in Claude's muted Play with stand-in events, a real 8-fold streak not yet;** [plan](../plan/PLAYER-INTERACTION-PLAN.md)**).** 8 folds in one life makes a pilot wanted (the plane's
`Wanted` attribute) until they go down or the round ends; the player who folds them gets 100 Paper in their save at once, never multiplied (the match's end only lists it, and "Double this match" leaves it out of its offer and its pay). The
server keeps who has folded you most (`RivalId`, `RivalThem`, `RivalMe` on the player). Numbers: `economy.points`. On
the screen (`FlightHUD` `MARKS`): a wanted plane's outline is a red that beats slowly, your rival's is purple (teammates stay blue), with WANTED or RIVAL above the
name, never through walls. The feed tells the room who is MOST WANTED and who took them down (`CombatEffects`); the folder's list adds "+100 PAPER, MOST WANTED",
and the counting Paper note by the match strip takes it, as it does a bounty's ([menus and HUD](menus-and-hud.md));
the rival's score shows only in the [fold cam](tutorial.md) (Alan 2026-12-16): when your rival folds you, a charcoal board over purple paper, "You 1 - 3 Mia", up top for as long as the fold
cam is there (`FoldCam`). Studio: Dev > **Marks and bonuses** marks a bot RIVAL or WANTED, marks you WANTED, has your rival fold you, shows each bonus, and has a bot ask you to a duel.

**The fold list** (Alan 2026-12-08, `ScorePopups`): to the right of the aim point (in view, out of the line of sight),
each fold slams in a short line ("+100 FOLD") with each of its bonuses on its own smaller line under it ("+50 COMBO",
"+25 STREAK"), every number what the server paid. At most 5 lines show; the oldest slides away when a 6th comes. From
x2 a slam plays at each step, two half steps higher each time, and "x2", "x3"... sits above the list with a pink line
running out over the 6 s. When the chain ends (6 s pass or you are folded) the lines count up into one total over a
money-counting machine's whirr (volume .2, Alan's pick) while the music dips, and the total flies up to the score. A lone fold just flies up.
Assists, zone, targets and props keep quick floating pop-ups, also to the right. Sounds: Pro Sound Effects "Boxing
Hits 5" (slam); the counter is a member's upload (the licensed library has no counting machine; Alan decides before
publishing). Studio only: Dev > Match > Range combos makes the Hangar Range's folds act out what the server would
pay, streak included (counted since it was turned on; the Range pays no points). Only folds are steps; leaving the
match or being folded ends the chain (`MatchService`).

Bonuses (streak, revenge, first fold, combo and the 2026-12-16 ones) are never reduced by the Airspace 40% rule. Paper and XP per point are
rescaled so a reference match pays the same Paper and XP as before (config economy.json).

**Bounties (built 2026-12-16, run in the PC version, not yet in Studio;** rules: [plan](../plan/PLAYER-INTERACTION-PLAN.md) B.3**).** A bounty is Paper, never
points ([how it is saved](saving.md#bounty-paper)); numbers in `economy.bounty`. Dev > Marks and bonuses starts one. Challenges are gone
(2026-12-31): [a duel after the match](duels.md) took their place.

## Voice
**Where it stands:** built 2026-12-16, rules tested. **The first live try, 2026-12-21, was silent** on both phones ([what happened](../playtests/2026-12-21-two-phones-and-no-voice.md)); since
then the microphones are Roblox's own, not the game's. Heard live by two phones in one match the same night, version 2392. Not yet tried live: Mute, Mute all, teams, a folded enemy. Who hears whom is Alan's table ([plan, piece 1](../plan/PLAYER-INTERACTION-PLAN.md#1-voice-who-hears-whom)).
- The server keeps each microphone's list of who may hear it (`VoiceService`), so a muted player's voice never reaches you. Everyone is equally loud:
  Roblox's own voice fades with distance, and the desks are far apart. At the main menu and in training nobody hears you and you hear nobody.
- After a fold in a team round the two hear each other for 5 s, unless the one speaking switched it off: **Enemies hear me** in
  Settings > Sound (`enemyVoice`), on from the start. The pop-up that asked is gone (Alan 2026-12-22: it came up about 2 minutes into a match and made no
  sense to him; in Free-for-all everyone hears everyone, unasked).
- **Mute** (under a clicked name) and **Mute all** are on the scoreboard only, which opens between matches too: not on the report card, which just shows who did what (Alan 2026-12-16). Both last until you leave the game. Bots have Mute too, or
  it would show who is a bot. Without voice chat on, none of these buttons show, and you hear nobody: never a voice you can't mute. The game asks Roblox
  whether you have voice when you join, then every 30 s until it is a yes (checked in Play 2026-12-16: the buttons came back by themselves with the scoreboard open).
- **Moved to another room:** mutes and Mute all go along in the move's note (`Voice.pack`, `MatchmakingAdapter:send`) and are put back on arrival, before you can hear anyone.
  A muted bot is left behind: the next room's bot is a different pilot. Checked 2026-12-16 with a played-out move in Studio; Studio can't do a real one, so see it once after a publish.
- The place needs `VoiceChatService.UseAudioApi` and `EnableDefaultVoice` on (both project files set them): Roblox puts a microphone under each player it lets talk, and
  its own playing of them, which fades with distance, hangs on a Character, which no player here has. Never give players one without looking at this. It also needs voice chat switched on in the game's
  own settings (Communication).
- Counted as "Voice": can talk, muted one, muted all; the switch as `SettingChanged`.

## Reactions
A fold gives each of the two one crayon drawing to send the other (Alan 2026-12-16, [the plan](../plan/PLAYER-INTERACTION-PLAN.md) piece 5): angry, laughing, crying,
shocked, smug or respect. The sheet folds into a paper airplane and flies off; on the other screen it flies in, opens at the side with the sender's name on a tag,
stays 3 s, folds up and leaves.
- **You folded someone:** the six show at the right for 6 s (keys 1 to 6, or a tap). It opens when they are back at their hangar.
- **Settings > Screen > React menu** (Alan 2026-12-17, on by default): off, the six never come up by themselves; the fold cam's button still opens them and reactions still arrive.
- **You were folded:** the fold cam's **React** button opens the six; you may still pick at the desk, until LAUNCH. The one who folded you sees it in flight, at the left.
- One each a fold, until the round ends. Never one back for a reaction (Alan 2026-12-23): one that arrives opens nothing.
- A pilot you muted (or Mute all) can't send you one, and isn't told. Bots send some after a fold (`gameplay.rounds.reactions`), 2 to 5 s later, and never answer one.
- All numbers are Claude's. The pictures are ours and nothing is typed or drawn, so Roblox's chat and drawing rules are not touched.
- Phones and tablets (checked 2026-12-16 in Studio's device view: iPhone 7, iPhone 16 Pro Max, Galaxy A06, iPad 9): in flight the six sit in the top right corner, where
  the kill feed goes away while they are up (one script decides that, `FlightHUD` `showFeed`, since 2026-12-17; two made it flash); at the desk between the stats sheet and the buttons, where a match tip waits. Every drawing to tap is 46 points or more.
- Open: a gamepad can't pick one in flight. Not yet seen between two real players.
- Counted: sent (which, to a bot or a player) and how often the six are shown.

## The winners' scene: clap, paper balls, throw back
**Mute all** stands top right in the scene for everybody who hears voices, and "Tap for standings" comes up beside a free-for-all's report card on phones, to mute one
pilot (Alan 2026-12-17; before, a phone could mute nobody for about 27 s). A team round's two cards leave no room: there it comes with the break.

Alan 2026-12-16 ([the plan](../plan/PLAYER-INTERACTION-PLAN.md) piece 4), from the first landing until the camera leaves (about 12 s).
- **Who watches:** a **Clap!** button (a press is a clap, everyone hears it) and a tap on a winner, which throws a paper ball at them: one a second. It bounces off and stays
  on the deck; a winner's emote is never touched.
- **A winner who was hit** gets **Throw back!**: the ball goes to the last one who hit them and smacks the glass of their screen.
- Everyone sees who: claps pop up with names left of the three, balls on the right. While an emote covers the screen, the buttons wait.
- **Bots:** half clap, a third throw, a bot winner throws back half the time. A person who won is always hit once early on, so they get to throw back.
- All numbers are Claude's (`rounds.crowd`). Counted: claps, balls and throw-backs a person did, and how often the buttons showed.
- Try it: Dev > Match > "End match: you watch the winners" or "you win it"; "Bots always react" makes every bot clap, throw and throw back.

## Code
| File | What it does |
|---|---|
| `src/server/MatchService.luau` | Rounds, lives, points, teams |
| `src/server/RoundRuntime.luau` | Round phases, the break, rewards, bounties, a duel asked for in the match, score pop-ups; the round end in the room (planes hold, then home to their desks) |
| `src/client/WinnersCrowd.luau` | Clap, paper balls and Throw back in the winners' scene: the buttons, the names, the balls; the rules are in `RoundRuntime` (`openCrowd`, `crowdAct`) |
| `tools/art/crowd.py` | The crowd's two pictures (clapping hands, a paper ball) from `assets/ui/crowd/source/` |
| `src/client/Reactions.luau` | The six to pick from, the folding and flying, the one that arrives ([reactions](#reactions)); the rules are in `RoundRuntime` (`react`) |
| `tools/art/reactions.py` | Reactions' pictures: the torn sheets and each one's eight folding steps, from `assets/ui/reactions/source/` |
| `src/server/VoiceService.luau` | Who hears whose microphone ([voice](#voice)) |
| `src/shared/MatchRules.luau` | Mode rules; the winners' top 3; the report card's grade for a place |
| `src/client/ControlZone.luau` | Drawing the Airspace zone |
| `src/client/PaperTargets.luau` | Hidden paper targets |
| `src/client/ScorePopups.luau` | Point pop-ups |
| `src/server/PropsService.luau` | Breakable props |

## Tuning numbers
`config/gameplay.json` `rounds` (durations, targets, `control_zones`), `world.paper_targets`; points in `config/economy.json` `points`.

## Related
- [Modes workshop](../decisions/2026-10-13-stage-9-modes-workshop.md)
- [Points system](../decisions/2026-10-14-points-system.md)
- [Escapes](escapes.md)
- [Economy and shop](economy-and-shop.md)
- [Playtest 2026-10-14](../playtests/2026-10-14.md)
- [Milestones](../plan/MILESTONES.md)

Back to [HOME](../HOME.md)
