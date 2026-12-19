# Steam: playing online (how it would work)

2026-12-19. **A plan only. Nothing here is built until Alan says go.** He asked for it the same day: friends, squads and saving are part of
it, and no money is spent. Renting servers stays where he put it, [at launch](STEAM-PLAN.md#4-real-servers).

## In short
- **The hard part is already there.** Our Steam game runs as two separate halves, a server and a player, that only send each other packed
  messages. Today both sit inside one program on your PC. Online play means putting a real internet line between them and letting the server
  serve twelve people instead of one.
- **It can all be written and tested on this PC for $0**, with several copies of the game open and a made-up bad connection.
- **Only the last bits wait for money:** real Steam names and invites (Valve's $100), and rented machines (launch).

## What the player gets
1. **You press Play and you are in a room with people.** Beginners land with beginners, as on Roblox
   ([the rule](../decisions/2026-12-03-beginners-rooms-and-friends-first.md)). Bots fill only the empty seats, and one leaves when a person comes in.
2. **No server, no problem.** If ours is full or can't be reached, the match starts at once on your own PC against bots, and one line says so.
   Lessons and the Range always run on your own PC.
3. **If your connection drops**, your plane flies on for a moment, then a bot takes the seat. You get it back, with your points, if you return to the same match (new: Roblox doesn't do this).
4. **Your name** is your Steam name, over your plane and in the standings.

## Squads
The Roblox invites are gone from the Steam game, and Alan asked for "a squad or party system ... I don't know, something". This is my idea of it:

1. **On the main menu** your photo sits beside three empty seats. Click an empty one and your Steam friends list opens. A friend who says yes appears
   in the seat, with their student and level.
2. **You stay together.** Whoever is the leader presses Play and all of you go into the same room. Between rounds nobody is split up.
3. **Same team** in Team Deathmatch and Airspace Control. In Free for All you are against each other, like everyone.
4. **Friends come before levels**, as on Roblox: a beginner in a squad goes where the squad goes.
5. **A short code** does the same job without the friends list ("join with code"), for someone you only know from Discord. It is also how I test squads
   before we have a Steam account.
6. **The +10% Paper** for flying with a friend comes back, for squad members in your room.
7. **Talking:** no voice and no text chat at launch. The quick reactions you have today stay. Steam friends can already talk to each other through Steam itself.

The picture for the menu gets its own concept from Astra for your OK before I build the screen.

## Saving
Today your progress is a file on your PC, and a cheater can open it and write "level 50". Online it lives with us, in **the bank**: one small program that
keeps every player's save under their Steam number.

- **The game's own saving code stays.** It already locks a save while somebody is playing and records each purchase once. Only the place it writes to changes.
- **If our server dies in the middle of a match**, you lose at most the last minute or so, never the whole save. A copy of everything is made every day.
- **Stamps and bought things can only be given by the bank**, never by the player's PC.
- **Matches against bots at home** are the weak spot, because they run on the player's own PC. My pick: they count, but the bank never accepts more than
  somebody could really earn in that time. A cheater gains a few levels, which everyone gets by playing anyway, and no cosmetics that cost Stamps.

## What I measured (2026-12-19, this PC, the current version)
| Question | Today | What it needs |
|---|---|---|
| How much is sent to one player during a match | 110 to 140 KB a second, 60 times a second | Squeezed like a zip file it is about a third; 30 times a second instead of 60 about halves that again. Aim: under 30 KB |
| How much is sent when you join | 12 MB: the server describes the whole room. 2.2 MB squeezed | Both sides already have the room on their disk, so only what changed has to be sent. Aim: under 2 seconds to join on an ordinary line |
| How hard the server works | About 4 to 5 of the 16.7 thousandths of a second there are, on one core, with one person and eleven bots | That is 3 rooms a core on this PC. The cost plan assumed 2, so it still holds. With twelve people: not measured yet, step 6 does it |

## How it is tested without servers or money
- **One server program without a window, and several copies of the game**, all hidden on this PC. Three full copies at once is the most this PC takes today,
  so the rest of a crowd are small copies that fly but draw nothing.
- **A made-up bad line:** 40, 80 and 150 thousandths of a second of delay, and two messages in a hundred lost.
- **Nasty tests:** pull the plug in the middle of a match, join in the last ten seconds, log in twice, kill the server while it saves.
- **You fly it yourself** with the delay switched on. That is your gate: does it still feel like our game from 80 away?
- **Not possible on one PC:** real Steam invites (one Steam account a PC), and lines from other parts of the world.

## The steps
| Step | Done when | My guess |
|---|---|---|
| **1. Two programs.** The server half runs on its own, the game connects to it over a real line | A whole match through the line, and every test we have today still passes | 1 to 2 days |
| **2. More people.** Joining late, leaving, dropping out, bots giving up their seats | Three copies and nine bots play a match to the end and into the next | 1 to 2 days |
| **3. Bad internet.** Squeezing, delay, lost messages, one clock for all | The numbers above are met. ★ **You fly it at 80 and say yes** | 1 to 2 days |
| **4. The bank.** Saves, purchases, the limit for matches at home | Every nasty test above, and no save is ever lost | 1 day |
| **5. Rooms and squads.** Finding a room, beginners' rooms, squads with a code | ★ **You OK the picture first.** Then a squad of three stays together for three matches | 1 to 2 days |
| **6. A crowd of robots** | We know how many rooms a machine holds, and so the real bill | half a day |

**Together about 5 to 9 days like the last ones.** That is a guess from how long the shop and the port took; after step 1 I will know better. Each step leaves
the game playable, and playing alone against bots keeps working the whole time.

## What we build on
- **The line: Unity's own network piece** (Unity Transport). It comes with the Unity we have, so there is nothing to download, and it can fake a
  [bad connection](https://docs.unity3d.com/Packages/com.unity.transport@6.6/manual/pipelines-usage.html) for testing. This replaces Fish-Net in the older plan: that add-on
  is for games that still need their two halves written, and ours are.
- **At release the same messages go over [Steam's own network](https://partner.steamgames.com/doc/features/multiplayer/steamdatagramrelay).** It hides players' and servers'
  addresses, so nobody can be attacked, and it only works for games on Steam. I keep the line behind one small file, so swapping it is one change.
- **Finding a room: our own rules.** They are written already and only need a shared list of open rooms, which the bank keeps. Epic's
  [free matchmaker](https://onlineservices.epicgames.com/licensing) stays a spare for the day Epic's store or consoles join.
- **Who you are:** [Steam's signed ticket](https://partner.steamgames.com/doc/features/auth), checked by the bank, so nobody can pretend to be you. Until the Steam account exists, a test name.

## What waits, and for what
| Waits for | What |
|---|---|
| The Steam account ($100, your hands) | Real names, the friends list, invites, achievements, real purchases |
| Launch | A rented machine, its daily backup, the crowd weekend |
| A Linux version of the server | Rented machines mostly run Linux, not Windows. Our script runner needs a Linux version and Unity an extra free piece. Both are downloads, so your go then |

## What can go wrong
- **The feel.** You fly on your own PC, so your plane answers at once. What changes is everyone else: they are drawn a little late, as on Roblox today. Step 3 is early on
  purpose, so we find out before the rest is built.
- **Cheating.** The server judges every hit, as now. A cheater could still see through walls or aim by machine. Epic's free anti-cheat is for later, before release.
- **Beta changes coming over later.** The online work sits under the game, in the layer that stands in for Roblox, so the newer beta can be laid on top afterwards.
  The places where the two could meet are few: rooms, saves and the friends' bonus.

## Decisions for Alan
My pick comes first.
1. **Start steps 1 to 3 now**, or wait until the beta and Update 1 are settled?
2. **Squads of 4.** Teams are 6, so four friends still meet other people. The other choices are 2, 3 or a full 6.
3. **Matches at home against bots count, with the limit.** Or they are only practice and give nothing.
4. **No voice or text chat at launch.**

## Related
[Steam plan](STEAM-PLAN.md) · [What Roblox gave us and Steam doesn't](STEAM-ROBLOX-GAPS.md) · [Change-once list](STEAM-CHANGE-ONCE.md) ·
[Invites go](../decisions/2026-12-18-steam-no-invites.md)
