# Bring friends: invite button, invite gifts, a friends Paper bonus, a group ready for later

**Decided:** 2026-11-30 (Alan, on the how-it-works note)  
**Status:** in force; being built

## Decision
- **An Invite friends button** on the main menu and at the desk, opening Roblox's own invite window. Main menu (Alan's
  pick of three): a pinned note in place of the bottom-left crayon drawing, "Bring a friend! A chest for each friend who
  plays", an Invite strip and 5 small chests that fill in as friends join. Desk: one more strip under Missions. Hidden where
  Roblox says the player can't invite. The invite's notification keeps Roblox's default words for now (Alan: "I don't
  know how important it is").
- **Invite gifts.** A new player who came through a friend's invite gets a **Paper chest** once they finish their first
  match, arriving on the gift plane with a note naming the friend ("so they can invite more people"). The inviter is
  paid when that friend has received and opened it, **progressively up to 5 friends**: friend 1 and 2 a Paper chest,
  3 and 4 a Sticker chest, 5 a **Blue Ribbon chest** (Alan: "all the way up until a blue ribbon chest"; the steps in
  between are Claude's guess, in STATE "Decisions to review"). Each new player counts once.
- **Flying with friends: +10% Paper for every Roblox friend in the same match, up to 5 friends (+50%).** Paper only.
- **An invited friend goes straight to their friend.** No tutorial first and no qualifying match (replaces
  [2026-10-17's one-match rule](2026-10-17-real-players-join-instantly.md) for invited players); once there, the game asks if they want
  to play the tutorial.
- **A group: everything built, no group yet.** A Join our group button and a one-time **Sticker chest** for joining,
  switched off until there is a group id in the settings. Alan has no group yet: he would rather the game weren't on
  his personal account (old account, his full name). Roblox can move a game to a group he can publish to
  ([game ownership transfer](https://create.roblox.com/docs/projects/game-ownership-transfer)): a new dev account
  makes the group, the game moves to it. His call, later (it costs Robux to create a group, and our runtime-loaded
  models would need re-uploading under the group).

## Why
"Bring friends" is a standard Roblox thing (Alan, release picks), and every invite is a player we didn't have to find.
The research's strong finding is that "your friends fly this" pulls harder than "everyone does"; invite rewards and
friend bonuses themselves are Roblox practice, not tested research. A finished first match before any reward keeps
fake accounts from farming it.

## Affects
- [Release picks](2026-11-29-release-picks.md); [economy and shop](../systems/economy-and-shop.md) (rewards, friend
  gifts); [saving](../systems/saving.md); matchmaking (rooms) and the tutorial.
