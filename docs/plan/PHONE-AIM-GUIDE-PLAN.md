# Phone aim guide: staying on a plane you are chasing

How-it-works note for Alan's OK before any code (2026-12-14). **Approved and built the same day** (what changed while building: [menus and HUD](../systems/menus-and-hud.md)). His ask, in the
[decision note](../decisions/2026-12-14-phone-writing-loading-then-aim-assist.md): like Wings Fight's, "a strong guide"
that keeps you on a plane while you are trying to follow it and lets go when you aren't; never a lock-on.

## What phones already have
- **Bent shots:** within 6 degrees of the lead ring (the spot to shoot at), shots bend onto it (fading from 3 degrees);
  up to 800 studs. A mouse gets 3 degrees.
- **Slowdown:** within 8 degrees of the lead ring the thumb turns the aim at 65% speed, so small moves settle on it.
- **Speed match:** close behind an enemy your speed eases to theirs, so you don't overshoot. Plus the BRAKE button.
- What is missing: nothing moves the aim *with* the plane you're chasing. When it weaves, your thumb has to chase every
  wiggle, and on a small screen it can't. That is the "hard to stay on planes" part.

## What others do
- **Wings Fight:** nothing public about its aim help (searched; no notes, no guides). Alan's own description is the
  best record we have.
- **Shooters on pads and phones** (Call of Duty, Apex, Fortnite, Halo) use three pieces together: slowdown near a
  target (we have it), a **follow** that turns your aim along with a moving target, and a gentle **pull** toward it.
  The fair versions only work while the player is already steering toward the target, and stop the moment they steer
  away ([earlier research](../research/TOUCH-AIM-RESEARCH-2026-10-23.md); Overwatch's console rules; a published
  Unreal aim kit and a Halo wiki describe the same gate). Studies found players accept help they barely notice and
  dislike help that visibly grabs the aim.
- **Roblox's own Aim Assist** (a module in Roblox's shooter templates, November 2025: slowdown, follow, centring) turns
  the *camera* toward tagged targets. Our aim is not the camera (the camera follows our aim circle), so using it would
  mean rebuilding the flight aim around a shooter's camera. The few lines below sit in our existing aim help instead.

## The plan: a follow guide (phones only)
Every frame, for the enemy whose lead ring is nearest your aim (the one with the bracket on it today):
1. **Follow.** The aim turns by itself along with that plane's lead ring: **70%** of the ring's movement across your
   view. Your thumb only has to do the other 30%. This is the "keeps you locked on and guided" part.
2. **Pull.** A gentle drift onto the ring: it closes **2.5 x** the gap per second, never faster than **15 degrees a
   second** (your thumb turns the aim at 110). So a 4-degree miss closes in about half a second.
3. **Only while you're trying.** It works while your thumb is on the stick and you are not pushing away from the
   plane. Push away and it lets go at once, and stays off for **half a second** so you can break off cleanly. Thumb
   off the stick: no guide (the plane flies on, the aim levels as today).
4. **Where it works.** Within **10 degrees** of the ring (full strength inside 4 degrees, fading to nothing at 10),
   up to **800 studs**, eased in over **0.3 seconds** after the plane comes into range, so it never snaps.
5. **Never a lock.** Both pieces together top out well under your thumb's speed, so a deliberate turn always wins;
   a plane that out-turns yours still gets away (the plane's own turn speed is unchanged, only where it's trying to
   point).
6. **A switch.** In Settings, "Aim guide" beside "Speed match", on by default, phones only.

## How it gets checked
- Unit tests for the math (follow share, pull cap, the push-away release, the fade).
- **The numbers:** the fake thumb pilot from the touch tests (a thumb with human-sized wobble and delay) chases a
  weaving bot for a minute, with and without the guide: time with the aim on the plane and hits, against a mouse
  player's. Target: a phone close to a mouse, not above it.
- **Bots are the balance test:** bots don't get it; if phone players start beating strong bots far more than mouse
  players do, the numbers come down (about 25% a step, the usual step in shipped games).
- **Your play on the phone** is the real sign-off.

## Cost
About an hour of building and testing: one new piece in `AimHelp` (pure math with tests), a few lines in
`FlightController`, the Settings switch. No pictures, no uploads.
