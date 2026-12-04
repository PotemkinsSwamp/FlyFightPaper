# Plane collisions rolled back to before 2026-12-03

**Decided:** 2026-12-04 (Alan)
**Status:** done. The code is back to how it was before 2026-12-03: planes mostly pass through each other again, and
shots rewind as before. Alan, later the same day: keep it as it is for now (not dropped, no new plan yet).

## Decision
- **Roll back every plane collision change since 2026-12-03** (swept paper wings, the one-step sweep, every plane
  drawn and judged where it is now, the eased drawing and its speed fix). Alan: "2 regressions and little benefit".
- **Why:** after the changes, collisions with very fast planes happened off screen where he couldn't see them, so
  they felt unpredictable, and the aim ring was still off at range. Before, planes simply flew through each other.
- **Next, before any new collision code:** a written plan for Alan's OK, or dropping plane collisions. Any new plan
  must keep the aim ring and shots exactly as they are now and show how a collision with a fast plane is seen
  coming on screen.

## What was learned
Measured in Studio Play with 4G lag: Roblox draws other planes about 24 studs behind where they are; drawing them
where they are now brought that to under a stud, but moving them on a client broke their speed there and with it
the aim ring ([lessons](../workshop/lessons.md#planes-where-they-are-now-dead-reckoning-2026-12-04)). The rolled-back
code is in git: commits 7af89b99f, fd3023d37, 3bc7f030b, 9db3803b3 and 7b2063422.
