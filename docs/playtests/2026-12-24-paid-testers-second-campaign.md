# What the second paid campaign wrote (Earnaldo, first 32 of 200, read 2026-12-24, 23:50)

**Who:** the first 32 people to finish a paid 25-minute session of Earnaldo's second campaign, all on version 2503 (published 18:06). No names or exact words here; they are on Alan's Earnaldo page, Feedback.
**How far to trust it:** the same limits as [the first campaign](2026-12-24-paid-testers.md) (paid to answer, many translated), and only 32 people, so a gap of a few people can be chance. Counts are Claude's sorting; one person can be in two groups.
**They really played:** the tracker saw all 32, active 22 to 25 minutes each. It blocked 2 idle sessions, which are not charged. It reported no script errors.

| What they wrote about | These 32 | First 130 |
|---|---:|---:|
| More of something: maps 4, planes 2, buildings, skins, abilities, small games | 8 (25%) | 30 (23%) |
| Steering, aiming or how the plane flies is hard | 6 (19%) | 30 (23%) |
| Teach me how to play, or I needed help | 4 (13%) | 7 (5%) |
| Lag | 4 (13%) | 5 (4%) |
| **Hard to see the other planes** | 3 (9%) | 2 (2%) |
| Boring | 3 (9%) | 5 (4%) |
| Changing the plane or the menus confusing | 2 | 3 |
| Collecting Paper too slow or hard | 2 | 2 |
| Too expensive, or too much sold for Robux | 2 | 1 (tapped) |
| Camera movement disturbing | 1 | 3 |
| Tutorial too long | 1 | 0 |
| **The level-up backpack stuck: dragged the zip, nothing worked** | 1 | 0 |

- **Taps:** average 3.5 (first campaign 4.0); would play again yes 15, maybe 11, no 6. Controls are the most named bad thing: 7 of 32 (22%, was 11%), then too hard 5, boring 4.
- **Who marks it down:** the 17 who wrote in Arabic gave 3.0 on average, the other 15 gave 4.0.
- **When they came:** answers before 8 PM, 16 of 25 in Arabic; after 8 PM, 1 of 7. What that did to the hours is on [the tracker's page](../decisions/2026-12-24-earnaldo-tracker-testers-only.md).

## The next 8 (2026-12-25, 11:45 to 12:40, version 2509)
- **Marks:** 4.0 on average; would play again yes 4, maybe 3, no 1. One of the 8 wrote in Arabic. Nobody named the backpack.
- **Lag: 2 of 8, so 6 of 40 in this campaign (15%; first campaign 4%).** The match records agree that phones are slow: on 2509, 17 of 77 new players on phones were under 20 frames a second (22%), average 33. On 2478 it was 45 of 223 (20%), average 35, and before that 19 of 166 (11%), average 40. The light look was already on for 65 of the 77. Different people came each time, so this doesn't show that a version made it slower; it does show the light look has not been enough.
- **Once each:** flying in the air isn't much fun; didn't know the controls in the first minutes; a bit boring, with planes flying into each other; too hard and pay to win; the rocket is annoying (being hit by it or using it, not said); a bug tapped with no words.

## The stuck backpack: found and mended (2026-12-25)
- **Cause, reproduced on the published code:** the bag opened only at 96% of the zip, and the zip's last bit curves down. A drag along our own drawn arrow stopped at 94.5%, straight left at 95.8%, a little higher at 86 to 89%. The bag looked wide open and nothing came out. The 2026-12-17 fix was about where touches land; this fault was there from the first version.
- **Now:** past 80% the zip runs the rest by itself; the hint comes back after a half drag; the shut bag has an X (what you unlocked is still in the Hangar); and if a card's picture can't be built, the screen closes instead of staying open for good.
- **Checked:** the same three drags open it (hidden PC copy); at iPhone 16 size in the public game's Studio place, with touch input: the drag along the arrow, Open, X, Later and Put it on. All 43 unlock cards build. **Live since version 2506 (2026-12-25, 00:14). Not checked:** a real phone.
- **A second fault behind it, at every new player's first main menu:** the beta's welcome opened on top of the backpack, so both were up and a drag on the welcome reached the zip behind it. Now one at a time: welcome, "Got it", backpack, then the note (`MenuController`, `welcomeDue`; it also holds back a friend's gift and the reward note). Played at iPhone 16 size on the brand-new test account.
- **Not explained:** the tester said nothing else worked, but Open did work from a half-open bag here. Their device isn't known.

Back to [playtests](README.md)
