# The scoreboard gets its own design, and opening it frees the mouse

**Decided:** 2026-12-16 (Alan, [playtest](../playtests/2026-12-16-bounties-and-the-scoreboard.md))  
**Status:** built 2026-12-16 ([how it works](../systems/menus-and-hud.md)), his playtest next

## Decision
- **In a match the standings are no longer the report card,** but a scoreboard of their own: bigger, names easy to read, only what is useful. The report card stays for
  the end of the match.
- **On a PC, opening it frees the mouse,** so you can click a pilot and open their card (Challenge, Bounty, Mute) without going back to the hangar.
- **Paper earned in a match shows in the counting Paper note,** Most Wanted and bounties too.

## Why
Half the report card is empty or not needed in flight, which squeezes the names. With the mouse locked to the aim, the pilot cards could not be reached at all in flight.

## How it looks: two columns (Alan, the same day, from three pictures)
[His pick](../../.planning/scoreboard/c.png): one wide cream board, every pilot on a torn strip of their own in two columns of six. Click a pilot and a small sheet with
Challenge, Bounty and Mute opens under their strip. A red X closes it; "Mute all" is in the other corner.
- **Why this one:** "C is the cleanest and allows for you to split that up between teamed matches and free-for-all matches. Versus the other ones don't." In a team round
  each team has its own column.
- **Not picked:** [one list](../../.planning/scoreboard/a.jpg) and [a list with the pilot's card beside it](../../.planning/scoreboard/b.jpg). Of that card: "it's just
  taking unnecessary space". So no card with a plane picture and level beside the list.
- **While it is open your plane keeps flying and can be hit** (Alan: "It should keep flying. And it should be hittable").

## What the picture left open (Claude's calls, to correct if wrong)
- A long name with a tag: the tag goes under the name, so the name stays big. On a PC from 11 letters, on a phone from 7.
- A button that can't be used now is grey and says why, instead of disappearing.
- A teammate opens with Mute only; your own strip doesn't open; a muted pilot wears a grey MUTED tag.
- Every pilot has a place of their own: equal points go by folds, assists, then fewest crashes. The match strip follows the same order (it gave everybody with 0 points "1st").
- On a phone there is no SCOREBOARD title: the match strip lies there, and the strips are a finger high.

## Built from what we have (Alan, the same day)
"We pretty much have all of those assets, they just need to be recolored and rearranged." Claude had Codex draw new papers and uploaded four pictures on his yes, without saying they
were new. They are out of the game again; on Roblox they lie unused (79729733125406, 106983833541872, 119046526638171, 126077025596438).
- **Pins:** "The under name buttons don't need pins, not every strip of paper needs [them]. That's too many." Only the title keeps its two blue ones.

## Affects
[Menus and HUD](../systems/menus-and-hud.md) · [interaction plan](../plan/PLAYER-INTERACTION-PLAN.md). Replaces the "same card" part of Tab's live standings (2026-11-06).

Back to [decisions](README.md)
