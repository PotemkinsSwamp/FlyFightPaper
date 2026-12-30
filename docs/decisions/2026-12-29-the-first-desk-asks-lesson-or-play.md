# The first desk asks: the Crash Course, or play now and learn later (2026-12-29; built, not in the public game)

**What Alan decided:** a brand-new player is asked at the desk before the first flight, in words close to "quick lesson now" or "play now and learn later", "and then it comes back up later". The offer after the first match, with the chest, stays.
**Why:** the Crash Course is offered only after a first match, and about 41% of new people (693 of 1,684 on versions 2509 to 2516) leave during it: "we have a lot of people leave before the match is done because they get confused on how everything works".

**How it works** (changed the same night; the first version, a "quick lesson" of the flying half only, was FFP Test 257)
- **A pop-up** (`CrashOffer.start`) a moment after the desk is seen: "Want a 3-minute Crash Course to learn how to play, with a reward? Or play now and learn later?", the chest and its price, **Crash Course** and **Play now**, two buttons of one size. Play now flies at once. The first try, two buttons under the plane, went unseen: "No one's really gonna see them. ... It needs to be a pop-up."
- **It is the whole course, with the chest.** Alan picked the quick lesson and took it for broken: "It only did the flying part. ... Didn't even give me a reward."
- **The end leads straight on:** "after the crash course is done, it immediately sends you back to the beginner match and then gives you the reward". No card: you are at your desk in the match, and the chest comes there (0.2 s and 0.8 s in the test copy). Skipped or flown again: straight to the desk too.
- **No room change for a beginner alone in their own room** (`Matchmaking:alone`, `RoundRuntime:lessonRoom`): the bots leave, the match and its clock wait, and all come back after. The move to a practice room had taken 12 to 14 s, with a loading bar that stood still: "was it stuck? ... that might have made me leave". Somebody else in the room, or a regular player: still a practice room of its own, and the bar now creeps on to half way during a move.
- **After the first match** whoever chose to play is asked, in his words, "Now that you've played, want to do the Crash Course for a reward?"
- **To watch:** once [beginner rooms are open to other beginners](2026-12-29-beginners-face-each-other.md), fewer are alone, so more lessons will need the move again.

**Being talked through again (Alan, 23:40, after version 258 was saved; nothing built):** with other beginners in the room the lesson can't stop the match for everybody. He wants the quick lesson back: under a minute, the basics and the eraser missile, then the beginner match; later "finish the Crash Course for a reward", or the whole course for whoever skipped the lesson. The reward is only for the whole course. And the whole should be shorter than 3 minutes, or never let the attention go.

**Claude's proposal, agreed in the same talk:** only half of the new players are asked (`BeginnerRules.asked`), and after about four days `tools/read_matches.py` shows which half finished a first match more often ("asked at the first desk", "not asked"). Testers always see the question.
**The doubt:** on [2026-12-26](2026-12-26-crash-course-offer-and-languages.md) he left the question out because every step in the first 60 seconds can lose people; and 258 of the 693 who left had already taken a plane down, so confusion is not the whole reason.

How the course works: [tutorial](../systems/tutorial.md). Back to [decisions](README.md)
