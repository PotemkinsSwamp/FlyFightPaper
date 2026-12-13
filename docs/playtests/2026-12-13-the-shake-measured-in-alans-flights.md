# The shake, measured in Alan's own flights (2026-12-13)

Back to [playtests](README.md).

## What happened
- Alan flew the Phantom slowly in the First Fold place, Studio in front, and said "its jittering right now, look".
  Claude measured his flight from a read-only script (nothing driven): the plane's per-frame movement swung between
  about 0.65 and 1.25 of what its speed said, every frame, at 38 frames a second; the view wobbled 0.84 studs.
- Cause: Roblox's Adaptive physics stepped the slow plane at 60 a second (fast ones get 240). Alan set
  Workspace > PhysicsSteppingMethod to Fixed in Studio's Properties (scripts cannot set it) and flew again:
  off by 8%, wobble 0.18 studs, 47 frames a second. Holding the mouse still, the plane sat exactly on its target.
- Alan: "it looks smoother for sure but it still wobbles"; then "the wobble is subtle enough where we can move on".
- He played a full match with bots for the frame check: it passed ([performance](../systems/performance.md)). He saw
  one freeze of about 1.6 s and cannot tell whether it was his busy PC: "I've never noticed a freeze playing on my
  phone". He is saving and publishing the place with the setting.
- Earlier the same day he looked at the coloured kill feed slips ("looks good to me move on") and at the Robux part
  buy note: the sticky note and tape "looks really bad", "something with layers"; the yellow name on a dark plate
  was "incredibly difficult to see"; he picked the blue strip.

## What changed because of it
- [Flight](../systems/flight.md): physics stepping Fixed, in both Rojo project files.
- [Robux part buy note](../decisions/2026-12-05-hangar-buy-row-and-skip-level-price.md): layered paper, white name on a
  blue pinned strip.
