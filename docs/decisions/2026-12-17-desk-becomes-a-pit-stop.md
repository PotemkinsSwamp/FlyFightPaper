# The desk becomes a pit stop: free plane changes, no paid Full refold, a calmer desk screen

**Decided:** 2026-12-17 (Alan)  
**Status:** decided (screen 2026-12-17; the rule, the launch and the wrench 2026-12-18). Built and checked in Play 2026-12-18
at PC and iPhone 16 size; Pit stop is Alan's layered wrench (uploaded). Next: the [hangar you can look around](2026-12-18-hangar-you-can-look-around.md)

## Decision
- **The paid Full refold goes** (Alan: "outdated and poor"; "60 papers kind of a lot ... what does it really do? ... I feel like
  we should just get rid of it").
- **Changing your plane at your desk is free and keeps your life and streak, like a pit stop at a race** ("why should you have to
  keep using the same weapons? ... you should be able to freely move things around if you go to your Hangar"). Health and
  durability stay "at the same level", with "no edge cases, no exploitation".
- **The desk screen is too busy, above all on phones; collapse what can be collapsed** (one Pit stop button that opens).
- **The big plane photo and the stats stay in some form:** they let you see which loadout is which before you pick it ("unless we
  can figure out a way to complete that objective while keeping it dense or collapsed, then we can't get rid of those things").
- **Design it in a clickable mock-up built from the game's real UI pictures, perfect it there, then build it in the game.**

## The screen (Alan, 2026-12-17, picked in the [mock-up](https://claude.ai/artifact/FQGQwkcRe5tqPUFFRFc4bP))
- **Desk: layout A, with Pit stop moved to the left of LAUNCH** ("if the kill feed's going on the right side, so it's not too
  heavy on the right side"). Pit stop shows the plane's name. Repair (only when hurt, "Repair +50") stays on the right where A
  had it. LAUNCH carries the safety time on a plate. Menu gets a red count; Rewards, Missions and Invite friends leave the desk
  (they are on the Menu board already).
- **The friends tag (smiley "0%") goes to the bottom-right corner at the desk, and moves away again while flying** ("because
  that's where the thumb goes"). Mine, to confirm with him: on a PC it stays in the top bar beside Menu (he spoke of thumbs),
  so on a PC Repair sits in the bottom-right corner.
- **Pit stop sheet: the mock-up's first layout on the cream board, with the five photos taped on a strip of the desk's cork**
  ("a middle ground ... I liked the portraits being stuck on the pin board, but I also liked your design"; "you're going too
  far into the Hangar": no wooden frame, no shelf). The tapped plane's big photo and four stat rows (Health, Speed, Lift,
  Boost, with numbers and a weapons line), My planes / Presets, Customize, Fresh plane ("ends your streak"), Fly this biggest
  and last; only X closes it.

## The rule (Alan, 2026-12-18)
- **Yes:** health and repair wear carry as a **share**: half health on a light plane (42 of 85) is half on a heavy one (110 of
  220); swapping back and forth ends on the same health; repair before or after a swap ends the same. The hangar safety
  clock keeps running. Only at your own desk. Fresh plane stays (the only way to clear wear; it ends the streak).
- **No to carrying reload waits:** "unnecessary, no weapon takes that long to reload".
- **Damage credit:** "no to that, only if they dont heal possibly". Read as: the swap itself changes nothing about who gets
  credit; a repair clears it, as on any plane (`repairedAt`). Mine to confirm if he meant the swap should clear it too.
- **PC friends tag:** stays in the top bar beside Menu (phones: bottom-right corner at the desk).

## The launch, the look and the words (Alan, 2026-12-18, after the game build)
- **No LAUNCH button:** tap your plane, flick it up, or press Space, Enter or a controller's A; each plays today's throw
  unchanged ("something more interactive than just pressing a button", optional and obviously optional; "I don't want a
  skill check"; no hold: "if someone wants to get out fast, then you're just kind of inconveniencing them"). A flick also
  draws a crayon swoosh up the screen. A plate under the plane: "Tap or flick your plane to fly" with the safety time.
  A pull-back throw that drives the animation was offered and turned down as too much work.
- **Pit stop in the bottom-left corner, Repair bottom-right (when hurt), nothing near the plane;** the hangar stays mostly
  empty for Update 2's hangar decorating.
- **Pit stop gets a crayon wrench picture** beside its words ("that's how people intuitively know what pit stop means").
  New art: Codex draws 2-3 on see-through sheets, Alan picks, sees it on the button, then his upload go. The old strips
  read as "flat strips, no depth" and "don't match newer screens": show options.
- **Bigger words:** "a lot of very small text": about 18 points on a phone and 30 pixels at 1080p at the least, papers
  grown to fit. (The blur he saw was the mock-up's phone picture, a one-times phone screenshot blown up; the game draws at
  the phone's own resolution: to prove with a phone-size capture.)

## Why
The refold charged for something players should do freely, and it was the only way to change weapons mid-life. On a phone the
desk showed about fifteen things when a normal landing needs LAUNCH and sometimes Repair (design rules: the main action big
and alone, rare things grouped: [design theory](../../.claude/skills/design-theory/SKILL.md), L2 and L13).

## Affects
- [Desks and service](../systems/desks-and-service.md) · [Planes and hangar](../systems/planes-and-hangar.md) ·
  [Menus and HUD](../systems/menus-and-hud.md) · [Tutorial](../systems/tutorial.md) · [VISION](../vision/VISION.md) (its refold line)

All decisions: [decisions](README.md)
