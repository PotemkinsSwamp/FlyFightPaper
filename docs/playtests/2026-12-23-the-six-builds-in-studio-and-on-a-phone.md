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

Back to [playtests](README.md)
