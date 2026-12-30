# The first desk asks: "Play now, learn later" or "Quick lesson now" (2026-12-29; built, not published)

**What Alan decided:** a brand-new player is asked at the desk before the first flight, in words close to "quick lesson now" or "play now and learn later", "and then it comes back up later". The offer after the first match, with the chest, stays.
**Why:** the Crash Course is offered only after a first match, and about 41% of new people (693 of 1,684 on versions 2509 to 2516) leave during it: "we have a lot of people leave before the match is done because they get confused on how everything works".

**How it works**
- Two buttons under the plane and nothing else. A tap that misses both does nothing; tapping the plane, Space or A still flies.
- **Quick lesson:** the flying half of the course (steer and shoot, Lift, brake turn, boost, fly home and repair), five steps, then straight into a match with no card. No eraser and no hangar. It opens in a practice room of its own, so there is a room change before and after it.
- **After the first match** everybody is offered the Crash Course and its chest. Whoever had the quick lesson goes on from the hangar half ("Now the hangar!").

**Claude's proposal, agreed in the same talk:** only half of the new players are asked (`BeginnerRules.asked`), and after about four days `tools/read_matches.py` shows which half finished a first match more often ("asked at the first desk", "not asked"). Testers always see the question.
**The doubt:** on [2026-12-26](2026-12-26-crash-course-offer-and-languages.md) he left the question out because every step in the first 60 seconds can lose people; and 258 of the 693 who left had already taken a plane down, so confusion is not the whole reason.

How the course works: [tutorial](../systems/tutorial.md). Back to [decisions](README.md)
