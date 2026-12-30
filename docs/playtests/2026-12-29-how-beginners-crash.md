# How beginners crash when it is so hard to crash (2026-12-29)

Alan: "It's actually so hard to crash. ... I had to continuously fly into the same building. So unless they're crashing because they're already low health, like, I don't understand how people are crashing."

**He is right on both counts: nobody dies from one wall, and they are low on health. The walls did that, not the enemies.** From our match records: 805 first matches ever on versions 2515 and 2516, beginner rooms.

| | |
|---|---|
| Walls hit head-on | 2 a minute of flying, so one every 30 seconds |
| Walls hit for each crash that ended a plane | 3.5 (the last one most likely counted in) |
| What one hit costs | a quarter to half of full health (`combat.beginner_wall`) |
| Health coming back by itself | never; only by landing at the desk and repairing. **85% never repaired** |
| Damage from enemies in the fight before the crash | none in 71% of crashes, under 12 in 25% |
| Hit 3 walls or more in the first match | 59% |
| Phone or tablet | 95% (450 phones, 312 tablets, 43 PCs) |

- **What happens:** a bump, half a minute of flying, another bump, and the third or fourth ends the plane. Each one alone feels harmless.
- **Not only slow phones:** at 50 frames and more they hit as many walls (2.0 a minute) as at 20 to 35 (2.1). PC players hit 1.6; only 43 of them.
- **The help near walls was on** (99% of full strength for the middle player), and they still hit two a minute.

**Not known:** whether the hits come one after the other on the same building or spread out; the record counts them without the time. A plane that keeps pressing into a wall pays again every second, so some may lose everything in three seconds. Shallow scrapes cost health too and aren't counted here.

## Idea (Claude's, not agreed)
**In beginner matches health comes back by itself after a few seconds without a hit,** as in Call of Duty. Flying into the same building again and again still ends the plane, so [crashing stays real](../decisions/2026-12-22-beginner-rooms-forgive-walls.md), but three bumps in two minutes don't. If the hits turn out to come right after each other, this won't help and the push away from the wall has to be stronger. So the record should keep the time of each hit first, or with it.

Back to [playtests](README.md)
