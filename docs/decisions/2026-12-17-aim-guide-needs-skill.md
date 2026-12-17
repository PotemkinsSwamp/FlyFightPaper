# The phone aim guide must take skill (2026-12-17)

## What Alan decided
After [his phone match](../playtests/2026-12-17-phone-aim-guide-no-skill-and-react-menu.md): the guide needs "some sort of skill"; now "you just hold it and it
jumps from person to person". How is **waiting on his OK**; nothing is changed yet.

## The proposal (Claude, put to him 2026-12-17)
1. **A still thumb gets no help.** Only a thumb steering toward the ring, or along with the plane as it turns (`touch_guide_hold_push`: a push under
   0.15 stops counting as trying; a quarter second of grace, so a small lift doesn't drop it).
2. **You get near it yourself.** Help starts once your nose is within 10 degrees of the ring (25 today), and lets go past 15.
3. **It does most of the work, not all.** It follows 70% of the plane's movement (100% today) and pulls about half as hard (8 x the gap a second, at most
   60 degrees a second; 16 x and 100 today).
4. **No jumping.** When your plane is folded or gone, no help for half a second, and rule 2 again for the next one.

Firmer, if that is still too easy: start within 8 and let go past 12, follow 60%, pull 5 x and at most 40 degrees a second. The numbers of both are in the playtest note.

## What else has to change with it
- The match tip says "Rest your thumb on the stick. It pulls your aim onto the orange ring.": it must say to steer.
- `AimHelp.spec` holds today's rules (a resting thumb is trying; both thumbs three times better): rewrite with a still thumb that must get nothing.
- The hook that stays on one plane stays off ([why](2026-12-15-aim-guide-hooks-one-plane.md)).

## Why
The stronger versions were built because a weak guide "barely helps". Strength while steering was the ask; help without steering came along with it, because a
resting thumb was counted as holding on.

## Affects
[menus and HUD](../systems/menus-and-hud.md), `AimHelp`, `FlightController`, `MatchTips`, `config/gameplay.json`.

Back to [decisions](README.md)
