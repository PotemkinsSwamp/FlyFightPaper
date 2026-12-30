# After the first match: the gift, the Crash Course and building your own plane

**Status, 2026-12-29: Alan said "build it". Steps 1, 2, 3, 4 and 6 are built and in FFP Test 251 (Alan published it 2026-12-29 for his phone check), not in the public game; rehearsed in the hidden PC version, still to be played in Studio (step 4's furniture and every phone size are unseen). Step 5 waits for Studio pictures. To publish steps 1 and 2 alone: commit `4effe370e`.** Before that, Alan: "let's not build anything yet because I have something else going ... take everything, look at everything, analyze everything, and then plan, and then when we have the time, we'll build things." Back to [HOME](../HOME.md).

Two outside game makers played it (one has made successful Roblox games). Their notes, in our words:
1. The Crash Course and the free skin sit behind the small gift button. Whoever leaves after one match never sees them. Open the gift by itself after the first report card, then offer the course.
2. Then put them in the plane builder with one cheap part to buy: building your own plane is the reason to stay. **Alan: "that's a pretty good point. I think we need to really lean on that."**
3. After the match the room shows a lot at once. Point at one thing.
4. Lift is never explained in the first match, and the arrow to the enemies took about 50 seconds. Show both right away.
5. Too much on the screen during the first flight; a longer tutorial, at least an optional one, would go a long way.

## What we checked (2026-12-29)
From Roblox's Creator Hub, our match records (449 new people on versions 2515 and 2516, to 2026-12-29) and the code.

| Note | True? | What we found |
|---|---|---|
| Gift hidden | **Yes, the strongest finding** | December 28: 134 new players finished a first match, **14 opened the gift (10%)**. December 25 and 26, when it opened by itself: 354 of 448 (79%; paid testers are in there) |
| Course hidden | **Yes** | `MenuController` offers it only once the gift is opened, so in the first break nearly nobody is asked. When it was shown (December 24 and 25): 48 said Play, 8 said no; paid testers again. Version 2515's own count isn't out yet |
| Building is hidden | **Yes** | Of 151 who played two matches or more, 23 (15%) ever flew another plane shape. All players together bought 74 part upgrades on December 28, and over half of that Paper went in one hour, so few people did it |
| Too much in the room | Fits | Launch, gift, invite, rewards, menu, mechanic, workbench and shop at once. When one thing was lit it worked: the new gun was tapped 204 of 208 times, the ready-made plane 140 of 164 (same days, same testers) |
| Lift not explained | **Yes** | The only Lift tip waits for a first takedown and for a quarter left. A first plane lasts about 53 seconds, so most never see it; 13% flew through a fan. But only 5% went down with an empty Lift bar, so it confuses more than it kills |
| Enemy arrow late | **Yes, from the code; not played back** | The big arrow ("Enemy planes are this way!") waits for 4 seconds with no enemy on screen, and counts an enemy behind a building as seen. Each one starts the wait again. The small faint arrow does check walls |
| Too much on the first flight | Not measured | Look at real pictures, PC and phone, before cutting anything |

**The cause of the first two is our own change:** the [break of 2026-12-26](../decisions/2026-12-26-the-break-in-your-hangar.md) moved the gift from "opens by itself" to a button beside Launch, so it would never block Launch, and the course was left waiting behind it.

**What this plan can't fix:** 229 of the 449 (51%) left during the first match, before any of it. Only steps 1 and 5 reach them. That is the version live now, by day: December 27 54% of 186, December 28 48% of 246 (December 29 has only 17 people yet). On 2509 it was 51% of 859 too, so the last changes didn't move it; they did move second matches, 14% to 34% (paid testers in the old group).

**Two facts that change the advice:**
- **No plane part costs anything any more**; all 24 are free and [upgraded with Paper](PART-UPGRADES-PLAN.md). So "one cheap part" becomes: pick a shape (free), then buy its first upgrade (200 Paper).
- **A first match doesn't always pay for it:** 67% of those who finish have 200 Paper, the first-takedown gift counted in. So it is given. One small upgrade also changes no looks (three do), so the new shape has to be the part they can see.

## The plan

### 1. The first flight (small)
- **The enemy arrow comes at once:** first match only, until the first takedown, whenever no enemy is in plain sight. Same wall check as the small arrow. One arrow, never both.
- **Lift, once, early:** when the bar first drops to three quarters and nobody is being fought, the bar pulses, an arrow points at the nearest fan, and one line says "Lift keeps you up. Fly through a fan to fill it."
- Steering and shooting stay first; still one line at a time.

### 2. The gift opens by itself, then the course is offered (small)
- Report card closes, Hangar, the chest is carried in and opens. No button to find.
- Then the Crash Course card, with its own chest on it: **Play** or **Keep fighting**.
- Whoever closes or launches past it gets the gift at the next break. Nothing is lost.

### 3. Build your plane (built 2026-12-29;  Alan's words, 2026-12-29: [decision](../decisions/2026-12-29-new-players-are-walked-through-an-upgrade.md))
Whoever said "Keep fighting" goes straight here. The Crash Course already ends in the same lessons, so whoever took it skips this. It is a guided step they have to do, like most tutorials: only the next thing to press works.
1. It opens the Customize board; a glowing frame is on the next thing to press, and nothing is dimmed (Alan, 2026-12-29).
2. **"Pick a shape!"** The board opens on Body with all six, every one free (Alan, 2026-12-29: "It should just tell them pick a shape"; no picked three). Tapping one folds it on your plane there and then; they can tap others until they like one.
3. **"Here's 200 Paper. Use it to upgrade any part!"** The Paper lands on their count. Everybody gets it, whatever they earned.
4. **"Click any part."** Any of the four kinds, their choice.
5. **The choice, said for that part:** "Pick one: more Speed, or more Health." Each button shows what it adds.
6. **After the press:** the number goes up, one of the part's three boxes fills, and one line says what it is for: "Every 3 upgrades your part gets a new look and more power."
7. The plane turns once, whole and theirs, and **Launch** lights up.

- **A Classic part has no choice:** its one button is "Better", and the plane they start on is all Classic. The words fit the part ("Click to make it better"). Any shape but Classic has the choice, so the new shape is the part that glows softly while every part can be clicked.
- Never on the screen: "condition", "material", "Stronger/Steadier" without what they add.
- Built from what exists: the board, the one-lit-thing light, and the course's own way of pointing at the board's buttons.
- **The new gun waits for the second break** (Claude's idea, Alan's okay 2026-12-29): today the Point Popper from the first level-up is lit on the workbench right after the first match.

### 4. One thing at a time in the room (built 2026-12-29)
- In the first break everything but the lit thing and Launch is put away: invite, rewards, shop, mechanic's sign.
- They come back one a break: invite and rewards second, shop third.

### 5. A calmer first flight (needs a look first)
- Take pictures of the first 60 seconds at PC and phone size and list every piece on the screen.
- Proposal to Alan with a before and after: what waits until the first takedown, what waits until the second match.

### 6. Pages turn the way each device does it (Alan, 2026-12-29)
**Built 2026-12-29 (`PageTurn`), not published.** Rehearsed in the hidden PC version: wheel and mouse swipe on Customize. A finger, a controller and the other three screens are still to be tried in Studio. The old code only listened on the board itself; what stopped it for Alan was not found, so his own try decides. The page does not follow the finger yet, it turns when the finger lifts.
"You should be able to use the scroll wheel to scroll through the pages. You should be able to swipe like people do on mobile phones." Wherever a menu has pages: mouse wheel on a PC, swipe on a phone or tablet, the stick or shoulder buttons on a controller; the arrows stay.
- **Customize already has both in its code** (`HangarStage`, `swipes`, since 2026-12-24), and Alan still has to press the arrow. So first find out why, in Play at PC and phone size: it doesn't work, or it works only on part of the board, or nothing shows that it's possible.
- **Have arrows only (read in the code):** the gift screen's friends (`ShopScreen`), Boosts (`BoostsScreen`), the unlock cards (`UnlockMoment`). Go through the other screens for more.
- One shared helper for all of them. On a phone the page follows the finger and snaps, so people see that it moves.
- Doesn't depend on the rest: it can go in either version.

## Order and how we'd know
Two versions, about a day apart, so we can tell which one helped.

| Version | Steps | The number to watch (today) | Undo it if |
|---|---|---|---|
| First | 1 and 2 | gift opened (10%), course answered, still there at 2 minutes (61%), first takedown (68%) | fewer than 68% of finishers go on to a second match |
| Second | 3, 4 and 5 | flew another shape (15%), first upgrade bought, second match (68% of finishers), third match (23 people of 449), back next day (about 2%) | the same |

Count from the first version on: the gift opened, each builder step seen and tapped, Launch pressed instead.

## Alan's calls
**Decided (2026-12-29):** the free shape and the first upgrade, guided; 200 Paper given first; any part; scroll and swipe on every paged menu.
The new gun waits for the second break (his okay). Nothing is open.

Not changed by this: nothing pops up during the first match except the lines in step 1, and the first chest stays the Paper chest (about 1 in 5 is a Rare, so it isn't always the "rare skin" the adviser got).

## Related
[The first 60 seconds](../decisions/2026-12-23-the-first-sixty-seconds.md) · [one lit thing](../decisions/2026-12-24-one-lit-thing.md) · [learnable with the words covered](../decisions/2026-12-26-learnable-with-the-words-covered.md) · [Crash Course offer](../decisions/2026-12-26-crash-course-offer-and-languages.md) · [tutorial](../systems/tutorial.md)
