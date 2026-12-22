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
  plays it twice; 1,109 tests pass. **Not published. Only two people live can prove it.**

## The disappearing buttons: open
"Play beginner match" moves a player to another server, with our loading screen shown through the move. Nothing in the game's normal code hides Roblox's
buttons but the player list. Other developers write that Roblox takes its top bar off for a move and puts it back on arrival; the guess is that it
never came back. Asked Alan: were they back after the friend joined again?

Back to [playtests](README.md)
