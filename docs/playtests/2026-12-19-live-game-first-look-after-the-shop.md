# Alan plays the published game: the Hangar at a match's end, the Toilet Roll that wouldn't launch, pushy bots

**When:** 2026-12-19, evening. **Where:** the real game on Roblox, version 2248 (published 18:03; it held the new shop without its
pictures and boosts without their page). Alan: "problems popping up in the actual published version that don't pop up in the studio".

## What he said, and where each stands
1. **"I was in the hangar when the game ended, so it caused a huge visual problem."** Open, not reproduced yet. A strong clue from the code: the
   Hangar's 3D room takes the camera on every frame (`HangarStage` `step`, `aim`) and so does the winners' scene (`WinnersCutscene`), and nothing
   puts the Hangar away when the results begin (`RoundEnd`, `MenuController`). Try it: Dev > Match > end the match with the Hangar open.
   **What he saw (asked, same evening):** he was in the Hangar as the match ended. "Weird flickering, like the camera was moving up and down", not on its
   usual path. Then the winners' scene ran as normal. Then the vote cards came up **over the Hangar**: "I couldn't vote on anything. And I was stuck. I couldn't
   leave the hangar or anything until the next game had started." The menu that "wasn't popping up right" was this one too.
2. **"I spawned in with the toilet paper roll plane, and ... it would not let me launch in the hangar."** Open, no cause known.
   **What he saw:** he pressed Play and came in with the Toilet Roll he had picked before. No "Click or flick your plane to fly" and no way to fly. The mechanic
   could be clicked, and presets switched, and it still would not go. Leaving the match and pressing Play again fixed it.
   The Toilet Roll Gunship is a ready-made plane. Check it in Studio and on the live game, which had half-built code in it then.
3. **"The bots need to challenge people less ... a little annoying. Also reacting a little too much."** Done: a bot asks in about one round in three (was
   every round), sends a drawing after one fold in ten (was one in four) and answers one in four (was one in two). Numbers: `rounds.challenge` and
   `rounds.reactions` in `config/gameplay.json`. His look owed.
4. **Boosts:** "they look good. As long as everything works properly and is tested, then I'm okay to move on."
5. **Go given:** upload the shop's pictures, make the seven "Weekly deal" products with one shared picture.

Back to [playtests](README.md)
