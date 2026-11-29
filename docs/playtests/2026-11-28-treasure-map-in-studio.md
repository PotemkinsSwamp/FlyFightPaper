# The Treasure Map in Studio, Alan's first looks

**Date:** 2026-11-28 · **Who:** Alan, from the concept-beside-Studio picture, then in his own Play · **Build:** `1f186b671` (standing still), then `04a0bca7e` (moving)

The map ran in Play from Codex's cut-out pieces, compared with his concept in
`.planning/playtime/treasure-map-concept-vs-studio.jpg`; the moving one is filmed in
`.planning/playtime/treasure-map-moving.mp4`.

## His notes
| # | What he said | What was done |
|---|---|---|
| 1 | Standing still: "it needs some like movement". "When one is ready, it needs to kind of bounce and slightly shake ... grabbing your attention that it's ready." | Ready stops (and the ready chest) hop, then shake, every 1.7 s. |
| 2 | "There needs to be a feedback whenever you click it. Right now, it's just like a check appears ... almost feels like a physical feedback." | A press squashes the stop; the tick stamps down, the stop jolts, gold bits fly, the coin sound plays, the prize's words rise. |
| 3 | "There also should be a collect all button." | Collect all: the Missions' green strip, bottom right, only while a prize waits; never the chest. |
| 4 | "The treasure box has a sort of movement. But you can't even click on it yet." | Open: the chest's opening and the "Pick one!" screen. |
| 5 | Moving, in his own Play: **"movement is good"**. | Nothing to change. |
| 6 | Its button, the name and the chest's coin opening. | His calls are in the [decision](../decisions/2026-11-28-treasure-map-moves.md). Open: all three to build. |

Not said: anything about the plane flying behind the stops, the place of Collect all, or the sounds (my calls; he played with
them in).

## The chest's opening and "Pick one!" (evening, from the Studio video `.planning/playtime/pick-one-in-studio.mp4`)
- "Everything looks good. It's just the things I pointed out." His words are in the
  [decision](../decisions/2026-11-28-treasure-map-moves.md): the pencil's tip must be on the prize that is given
  (fixed), and the chest should be a lot larger and wider, look like an opened wooden chest in 3D, with mounds of coins
  at the sides, a dip in the middle, and the prizes sitting inside it (not built). The wheel's chest pictures stay.
- Not said by him: the Rewards strips' places, the Take strip, the prize sheet, sound (my runs were muted).

## The bigger chest in Studio (that night)
- **"the collect all misses sometimes and doesnt collect everything."** Cause: Collect all sent one take per stop,
  0.12 s apart, and the server's click budget (six quick actions, then one per 0.25 s) dropped the rest without a
  word. Measured in Play: 13 of 15 taken the old way. Fixed: Collect all is one action (`takePlaytimeAll`); the server
  takes every stop reached, and the map stamps them one after another. Measured: 15 of 15, the chest left alone.
  **Dev: fill the treasure map** had the same fault (16 presses 0.15 s apart) and now spaces them 0.3 s.
- **"bigger chest is fine"** (after trying it in Studio). Not said: the pencil's tip, Open now, the stamps one after
  another.

## Phone, tablet and 16:9 sizes (my check that night, his go; Studio's device emulator, in Play)
Screens: the main menu, the Treasure Map (filled) and "Pick one!". Pictures: `.planning/playtime/sizes-*.jpg`.
| Size | What I saw |
|---|---|
| iPhone 17 Pro (874 x 402) | Everything is on the screen; nothing overlaps. Too small to tap: the four strips under the stats card (Shop, Missions, Emotes, Rewards) are about 73 x 19 points each (a finger needs about 44); the "?" on "Pick one!" is 23 points. Borderline: the map's X (43 x 40), Collect all (144 x 39). Fine: Spin!, the stops, the chest. |
| Samsung Galaxy A06 (800 x 360, the smallest phone) | The same, a little smaller: strips about 64 x 16, "?" 20, X 36 x 34. |
| iPad 10th (1180 x 820) | Both screens fit; on "Pick one!" the whole chest shows (the screen is taller than the sheet), its bottom edge at the screen's. |
| 1920 x 1080 | "Pick one!" is the approved picture. |
Not checked: a real phone, touch itself, the opening in motion at these sizes, the desk's Rewards strip, sound.
The point sizes in this table are about 14% too big (my sum was wrong): the strips are really 64 x 16 points on the
iPhone, and their 46-point tap areas lay over each other (rows 20 points apart), so a tap on one could open another.

## The main menu's strips on a phone (built later that night, his yes to the picture)
Shop, Missions, Emotes and Rewards are one column under the stats card on a phone-size screen; the photo is not shown
there. Measured from the real code drawn in Edit at each size (no Play run yet):
| Size | Strips | Tap area | Words |
|---|---|---|---|
| iPhone 17 Pro | 148 x 38 points | 46 tall each, none over another | 25 points |
| Samsung Galaxy A06 | 131 x 33 | 46 tall, neighbours share 2-3 points in the gap | 23 |
| iPad 10th, PC window | the two by two, as before | | |
Left: Rewards is about 12 points above the screen's bottom and its "!" covers its right tack. Not seen: in Play, by
Alan.

The other small ones, phones only (built, compiles, not yet run in Play): the "?" on "Pick one!" is a sticky note 48 x 50 points
(a 20-point disc before; measured in Edit at iPhone size) and it, the map's X and the X on "Pick one!" (37 x 34) each get the 46-point tap area every paper
button has (`PaperUI.tapArea`). Collect all needed nothing: it is a paper button, so its 124 x 34 strip already had one.

## The desk's strips on a phone, and the tests (Claude's muted Play run, 2026-11-29, Alan's go)
- **Tests:** 810 of 810 pass (54 suites), after the Collect all change and everything since.
- **The desk at iPhone size** (the left group draws at 0.311 there): Switch, Rewards and Missions were 106 x 44 point
  boxes only 31 points apart, so each box covered the top of the next and the bottom of Switch and of Rewards pressed
  the strip below. Now 148 sheet pixels apart on a phone (46 points): no box overlaps
  ([before and after](../../.planning/playtime/desk-phone-strips-before-after.jpg); the after was shown by moving the
  built strips in Play, the code change itself is not yet run). The missions list starts 96 pixels lower there, so
  less of it shows at once (it scrolls): not yet looked at.
- **"Pick one!" in Play at iPhone size:** the opening runs, the sticky-note "?" is 48 points and clear of the wheel; the
  new chest sounds are found by the sound player (the run was muted: Alan's ears).
- Not checked in this run: the line above Play clearing on the way back to the main menu (needs a click).

## Alan's word after his own Play (2026-11-29)
After the menu loaded again (a cleanup of Claude's had removed `HangarTrailPreview` from Studio: he "was just looking at
the street"; put back, [lesson](../workshop/lessons.md)), and with the map at the desk, the chest's sounds and the music
dip in: "ok I think thats done now." No item was called out as wrong. Not named one by one by him: the desk's strips at
phone size, the line above Play clearing, Collect all's stamps, the pencil tip, Open now.
