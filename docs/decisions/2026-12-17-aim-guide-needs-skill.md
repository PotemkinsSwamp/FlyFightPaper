# The phone aim guide must take skill (2026-12-17)

## What Alan decided
After [his phone match](../playtests/2026-12-17-phone-aim-guide-no-skill-and-react-menu.md): the guide needs "some sort of skill"; now "you just hold it and it
jumps from person to person". He OK'd the four rules below the same day ("a still thumb gets no help ... that was a little overpowered"; "1 through 4, I
agree with all of it"). **Built the same day, and approved after he tried it: "the aim is good now. It works."** The firmer numbers are not needed.

## The rules
1. **A still thumb gets no help.** Only a thumb steering toward the ring, or along with the plane as it turns (`touch_guide_hold_push`: a push under
   0.15 stops counting as trying; a quarter second of grace, so a small lift doesn't drop it).
2. **You get near it yourself.** Help starts once your nose is within 10 degrees of the ring (25 today), and lets go past 15.
3. **It does most of the work, not all.** It follows 70% of the plane's movement (100% today) and pulls about half as hard (8 x the gap a second, at most
   60 degrees a second; 16 x and 100 today).
4. **No jumping.** When your plane is folded or gone, no help for half a second, and rule 2 again for the next one.

Firmer, kept for if that is still too easy on his phone (numbers only): start within 8 and let go past 12, follow 60%, pull 5 x and at most 40 degrees a second. The numbers of both are in the playtest note.

Claude's calls inside it: steering well means toward where the ring is going (0.15 s ahead), so on the ring it means turning with the plane; a push away
gets no grace; planes crossing don't start the half second, only a fold does.

## What came out
- `AimHelp.spec`, one weaving plane, share of the time shots land: still thumb 7% with and without the guide; shaky 5% to 22%; skilled 13% to 57% (it was
  47% and 86%); mouse 21%.
- In a real match in Studio (phone layout, a scripted thumb, 6 degrees off the ring each time): steering ended 1.2 s later on target 8 times in 14; a still
  thumb drifted to 9 degrees and was on target 3 times in 15.
- The match tip now says "Steer toward the orange ring. Get close and it pulls your aim on."
- The hook that stays on one plane stays off ([why](2026-12-15-aim-guide-hooks-one-plane.md)).

## Why
The stronger versions were built because a weak guide "barely helps". Strength while steering was the ask; help without steering came along with it, because a
resting thumb was counted as holding on.

## Affects
[menus and HUD](../systems/menus-and-hud.md), `AimHelp`, `FlightController`, `MatchTips`, `config/gameplay.json`.

Back to [decisions](README.md)
