# Steam: port the whole game to Unity now, by running the same game (2026-12-15)

## What Alan decided
"Just port over the whole game. Translate everything. Make the game in Unity ... an exact replica of the game, minus a few
things like the Robux purchases and all that stuff ... But you have a full working game in Unity." Codex and concept
pictures are allowed. A handoff about every 400,000 tokens, then keep working.

## How (Claude's choice, for him to reverse)
The game is not rewritten. Unity runs **our own files, screens and effects included**, on a layer that answers the way Roblox
would: parts, screens, sounds, saving, the server and the player's side. Unity does the drawing, the bumping and the keys.

| Why | What it costs |
|---|---|
| 45,000 lines stay the same, so the copy is exact and mistakes are few | The layer has to behave like Roblox, quirks included |
| An update made for Roblox reaches Steam almost by itself, screens included, not just 40% of the code | Roblox's way of drawing limits a screen until we choose to rebuild it for Unity |
| A whole match with bots already ran this way on the first night | Speed has to be watched: one program does both sides' thinking |

## Left out
Robux buying, Roblox friends, parties, badges and reminders, and Roblox's own avatars, songs and free models. Each gets our
own version or nothing, per the [replacement list](../plan/STEAM-PLAN.md#not-ours-outside-roblox-the-replacement-list).

## Affects
- [Steam plan](../plan/STEAM-PLAN.md), sections 8 and 11
- [Change once](../plan/STEAM-CHANGE-ONCE.md)

All decisions: [decisions](README.md)
