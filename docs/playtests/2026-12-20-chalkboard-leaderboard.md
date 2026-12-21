# 2026-12-20 Alan looks at the chalkboard leaderboard: "looks good"

## What was played
First Fold in Studio (not published), the evening of 2026-12-20, after the chalkboard leaderboard was built ([decision](../decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md)).

## What he saw
- First build (FredokaOne numbers and title): "the font on it, I don't like. The font does not look written ... it needs to look like it was written by hand with chalk. All of it does." Then: "Why not just use the font we use for everything else? And just make it look like it was written with chalk."
- "You can clip through the chalkboard. That's not okay."
- "Don't worry about the Jupiter" (the hanging planet covers part of the board from the back corner).
- After the fixes (the game's Kalam written letter by letter in chalk, a solid board, silhouettes and 0 on empty places): "looks good".

## What was found
- The board's own parts never collided; two invisible solid blocks now match the board and its tray (`tools/chalkboard_bigger.lua`), checked with the plane's own crash test.
- Studio's pretend names were Studio-only; Studio now reads the live boards without writing, so it shows what the live game will.

Back to [playtests](README.md)
