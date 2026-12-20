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

## 2026-12-17: the same for beta testers Alan names
His ask: "give certain accounts a version of their account that has everything unlocked ... specific people". His OK the same day, with the emotes and the Secret
skin in ("this is select people that I'm choosing"), and "we have to make sure this is airtight". **Built the same day; live once published and the list is set.**
- **Who:** Roblox account numbers in the game's live settings (Creator Hub > Configs, key `testers`, `{ "Their name": their number }`), so no publish to add or
  remove one. Never a username alone: the number is looked up, and he confirms the person before it goes live. Every change is his go.
- **On the live list** (settings version 2, 2026-12-19): RBXHitman17 and youbroyay, each confirmed by Alan. The list itself lives in the settings, not here. While the game is private a tester
  also needs Play under Studio's Collaborate (never Edit).
- **What they see:** a Test button at the main menu with three choices: Unlock everything, +100,000 Paper, Back to my real account. None of the Dev tools.
- **What they get:** level 50, every part, weapon, booster, skin (the Secret one too), trail and emote, 100,000 Paper, on a copy of their account.
- **It stays on** through room moves and the next visits until they switch it off. Each visit starts from a fresh copy: loadouts made on it are not kept.
- It earns nothing real: no XP, missions or time capsule goals. Robux buys are refused on it.

**Airtight, and how it was tried** (Studio, as a player without Dev rights): off the list, no button, and asking the server straight for it did nothing, also with
the button faked on the own screen; somebody else on the list, nothing; a broken list, or the name taken off, and the player was back on the real account within
2 s at the menu (in a match it ends with their visit); no list or no answer from Roblox means nobody. A tester can't use a Dev tool, nor switch in a match. Bounties,
gifts, receipts and late rewards were already closed to a test copy. Rule tests cover the list, the copy and the real save staying the same.

## Why
The Studio button writes straight into the open profile. Live, that would be saved, and a crash would make it permanent.

Rules and code: [saving](../systems/saving.md#the-test-account-the-owner-and-listed-testers-live).
