# Boosts wait until you use them (before the beta)

2026-12-19. Alan, after his look at the new shop: "When you earn boosts, they don't go anywhere. They just immediately applied ... You should get to choose
when you apply them. So we need a place where you can find your boosts and apply them when you want. So you can pick and choose whenever, what time of day, how
you want to use it. It's not just constantly applied to your account." And: "This needs to happen pre-beta."

## Decision
- **A boost you get is kept, and starts when you choose to start it.** There is a place in the game that shows the boosts you have, with a way to use each one.
- **Before the beta opens** ([roadmap 31](../plan/BETA-ROADMAP.md)). Not built; the how-it-works note for his yes comes first.

## Today
A 2x XP or 2x Paper boost is added to one running clock the moment it arrives, wherever it came from: the daily gift, the Treasure Map and its wheel, the starter
pack, a friend's gift, the shop. The clock only runs while you are in the game, but it starts at once and can't be held back (`src/shared/BoostClock.luau`).

## Still his to settle (for the note)
Whether boosts bought in the shop wait too; where the place is; what happens to time already running on a save.

## Why
A boost that runs out while you are in the menus or about to leave feels wasted; one you start yourself before a good session feels like yours.

Back to [decisions](README.md)
