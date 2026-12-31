# FFP Test 295 on Alan's phone (2026-12-30)

As a brand-new player: the Crash Course, two or three beginner matches, slow mode.

| What he said | Cause | Now |
|---|---|---|
| "The boosting sound just kept playing" | the eraser step changes the plane in the air; the old booster was forgotten while its sound ran on. The new booster also stood still and silent | fixed, checked with boost held through the change (`BoosterMotion`) |
| The chest hung in the corner all the time | it was shown for the whole course | gone from the course |
| The question said the quick lesson earns the chest | wording | [new words](../systems/tutorial.md) |
| The course's second half "too fast", "didn't really tell you how to get to the customization menu" | it opened the hangar by itself | starts at the desk: mechanic, Customize |
| Repair "should just be automatic" | | [built](../decisions/2026-12-30-the-desk-repairs-by-itself.md) |
| Slow mode's match end: "a flash and you see the whole thing", "the transition is just black", then a jump back to the desk | the plain town was drawn bright over the dark while it faded; the plane was still in the air behind the report card | no flash in either mode, the way is visible, the camera ends at your own desk |
| Level 11 after about two matches: "we don't actually want you to be accessing things this fast" | about 2,000 XP a match for a strong pilot, plus up to 800 from the day's missions. A usual new player is level 5 by then | [the Crayon opens later](../decisions/2026-12-30-the-crayon-opens-later.md) |

**How fast people level (match records, 1,431 new players since December 26, versions up to 2516):**

| After | Usual level | The fastest tenth |
|---|---|---|
| 1 match | 3 | 5 |
| 2 matches | 5 | 7 |
| 5 matches | 7 | 10 |
| 10 matches | 13 to 14 | 19 |

What opens now comes later, the XP stays: [decided and built](../decisions/2026-12-30-the-crayon-opens-later.md).

**Later the same evening, FFP Test 300:** "I just destroyed it with the paper pellets", before the lock-on. The runaway plane has 30 health; pellets took it down in 1.3 s, in the boost step too. And the lock fills by aiming alone, so the
words went on to "Keep it in the circle!" and "It chases by itself!" with right click never pressed. Now pellets leave it at 1 health at least, the eraser waits for its lock, and the words are "Aim at it: lock on!", "Keep it in the circle!", "Locked! Hold right click!",
and "It chases by itself!" only once an eraser is really away. Played in Studio with left click held all through (PC, muted); not on a phone.

**FFP Test 303, minutes later:** "I'm just shooting at the plane with the rubber bands, and it's invincible." Claude's own fix for the lock-on: the ending's plane also flies in the "away" mode once it is past you, so it was spared too. The lock-on step's
plane now carries a mark of its own (`eraserLast`, `RoundRuntime:lesson`); the ending's one always has 12 health, also when it had to be replaced. Both steps flown again in one Play.
And "the little shop is gone, and the treasure box is invisible. You can still see like little details bouncing in its shadow": meant for new players (chest after two finished matches, shop after three), but the chest's stickers, trail and shadow stayed.
Now nothing of it shows until it is there (`HangarWalls` `tidy`). Seen as a brand-new player through three match ends.

"The low version looks fine to me": the plainer kids in slow mode are settled.

Back to [playtests](README.md)
