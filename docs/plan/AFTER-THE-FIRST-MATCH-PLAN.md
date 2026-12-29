# After the first match: the gift, the Crash Course and building your own plane

**Status: a plan, 2026-12-29. Nothing built.** Alan: "let's not build anything yet because I have something else going ... take everything, look at everything, analyze everything, and then plan, and then when we have the time, we'll build things." Back to [HOME](../HOME.md).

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

**What this plan can't fix:** 229 of the 449 (51%) left during the first match, before any of it. Only steps 1 and 5 reach them.

**Two facts that change the advice:**
- **No plane part costs anything any more**; all 24 are free and [upgraded with Paper](PART-UPGRADES-PLAN.md). So "one cheap part" becomes: pick a shape (free), then buy its first upgrade (200 Paper).
- **A first match doesn't always pay for it:** 67% of those who finish have 200 Paper, the first-takedown gift counted in. One small upgrade also changes no looks (three do), so the new shape has to be the part they can see.

## The plan

### 1. The first flight (small)
- **The enemy arrow comes at once:** first match only, until the first takedown, whenever no enemy is in plain sight. Same wall check as the small arrow. One arrow, never both.
- **Lift, once, early:** when the bar first drops to three quarters and nobody is being fought, the bar pulses, an arrow points at the nearest fan, and one line says "Lift keeps you up. Fly through a fan to fill it."
- Steering and shooting stay first; still one line at a time.

### 2. The gift opens by itself, then the course is offered (small)
- Report card closes, Hangar, the chest is carried in and opens. No button to find.
- Then the Crash Course card, with its own chest on it: **Play** or **Keep fighting**.
- Whoever closes or launches past it gets the gift at the next break. Nothing is lost.

### 3. Build your plane (the big one)
Whoever said "Keep fighting" goes straight here. The Crash Course already ends in the same lessons (guns, one upgrade, another part), so whoever took it skips this.
1. The room is dim, only the plane is lit, and it opens the Customize board.
2. **Pick a shape:** three bodies that look clearly different. Tapping one folds it on your plane there and then.
3. **Make it stronger:** one lit green button, the first upgrade, 200 Paper. The numbers go up.
4. The plane turns once, whole and theirs, and **Launch** lights up.
- Three taps. Launch or X leaves at any moment.
- Built from what exists: the board, the one-lit-thing light, and the course's own way of pointing at the board's buttons.
- **The new gun waits for the second break** (Claude's pick), so the first break never holds four things.

### 4. One thing at a time in the room (small, with 3)
- In the first break everything but the lit thing and Launch is put away: invite, rewards, shop, mechanic's sign.
- They come back one a break: invite and rewards second, shop third.

### 5. A calmer first flight (needs a look first)
- Take pictures of the first 60 seconds at PC and phone size and list every piece on the screen.
- Proposal to Alan with a before and after: what waits until the first takedown, what waits until the second match.

## Order and how we'd know
Two versions, about a day apart, so we can tell which one helped.

| Version | Steps | The number to watch (today) | Undo it if |
|---|---|---|---|
| First | 1 and 2 | gift opened (10%), course answered, still there at 2 minutes (61%), first takedown (68%) | fewer than 68% of finishers go on to a second match |
| Second | 3, 4 and 5 | flew another shape (15%), first upgrade bought, second match (68% of finishers), third match (23 people of 449), back next day (about 2%) | the same |

Count from the first version on: the gift opened, each builder step seen and tapped, Launch pressed instead.

## Alan's call before building
1. **Paper for the first upgrade.** Claude's pick: the first gift also holds 200 Paper, so nobody meets a button they can't press. New Paper, so his yes. The other way: the first upgrade is free.
2. **The gun moves to the second break.** It works well where it is, so this is the riskiest part.
3. **Which three shapes.** Claude's pick: Swift, Courier and Cardboard Gunship: fast, floats longest, toughest. The starter's two guns should fit all three (they have at least three gun spots each).

Not changed by this: nothing pops up during the first match except the lines in step 1, and the first chest stays the Paper chest (about 1 in 5 is a Rare, so it isn't always the "rare skin" the adviser got).

## Related
[The first 60 seconds](../decisions/2026-12-23-the-first-sixty-seconds.md) · [one lit thing](../decisions/2026-12-24-one-lit-thing.md) · [learnable with the words covered](../decisions/2026-12-26-learnable-with-the-words-covered.md) · [Crash Course offer](../decisions/2026-12-26-crash-course-offer-and-languages.md) · [tutorial](../systems/tutorial.md)
