# Phone aim guide "doesn't work at all"; strong bots in a solo game (2026-12-14, live game version 1932, Alan's phone)

## What was tried
Alan played version 1932 (the stronger aim guide) on his phone, alone, on a low-level account.

## What he found
"The aim assist doesn't work now like at all", and high-level bots joined his solo game.

## What changed
Aim guide, measured in Studio Play with a moving test thumb (`DevStick` set every frame from where the lead ring was
0.2 s earlier; a smooth thumb and a "slam" thumb that pushes to the edge), guide on and off in turns in a real match:
- The suspect from the last handoff, the let-go on a hard push away, is not it: it fired on 0 to 2% of frames.
- The guide does act, but in real chases its help is lost in the noise. Time the shots land (red or yellow ring), guide
  on against off, in five runs: 34% / 9%, 2% / 16%, 21% / 14%, and at steering speed 1.8: 25% / 30%. Aim on the ring
  (within 3 degrees): 60/49, 57/41, 49/38, 36/41, 54/62.
- Where the loss is (last run): the aim is within the guide's reach (15 degrees) 91% of the time and on the ring 49%
  (38% without), but the shots land only 21%: the shots go where the plane's nose points, and the nose trails the
  aim circle. The guide moves only the aim circle.
- A real touch runs the same code past the stick; the stick code also steers, which works on his phone.
- Test kit notes in [lessons](../workshop/lessons.md) (planes are named by user id; launch with `FlightAction`).

Strong bots: bots follow the hidden pilot rating, not the account level
([decision](../decisions/2026-12-08-bots-at-players-skill.md)). Possible causes, not yet checked against his account:
an old save's rating was seeded from its lifetime folds per death (a good record against rookie bots seeds a high
rating, the flaw the decision named); a new account rises up to 16 points a fold; bots already seated keep their skill
until folded, and the owner's Dev "High-level bots" stays on for the whole server. Needs his phone account's name to
read its saved rating.

Menu sounds (the same playtest list): fixed, see [sound and effects](../systems/sound-and-effects.md).
