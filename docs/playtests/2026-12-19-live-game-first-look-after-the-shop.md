# Alan plays the published game: the Hangar at a match's end, the Toilet Roll that wouldn't launch, pushy bots

**When:** 2026-12-19, evening. **Where:** the real game on Roblox, version 2248 (published 18:03; it held the new shop without its
pictures and boosts without their page). Alan: "problems popping up in the actual published version that don't pop up in the studio".

## What he said, and where each stands
1. **"I was in the hangar when the game ended, so it caused a huge visual problem."** Fixed the same evening; tried by him in the real game (version 2260): works.
   **What he saw:** "weird flickering, like the camera was moving up and down", then the winners' scene, then the vote cards **over the Hangar**: "I couldn't
   vote on anything. And I was stuck."
   **Cause (seen in Studio):** nothing put the Hangar away at a match's end. Its room shows through its own screen, so the winners' name plates and the vote
   cards showed on top of it, but a click on a card landed on the plane hung behind it (it changed his loadout). Both the Hangar and the winners' scene set the
   camera every frame. The flicker itself was not seen here.
   **Now:** every open menu is put away as the match ends, and a build left unsaved is still there next time. Opened during the break, the Hangar ends the
   winners' scene on that screen, and no card shows over it.
2. **"I spawned in with the toilet paper roll plane, and ... it would not let me launch in the hangar."** Fixed the same evening; tried by him in the real game (version 2260): works.
   **Cause (seen in Studio):** the launch words and the tap area are placed round the plane from its corners, and the code stopped if any corner was off the screen.
   The Toilet Roll is big enough for that on a normal 16:9 computer screen, so on a fresh join there was nothing to click and the words sat in the top left corner. Not the
   half-built version's fault: in the game since the plane itself became the launch (2026-12-18), for any plane that big (Bomber, probably Carrier). Space and Enter worked.
3. **"The bots need to challenge people less ... a little annoying. Also reacting a little too much."** Done: a bot asks in about one round in three (was
   every round), sends a drawing after one fold in ten (was one in four) and answers one in four (was one in two). Numbers: `rounds.challenge` and
   `rounds.reactions` in `config/gameplay.json`. His look owed.
4. **Boosts:** "they look good. As long as everything works properly and is tested, then I'm okay to move on."
5. **Go given:** upload the shop's pictures, make the seven "Weekly deal" products with one shared picture.

Back to [playtests](README.md)
