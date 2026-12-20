# Alan on his phone: the mechanic's sign, where Back sits

**When:** 2026-12-20, just after midnight. **Where:** the real game (version 2284), on his phone. "It plays well. Everything seems fine."

## What he said, and what changed
1. **"When you click the mechanic, if you click on his sign, it doesn't count. The sign is part of him."** True on phones and PC: the face opened the Pit stop sheet, four spots on the sign did nothing. The sign's tap button was a second
   layer on the same face as its painted paper and never got a tap. **Fixed:** the button lies on the sign's own paper (`HangarWalls`); every spot opens the sheet at two phone sizes and on a PC.
2. **The Hangar's Back on phones: "I don't like where it sits ... kind of atrocious. Move it to the right side of the screen, in the corner."** **Done** on the room and on Customize, where your Paper moved left to make room (`Hangar`,
   `HangarCustomize`). A PC keeps its place.
3. **Loadouts and Presets:** he thought of moving them further from the mic button, then ruled: **leave them where they are.**
4. **He sent a Feedback note: it arrived,** with his phone, 59 frames a second, 41 ms ping, the version and the screens he had opened. The reading tool asked for it by the wrong name at first; fixed.

5. **The new ceiling: yes.** "I did fly up to it. It's fine."
6. **"Why is there a character limit?"** 300 was only what fits the box without scrolling. **Now 2,000,** and the box scrolls as you type.
7. **The daily look at feedback waits until the game is launched** (and the key's delete with it).

## The click check he asked for
"Click every button like a player would ... tap it in places where someone might try to tap it and it doesn't work." Every menu page, the desk, the round's end and the first minutes, pressed for real and away from each button's
middle, on a PC and at an iPhone 16's size ([the tool](../workshop/testing.md#the-click-check)). Found and fixed:
- **Clicks near a button's edge were lost, on every paper button:** it shrinks while pressed, so the pointer let go beside it (4 of 21 spots on Emotes; 21 of 21 now). `PaperUI.onPress`.
- **Training board:** a tap on a lesson's picture went through the board and pressed the main menu under it (Play, Hangar, Settings). The whole card starts its lesson now and nothing behind the board can be pressed.
- **"Leave the match?":** a tap beside Stay opened the Hangar, Settings, Feedback or Boosts under the note. And beside the match menu's clipboard, the goals board and the treasure chest behind it could be pressed; the shop, the chests
  page and the Hangar leaked the same way.
- **The loadout clipboard in the hangar did nothing,** while its twin, the goals board, opens Missions: it opens the Pit stop sheet now, as the mechanic does. The "!" over the chest counts as the chest.
- **Phones:** the scoreboard's Mute all lay under Roblox's own buttons (moved beside the X); on a small phone the match strip covered the scoreboard's column heads; a slider's thin ruler takes a press a little beside it.
- **Tutorial:** a press on a phone's enlarged tap area wasn't counted, so a lesson waiting for Save & fly could wait for ever. The rename pencil takes a press all over.

**Not checked:** a real phone, a controller, tablets, two real players, the lessons step by step, the trail and boost tabs of Customize on a phone (only mapped), and no Robux button was pressed. **His answer on the shop, the same night:** the price on a card buys at once ([decision](../decisions/2026-12-20-fewest-steps.md)), and Back goes back to where you were ([decision](../decisions/2026-12-20-back-goes-where-you-were.md)).

Back to [playtests](README.md)
