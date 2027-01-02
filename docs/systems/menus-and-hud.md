# Menus and HUD

## What the player sees
Every screen is made of classroom crafts: a main menu on your own hangar's runway, a kraft-folder hangar, lined-paper results, crayon lettering. In flight the HUD shows the aim circle and nose dot, health, Lift and boost, weapon readiness and heat, lock-on warnings, enemy markers with edge arrows, the kill feed and the round strip.

## Where it stands (2027-01-02)
**The main menu is the Launch Desk (2027-01-02, [why](../decisions/2027-01-02-launch-desk.md); in the open FFP Test Studio window, not saved or published, not in the public game).** Seen in the hidden running copy at
1600 x 900 and a phone's shape: every button and its way back, Play from the menu, from the middle of a winners' scene and from the break, leaving and playing again, a duel against a bot start to end, a Hangar visit,
low mode, a gift, an invite chest, full badges, a 20-letter name, a day without a mode, a full room's message, and a brand-new pilot's start (unchanged). The menu is up in about the time the corkboard took (20.7 s against 20.0 s in
that copy, one run each). **Not seen:** a real Studio Play, a real phone, a room full of real people.
**Going down shows what the flight earned (2026-12-26, `GoingDown`, on the `part-upgrades` branch, in FFP Test 196, not in the public game; [the bar climbing level by level](../plan/GOING-DOWN-PAYOUT-PLAN.md) only on the branch):** at the top right, clear of the
fold cam's cards and of Launch, up to six Paper slips slam onto one count, burst into XP scraps and fill the level bar; launching early rushes the rest
in at four times the speed. Launch has a plane taking off across it, Hangar a still picture of the desk. In the air the same pictures pop up with "+2"
(`ScorePopups`). Studio: Dev > "Going down (show)". Seen in real Play ([the big test](../playtests/2026-12-26-the-big-test.md)).
**The match strip on a phone:** when Roblox's own buttons push Menu nearly to the middle (the voice button), the strip takes the room between Menu and the kill notices, a little off the middle, never under 0.34 of its size.
**Touch screens' Health, Lift and Boost (2026-12-20, after Alan's look at live 2340, [playtest](../playtests/2026-12-20-live-2340-first-look.md)):**
they sit under the plane in the bottom middle (`BarsTouch`), slimmer and shorter strips (52 tall, cells 24 x 26, 540
wide, against a PC's 70, 31 x 32 and 630), the words at their size (already a phone's smallest, about 17 px on an
iPhone). Up top they covered the view, worst with Boost. On an iPhone they take 216 x 66 of 749 x 381 (were 252 x 92
in the top-left corner). A PC keeps its bottom-left bars as they were. Seen in Play at iPhone size; not yet on his phone.
**Small laptop screens (1366 x 768, 2026-12-19, [what was checked and fixed](../playtests/2026-12-19-laptop-size-screens.md)):**
every desk and match screen fits. Between rounds the zone strip is away, the "Next round" banner hangs under the match
strip, the fold cam closes when the round ends (not while a buy or a menu is open), and tips wait while a notice is up.

**The pit stop desk (2026-12-18, [decision](../decisions/2026-12-17-desk-becomes-a-pit-stop.md)):** the desk is being
rebuilt to Alan's 2026-12-18 rulings (`DeskHangar`, compiled, not yet seen in Play): no LAUNCH button, the plane is
the launch (tap or flick it, or Space, Enter or A; a flick draws a chalk swoosh; a plate under the plane says how, with
the safety time, and follows it on screen), no Repair button since 2026-12-30 (the desk mends by itself; no Pit stop button since 2026-12-18: the hangar's toy mechanic opens the sheet), words at
least 30 pixels at 1080p and 19 points on a phone, and the Pit stop sheet. Invite friends is back as a corner
button (2026-12-18, his ruling; seen in his Play: "fine with me"): bottom-right, the friends tag's scrap lapping onto a blue
strip; it steps aside for the Pit stop sheet and the tutorial room. A tap pops a small paper up over it (his ruling the same
night; rehearsed in the PC version, not yet seen in Play or on a phone): "Bring a friend!", this round's five chests
(earned ones in colour), the friends' bonus, Invite, and a "How it works" page; X or a tap anywhere else puts it down. A Rewards strip bottom-left was
built the same night and refused: the Treasure Map's door is a toy chest by the goals board instead (`HangarWalls`, built the same night,
[decision](../decisions/2026-12-18-hangar-you-can-look-around.md)). Missions
is the hangar's cork board, and the Menu button carries a red count of Treasure Map prizes and missions waiting (`MenuController`,
`MissionsScreen.waiting`). Pit stop is layered to Alan's sketch (2026-12-18): the blue paper, a big grey crayon wrench
(his pick; `assets/ui/deskmenu/ready/wrench.png`, drawn by Codex) with "Pit stop" on its handle, the plane's name on a
pale blue label under it with even room (his calls). The wrench was uploaded with his go (2026-12-18). The notes below
describe the old desk.
**Phones and the desk (2026-12-04, Alan's phone-view notes; seen in Claude's Play on iPhone 16 Pro Max / 17 Pro and 1080p):**
the desk's Repair / Fresh plane / Full refold / Customize sit at the bottom right, Customize level with LAUNCH (PC too,
`DeskHangar` `rightUsed`); on a phone, and on an iPad's narrow screen since 2026-12-16, the friends tag sits above Repair (`FriendsTag`), the four left strips are 420 x 112
and 124 apart, the Missions strip (PC too since 2026-12-04; the PC drop-down list is gone) opens the Mission Planner
over the game (`MissionsScreen.float`, X back to the game; a red "!" on the strip while a mission waits to be claimed), the Menu button is a narrow yellow scrap
(`settings.tag`) whose tap area calls `Menu.pause`, and the match strip is one line in the middle, as big as the room
beside the Menu allows, as the lilac paper pencil ([decision](../decisions/2026-12-04-match-timer-pencil.md); `hud.pencilEnds`,
`hud.pencilMiddle`, `FlightHUD` `layPencil`): tip, paper ends and eraser keep their shape, the plain middle repeats,
the paper grows to its words (48, thin dark edge) and the gold star's room in 1st place, and never shrinks while
only the numbers change (Alan's phone 2026-12-04: digits differ in width, so the timer pulsed every second). Match tips (2026-12-04, [slim in flight](../decisions/2026-12-04-match-tips-slim-in-flight.md)):
dark letters with a white edge (Alan: white on yellow looked bad); in flight a slim strip (no title, small tape) under the match strip; at the desk the full note; both keep between the
corner pieces (the desk's stat sheet is one, `DeskHangar`), rewrapping their words to the free width
(`ScreenFit.place` returns it). Notebook strips keep their file's shape (`PaperUI.keepShape`): a phone's shorter strip
shows both torn ends at true size meeting in the middle instead of squashed soft. Open: Alan's look on his phone view.
Missions redo (2026-12-04, [decision](../decisions/2026-12-04-missions-redo-and-overlays.md)): Alan picked the two-page
"Mission Planner" (`.planning/missions/planner/planner-1-swaps.png`). **Built 2026-12-04, not yet seen by Alan in Play:**
`MissionsScreen` is the planner (Today and This week side by side, no tabs; a Swap tab per open mission, Claim! when
done, "Claimed" after; the calendar stars the days a daily was finished and circles today). **Claim all** (Alan
2026-12-18) sits beside "This week" on the same yellow paper while a finished goal that pays at once waits: one press
claims each of them (`missionClaimAll` in `HangarService`, an ordinary claim per goal, one summed message) and leaves a
goal whose reward holds a chest its own Claim! (the rule: `Missions.payNow`). Each reward's words are built from
`config/missions.json`, so they can't drift from what is paid. A chest mission's Claim!
then asks "Skin chest or Trail chest?" on a yellow mission-row paper over the planner (Skin or Trail, no Later: Alan
2026-12-04) and opens the earned chest right there (`api.openChest`, the same server action as the binder). Nothing
is lost: a mission finished and never claimed is paid when its day or week ends, and a chest claimed but not opened
waits in the Hangar; `RewardNotice` tells the player at the next main menu (no dimming, an OK button). Its places are
`.planning/missions/planner/preview.py`'s, in the concept's pixels; `pack.py` packs the pieces with their shadows into
five pictures (`assets/ui/planner/`, uploaded with Alan's go). Alan's preview notes: every paper casts a shadow, words
centred on their paper, hand-drawn pieces keep their shape (a paper made shorter loses a band from its middle, never
squashed), "Earn ... Paper" shows the Paper picture, not a chest. Missions and the Treasure Map open as overlays: the
main menu stays behind, dimmed (`MenuController` keeps `paper.home` under them), a full-screen blocker catches taps;
from the desk, over the live game. After a chest opens, the Hangar binder stays where it was (no "You found" sheet:
it showed through behind the opening; Alan 2026-12-04). The map now always uses its own picture without cork or tape.

## Earlier (2026-11-18)
**Missions (seen in Studio Play 2026-11-18; Alan: "the mission stuff is good"):** the main menu's Missions sheet has
Daily and Weekly tabs and one card per mission, neat scissor-cut construction paper (one white piece,
`tools/art/cut_paper.py`, tinted green/yellow/red by difficulty, blue for Blue Ribbon), goal across the top, bar and
count bottom left, reward bottom right with its chest after the words. After a match that finished a mission, the
report card's gold star slams down and pins the "Mission done!" note. **Live progress (built 2026-11-18):** while a match runs, the
profile view the client already asks for every 3 s (and when the desk list opens) carries the saved missions plus the
match's running counts (`RoundRuntime:liveMissions`, `Missions.applyMatch` live); a one-match goal reads "5 / 9" for
this match; matches played, wins, top 3 and "folded N or fewer" wait for the end; nothing is saved until the match's
statistics at the end. **Dev: finish missions** pressed mid-match also sets "mission next match", so the star shows at
the end ([decision](../decisions/2026-11-18-daily-and-weekly-missions.md)). Seen in Studio Play the same day: speed
boosts 4/10 then 10/10 "Done!" and damage 12 then 40 on the desk list mid-match, and the star after Dev: finish
missions mid-match ([pictures](../../.planning/missions/live-desk-2.jpg)). Not seen in Play: the end-of-match save
matching the live numbers (my scripted plane never qualified a match; a unit test checks it). A match that doesn't
count for the player (under 2 minutes active, or hits on fewer than 3 planes) drops its live progress at the end.

**Unlock moment (built 2026-11-11, Alan OK'd it in Studio Play; not published yet):** leveling up in a match flies a small taped index card in
at the top left, under the Menu button and tilted (`ScreenFit.topLeft`); it unfolds (the part below the fold shaded as it
swings down, a faint crease after) with confetti that shoots up and tumbles down, sits 4 s, then folds and flies back
out ("You unlocked 2 new things! See them in the main menu."). The card is the index card with three ruled rows cut out
(two picture slices, nothing stretched). The main menu plays the backpack (never the in-match menu; after the beta welcome, never under it): drag the zipper (past 80% it opens by itself; a red X closes the shut bag), each thing pops out turning in 3D with Put it on /
See it and Later. How it works and its numbers: [the unlock plan](../plan/UNLOCK-PLAN.md); saving: [saving](saving.md).
**With part upgrades** (2026-12-25, in no game yet; [picture and game](../../.planning/part-upgrades/level-up-picture-vs-game.jpg)): levels 10, 20, 30, 40 and 50 bring a token, so the backpack's
first card is then the token ("Use it" opens Customize on the first part of your plane that can take it), the board in a match shows the new gun with "and 1
upgrade token", or the token alone. Levels 15 and 30 show the condition they open (Crisp, Mint). The taped card is for a new rank, and for a level with nothing new (its last line is what comes next). "Next:" on the level bar and profile card is `LevelBar.nextLine`: the next gun,
booster, condition or token, whichever comes first.
Back/next are ink chevrons (Path2D: their points are shares of the box, they ignore UIScale); the zipper sound is one 1.3 s
nylon zip (no loop): moving the pull either way earns a little of it (2 s per whole pull, 0.3 s banked at most), so it
pauses when you stop, carries on when you go on, plays back and forth, starts over at its end and plays out when the bag
opens (moving a playing Sound's TimePosition gaps on Roblox, so it only pauses and resumes). Studio tests: `DevUnlock` = a level on ReplicatedStorage.FlyFightPaper opens a backpack of everything up to it (not saved),
`DevLevelNote` = a level shows its note, `DevLevelUp` = a level is a pretend level-up in a match (its note, then its
backpack when you open the Menu; while set, your saved unlocks don't wait).
**Menus fit (branch `wip/stretch-fix-2026-11-09`, not in the game yet):** every picture is drawn at its own shape
(`PaperUI.button` and `image` use Fit; boxes set to the picture's shape) and words sit inside their paper
(`PaperUI.fitWords` shrinks only words too long for their strip). Stats papers: Hangar uses the original paper widened on
both sides of its tape (`tools/art/widen_paper.py`), rows filling it evenly, centred over Customize; Customize uses the
original paper at 540 wide, rows written between its ruled lines at their original sizes, the binder drawn at 95%.
Sticky notes (lesson goal note, Range notes, Match tips, the welcome/end card) use the wide sticky note at its own
shape with everything on its paper; the note's X is a little torn red square (`tools/art/square_from_strip.py`).
Alan approved the Hangar and Customize stats on 2026-11-10; the 7 new pictures were uploaded 2026-11-11 (all approved
by Roblox, online pixels match the files) and the work merged to main. Phones: the lesson goal note keeps its old square note (its phone shapes not redone yet).

**Text style C** (2026-11-08, [decision](../decisions/2026-11-08-text-style-crayon.md)): every word made by
`PaperUI.words` is warm black over a cream edge and a soft shadow (`PaperUI.crayon`: the label's own letters are hidden
and three child copies draw the look, since a label shows only one UIStroke). Loud words (`PaperUI.loud`: every
`PaperUI.button`, titles, card and build names, the HUD's paper slips, the build-name box) are heavier with the full
edge; all other words are quiet, a thin edge and fainter shadow (Alan: descriptive words with the full look were hard
to read). Checked in Studio Play on the main menu and the Hangar binder's Gear page. The copies take the label's ZIndex
(Alan's phone 2026-11-11: in the touch buttons, a Global-layered screen, the crayon fill covered FIRE's words). Not
styled: the labels made directly (score pop-ups, dev buttons) and words that add their own outline. The BRAKE /
SPEED MATCH tag under the view is crayon words since 2026-11-11 (it was white words; Alan didn't want paper behind it).

Menu-only screens (loading, main menu, settings, hangar, shop, wait, Training, round end) draw their boards and
pieces as 3D pictures inside little ViewportFrames (`first/BoardPlate`, `first/MenuArt`): same place, clicks and
tilt, a little softer up close (Alan OK'd), much smaller downloads. Flying screens keep ordinary pictures.
Stage 6 approved by Alan (2026-10-13) after the on-brand HUD restyle. Edge arrows now stay below the top strips.
Event messages and kill-feed lines now rotate (`src/shared/Lines.luau`); death lines say how it happened (weapon, the
building or thing hit, who chased or rammed you), the same line on your note and in the feed. Seen in Studio Play 2026-10-17 except the
between-rounds lines. Warnings (INCOMING!, LOCKED ON!), zone words and error messages stay fixed on purpose.
Folded by a paid part you don't own ([Alan 2026-11-12](../decisions/2026-11-12-fold-card-and-shop-mats.md)): a card under the
"folded by" note (the shop's Featured card, smaller) with the part in 3D turning slowly over a soft shadow (Alan's pick
over a backing circle, [design examples](../workshop/design-examples.md)) and, down the middle, "Folded by Mia's", its
name, the level it unlocks at and its Paper price, then the buttons: Buy with Paper and Buy now (Robux) side by side when
you have the level and the Paper, else one big Buy now. A red corner button closes it and says why: "Not now" when you
could buy it already (Alan 2026-11-12, was a red X), else "Wait for level N" / "Save N more Paper". Free gear (0 Paper,
yours at its level, no Robux product) never gets the card (Alan was offered the Thumbtack Shooter he had). It shows on
the fold screen (only for a fold with no [fold cam](tutorial.md): with one, the fold cam's box carries the weapon and its Buy, Alan 2026-12-03) and stays at the desk; its red button, LAUNCH, a menu over the desk, the report card or owning the part
put it away. Once per part a session; not in practice. That part also becomes the shop's
Featured card (`FoldGoal`, this client only). Built 2026-11-12, not yet seen in Play (it replaced a line on the top
note, which Alan found too easy to miss).
Main-menu ruler repainted by Codex (reads 3 to 12, right way up; 1 and 2 behind the paper ball), uploaded and seen
in Play 2026-10-17.
Level bar with next unlock in the hangar under the plane and on the results card (seen 2026-10-17). The main menu's
stats note became the quick profile card (`ProfileCard`, 2026-12-04, [decision](../decisions/2026-12-04-quick-profile-card.md)):
built from the uploaded pieces at the preview's places, the head shot on the sky, live name, rank badge, level, XP bar,
next unlock and four stats; names cut out of cream paper by stacked stroked copies plus a rounded band (smooth edge,
not torn). Roblox sizes Kalam by its whole line, so preview word sizes x 1.594. No "My profile" strip for now (Alan
2026-12-04: the profile page comes with prestige in an update); the card ends under the stats (its picture's middle
rows squeezed). No Prestige button until Update 1 ([decision](../decisions/2026-12-04-prestige-in-update-1.md)). Board (Alan 2026-12-04, after his first look): card 15%
bigger (`ProfileCard.SCALE`), grown down and to the right from its top-left corner (1460, 215) so it stays clear of the
title and the paper plane (he rejected growing it up and left, which pushed the plane out of its spot); the four strips
two by two under it and the friends tag under them, the same on PC and phone; the head shot sits 16% low so no sky
shows under the shoulders; the classroom photo is off.
Seen in Studio 2026-12-04 (PC and DevPhone); waiting on Alan's look.
The board's chest (Alan 2026-12-04): one chest made of all four (Codex picture, `assets/ui/mainmenu/ready/board-chest.png`,
shut and lid-bumped side by side) on a yellow "Chests" strip between the plane and the Shop strips, a red count of the
earned chests waiting on its lid. It hops twice and thuds, the lid bumping up a crack at each landing, every 3 s while
chests wait and every 10 s with none; silent (Alan). A tap opens `ChestsScreen`, the Hangar's chest shelf over the
main menu; the Hangar has no Chests button any more. Preview and video: `.planning/board-chest/`.
Settings: the steering bar runs 0.2-1.8 with the default 1 in the middle (was 0.2-3; older saves above 1.8 fly at
1.8, Alan 2026-10-28). Menu pictures drawn as 3D cards lift their words to the card's layer (a word under the card
was hidden: the Hangar shelf's "Range" tab looked like a blank second Back). A phone tap area is sized from the
button's resting size, so the hover grow can no longer switch it off mid-tap (that lost taps on the Range Hangar's Back).
A button sized as a share of its parent (the red X in Settings and Missions) gets its full tap area too (2026-12-20).
Phone screen check 2026-10-29 (Device Simulator): Training board, match desk, Range menu good; the vote's cards and
help line were ~13 points, now taller cards with ~17-point words; the results card's names are ~14 points (heads crowd).
Phone writing (2026-12-14, iPhone 17 Pro, measured as TextSize x the UIScale chain, or TextBounds for scaled words;
the aim is the skin names' 14): the desk's stats card is drawn 1.5x (`StatsCard` frame) with its four strips lower,
14; the main menu card's labels 14, "Planes downed" says "Folds" on phones (too long for its square at that size); the
Gift Calendar's prizes 14 (two-line ones 13) on a torn plate of their own over the picture's; Emotes' card names 12
(one size for all: under 40 Kalam's bold weight drops), prices 11, board lines 13.
Phone screens (2026-12-14, [Alan's notes](../decisions/2026-12-14-phone-check-two-and-before-beta-fixes.md); measured on
iPhone 17 Pro, Galaxy A06 and S25 Ultra, iPhone 7 and 16 Pro Max in Studio's Device Simulator): the desk's loadout and
preset names are on tape the cork's width (the tape keeps its shape, so its height sets the words: 13 points, 11 on the
small Galaxy; were 6 and 4), a locked preset's "level 5" on a second tape; the big photo's name 14 (was 8). The note and
LAUNCH are a little smaller on phones and fit between the left strips and the right column (`DeskHangar` `fit`: centred
while they fit, slid and shrunk into the gap on 16:9 phones, where they overlapped the strips).
**Settings is the blue binder** (Alan's pick B of three concepts, 2026-12-14,
[decision](../decisions/2026-12-14-settings-blue-binder-overlay.md); concept and build pictures in
`.planning/settings-redo/`): the Customize binder over a dim, an overlay like Missions (the main menu stays behind it; in
a match the live game; opened from the pause menu over the Hangar, the Hangar). Four sections as plain cream strips
(the Mission Planner's) on the blue page, the open one yellow, bigger and pulled toward the page; the open section's
settings on the cream page. Controls: a touch screen gets Steering speed, Move buttons (the green strip), Launch throw,
Auto-fire, Speed match; a PC gets Mouse sensitivity, Launch throw and Aim help, its keys written on the page (Boost, Brake, Got
it, Reset; the old sticky-note pop-up is gone). Sound: two pencil sliders, and Vibration on a touch screen. Screen: Graphics quality (Auto, Low, Medium, High; Auto for everybody until they pick), Reduced shake,
Crazy Camera Flight, Match tips, React menu, Stay upright (only with Legacy camera on). Crosshair: six stickers on a dark backing sheet (the white one showed poorly on cream), the chosen one
bigger with the red tick, and the crosshair drawn as the HUD draws it on a dark card. On/off settings are the
planner's tick boxes; a chosen option is yellow with the red tick (not colour alone). One layout for PC, tablet and
phone (the old touch-tablet overflow is gone): labels 18 points on an iPhone 17 Pro, 16 on a Galaxy A06; the
smallest words 15 and 14. Its own background picture is no longer loaded. Text sizes in `SettingsScreen` are the
concept's, times 1.594 (Roblox's TextSize is Kalam's whole line), as `MissionsScreen` does.
Open: Alan's Dev button sits over Customize on his phone (only his account sees it).
Phones (2026-10-24, seen in Studio's Device Simulator, not yet on a real phone): every paper screen has phone sizes
(`PaperUI.phone`, a screen under 540 points tall; a PC keeps exactly what was drawn). Menu backgrounds reach past a
phone's notch and crop from the bottom (titles stay whole); buttons stay in the safe area. Desk strips, lesson notes,
tips and the round end sit below Roblox's top bar (the Menu button). The main menu's phone layout (one column of
big strips, [sizes](../playtests/2026-11-28-treasure-map-in-studio.md)) gave way to the profile card's two by two
(2026-12-04). The line above
Play shows the server's reply (`MenuMessage`, one slot shared by every menu screen): coming back to the main menu
clears it, so a chest's "... is yours!" no longer stays there (Alan 2026-11-28); Play's own room messages still show.
Results card = a school report card (Alan 2026-11-11, [plan](../plan/REPORT-CARD-PLAN.md)): six rows (places 1-5
and your own, yellow highlighter) in a printed table with a red-pen grade per pilot (`MatchRules.grade`: 1st A+, top
quarter A, top half B, the rest C, from the place shown; team rounds by points across both teams), the top right box
your place circled (team rounds: the team's score), a teacher's note about the round, your pocket money and level bar.
The card picture is paper, printing and lines only (`tools/art/report_card.py`); every word is game text. Every cell
shrinks its words to fit its own column (long names). Team rounds: a card per team side by side (Red left, Blue
right, spaced so they don't touch); the winners' card has the gold star by its note. After a match: one big green button taped under your own card, up with the card: [Double this match](../decisions/2026-11-12-double-this-match.md) (built 2026-11-12, replaces the 2x Paper button). It reads "Double this match! Ns left" over "+P Paper  +X XP (R$ price)", with a blue "Worth N R$!" sticker propped on its corner that pops in with a bounce as the card comes up and then gently pulses. Pressing it asks the server (`doubleMatch`), which locks the amounts; it says "One moment..." until it pays, then "Doubled! Thanks!" (the server sets `MatchDoubled` to the match). Only at 75+ Paper, while the card is up, once a match, and fewer than 3 buys today (the calm rule P). Price and worth: `CommerceRules.matchDoublePrice`. Alan's first two playtests
didn't show it: in a free-for-all "your page" was the hidden page 2, so the note (and the level bar) hid with it; fixed
2026-11-12. Double this match: seen working in Alan's Play 2026-11-12. Seen in Studio Play at phone size 2026-11-11 (Alan: "looks good"); PC size not yet
seen in Play (only the put-together preview). Match tips: the words fill the sticky note, as big as fits. Seen in Studio
Play at phone size 2026-10-29.
Dev mode: in Studio, and on the game owner's own account in live servers (server-set `Dev` attribute,
[decision](../decisions/2026-10-29-dev-mode-on-alans-account.md)), a small "Dev" button in the bottom-right corner opens
the **dev menu** (`DevTools.menu`, [decision](../decisions/2026-12-04-one-dev-menu.md); F8 hides or shows it): categories
Match (fold cam = a real fold by the nearest enemy bot, `devFoldMe`; fold cam, paid gun = the same fold named by the lowest-level paid gun you don't have, so the weapon card is the buy moment; end match now; next mode; next Airspace spot), Bots
(High-level bots: Regulars, Veterans and Aces), Account (live too: the [test account](saving.md#the-test-account-the-owner-and-listed-testers-live); Studio: level account or everything unlocked, rank-up note, first
visit), Looks (skin, trail), Rewards (tally marks, next day, playtime, treasure map, open chest, a pretend gift),
Missions, Sound (Booster loudness: each booster's sound on a loop with a slider for how loud it is, `[` and `]` while flying; the three numbers show for Alan to read out) and Old (ace bots). Rows needing Studio's pretend save are left out live. Every other account gets no menu, and
the server refuses its dev requests (it checks its own `Dev` mark). The desk's old dev panel code in `FlightHUD` never
shows now (it waited on the retired `DevShown`).
Top of the screen (screen fit step 2, every screen): one row (Roblox's bar, the Menu button, the match strip, which
moves right of the Menu button when centred would hit it), then one column under it in a fixed order: Airspace
capture strip, news note, lesson or Range note, warning or lock note, match tip; each sits under the real bottom of
every shown piece above it that it would touch side to side (`ScreenFit.inRow`, `atSide`, `inColumn`, `place`). A
note that would touch a top-corner piece (the kill feed) slides into the gap
between them and shrinks to fit (small phones, Alan 2026-10-24). The match tip instead rewraps into the gap (it no
longer covers the kill feed on a phone: Alan 2026-12-04). The desk's
stat sheet's top is level with the photo's on every screen (Alan 2026-10-24); the photo's plane rebuilds when more
of its parts arrive from the server (it once showed without a wing). Kill feed: up to 4 slips, level with the match
strip on every screen, filling top down (newest at the bottom) and fading oldest-first after 6 s with no new kill (Alan
2026-10-29); a slip about you is coloured paper: gold when you fold someone, red when you are folded, blue for your
assist (the server's death news names the assisting pilots; built 2026-12-13, seen in Play with test slips; Alan: "looks good to me move on"); the desk's service strips start under the feed's real bottom; edge arrows stop above the bars on touch
screens. Match tip on a touch screen: tap the note (no Got it button).

## Rules
**A button that can't be used says why** (the small-things list, item 9, Alan's go 2026-12-12). Built that day, each
reusing words or paper the screen already has. Alan tapped through them in his own Play: "looks good to me" (Claude
never ran them in a Play of its own; the used-up Swap is the one state he may not have reached):
- Treasure Map: a stop not reached, a stop already taken and the chest not ready shake as before and the "Next stop"
  line says why for 2.5 s ("Keep playing to reach this one.", "Already collected.", "Reach the last stop to open it.").
- Gift Calendar: a day that isn't today shakes and the "Every day's gift" plate says "Come back on day N." or
  "Already opened." for 2.5 s.
- Mission Planner: when the swaps are used up the Swap tab stays, greyed, reading "No swaps left today" (or "this week").
- Chests: with no earned chest the page's status line says "Earn chests from missions, gifts and the map."
- Locked preset planes (desk photos and Hangar cubbies): "Unlocks at level N" in place of "Level N".
- The free chest's "Join our group" strip reads "Checking..." while it waits for the chest (up to 20 s, then a tap works again), and the chest opens by itself when it comes (broken 12-15 December, fixed and played through).
Built 2026-12-12 (second sitting), each seen in a Play of Claude's on a phone-size screen; Alan saw the pictures and tried Refuse next ("it works",
"ok lets move on"; he did not say he flew with the phone layout):
- The phone's buttons: FIRE and 2 read "Too hot" while the gun cools and "Reloading" once a reload has lasted 0.6 s
  (said at once, a fast gun's button flickered); BOOST reads "Empty". The reason takes the place of the button's own
  word (on the weapon-name line under it, it was about 1.5 mm tall); the word comes back when the button works.
- The rare refusals now show the server's own sentence: "Pick one!" goes back to the map, whose "Next stop" line says
  it; the Gift Calendar's Claim says it on the "Every day's gift" plate; Settings writes it in red beside Back; Save &
  fly keeps the Hangar open with the sentence under the cards (it closes only on the server's "Saved...").
- The server's `MenuAnswer` (the same words with a count in front, `HangarService:message`) is what a waiting screen
  watches: the same sentence twice in a row is no change to `MenuMessage`, so the second never arrived.
- To see them: Dev menu > Account > **Refuse next** (Studio only): the server says no to your next save, gift claim or
  chest prize.
Found on the way and fixed the same day (Alan: "you need to fix that"): on a touch screen, Settings drew "Launch
throw" on top of "Phone buttons", so Move could not be tapped. The phone sheet had no free spot, so there Match tips
is one On/Off tab (like Auto-fire) and Launch throw sits beside it. **One pop-up at a time:** a main-menu note
(`RewardNotice`) waits while a chest prize is up and is offered when it is put away (the time capsule's note showed
under the prize). **Pop-ups pop in** (roadmap item 10, backlog G4; built 2026-12-12): every
dimmed pop-up over another screen opens at 94% of its size, swells to 101% and settles in a quarter second
(`PaperUI.popUp`, called by `PaperUI.screen` for a screen with no background that is not floating; the beta
welcome and the Missions chest choice call
it themselves; Alan 2026-12-12: "it looks good", apply it everywhere it can be). Not popped: whole screens, floating layers that move
their own pieces (Gift Calendar, report card) and the tally help note, whose frame must stay on its card.
**Never half-built** (Alan 2026-12-12: "you'll see the buttons on top of it, but you won't see the background"; his
go on both halves and the half second): when a screen's cover shows, `PaperUI.screen` looks for pictures on it that
have not been drawn this visit (`PaperUI.missing`, by picture id). If there are any, the sheet stays out of sight
while a small twin of each is drawn (`PaperUI.fetch`), then the screen arrives whole with the pop (whole screens
too). A slow phone (2026-12-14: on Alan's phone, with "Connection is unstable", the Gift Calendar's days and prizes
floated over the menu with no paper, because the wait gave up at half a second): past `PaperUI.HOLD` (0.5 s) an
overlay switches its whole layer off, so the menu behind still answers taps, and keeps waiting until every picture
is in or Roblox has given up on it (`GetAssetFetchStatus`), `PaperUI.LATE` = 30 s at most; a whole screen keeps its
plain cover meanwhile. Proven in Studio with a held-back picture (out of the way at 1 s, back whole at 4 s) and a
refused one (no hold); not yet seen on a real slow phone. Each picture is waited for once a visit. A part's 3D picture on a card (`UnlockMoment`'s `view`: shop, backpack, fold cam) stays unseen until its
shapes and paint are in, 3 s at most, then fades in. The load behind the menu that makes this rare is on
[performance](performance.md). Not looked at by Alan yet; the Hangar's big plane photo already swapped in whole and
was not changed. On hold with the shop (Alan's go needed): "Get Paper" doing nothing, Emotes with a price and no Buy, the
fold cam's "Buy now", all only while the shop is not selling. Not audited: the Range board, the Training board.
**Scoreboard ([his pick](../decisions/2026-12-16-scoreboard-of-its-own.md), built 2026-12-16; it replaced the standings on the report card):** during a round, Tab, the
score strip or "Tap for standings" opens and closes it. One cream board, a torn strip per pilot (place, rank, name, Folds, Crashes, Points) in two columns of six, best first,
yours yellow. A team round: red left, blue right, each with its score, places inside the team. Equal points: more folds, then more assists, then fewer crashes; the score strip's place goes by the same order (`ScoreRows`).
- **While it is open** the mouse is free, steering and triggers are off, the plane flies on where it aimed and can be hit. Closing it gives the aim back. Only the score strip
  stays over it; the rest of the flying screen steps away. A menu, a lesson or the end of the round puts it away, so the mouse is never left free.
- **Between matches** (from the report card until the next round; not over the winners' scene) it opens too, with the last match's numbers and only Mute and Mute all
  (Alan 2026-12-16). On a phone "Tap for standings" is there from the break on; during the report card only Tab opens it.
- **Click a pilot:** [Duel](duels.md), Bounty and Mute open under their strip, and that column closes up to make room. A button that can't be used is grey and says why ("Asked" while they haven't answered, "Said no" after two noes, "It's on!",
  "1 at a time", "Has one", "1 per match", "Need 100", "All muted"). A teammate has only Duel and Mute. Yourself: nothing.
- **Tags,** one per pilot, the first that fits: WANTED, BOUNTY and its Paper, DUEL, RIVAL, MUTED. Right of the name; under a long one, so the name stays big.
- **Its papers** are the shop's cream square (the board), the Hangar's white label tinted (name strips, tags, grey buttons) and the desk menu's strips. `dress` pieces one together at its own
  scale, so any length keeps its tears: cut from the packed sheet (`UISheets`), because the packer undoes a cut made on the picture itself. Pins only on the title.
- **Phone:** no title and no foot, so a strip is 48 points high and a button's finger area 94 x 45.
- Seen in Studio 2026-12-16 with real clicks and taps, PC and iPhone 16 size, both kinds of round; three bot hits landed while it was open. Not on a real phone yet.
While it waits only the background's picture is hidden (`Backdrop.Board`), never `Backdrop` itself: that is the screen's own switch. Until 2026-12-25 the wait
turned it back on, so a Hangar opened before its pictures were in could show cork where its room is (the public game, 2509, still has this).

Esc over the Hangar opens the clipboard menu on top of it, with the Hangar still showing underneath; Keep flying (or Esc
when Roblox's own menu isn't open) goes back to the Hangar, not the room (Alan 2026-10-22). Esc always toggles Roblox's
system menu too, and the press that closes it never reaches the game.
The nose dot turns red when the shots would land with no aim help (Alan 2026-10-19,
[decision](../decisions/2026-10-19-less-aim-assist.md)): the target in range and the nose line passing within 2 studs of
the orange ring's point. The gun assist (`combat.gun_assist_deg`, 3 degrees, lessons too; was 7; without touch more the closer the plane, evenly from 3 at 500 studs to 6 at 100 and nearer: `gun_assist_near_*`, Alan 2026-12-23, not published, not yet felt) sends
shots to the ring when the nose is that close.
**Phones (Alan 2026-10-23, [research](../research/TOUCH-AIM-RESEARCH-2026-10-23.md); built, first numbers from the
fake-pilot test there, not yet tried on a phone):** a wider gun assist that fades out towards its edge (`combat.touch_gun_assist_deg` 6, full inside
`touch_assist_inner_fraction` 0.5 of it, none past `touch_assist_max_range_studs` 800; never less than the mouse's), and the aim turns slower
(`touch_slowdown_scale` 0.65 within `touch_slowdown_cone_deg` 8, easing in over `touch_slowdown_ease_in_s` 0.25) while
the stick sweeps it over an enemy's ring, unless the stick is leaving it. The plane itself always turns at full speed.
The nose dot turns yellow (and the ring fills faintly) when the shots land only thanks to that help.
**Easier aim for new players (built 2026-12-23, [decision](../decisions/2026-12-23-easier-aim-that-eases-off.md), [plan and numbers](../plan/EASY-AIM-PLAN.md);
phones made weaker the same day after Alan's match).** The server puts `EasyAim` on the player, 1 down to never under 0.5, and moves it a little between matches by how they do
(`src/server/AimTuner.luau`, numbers `combat.aim_tuning`, [how](../decisions/2026-12-23-easier-aim-that-eases-off.md#moved-a-little-between-matches-never-under-half)); each device blends its help by it.
- **Phones and tablets:** their own guide, `AimHelp.hold` (`easy_guide_*`, `easy_hold_*`). Steering at a plane within 18 degrees catches it. From then on the aim goes along with 95% of
  the plane's own move, also while the thumb goes wrong; the pull brings it by itself to 3.5 degrees from the ring, just outside the 3 where shots land, and further in only while the thumb goes there (never against a firm push away). While it holds, the thumb turns the aim at 40% of its speed, 20% the wrong
  way, so overcorrecting doesn't throw it off. It lets go a second after the thumb last moved the aim, past 26 degrees, or on a hard push away held a quarter second. A thumb that never steers gets nothing.
- **PC:** near a plane or its ring (7 degrees), while the hand moves and not away, a share of the hand's own move is added toward the ring and the aim goes partly along with it
  (`AimHelp.mouse`, `mouse_guide_*`); a still mouse is never moved. Settings > Controls "Aim help" (the phone's "Aim guide" setting).
- **For everybody:** the marked plane and the guide go by the plane or its ring, whichever is nearer the aim, and the hook (below) is on.

**Phone aim guide: pulls the nose (Alan's design and numbers, 2026-12-14,
[decision](../decisions/2026-12-14-phone-aim-guide-approved.md); built, not yet tried on a phone).** The first builds
([plan](../plan/PHONE-AIM-GUIDE-PLAN.md)) moved only the aim circle; the shots go along the nose, which trails it, so on
his phone it "doesn't work at all" ([playtest](../playtests/2026-12-14-aim-guide-real-thumb-and-strong-bots.md)). Now,
while a thumb is on the stick (`Touch.steering`), the guide flies the plane's nose with a weapon's marker and onto it,
the aim circle turning with it (`AimHelp.hold`, `pull`; `FlightController`): the orange ring
(`leadPoint`), or the secondary's blue diamond (`leadPoint2`, set by `FlightHUD` when there are two weapon types) once
the 2 button has been pressed, until FIRE is pressed: **a switch** (Alan 2026-12-15,
[decision](../decisions/2026-12-15-aim-locks-last-weapon-smooth-first-launch.md); `guideGroup`, set by
`CombatController`; auto-fire is no press; the stick's slowdown follows the same marker). With 2 held to pick it, a
one-shot weapon could not be timed. Checked in Play (pellets + crayon, phone layout): nose 7 px from the ring; after a
tap on 2, which fired in 0.12 s, 15 px from the diamond; after a tap on FIRE, 9 px from the ring. Until 2026-12-14 it took the diamond once the nose was 2
degrees nearer it: with a slow main gun (thumbtack) the faster gun's diamond sits between the plane and the ring, so
the nose passed over it on the way and the guide held it there ("stops working altogether", Alan's phone; a hard thumb
on the ring fell from 93% to about 50% in a chase sim). **It takes skill since 2026-12-17**
([decision](../decisions/2026-12-17-aim-guide-needs-skill.md); before, a resting thumb got the full pull from 25 degrees off). **One kind of help for everybody since 2026-12-23** (`AimHelp.hold`, above under Easier aim): what everybody keeps at
no `EasyAim` at all is `touch_guide_cone_deg` 14, `touch_guide_keep_deg` 20, follow 0.7, pull 6 a second and at most 50 degrees, the thumb at half speed while it holds (`touch_hold_*`),
and the pull stops 6 degrees short unless the thumb goes there. After a fold it rests `touch_guide_rest_s` 0.5 s; eased in over 0.3 s; a jump over 5 degrees is not followed. The hook moves to
another plane only from `touch_hook_swap_off_deg` 8 degrees off (was 5, nearer than the pull brings it: 17 wrong swaps a minute in the test, now 5). **Breaking off:** a hard push away (`touch_guide_release_push` 0.75, past `touch_guide_away_cos` -0.5) held
`touch_guide_release_hold_s` 0.25 s lets go for `touch_guide_release_s` 0.5 s. The guide's turn is the plane's
own: it comes out of that frame's turn speed, never above the plane's `TurnRate`. Settings > Controls "Aim guide"
(phones, on by default). History: the first nose build stopped 3 to 6 degrees short (a close zone), which from behind
left the nose on the plane's body ("not the target", version 1958); the all-the-way build without the follow "still
just doesn't do enough". Chase test in `AimHelp.spec` prints the time the shots land. **Play checks against real bots**
(scripted pilots taking 15-s turns; `DevTouch` + `DevStick` set every frame from the marker seen late, with a slow
wobble; the desk's Dev `loadout` "thumbtack" for two weapon types; measure the nose within 3 degrees of the marker on
screen, since the ring's red/yellow also needs the target in the weapon's range). **This build** (follow, 16/100, reach
25; 2026-12-14, about 10 minutes; nose within 3 degrees / red or yellow): skilled thumb on the orange ring 6% to 35% /
5% to 24%; a hard-pushing thumb (the stick to the edge once it moves) 6% to 24% / 3% to 17%; clumsy 5% to 21% / 1% to
14%; skilled on the blue diamond 9% to 57% / 6% to 48%. The build before it, all the way without the follow, 6 minutes:
skilled thumb on the orange ring 2% to 10% (red/yellow), on the blue diamond 6% to 20%, clumsy 1% to 3%; with the guide,
the nose within 3 degrees 42% of a chase, within 15 degrees 85%. (The close-zone build, 10 minutes: a scripted mouse
was no better than the skilled thumb without help, because the nose lagging the aim limits everyone more than hand
speed, so these tests cannot say where a real mouse player sits.)
Studio's `DevStick` attribute (a Vector2, may pass 1 for a mouse-speed hand) is a thumb on the stick for these checks;
the player attributes `DevFire1` and `DevFire2` are a finger on the phone's FIRE and 2 buttons.
**Checked in Play (2026-12-14, phone layout, pellets + crayon on the heavy body, ~15 minutes):** thumb tip: shown with the ring in reach and no thumb, once
the tip before it ended. Launch rescue: a test wall and roof over the takeoff exit trapped the plane; 0.5 s stuck, it
was put back on its path with no damage and the server note written.
**Standings on phones (Alan 2026-12-14, built 2026-12-15, [decision](../decisions/2026-12-14-phone-gaps-order-standings-paper.md)):**
a tap on the score strip opens the scoreboard (Tab on PC). A blue strip (the Menu button's paper, at its own shape: a hair narrower
and its painted pins squash) right under the score always says "Tap for
standings" (gone while it is open) and takes the tap too (real clicks on the paper and on the clock checked 2026-12-15; `FlightHUD`, `TapStandings`; touch screens, while
a round is on, not over the fold cam; the notes stack under it; letters about 15 points on a phone). A one-time match tip
says it once (`tipStandings`). Seconds it stays open are counted as the screen "standings".
**Dragging on the right half aims too (Alan 2026-12-24, in FFP Test 111, not in the public game; he tried it on his phone: "Works good"):** a player "used the camera to aim", and a finger there did nothing. Now a drag that starts on the right half, off the
buttons, is the stick, drawn under that finger; a thumb landing on the left half takes over (`TouchControls`, `stickRight`).

**Arrows and bars (built 2026-12-26 on the `part-upgrades` branch, in FFP Test 196, not in the public game):** orange arrows at everybody are gone. One big red arrow follows whoever hit you until 3 s after
their last hit (`FlightState.hitBy`, set in `CombatEffects`), and their mark turns red and bigger; the red lock-on arrow stays; one faint arrow to the nearest
enemy shows only after 1 s with none on screen, never in the vents. Airspace Control's zone arrow hides while the zone is on screen. Health, Lift and
Boost bars change the moment their number does; Boost shows its key beside it on a PC. After 6 s in the vents one green "Way out" arrow points to the next turn towards the
nearest vent (`DuctRules.wayOut`). Far enemy planes get a tint of their outline's colour from 150 studs, full at 450 (`TINT` in `FlightHUD`; Alan picks how
strong, Root `DevTint` 0 to 1 tries it).
**Auto-fire is on for every touch player unless they switch it off (built 2026-12-26 on the `part-upgrades` branch, in FFP Test 196, not in the public game, [why](../decisions/2026-12-26-auto-fire-always-on-shoots-what-lands.md)):**
each weapon shoots when its own shots land, and a held aim moves to another plane only after a push away and steering nearer it (`AimHelp.over`). Older history:
**Phone auto-fire (Alan 2026-10-28, built 2026-10-29):** on a touch screen FIRE (weapon 1) shoots by itself while its
ring is red or yellow (the shots land), if Settings' Auto-fire is on (touch screens only; **off since 2026-12-23**, Alan: "people can enable it if they want";
`settings.autoShoot`, missing = off; the old `autoFire` is read no more). The 2 weapon fires on the press and again as each shot is ready while held.
`FlightHUD` sets `onTarget`, `CombatController` fires. The guide only pulls with a thumb on the stick, so phones get a
thumb tip (`tipThumb`) and, with two weapon types, the switch's tip (`tipLock1` to `tipLock3`, [tutorial](tutorial.md)). **The faster gun on FIRE (phones, Alan 2026-12-14):** the big FIRE button
fires whichever weapon type has more shots a second (`CombatRules.shotsPerSecond`: one over the time between shots, a
burst's shots over its period; equal keeps the mount order), and everything tied to FIRE goes with it (orange ring,
auto-fire, the guide's orange); 2 gets the other. Settings > Controls "Fast gun on FIRE", on by default
(`settings.fasterOnFire`); off = the front gun on FIRE as on PC. The client sends FlightAction "fastFirst" (touch and
the switch); the server sets the player attribute `FastFirst` and rebuilds the triggers (`CombatService:fastFirst`,
`refit`), and every reader of the groups (`CombatEffects`, `FlightHUD`, `HangarCustomize`) passes the catalog to
`CombatRules.triggerGroups` while it is on. PC and bots keep the mount order. Checked in Play (2026-12-14, thumbtack in
front + pellets, phone layout; tests 956): FIRE named and fired the pellets, 2 the thumbtack; the switch off, PC, and
back each swapped them at once, mid-flight too. Controls' five switches sit 78 apart (were 95) to fit the fifth: seen
on an iPhone 14 size, every word on the page, each tick clear of the box above.
Mouse players are unchanged.
The orange ring follows the enemy whose ring (its lead) is nearest the aim circle, not the nearest plane, and keeps it
until another's ring is 3 degrees nearer (Alan 2026-10-19, [decision](../decisions/2026-10-19-range-row-picker-and-aim-pick.md)).
An experienced PC player has only the 3-degree shot bend. **A hook keeps one plane in a group** (`touch_hook_on`; off from 2026-12-15, when it
would not let go in Play, to 2026-12-23: a push away is now judged from the aim circle, not the nose; [decision](../decisions/2026-12-15-aim-guide-hooks-one-plane.md): what lets go, and the numbers;
`AimHelp.pick`, the one place that chooses the marked plane for PC too; `touch_hook_*`). `FlightController` gives it the
thumb's push (`state.guiding`) and the last hard push away (`state.push`). Behind a wall the hooked plane has no ring but is
remembered. An earlier sticky pick (2026-12-14) was taken out the same day: it kept
pulling toward the old plane against the thumb.
The ring guesses a plane's path from its speed and turn; practice targets (the Range, Combat School drills) publish
their set path (`DrillPath`, `TrainingCourse.pathOf`), so their ring is exact (2026-10-20: the guess hit 0% with a
pencil on Veteran long range), and their card on screen and the server's hit check use that same path at the same
moment: the client draws it on its synced server clock, the server rewinds only the trigger message's trip
(`pathRewind`). The whole picture (26 x 13.6) is the hit area. Checked by `tests/unit/RangeAccuracy.spec.luau`
(Alan's idea, 2026-10-20): 3,709 of 3,709 shots aimed at the ring hit; pellets can't reach the long row's far swing. The Range has
no gun assist: shots go where the crosshair points, at its range.
The in-match **Menu** button sits in Roblox's top bar, just right of Roblox's own buttons (`GuiService.TopbarInset`;
Alan 2026-10-20: lower down it covered the Range Menu strip).
In a lesson the INCOMING / BREAK NOW! note drops just under the lesson's note, a size smaller (it was hidden behind it). A shot-path check against the target's shape was dropped after a Play measurement.
*Moved word for word from the old rulebook (GAME_SPEC.md section 9).*

All first-release screens and controls must be navigable at 1280×720 and the reference 1920×1080. Team markers
use shape/text as well as color. Health shows current and worn maximum; Lift and equipped boost are distinct.
Weapon groups show readiness/lock, with two individual pencil pips when equipped. Keep essential HUD readable.

Follow ART_DIRECTION for geometry, audio and effects. Start with repeatable procedural geometry; polish it,
do not substitute a generic baseplate for the promised classroom. Preserve sensible cover, fan routes, desk
approaches and heavy-plane clearance. Acceptance requires actual screenshots, logs, movement/combat scenarios,
profile/receipt failure tests, and genuine multi-client network checks—not code existence alone.

The full look brief is in [Art direction](../vision/ART_DIRECTION.md) ("Menu and UI look", "Required screens").

## Code
| File | What it does |
|---|---|
| `src/client/ClipGlint.luau` | The paperclip's warning glint (rules on the weapons page) |
| `src/client/MenuController.luau` | Which screen shows, and the way back: every page's Back returns to where it was opened from (`goBack`, [decision](../decisions/2026-12-20-back-goes-where-you-were.md)); Esc; Tab opens the scoreboard |
| `src/shared/TouchWords.luau` | Phone wording: "Click" becomes "Tap", "hold left click" "hold FIRE", key hints like [Space] go; TouchControls rewrites every text on screen with it on a touch screen, and puts the PC words back when the mouse takes over again (a touch laptop, Studio's Device Simulator; Settings' Shift plate stayed "BOOST" before, 2026-12-14) (tests: `tests/unit/TouchWords.spec.luau`, which also checks every lesson's text) |
| `src/server/AimTuner.luau` | How much aim help each player gets: each match's score moves it a little for the next, never under half; kept 45 days in a MemoryStore. Test: `tests/unit/AimTuner.spec.luau` |
| `src/shared/AimHelp.luau` | Phone aim help numbers: how far a shot bends to the ring, how much the stick slows over an enemy, which plane the marker is on and the guide is hooked onto (tests: `tests/unit/AimHelp.spec.luau`) |
| `src/client/MenuBoard.luau` | The main menu's buttons (Launch Desk, 2027-01-02): badge that unfolds into the profile card, Today, Paper, [Codes](economy-and-shop.md#creator-codes), Settings, the two side columns, Play and Duel; its stage is 900 high on a PC, 780 on a phone |
| `src/client/MenuDesk.luau` | What stands behind them: the view of your hangar's runway and your plane on it, kept in step with your loadout and skin, handed over to the launch |
| `src/client/MenuLife.luau` | What moves there: three planes past the door (not in low mode), the breeze that rocks your plane, the paper scraps |
| `src/client/ChestsScreen.luau` | The chest shelf (`HangarChests`) over the main menu, opened by the board's chest; skin chests first, Skins/Trails inside; X back to the menu |
| `src/client/BoostsScreen.luau` | Boosts: a strip under Rewards on the main menu (lower on a phone, clear of Rewards' tap area), and half of the Hangar's row on the in-match clipboard ([what it does](economy-and-shop.md#boosts-you-keep-2026-12-19)) |
| `src/client/FeedbackScreen.luau` | Feedback: bug reports and ideas, from the main menu's small strip and the in-match clipboard ([how it works](../plan/BUG-REPORT-PLAN.md)) |
| `src/client/RewardNotice.luau` | The yellow note over the main menu: missions the game paid without a Claim! (the server's `takeKept`, sent once in the profile view), then once a visit any earned chests waiting ([redo decision](../decisions/2026-12-04-missions-redo-and-overlays.md)) |
| `src/client/MissionsScreen.luau` | Missions, the "Mission Planner" overlay: Today and This week pages, each mission's goal, crayon bar, count and reward, Swap / Claim! papers, the week's calendar ([redo decision](../decisions/2026-12-04-missions-redo-and-overlays.md)) |
| `src/client/Hangar.luau`, `src/client/DeskHangar.luau` | Main-menu and in-game hangar; `Hangar.warmSkins` loads every skin's photo ahead in the background ([performance](performance.md)) |
| `src/client/HomeSign.luau` | YOUR HANGAR: the paper with an arrow over your own hangar while you fly ([why](../decisions/2026-12-24-home-sign-auto-graphics-and-the-pipe.md)) |
| `src/client/SettingsScreen.luau`, `src/client/Options.luau` | Settings screen and applying settings |
| `src/client/PauseScreen.luau` | In-match clipboard menu: Keep flying; Hangar and Boosts; Shop (2026-12-23: a second way in, its Back comes back here); Settings and Feedback; "Go to menu", which asks nothing ([why](modes-and-scoring.md)) (Feedback in Training's old place since 2026-12-19: lessons start from the main menu) |
| `src/client/PlaceLadder.luau` | The small ladder at the match strip's left end (free-for-all): your plane climbs it as you pass others, the star at its top; no points yet = the bottom ([why](../decisions/2026-12-26-learnable-with-the-words-covered.md)) |
| `src/client/RoundEnd.luau` | Round end in the room: "Pencils down!", the winners' cutscene with the results card, which its X or a press beside it closes. At a match's end it puts every open menu away (`MenuController.away`; an unsaved build is kept), and nothing of it shows while the Hangar's room is up (Root's `Showroom`) (2026-12-19). A phone's vote cards use the main menu's taller strips, tacks at the ends, so both lines sit inside the paper (2026-12-19, iPhone 16 and Galaxy A06 size); a PC keeps its own. Invite friends steps aside at the desk while the winners' scene and report card are up |
| `src/client/TallyHelp.luau` | How tally marks work: on an account's first report card (saved as the `tipTally` Match Tip) the rest dims and your card stays lit where it is, the tutorial frame rings its tally box with the arrow beside it, and the welcome note's sticky note sits in the room beside the card (as small as its words, a drawing per line: pencil tally marks, Paper, the alarm clock; longer lines wrap and the paper grows). It stays up, holding the card on screen past the results, until Got it, a tap on the card (whose buttons still work) or 15 s (Alan 2026-12-05), with the mouse free meanwhile even mid-flight; putting it away marks the card read (`CardRead`), also in the vote; after that a written "?" in the box's corner and a tap on the box show the same note beside the card. Taps on the dim do nothing; dev "tips again" shows it again |
| `src/client/PageTurn.luau` | Pages turn by mouse wheel, swipe or a controller's bumpers, the arrows stay (2026-12-29, built, not published): Customize (the wheel anywhere on the screen), a gift's friends, Boosts, the backpack's cards. A new screen with pages calls `PageTurn.on`; a swipe never presses the button it began on |
| `src/client/UnlockMoment.luau` | The level-up note in a match (new ranks), which won weapon waits to be put on (`prize`), and the backpack you unzip in the Menu, with a card per unlocked thing (3D; a weapon is its drawn picture everywhere off the plane: [decision](../decisions/2026-12-04-weapon-pictures-off-the-plane.md)) |
| `src/client/ProfileCard.luau` | The main menu's quick profile card (student ID) |
| `src/client/MatchBoard.luau` | The charcoal boards of the [player interaction plan](../plan/PLAYER-INTERACTION-PLAN.md): torn charcoal paper on a sheet in the subject's colour, a tab on top. The fold cam's RIVAL score and every `MatchNotices` board |
| `src/client/MatchNotices.luau` | What a new level just gave you (`unlock`, drops in from the top), the bounty notice, a [duel's](duels.md) question and that it is on, one at a time under the match strip. An unclaimed bounty's "came back" notice waits for the winners' scene and shows beside the report card (`CardUp`, set by RoundEnd). They go when the vote opens and wait for the "Next round" banner (`NextRoundUp`, set by RoundEnd). On a phone the boards are a quarter bigger and sit lower, clear of "Tap for standings" and the report card. All seen in Studio 2026-12-16, PC and phone size, names of 20 letters included |
| `src/client/PaperNote.luau` | The counting Paper note by the match strip: a claimed bounty or Most Wanted flies in as a slip and it counts up to the save's own total (the first fold uses the same note). It waits up to 20 s for the fold cam or a menu to go |
| `src/client/Scoreboard.luau` | The match scoreboard: the two columns, the tags, the buttons under a picked pilot; PC and phone sizes in one table each |
| `src/client/TornPaper.luau` | `dress`: torn paper laid over a box at the paper's own scale, never stretched (ends with a mirrored middle; `upright` for the desk's cork laid on its side), and the papers it knows (`PAPERS`, made from ones the game already had); used by the scoreboard and the Pit stop sheet |
| `src/shared/ScoreRows.luau` | Who stands in which column, and what each button may do or why not (tests: `tests/unit/ScoreRows.spec.luau`) |
| `src/client/PilotCard.luau` | Tap a name on the report card: their rank, level and match, nothing to press but the X (Alan 2026-12-16). Also what the scoreboard's and the fold cam's Bounty and Duel do, with the bounty's amount in steps of 100 (bigger on a phone; a button goes once used) |
| `src/client/VoiceOut.luau` | Plays the other players' microphones, all equally loud ([who hears whom](modes-and-scoring.md#voice)) |
| `src/client/LevelBar.luau` | Your level, XP bar and next unlock: on the results card, the main menu board and the hangar |
| `src/client/WinnersCutscene.luau` | The winners on the [bell tower](../decisions/2027-01-02-winners-on-the-bell-tower.md): the climb, the three landings with the bell, the slow circle, name plates, each one's emote, then back to the room under the results card. It shares the knock, the shade and the drop with `DuelRoof`, and makes the kids for the Emotes page's TV |
| `src/client/WaitScreen.luau` | "Waiting for a desk" note (only when 12 real players fill the server) |
| `src/client/Loading.luau` | Loading screen. After 5 s its note changes to "On a device low on storage, loading can take up to 30 seconds." (Alan 2026-12-21). Its card is drawn at its picture's own shape, 800 x 466, so two lines of words fit (2026-12-22) |
| `src/client/FlightHUD.luau` | Everything on screen while flying; hidden during the winners' moment (planes hold still, and the report card's Double and jar row sat where the weapon slip is; 2026-11-12) |
| `src/client/PartBuyNote.luau` | The layered paper note (no sticky note or tape, Alan 2026-12-13) before Roblox's buy box on every Robux part purchase: the part's price, the price of getting it early, the Prestige words, Buy and Cancel; an upgrade token (`token`), the shop's Upgrade (`upgrade`), Unfold (`unfold`); and the Hangar's "Not enough Paper" note on the same paper (`short`) ([decision](../decisions/2026-12-05-hangar-buy-row-and-skip-level-price.md)) |
| `src/client/PaperUI.luau` | Shared builder for the paper screens; the Treasure Map's movement for any screen (`mover`, `pop`, `pressable`, `sway`: pop in, hop, shake, squash); phone sizes (`isPhone`, `phone`) and the notch-safe sheet; `button` draws its picture at its own shape (Fit) and `fitWords` shrinks words only when they're too long for their paper |
| `tools/art/unlock_pieces.py` | The unlock backpack's pictures: sheet, its corner tapes, title tape, bags, pull, cream button and the 12 unzip frames (a real zipper's gap), plus the numbers UnlockMoment needs |
| `tools/art/square_from_strip.py` | Cuts a little square of torn paper from a strip's plain middle (the notes' red X box), torn all round from the strip's own edge |
| `src/client/ScreenFit.luau` | The one size rule ([screen fit plan](../plan/SCREEN-FIT-PLAN.md)): screen kind (phone, tablet, PC) and each piece's scale between its least and most; `dodger` keeps notes out of the way ([tutorial](tutorial.md)); Studio hooks `DevPhone`, `DevCover` |
| `src/client/ScreenCheck.luau` | Studio tool: lists overlapping pieces, pieces and taps under Roblox's buttons or off screen, words that run off their paper, small words and small taps. `python .planning/phones/sweep.py "Samsung Galaxy A06"` opens every menu at one phone's size in a muted Play, with a picture and this list for each |
| `src/first/UIAssets.luau` | Uploaded menu and HUD image IDs (in ReplicatedFirst, so the loading screen can fetch them first; `src/shared/UIAssets.luau` points to it) |
| `src/shared/UIAssets.luau` | One line: returns `src/first/UIAssets.luau` |
| `src/first/UISheets.luau` | Menu sheets (written by `tools/ui_sheets.py`): packed piece id -> its sheet and spot; `first/LoadingFirst` points every label showing one at its sheet |
| `src/first/Unseen.luau` | How see-through a picture is while it is only kept ready: the one number that never shows as a ghost (a commit with another is stopped) |
| `src/first/BoardPlate.luau` | Draws a menu board (the 2x2 background tiles) as a picture on a flat card inside the menu's own ViewportFrame: Roblox sends 3D pictures GPU-compressed (~7x smaller than as menu pictures). Used by `PaperUI.screen`, `first/LoadingFirst` and `Loading` (preloads) |
| `src/first/MenuArt.luau` | Menu-only pieces (the "3d" group in `first/UISheets`, never on screen while flying) drawn as pictures on flat cards inside little ViewportFrames: downloaded GPU-compressed. `first/LoadingFirst` calls it for every label; `Loading` preloads those files as full-size cards |
| `src/shared/Lines.luau` | Rotating event lines (plane down, landing, desk service, kill feed, between rounds); one is picked at random, never twice in a row ([decision](../decisions/2026-10-17-fresh-rotating-lines.md)) |

## Tuning numbers
`config/gameplay.json` `menus`, `accessibility`. Menu art: `assets/ui/` (made by `tools/ui_pieces.py`).

## Related
- [Menus are made of classroom crafts](../decisions/2026-10-08-menu-look-classroom-crafts.md)
- [In-game menus reuse the main menu's art](../decisions/2026-10-11-in-game-menus-match-main-menus.md)
- [UI concept pictures](../art/references.md)
- [Tutorial](tutorial.md)
- [Milestones, Stage 6](../plan/MILESTONES.md)

Back to [HOME](../HOME.md)
