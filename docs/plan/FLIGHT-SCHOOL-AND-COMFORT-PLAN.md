# One short tutorial after the first match, a calm camera, and aiming on a phone

**Status: agreed with Alan 2026-12-24 with his changes ([decision](../decisions/2026-12-24-crash-course-and-calm-camera.md)); built, not published: the Calm camera setting (his pick: d), dragging on the right, the Crash Course and the Hangar Tour on the new board ([how it works](../systems/tutorial.md)); left: Alan's play.** It answers players' notes: "made me nauseous", "I struggle with
the camera angle", "I wish you would add a tutorial", "tell the player to use the joystick to aim, not rotate camera". What exists today: [tutorial](../systems/tutorial.md).

## What the match records say (508 first matches of real people, read 2026-12-24)
- **87% were on a phone or tablet** (280 phones, 164 tablets, 64 PCs), so the phone version is the main one.
- **404 of 508 (80%) left before their match ended.** Nearly all of those matches ran 8 to 10 minutes. On version 2448, 70 of 170 were gone within 3 minutes, so with the
  3-minute beginner matches (live since 2478) perhaps half will see an offer after the match. That is a guess until a few days of records are in.
- **Hardly anyone opens today's lessons:** 11 were left unfinished in 7 days (7 of them at step 7 of Combat School).

## 1. The offer
- **When:** after the first match, following the report card and the welcome chest, in the place of the "You unlocked" card. The same offer waits on the desk's note on the next visit for whoever left early.
- **What it shows:** a picture of the chest, "Crash Course. 2 minutes. Finish it and this chest is yours.", "Worth 135 Robux". Two buttons: **Play** and **Keep fighting**. No is no: it then stays as
  a small tag on the Training button, never a second pop-up. Keep fighting carries on as today (the new gun on the bench).
- **The worth is the real shop price:** the Sticker skin chest costs 135 Robux, which is under $2, not $3. The Blue Ribbon chest costs 295. The words say Robux, never dollars: what a Robux costs differs by country and pack.
- **Once per player**, on finishing, skipped steps or not opened again.
- **Why it should work:** a clear, wanted prize right beside a short task with a visible end (goal-gradient, medium evidence; [research](../research/PLAYER-PSYCHOLOGY-RESEARCH-2026-11-28.md), P10). It is pay for a task, not a gift, so it won't
  feel like one. **Measured by:** offered, played, finished, step left at, and matches played afterwards by those who said yes, no, or never saw it. Undo it if those who finish play no more than those who said no.

## 2. The Crash Course: one flight and one look at the hangar, about 2 minutes
("Crash Course" is a working name, Alan's to change.) A small piece of everything in one go. **The old lessons stay** on the Training board for whoever wants more, the Hangar Tour above all. No frozen world, no reading pages: one short
line at a time while you fly. Cut, because the first match teaches it: taking off, steering through hoops, holding fire, what the Health bar is.

| # | About | What happens | What it teaches | The setting that comes up by itself |
|---|---|---|---|---|
| 1 | 20 s | Already in the air. Paper balloons drift left and right; pop them by aiming at the orange ring | Aim where it will be; the view follows your aim | **Calm camera:** "Do turns make you dizzy? Try Calm camera." |
| 2 | 20 s | The next balloons rise up a fan's wind and over the top, so you end upside down and roll level | A fan fills your Lift; you roll upright by yourself | **Stay upright:** "You roll level by yourself. Rather stay upside down? Turn it off." |
| 3 | 25 s | A cheeky plane runs off: boost to catch it, then your second gun folds it | Boost, second gun, the takedown | Phone: **Auto-fire:** "Rather not hold FIRE? Try Auto-fire." PC: **Mouse sensitivity** |
| 4 | 15 s | Your torn plane flies through the ring at its desk and the pieces fly back on | Land to repair | |
| 5 | 25 s | The mechanic holds out three guns: **choose one**. Then the hangar walk, below | How the hangar menu works | |
| 6 | 20 s | The Range, with that gun: everything you shoot at breaks. "Try any weapon here, free." | The Range | |
| 7 | 5 s | The chest opens. That's all: no card, no list of switches | | |

**The hangar walk (step 5; Alan 2026-12-24: "it's showing you how to ... without them having to actually do it"):** you pick the gun, the game does the rest in front of you, in the real hangar menu, at a pace the eye can follow:
1. The hangar opens on your plane. A crayon hand moves to **Customize** and presses it: the button lights and dips as if you had.
2. The binder flips to **Gear**. The hand slides to a gun spot on the plane; it lights.
3. The page turns to the card of the gun you chose; a crayon ring draws round it, the hand presses **Select**, the gun goes on.
4. The hand presses **Save**, then **Test in Range**, and you are in the Range (step 6).
A few words beside each press ("Customize", "Pick a spot", "Pick a gun", "Save"). A tap hurries it on. It runs on the Range's own plane, so any gun can be shown and none of your match planes change.
It drives the real menu (the Hangar Tour already reads and turns its pages, `Hangar.tour`), so it can never show an old version of it.

**The settings come up where you feel them, never as a list (Alan 2026-12-24):**
- Each is one small note at the moment the thing happens, with its switch on it. Phone: tap the note. PC: one key, shown on the note, since the mouse is flying. It changes at once, so you feel the difference while you still fly; the same press puts it back.
- The note names its place ("Settings > Screen"), so you can find it again. Ignored, it leaves by itself after a few seconds. One at a time, never over the thing you are aiming at.
- The words above are my draft.

**Phone:** step 1 starts with the stick lit: "Left thumb aims. The view follows. Dragging on the right works too." It waits for two seconds of steering; the second-gun button is lit at step 3. **PC:** the mouse and its two buttons, Shift for boost.
**Tablet:** as a phone. **Controller:** its own button names.
Stuck for 10 seconds: the target comes closer. Nothing can fold you. Skip is always there.
Built from what we have: the private room, the bench, the hangar, the Range and the lessons' step engine.

## 3. Aiming on a phone
Today a finger on the right half of the screen does nothing, so a player who tries to turn the view there gets no answer. **Agreed: dragging there aims too, exactly like the stick.** The wrong guess becomes a right one.
And whoever drags there in a first match sees the stick light up once: "Left thumb aims too."

## 4. Calm camera
**What moves today:** the horizon tips over with every turn and loop, the lens widens with speed, white air lines rush past, and the view shakes on every hit ("Reduced shake" is the only switch for any of it).
**What others do:** Star Fox on Switch 2 can stop the cockpit view turning with rolls; World of Warcraft has a motion sickness setting that keeps the character centred and moves the camera less; Xbox's guideline 117 asks for
shake to be switchable. No study was found on tilting horizons in a third-person flying game, so what follows is our best bet, to be judged by feel.
**One switch, "Calm camera":** no shake, no widening lens, no air lines, and **the horizon stays level while your plane still banks and dives on screen**. The price: no loops while it is on (the nose stops a little short of straight up and down),
because a level view would flip over at the top. Off by default; in Settings > Screen, and it comes up in step 1 of the Crash Course.
**First step is a trial, not a build:** a Studio button that steps through (a) today, (b) calm without the level horizon, (c) calm with it, (d) calm with it and further back. Alan gets sick from it himself, so he is the test.

## Order
1. The camera trial: Alan flies the four and picks. 2. Dragging on the right aims on phones. 3. [The new Customize screen](HANGAR-REBUILD-PLAN.md) (Alan 2026-12-24: before the tutorial). Then: Crash Course steps 1 to 4, played by Alan. 4. The hangar walk, the Range, the chest and the offer.

**My calls, his to change:** the Sticker chest as the prize (he named a sticker chest; he hasn't answered the $3 point), and the name.

Sources: [Xbox guideline 117](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117) ·
[Blizzard on motion sickness](https://support.blizzard.com/en/article/000362342) · [Star Fox settings](https://www.itechguides.com/stop-the-spin-star-fox-motion-sickness-settings-that-help/) (search summaries, not read in full)
