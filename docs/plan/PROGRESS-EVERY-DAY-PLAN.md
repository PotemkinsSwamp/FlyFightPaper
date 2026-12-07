# Progress every day plan

**Status:** draft (2026-12-05), reshaped by Alan the same day; no code until he OKs it. His rules: "there has to always be
progress, it has to feel like there's progress every day they play". Corrections: a new player gets a **Paper chest**
to start, not a skin to pick; **weapon mastery** changes only how the weapon fires (range, drop-off, shot speed and
the like), never its look or sound, and needs its **own plan** because it needs so much balancing; level-up rewards
are planned but their numbers (a Golden Star at 50 above all) wait for real players, since our timings come from bots;
more Common and Rare skins and about 4 more Mythicals later ([backlog](RELEASE-BACKLOG.md) H10). Built on the
[Voxel Wars notes](../research/VOXEL-WARS-SHOP-2026-12-05.md) (many small tracks that every fold moves) and the pacing
test (`tools/pacing.py`, backlog D9). Alan is weighing a public beta to measure real players first
([decision](../decisions/2026-12-05-earning-direction-and-beta-idea.md)). Back to [HOME](../HOME.md).

## What the player sees
1. **A Paper chest to start.** A new player's first chest. **How it comes (Alan 2026-12-07, [decision](../decisions/2026-12-07-before-the-beta-engagement.md)):**
   a reward at the end of the first visit's first match, in the Gift Calendar's place (the calendar counts day 1 and
   shows from the next visit). After the report card a paper plane (the main menu's, `mainmenu/ready/plane.png`) swoops
   in carrying the Paper chest on a string and drops it in the middle with a bounce; a crayon banner unrolls above it,
   "Welcome, pilot! Here's a gift for your first match."; one **Open it!** button plays the normal chest opening there.
   Not a yellow note (Alan: "so boring"; it must look welcoming), and not a waiting chest on the menu. Inside: a Skin
   chest's Paper-tier odds. Counted: "opened the welcome chest" joins the first-visit steps. **Stills OK'd (Alan 2026-12-07,
   `.planning/welcome-chest/storyboard.jpg`): "looks fine to me as long as there is animations and sounds and overall
   liveliness".** The banner reads "Welcome, pilot!" (Codex's crayon banner, `.planning/welcome-chest/banner.png`, not
   uploaded); the button "Open your gift!"; the second line was dropped (on its own plate it covered the chest). The
   string is a plain line (Codex's drawn twine ended in a loop like a noose: thrown out). Built on `GiftMoment.luau`'s
   flight, drop and bounce; sounds from the game's own (whoosh, thump); filmed for Alan before any upload. **Built
2026-12-07** ([economy and shop](../systems/economy-and-shop.md), `WelcomeChest`); Alan saw a film and asked for it
bigger and to watch it himself in Studio (dev **Rewards > Welcome chest**, prize included); then the banner's upload.
2. **Weapon mastery** (its own plan, not written yet): each weapon levels from the folds it lands, and its levels
   improve how it fires. The report card shows how close the next level is.
3. **Something on every player level** (numbers held): a little Paper each level and a chest every few levels.
4. **Chests as the way to earn looks.** No exact look is earned. Chests come from the daily gift, weekly cards, the
   playtime treasure's wheel and the level chests, at a rate the pacing test checks. Choosing an exact skin, trail or
   emote is the shop's job; its Paper price is still open.

## The numbers
- Earning (Alan 2026-12-05: about 330 Paper a match "a little bit better"; playtime treasure kept at 2,000): the
  Voxel-Wars-like set, about 3,800 Paper an average hour. Not in the game yet.
- The test's bar: for an average player (1 hour a day), never more than a day without something new (a level, a
  mastery level or a part); a sparing player (30 minutes) no more than 3.

## Why it should work
Players speed up near a goal they can see (goal-gradient, P10, medium), so each track shows how close the next step is.
A first gift that comes before any ask and is worth having works (P4, medium). Several small tracks mean one always
moves (Voxel Wars, seen; not a study).

## How we'll know
Not counted today: matches per player per day, day-2 / day-7 returns, how fast real players level. A beta with strong
telemetry would give these ([decision](../decisions/2026-12-05-earning-direction-and-beta-idea.md)).

## Building it (after Alan's OK)
Level rewards and the starting chest are server rules with unit tests (ProfileService, EconomyRules); mastery waits for
its own plan.

## Related
[Release backlog](RELEASE-BACKLOG.md) D4 (rank-up rewards), D9 (pacing test), H9 (Mythicals), H10 (more skins);
[economy and shop](../systems/economy-and-shop.md).
