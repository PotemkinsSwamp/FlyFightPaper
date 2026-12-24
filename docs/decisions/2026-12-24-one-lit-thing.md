# One lit thing at a time shows new players the hangar, instead of notes and arrows (2026-12-24)

**Decided:** 2026-12-24 (Alan, in chat: "Yeah, build it"). **Built and tested in the hidden PC version, at a computer's and a phone's shape; not published, not yet tried by Alan.**

## Why
Alan: "we have too much text being thrown at people", but each note is there for a reason: "if we're going to get rid of that text, we have to figure out how to get them to
understand what those texts were showing them intuitively. Something that, like, guides them, like guiding a flock of sheep to it." And no picker: "you unlocked this thing, equip it in the hangar."

## What a new player gets
Nothing pops up during the first match. After the podium, the report card and the welcome chest:
1. **The unlock:** the gun's picture, "You unlocked the Point Popper!", one button: **Equip it**.
2. **The hangar:** the button takes them there. The real gun turns slowly on the mechanic's workbench, in a round light; the rest of the room is dim.
3. **They tap it:** the plane tips its belly to the mechanic, who hops over and bolts the gun on while they watch (2.8 seconds).
4. **The plane is lit:** they tap it and fly.

On their next hangar visit a ready-made plane (the Fighter first) stands there the same way. Tapping it folds it on the desk.

**Gone:** the "Win a new weapon!" bar, the board that dropped in during a first match, the green "Put it on" button, the "Try a different plane!" sheet, the "What next?" card, and the
arrows to the mechanic, Presets and Customize. **Stays:** how to steer, how to shoot, "Take a plane down" / "Finish the match", Launch when down, and the mechanic for whoever taps him.

## Claude's choices, his to change
- **A finished first match always reaches level 2** (`RoundRuntime:queueSettlement`), if it pays any XP. By the live records about a third of new players would have ended a 3-minute match a little short, and found an empty bench.
- **The welcome chest comes only at the end of the first match,** no longer after the first takedown: nothing pops up before that. It is still saved at the first takedown, so whoever leaves early keeps it.
- **The "What next?" card is gone:** a third question between the chest and the gun. Leaving is still on the Menu button.
- **The mode vote waits** while one thing is lit.
- **They can ignore it:** a tap on the plane, or Space, flies as ever, and the gun waits on the bench. Launching halfway through the bolting puts the gun on at once.

## How we'd know it worked
At about 100 new players: still there at 5 minutes (28% before) and a second match played (10% before). Also counted: "unlock card", "bench gun" and "bench plane", each seen and tapped. If fewer than half of
those who see the gun tap it, the light isn't leading them.

Changes parts of [the first 60 seconds](2026-12-23-the-first-sixty-seconds.md) (6, the chest at the first takedown) and [2026-12-05](2026-12-05-first-fold-and-what-next.md) ("What next?"). How it works: [tutorial](../systems/tutorial.md).

Back to [decisions](README.md).
