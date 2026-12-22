# Update 2 | Make the desk yours

**Paused, 13 December 2026.** The [measured layout](HANGAR-PLAN.md), source for the test fixtures, sizing sheets and both playable examples live here or in the separate UpdateTwoVault next to the checkout. These are the measuring models. No decoration art, placement inventory or status editor has been built. Update 1 does not load this directory.

## Weapon mastery and talent trees

- [ ] Design a talent tree for each weapon. Build on the [original mastery idea](../../docs/plan/PROGRESS-EVERY-DAY-PLAN.md), where folds with a weapon earn mastery for that weapon. Show progress toward the next choice on the report card.
- [ ] Prototype a first branch with meaningful tradeoffs. For example, compare a faster projectile with shorter effective range against a slower projectile with less drop. Test each choice against the base weapon and against new players before settling numbers. Keep skins, sounds and weapon ownership separate.
- [ ] Plan how a pilot changes branches after a balance change. Consider a Paper respec that returns allocated points and preserves earned mastery. Decide the cost, branch limits and how retired talents return their points before building.

This is an Update 2 design task. It does not change the Update 1 Prestige token system or weapon stats.

## Prestige rewards

- [ ] Plan earned hangar themes with a recognizable exterior and coordinated interior. Check visibility from other desks and passing planes.
- [ ] Plan Prestige launch animations for both the full pilot sequence and the skipped launch. Check the release timing and sight lines. Leave rank assignments open until the customization pass.

## Status corner

Give the back corner a purpose even for pilots who own no props. Leave the normal scratches on the desk. Let the owner pick one headline on a two-sided display. Start with tallies as the default. Offer lifetime wins, lifetime folds, folds this round and current place. Label the time period and stat clearly. Use a large total with a small caption, readable in a single pass. Keep selected stats separate from the board's shape. Avoid rotating stats while someone is trying to read them.

Start with one fixed mount. Evaluate other compatible positions only after a flyby test. The choice of a marquee, chalkboard, projector or silhouette signal can be a reward. Every style should support the same stats. Test the back side, tall avatars, low graphics, mobile, twelve desks and an actual second player. Confirm whether the pilot can see the sign from inspection and how close a passing player must fly.

Use the game's authoritative lifetime totals, not just the career goals counters. Mark records that only start tracking in a later season. Never present unknown data as zero. Clear live figures when a round ends. Hide placement where the game has no individual standings. On a desk change remove stale information before showing another pilot's stats.

## Toybox return event proposal

Run a short Toybox Reunion alongside the then-current season. Put the six unshipped decorations on a separate event path. Let new players qualify through play even if they missed the original pass. Consider credit for past Toybox progress only if reliable season records exist. Preserve exclusivity of the original pass skins and trails. No automatic promise of old Premium items, paid reruns or new chest pools.

| Original draft | Event candidate | Fit check |
|---|---|---|
| Free 5 | Block Fort | A or B |
| Premium 15 | Rooftop Railway | Small train at D or full track at C |
| Premium 20 | Claw Catcher | B or C including the claw swing |
| Free 30 | Brick Arch | E framing the entrance |
| Free 35 | Toy Shelf | G/H near the opening |
| Premium 49 | Marble Mania | C including rolling marbles |

Alan moved launch effects to Update 2. Spring Loaded, previously at Premium 30, is a possible event finale. The event itself remains a proposal. Use the throw release or runway exit, never both. Handle skipping, late viewers, simultaneous launches, reduced motion and existing paper particles. Test the lab eruption before promising a full-screen burst.

## Proposed retroactive grants

If the six career decorations return, look up the stable earned IDs once at sign-in and on qualification. Preserve runway, scissors, pennant, globe, scholar and squad for the beacon, gold plane, pennant, globe, honor roll and mural respectively. Review earned Prestige milestones 5, 7, 9 and 10 for optional extra grants. Never require a player to repeat a completed achievement or reset. Use one ownership record per prize. These are ideas pending approval. The old reward tables inside the frozen demos are historical.

## Reopen the test

Open a local place from the sibling UpdateTwoVault folder. The copies preserve the two-map desk check as it ran before the split. Never replace the newer game with either snapshot. DeskFit.luau and desk_fit.py are the isolated kit and installer. The original calling builder is in the history of the two-map fit test. When development resumes, adapt the installer to a fresh disposable build, check the service hooks, then remove all test keys before release.

## My Desk fit test

Use UpdateTwo-Classroom-FlightTest.rbxlx for the original classroom or UpdateTwo-FlightTest.rbxlx for Room 14. Press Play on the main menu. The purple G/H block is the combined left display. At your desk press **V** to cycle through overhead, runway, moving flyby, roof, left wall, right wall and back to the pilot. Press **M** in any inspection view for 13 marks, 20 marks or the real count. Samples affect only the sign and clear on return to the pilot. Reduced motion keeps the flyby still. The [inspector](board/TestDeskTop.jpg) shows both orange launch boxes at full size. The regular desk view keeps them hidden until the launch cue.

**T** runs the character throw. **Y** takes off directly. Tap or press Space to skip during a throw. The normal Launch button follows Settings. In free flight, **B** puts a fresh plane at home for another test in a solo session. No preference changes are saved. See [the checks](../../docs/playtests/2026-12-13-desk-fit.md) and [measurements](HANGAR-PLAN.md).
