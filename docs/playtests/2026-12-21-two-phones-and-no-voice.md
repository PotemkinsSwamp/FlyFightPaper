# 2026-12-21: two phones in one match, and no voice

Alan and a friend, both on phones, version 2388, about 22:03 to 22:08. The first time two people were in one live match.

## What he said
1. The friend joined, saw the menu, pressed the beginner match, and **Roblox's own buttons (chat, settings) disappeared**.
2. They left and joined again and were in his match (the scoreboard showed both). **Neither heard the other**, and with the
   mic button on, it never showed that it was picking up sound. Both accounts are 18+ and verified.

## The mic
- The match record puts both in one free-for-all for about 45 s, so the rules let them hear each other. Roblox had told the game that players
  may talk, so the game being private is not the cause.
- **Likely cause, not proven:** the game switched Roblox's default voice off and made the microphones itself. Roblox's page says that works, but
  the same switch is its way to turn voice off for a place, and its phone app has two live switches named after it
  (`HideUIWhenVoiceDefaultDisabled`, `CheckPlaceDisabledWithEnableDefaultVoice`). Also possible: the speaker was not on their own microphone's list.
- **Changed the same night (Alan: "yes, switch to Roblox's own microphones"):** Roblox makes the microphones, the game only sets who may hear each,
  the speaker included ([voice](../systems/modes-and-scoring.md#voice)). In a muted Studio Play the microphone came, took the list, and nothing
  plays it twice; 1,109 tests pass. **Live in version 2392 (22:26). The two of them tried it in one match
  at 22:40: "Okay, that works."**

## The disappearing buttons: fixed (version 2393; Alan, about 22:54: "All right, it works")
- The load diary (`LoadLog`) has the friend's phone: a first visit, about 1,000 files still to come at 22:04:32, "Play beginner match" pressed and the move to another
  room started at 22:04:43, the next room fully loaded only at 22:05:50. So Alan's guess is right: they were sent on while still downloading.
- Nothing in our normal code hides Roblox's buttons but the player list, and Roblox's own code hides its top bar only for its menu or when a game asks.
- **Weak spot found:** through a move Roblox holds our loading screen in its own layer, over its own buttons, until the whole place is in. Its docs show a
  game taking that screen back on arrival; ours never did. Others report the same call leaving Roblox's own messages missing after a move
  ([1](https://devforum.roblox.com/t/100384), [2](https://devforum.roblox.com/t/639711)). That this is what hid the buttons is likely, not proven.
- **Built 2026-12-21:** `first/LoadingFirst` takes the screen back at once, `Loading.show` removes it when the new room's own is up. A made-up arrival in Studio
  handed over with no gap; 1,109 tests pass. Live, the diary shows a phone moved to a beginner room and on to the practice room, both loaded.
- If it happens again: stop handing Roblox our screen (`SetTeleportGui`), at the price of Roblox's own loading screen between two of ours.

Back to [playtests](README.md)
