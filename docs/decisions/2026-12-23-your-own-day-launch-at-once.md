# The gift goes by your own calendar, the plane launches at once, no reaction back, a second challenge, a speed match that slows enough (2026-12-23)

**Decided:** 2026-12-23, evening (Alan, after playing live version 2448 on his phone). **Built and tested; not published.**

## What he decided
- **Daily gift:** "if I played 3 p.m. yesterday, and then I come back tomorrow ... even if it's 8 p.m. it should still count because it's the next day."
  A day is now the player's own calendar day, midnight to midnight where they are.
- **A grace day** (later the same evening): "it needs to be more forgiving, as long as it's the next calendar day there should be a grace period." One
  missed day in a row costs nothing and asks nothing.
- **Missions:** the hangar and the menu must say the same, and a goal shown as done must pay.
- **Launch:** "make sure the plane launches immediately and there isn't a lag or a wait". This replaces the "Get ready..." wait of
  [2026-12-15](2026-12-15-aim-locks-last-weapon-smooth-first-launch.md).
- **Reactions:** "you can't send a reaction back for someone sending a reaction"; only a fold gives you one, whichever side of it you were on.
- **Challenges:** after a no you may ask once more; after the second no the button is grey for the round. They can still challenge you.
- **Speed match (phones):** the fastest plane behind the slowest "should brake enough to where I'm like tailing them".

## What was wrong
- **Gift:** the day turned over at midnight in London, 7 p.m. for him, so 3 p.m. to 8 p.m. the next day crossed two days and counted as one missed.
- **Missions:** the hangar added what this match had earned so far to the saved count; the save came only at the match's end. So Claim! showed with nothing to
  claim yet, and the menu showed the old count. "Earn 650 Paper" adds up over matches, which is how it could be done in a small one.
- **Launch:** three waits. Up to 5 s for the student to be in the chair; about 1.4 s for the new plane's folding show, and longer while a repair, refill or refold
  ran (a tap did nothing); and the server dropped a launch sent within 0.35 s of another press, after which the buttons stayed away for 2 s.
- **Reactions:** it was half a chain: a reaction that arrived opened your six again, and bots answered one in four.
- **Speed match:** it never went under 60% of the plane's speed, so a plane of 155 could not get under 93 while the slowest fly 45; it left out a speed pickup and
  a dive; and it let go when the other plane turned more than 30 degrees off the nose.

## Claude's calls inside it (Alan can reverse)
- A launch during a repair, refill or refold finishes that job on the spot, so tapping early skips its few seconds.
- A first launch in the first moments after joining, before the student sits, goes without the throw instead of waiting for it.
- A goal finished mid-match is saved, and can be claimed, at that moment.
- Speed match numbers: down to 25% of your speed (was 60%); it catches a plane within 300 studs and 18 degrees (250 and 12), holds it to 45 degrees (30) and for
  1 s after losing it (0.6). In a simulated minute behind a slow plane (60 against 140, with a speed pickup), a clumsy pilot was behind it 85% of the time, 15% before, and
  flew past it 0 times instead of 5 or 6; when it turns as hard as it can, 44% against 9%, and still past it 3 times.
- The grace is one whole day (`daily_gift.grace_days` in `config/economy.json`), so play Monday, come back any time Wednesday, and the streak goes on;
  the missed day's gift isn't paid. After two or more missed days the "save your streak?" question comes as before, but the first is always free: the free
  save covers the second, 25 Robux each after that. A question the old rule left open over one missed day goes away by itself.
- In the Americas a player may once wait until their midnight for a gift. No streak is lost by the change.
- Missions still turn over at midnight in London (7 p.m. in New York): not asked for.

## Affects
[economy and shop](../systems/economy-and-shop.md), [saving](../systems/saving.md), [desks and service](../systems/desks-and-service.md),
[modes and scoring](../systems/modes-and-scoring.md), [menus and HUD](../systems/menus-and-hud.md), [flight](../systems/flight.md).

Back to [decisions](README.md)
