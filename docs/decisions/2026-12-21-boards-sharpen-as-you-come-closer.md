# Boards sharpen as you come closer; speed fixes 2 to 5: yes

**Decided by:** Alan, 2026-12-21, after reading [where the time goes](../research/WHERE-A-FRAME-GOES-2026-12-21.md).

> "yes, build the boards, scripts, trails and joints fixes. On the board though, if you're going to have it stop drawing
> writing, I wouldn't do that, because then from far away all you would see is just like a bunch of portraits and then a
> black wall. It would look very tacky. It needs to just render a low resolution version that gets sharper as they get
> close."

## What it means
- **A board never loses its writing.** Far away it shows a simpler version of the same words in the same places; nearer,
  the sharper one. Claude had proposed switching unreadable writing off: no.
- The Top Pilots chalkboard has three versions: every chalk streak and smudge; the same letters without them; whole words.
  The tally marks on the desks have two. The plain versions carry the same amount of chalk, measured on captures, so the
  change is not seen. Any new board with a lot on it does the same (`BoardDetail`).
- **The joints fix was measured first and not built:** turning a joint the cheaper way saves less than a hundredth of a
  millisecond a frame in our rooms. Results: [performance](../systems/performance.md).

Back to [decisions](README.md)
