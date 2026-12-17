# A test account on Alan's own live account: everything unlocked or Paper to spend, and the real profile back after

**Decided:** 2026-12-15 (Alan)
**Status:** built; tests with a stand-in for the live save and a Studio Play run passed the same day. Not yet published, so
not yet pressed in the real game.

## Decision
Alan's ask: a Dev button in the real game that unlocks everything, or gives him Paper, "but then if I click it off, it
resets back to my natural profile". Dev menu > Account:
- **Unlock everything (test):** every part, skin and trail, level 50, 100,000 Paper.
- **+100,000 Paper (test):** his own account as it is, with more Paper each press, to try buying.
- **Back to my real account.** The Dev button turns red and says **TEST** all the while.

## How the real save stays safe
The buttons work on a **copy** held in the server's memory. The real profile is set aside unchanged and stays locked to this
server, so autosaves, leaving, moving servers and a crash can only ever store the real one. The copy is thrown away.

## Claude's smaller calls
- Only at the main menu, never in a match; any server move (the practice room too) is back on the real account.
- A match flown on the test account pays that account only, even if he switches back before it ends.
- Robux buys are refused on it; a receipt, a friend's gift or a reward earned before the switch waits for the real one.
- 2x time on the real account stands still meanwhile. The badge, owner counts and beta numbers skip the test account
  (the two plain "match finished" and first-minutes counts still see him, as they always did).
- Studio's own "everything unlocked" account now starts at level 50 too; it had stopped at 34 when the levels were re-priced.

## Asked 2026-12-17: the same for named beta testers (put to him, waiting on his OK; nothing built)
His ask: "give certain accounts a version of their account that has everything unlocked ... specific people ... usually from my friends list."
- **Who:** a list of Roblox user IDs kept in the game's live settings (`ConfigService`, read on the server), so adding or removing one needs no publish. The server
  checks it, never the player's device. Each change to the list goes live only on his go.
- **What they see:** a small Test button at the main menu with the three choices above, and none of the Dev menu's other tools (`Dev` stays the owner's).
- **What changes for them:** on until they switch it off, also after Play moves them to another room and on their next visit (today any move goes back to the
  real account). Every visit starts from a fresh copy: loadouts made on it are not kept.
- **Found while looking:** "everything" leaves out the emotes today, and includes the Secret skin. For testers: add the emotes, leave the Secret skin out
  unless he says otherwise (the time capsule keeps it a secret).
- Matches flown on it earn nothing real: no XP, missions or time capsule goals.

## Why
The Studio button writes straight into the open profile. Live, that would be saved, and a crash would make it permanent.

Rules and code: [saving](../systems/saving.md#the-test-account-the-owner-live).
