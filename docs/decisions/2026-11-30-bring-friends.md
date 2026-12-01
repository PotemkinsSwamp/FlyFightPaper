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

## Edge cases (Alan, 2026-11-30, later)
- **The friends' 10% counts live:** each piece of Paper earned during a match gets +10% for every friend in the match
  at that moment (Paper is paid as you play); when a friend leaves, their 10% stops. The end-of-match bonus gets it for
  the friends still there. (Fallback if live counting can't work: the whole match, and the next match without them has none.)
- **Friendships made mid-session don't count until one of you rejoins** (Alan: "you shouldn't be able to just add people
  randomly and get extra points"). Friends are checked when a player arrives in a server, never again.
- **No time limit** on an invite: it counts whenever they join through it (Roblox's invite link never expires), as long as
  they had never finished a match before.
- **Fake accounts: allowed** (Alan: "let them. That's how much they love the game"). The cap of 5 stays (later replaced: the chests repeat after 5, below).
- **The first match must be a real one** (the player actually flew and fought: the beginner rooms' "qualified" test), and
  the game tells them so.
- **A welcome note for an invited player** on their first arrival: who invited them and how to get their gift (play one
  real match). New screen piece: its look goes to Alan first.

- **The welcome note's look (Alan picked B of three):** the sticky note ("Sam invited you!", the friend's face, "Let's
  fly!") with the real Paper chest beside it, taped shut with a "From Sam" tag; after the note the chest stays pinned on
  the main menu board until the first real match, then the gift plane opens it as before. (A was the note alone; C the
  gift plane right away, which would play the big moment twice.)

- **After seeing the built pieces (Alan, 2026-11-30, night):** "Okay", then:
  - **A player with no invite sees the crayon drawing, not the chest** (already so: the chest shows only while an invite
    gift waits).
  - **Inviter chests repeat forever:** friend 6 starts again at Paper (Paper, Paper, Sticker, Sticker, Blue Ribbon, then
    again), each friend once; replaces "the cap of 5 stays". Alan chose this over a stop at 10 or 20 knowing fake
    accounts could farm it (each must play a whole real match and open its chest).
  - **A "See how it works" button on the invite note** opens a screen in the game's paper style that explains it all:
    you invite a friend, they play one full match and get their gift, once they open it you get yours; what each friend
    pays (the 5-chest round), that it starts again after 5, and the friends' +10% in a match.
  - **Not just for kids** (Alan, on the screen's look): "you are catering too much to kids because of the theme when
    plenty of teenagers and adults play roblox as well." The screen keeps the paper theme but reads plainly; its look
    goes to Alan before it's final.

- **The "See how it works" look (Alan picked C of three, later that night):** the invite note itself flips over
  ("I like the idea of the invite note flipping over, like the whole note"), Invite still at the bottom, words big
  enough on phones. Built: a blue "See how it works" strip in the small line's place, the whole note tappable; the back
  grows as it turns. Alan looked at it himself: "It looks fine... that works" (no picture round needed).
- **Inviter chests: the thanked-friends list stops at 200** (40 rounds) so the save can't grow without end; told to Alan.

- **The friends tag (Alan, same night):** a crayon smiley and the friends' bonus ("0%" to "+50%"). Where: on a PC beside
  the Menu strip in a match and under the photo on the main menu (the photo a little smaller); on a phone under the
  right-hand strips on the main menu (they're a little smaller), bottom-right at the desk, bottom-left while flying ("we
  don't want it overlapping with things"). A tap invites on the menu and at the desk, never in flight, where it fades
  almost out. Invites from it count for the gift like any other. Alan: "ok its good".

## Why
"Bring friends" is a standard Roblox thing (Alan, release picks), and every invite is a player we didn't have to find.
The research's strong finding is that "your friends fly this" pulls harder than "everyone does"; invite rewards and
friend bonuses themselves are Roblox practice, not tested research. A finished first match before any reward keeps
fake accounts from farming it.

## Affects
- [Release picks](2026-11-29-release-picks.md); [economy and shop](../systems/economy-and-shop.md) (rewards, friend
  gifts); [saving](../systems/saving.md); matchmaking (rooms) and the tutorial.
