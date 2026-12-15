# Phone aim guide: built on Alan's OK (2026-12-14)

## What Alan decided
- "yes" to the [plan](../plan/PHONE-AIM-GUIDE-PLAN.md)'s numbers: on phones, while the thumb steers toward the plane
  being chased, the aim follows its lead ring (70% of its movement) and drifts onto it (at most 15 degrees a second),
  within 10 degrees and 800 studs, eased in over 0.3 s, letting go for half a second when the pilot pushes away;
  a Settings switch "Aim guide", on by default.

- After his phone test the same day (published build): "it barely helps", too easy to shake; it must keep you locked
  on more but still take effort. He OK'd stronger numbers: follow 90% (top 80 degrees a second), pull top 35, starts
  within 15 degrees, full strength within 7; a hard push away still lets go. Then "save and publish".

- After that build on his phone: "doesn't work at all". Measured with a moving test thumb
  ([playtest](../playtests/2026-12-14-aim-guide-real-thumb-and-strong-bots.md)): the guide puts the aim circle on the
  ring more, but the shots go where the nose points and the nose trails the circle, so few more shots land. Offered
  wider shot help, the guide steering the nose, both, or no change: **he picked "Guide steers the nose"** (the guide
  also turns the plane's nose toward the lead ring, not only the aim circle). His words: "your aim is tied to your
  nose, therefore it should have been pulling the nose from the beginning" (it was built on the aim circle: Claude's
  mistake).
- **The design he OK'd (2026-12-14):** the guide pulls the nose (and so the aim) firmly toward the lead ring, but only
  while the thumb is pushing toward it or holding on it ("if you're actively trying, then it should aim you on there
  pretty strongly"), stronger the better the push points at it; it stops at a close zone about the plane's size on
  screen, inside which the pull fades to nothing, so the last placement is the player's ("even if you're a millimeter
  off, your shots are going to miss"). Aim: lift a player new to the phone without lifting an expert past their skill.
  Check before his phone test, in Play: a clumsy test thumb gains a lot, a skilled one a few points, and the skilled
  one with the guide stays below a mouse pilot. **Next: the numbers (pull, close zone, what counts as trying) to him
  first** ("Yes, write the numbers"), then build.
- **His OK on the numbers (2026-12-14, "yes, build it with those numbers"):** trying = thumb on the stick pushing toward
  the ring (straight at it full, sideways half, away none; a thumb at rest counts as holding: full); the pull turns the
  nose at 8 x the gap a second, at most 50 degrees a second; full until the nose is 6 degrees (about 6 mm on a phone)
  from the ring, fading to nothing at 3 degrees, where shots start landing; reach 15 degrees and 800 studs; a hard push
  away still lets go for half a second; the pull comes out of the plane's own turn speed, never extra. Told first: in
  the simulation no setting gives "clumsy gains a lot, skilled a few points" at once (a skilled thumb points at the
  ring more, so keeps the guide on more); these numbers keep the skilled thumb about level with a mouse (clumsy 5% to
  9%, skilled 14% to 24%, mouse 22% of the time shots land). A version that pulls on to 2 degrees was offered and not
  recommended (skilled 38%, far past a mouse).
- **After trying that build on his phone (published version 1958):** the nose ended on the plane, not the marker
  ("the target is where the weapons are... that orange circle is the target, not the actual plane"): the close zone
  stopped the pull 3 to 6 degrees short, and coming from behind that spot is the plane's body. His rules: the guide
  pulls the nose **all the way onto the marker** ("all the way onto the marker, build it", knowing a good phone pilot
  then beats a mouse); the orange ring (primary) by default; steer to the blue diamond (secondary) and it holds you
  there instead, steer back and it returns to the orange ring. The skill is in choosing and switching markers. Built:
  it takes the marker the nose is nearer, switching only once the other is 2 degrees nearer.
- **Next phone test: "it still just doesn't do enough"** ("it should feel like it's kind of flying your plane a little
  bit... almost locked onto this cone, that you have to use a little bit of skill to get it on the target fully";
  "as soon as the plane that you're targeting makes a slight left turn, you've lost it"). Measured with a gentle test
  thumb, the nose stayed within 3 degrees of the ring 42% of a chase and within reach 85%; a real thumb pushes hard,
  and the old way just after a turn read as breaking off. **His OK ("yes, build it with those numbers"):** the nose
  follows all of the marker's own movement; the pull twice as fast (16 x the gap a second, at most 100 degrees a
  second); reach 25 degrees; only pushing away stops it (straight at it or sideways count fully, a thumb at rest too);
  breaking off needs a hard push away held a quarter second, then off half a second; never faster than the plane
  turns; the blue diamond as before.
- **Which marker, with two weapon types (Alan 2026-12-14, after "two weapons break it"):** the orange ring always,
  the blue diamond only while the 2 button is held. Choosing by where the nose was grabbed the diamond on the way to the
  ring when a slow main gun (thumbtack) put the faster gun's diamond in between. Not taken: orange only (the diamond
  never guided); keeping "steer to it" with a quarter-second wait (fixed good thumbs, not clumsy ones, in the sim).
- **A group of planes (Alan 2026-12-14, "yes, phones only"):** the chased plane keeps the ring until the aim circle sits
  on another plane's ring or it leaves the guide's reach. **Taken out the same day:** on his phone the guide "doesn't
  work... seems to me like you broke something", even with one weapon type (switching needed aiming at another plane's
  ring, which isn't drawn). **PC gets no aim guiding** (Alan: "PC players should not have any aim guiding"); it keeps
  only October's 3-degree shot bend (his pick, same day).
- Not taken: a separate hidden skill score per device. Alan: real players will soon fill the rooms, so it would rarely
  matter.

## Why
Phone players could not stay on a weaving plane: the thumb has to chase every wiggle. Shooters on pads and phones solve
it with a follow and a gentle pull that work only while the player is already steering toward the target.

## Calls I made (to review)
- "Pushes away" means a hard push (75% of the stick): with every push away counted, the simulated thumb, a little late
  on a weaving plane, kept the guide off most of the time and gained nothing.
- The follow has a top speed of 40 degrees a second, so follow and pull together stay under half the thumb's 110.

## Affects
[menus and HUD](../systems/menus-and-hud.md) (the aim help), `src/shared/AimHelp.luau`, `src/client/FlightController.luau`,
`src/client/TouchControls.luau`, `src/client/SettingsScreen.luau`, `config/gameplay.json`.

Back to [decisions](README.md)
