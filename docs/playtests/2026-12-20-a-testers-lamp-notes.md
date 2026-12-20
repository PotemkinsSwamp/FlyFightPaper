# 2026-12-20 A playtester's note: doubled street lamps, and a lamp crash that said "tree"

## What was played
The live game (version 2312), by a playtester; Alan passed on the message at 2:03 PM.

## What they saw
- "Some of the street corners have lamps like merged together."
- "When you crash into a lamp it says the crashed into a tree message."

## What was found
- **The lamps:** three corners had two lamps 1 to 5 studs apart (of 289 lamps). The town tool put lamps along each street on its own, so where two streets meet, both put one there. The extra one at each corner is removed in First Fold (Studio, not saved by hand; it goes live with the next publish), and `tools/rug.py` now skips a lamp within 12 studs of another.
- **The words:** a crash picks its words by searching the hit part's name, and "s-tree-t-lamp" holds "tree", which was checked first. "Tree" now has to be a word of its own (`src/shared/Lines.luau`); checked in Studio: a lamp crash says "You crashed into the street lamp", a tree still says tree. Checked every other name in the room the same way: none else is wrong.

## What changed because of it
Both fixed in First Fold the same day; live after Alan's publish.

Back to [playtests](README.md)
