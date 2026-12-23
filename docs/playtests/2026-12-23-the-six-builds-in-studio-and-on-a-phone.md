# The six builds: phone aim way too strong, a blank hangar, half the room missing on middle graphics

**When:** 2026-12-23, FFP Test's code, as a brand-new player: PC in Studio first, then a phone.
**Who:** Alan.

## What he said, and what it was
| He said | Cause | Now |
|---|---|---|
| Phone aim "insanely way too strong ... It aims for them, it drives for them"; auto-fire should be off, for people to switch on | With nobody steering, a new player's shots landed 99% of the time in the chase test: the guide worked with a resting thumb, and auto-fire shot | A resting thumb gets nothing again (7%); a clumsy thumb that steers 45% (20% before, 80% today). Auto-fire off for everybody until switched on |
| The halfway aim, later that evening: "extremely hard ... you end up fighting with the aim assist" | It let go at every push the wrong way | It keeps up with a caught plane through mistakes ([numbers](../decisions/2026-12-23-easier-aim-that-eases-off.md)) |
| "why is everything blank? In the hangar ... no reason" | Claude hid the boards' words on a first desk, on purpose | They show; the mechanic's sign says "Good luck, pilot!", because a tap anywhere flies there |
| Graphics by hand at about half: "couldn't see the walls and everything" | Roblox then draws only 1,500 studs; the room is 2,000 across | The room's uploaded copy, which is drawn whole, stands in (`LightMode`, "short") |
| "my break got stuck. It just kept saying break" | Held while going down, the brake stayed on for the next plane on the server: the word, and Lift draining twice as fast, no braking | Let go with each new plane |
| "no button for taking you back to your hangar" | Left out in a first match, by Claude's choice | Hangar beside Launch from the first match on |
| No pop-up about the presets | Agreed 2026-12-22, not built: Claude left it out of the six builds | Next |
| Tearing paper and the new hit sounds missing | Agreed, not built: he picks the sounds by ear, and the torn pieces are new uploads | After the pop-up |
| PC aim: "That's pretty good"; self-righting: "good" | | As it is |

## The third aim, online in FFP Test (version 69, about 07:18)
Alan: "it seems to work better", and "all the bots are lagging ... they just freeze", hard to hit; hard to judge the aim because of it. **Cause not known yet.**
- Not his phone: 57 to 60 frames a second. Not a slow connection: 52 and 70 ms delay (90 in the match before). Roblox reported no trouble.
- The bots flew, shot and hit as usual on the server, and between version 68 and 69 only the phone aim changed.
- His shots landed 35% of the time (286 of 828), 20% in the match before (304 of 1,524). One match each.
- Nothing kept how smoothly the server ran, or whether other planes stood still on a player's screen. Both are in the match record from the next FFP Test publish on (`steps`, `still`).

**Next tries (version 70):** the bots were "still lagging everywhere", and "this kind of only happened after we did some changes". The record of the second one (07:33 to 07:35, 132 s):
- Phone: 60 frames a second, worst second 58. Delay 29 ms.
- Other planes stood still on his screen over 0.2 s 53 times; the longest was 1.3 s, **with all of them stopped together**.
- Server: 60 steps a second on average, one second with only 16, longest step 90 ms: too short to explain 1.3 s.
- So the planes' positions reached the phone late, in gaps. Whether the connection or something our game sends causes the gaps is not known. From the next publish the record also says when each gap was and how much data was arriving.
- His shots landed 37% (330 of 890).

**Version 72, phone (07:40) and PC by cable (07:44), and Studio:** no lag in Studio or on the PC to his eye, still on the phone. He can't try mobile data. "The new aim is good." The records:
- **The server itself stalled at the start of both matches:** 1 to 35 steps a second in most of the first 14 s (60 is whole), one step of 3.0 s (phone match) and 3.2 s (PC). After that it ran whole.
- PC: all other planes stood still up to 0.55 s, only in the first 13 s. Phone: 3 s at 10 s in, by the server; and 0.4 to 0.5 s three times at 54 s, when the server ran whole: that part is the phone or its Wi-Fi.
- Version 70's second match, probably on a server already up for a while, had one slow second only. So a fresh server is the suspect. First suspicion, not proved: 203 exact hit shapes built at once as a server starts (`HitShapes.preload`), and the bots' town map (`AirRoutes`). From the next publish each slow second in the record says what the server was busy with.

**PC aim that grows with nearness (3 to 6 degrees), in Studio, about 08:00:** "that's pretty good".

**Version 75, phone, 08:06:** "They were still stuttering, and it felt like the aim assist that we made was worse than when I had played it a few versions ago." The aim: his takedowns had passed 50, where the help ended ([decision](../decisions/2026-12-23-easier-aim-that-eases-off.md#moved-a-little-between-matches-never-under-half)). The stutter: the server's stall is gone, the rest is his phone's connection ([performance](../systems/performance.md)). 836 shots, 28% hit, 7 folds.

**Version 79, phone, 08:41 (93 s, 8 folds, help 99%):** "Okay, it's good." The server ran whole after its first second (longest step 93 ms). Seven gaps on his phone between 37 and 57 s, the longest 1.6 s: still the phone's connection, he didn't mention them this time.

Back to [playtests](README.md)
