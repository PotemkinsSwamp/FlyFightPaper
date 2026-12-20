# Steam: playing online (how it would work)

2026-12-19. **Steps 1 to 3 are built and tested; step 3 waits for Alan to fly it. The rest waits for his go, step by step**
([his answers](../decisions/2026-12-19-steam-online-play-squads-and-voice.md)). No money is spent. Renting servers stays where he put it, [at launch](STEAM-PLAN.md#4-real-servers).

## In short
- **The hard part is already there.** Our Steam game runs as two separate halves, a server and a player, that only send each other packed
  messages. When you play alone both still sit inside one program on your PC. For a room the server half runs by itself and players connect to it over a
  real line: that works since 2026-12-19, on one PC.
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
7. **Talking:** your squad hears you, also between rounds ([voice](#voice)).

The picture for the menu gets its own concept from Astra for your OK before I build the screen.

## Voice
Alan: "There should be voice at launch", with the ideas Roblox didn't allow.

- **Who hears whom** is the table he made for Roblox ([piece 1](PLAYER-INTERACTION-PLAN.md#1-voice-who-hears-whom)): your team in a team round, everyone in Free for All and in the break,
  and for 5 seconds after a fold the two of you hear each other. Those rules are written and tested; only the sound itself was Roblox's.
- **New: last words.** The winner also hears the last seconds *before* the fold, the shout as it happens. Roblox can't play back a microphone, so it was dropped there. Here
  each player's game keeps only the last 5 seconds, in memory, and they are never saved.
- **The game asks once** whether enemies may hear you. Mute is one click, and reporting somebody must be as easy, before strangers play.
- **Settings PC players expect:** which microphone, push to talk or always open, how loud.
- **Text chat** comes last, if at all; he finds it "not really necessary".
- **How it is built:** your PC's microphone, squeezed small, over the same line as everything else. At release
  [Steam's own voice](https://partner.steamgames.com/doc/api/ISteamUser) can do the squeezing. I test it with sound files in place of microphones; two real voices need two people.

How it works in detail goes to Alan in words first.

## Saving
Today your progress is a file on your PC, and a cheater can open it and write "level 50". Online it lives with us, in **the bank**: one small program that
keeps every player's save under their Steam number.

- **The game's own saving code stays.** It already locks a save while somebody is playing and records each purchase once. Only the place it writes to changes.
- **If our server dies in the middle of a match**, you lose at most the last minute or so, never the whole save. A copy of everything is made every day.
- **Stamps and bought things can only be given by the bank**, never by the player's PC.
- **Matches against bots at home** are the weak spot, because they run on the player's own PC. My pick: they count, but the bank never accepts more than
  somebody could really earn in that time. A cheater gains a few levels, which everyone gets by playing anyway, and no cosmetics that cost Stamps.

## What I measured (2026-12-19, this PC)
| Question | Before | Now |
|---|---|---|
| How much is sent to one player during a match | 110 to 140 KB a second | About 30 KB, plus some 3 KB of addresses on the envelopes. The aim was under 30 |
| How much is sent when you join | 12 MB, the whole room; 2.2 MB squeezed | About a quarter MB: only what differs from the room on your disk. The room appears within a second even at 150 ms (aim: 2) |
| How the others move on a bad line | Not possible yet | At 80 and 150 ms with 2 messages in 100 lost: no stops, almost no jumps |
| Do your shots still count on a bad line | Not possible yet | 80% of the test pilot's shots hit on a clean line, 70 to 77% at 80 and 150 ms |
| How hard the server works | 4 to 5 of the 16.7 thousandths of a second there are | 8 to 13 for a room with a program of its own, on a PC that also drew two or three games. **That is more than the cost plan assumed (2 rooms a core).** Step 7 measures it properly, and there is room to make it lighter |
| When somebody joins | - | The server stands still for about a tenth of a second. The others glide through it |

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
| **1. Two programs.** The server half runs on its own, the game connects to it over a real line | A whole match through the line, and every test we have today still passes | **Done 2026-12-19** |
| **2. More people.** Joining late, leaving, dropping out, bots giving up their seats | Three copies and nine bots play a match to the end and into the next | **Done 2026-12-19** |
| **3. Bad internet.** Squeezing, delay, lost messages, one clock for all | The numbers above are met. ★ **You fly it at 80 and say yes** | Built 2026-12-19; **waits for Alan's flight** (the second button on his desktop, "online test") |
| **4. The bank.** Saves, purchases, the limit for matches at home | Every nasty test above, and no save is ever lost | 1 day |
| **5. Rooms and squads of 4.** Finding a room, beginners' rooms, squads with a code | ★ **You OK the picture first.** Then a squad of three stays together for three matches | 1 to 2 days |
| **6. Voice.** Who hears whom, last words, mute, report, the settings | ★ **His yes to how it works first.** Then the right copies hear the right sound file, and nobody else | 1 to 2 days |
| **7. A crowd of robots** | We know how many rooms a machine holds, and so the real bill | half a day |

**Steps 1 to 3 took one evening, not the 3 to 6 days I guessed.** So the rest is probably quicker than it says too. Each step leaves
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
  purpose, so we find out before the rest is built. (Built: the others are drawn where they are by now, worked out from their speed and turn, not where they were.)
- **Cheating.** The server judges every hit, as now. A cheater could still see through walls or aim by machine. Epic's free anti-cheat is for later, before release.
- **Beta changes coming over later.** The online work sits under the game, in the layer that stands in for Roblox, so the newer beta can be laid on top afterwards.
  The places where the two could meet are few: rooms, saves and the friends' bonus.

## Decisions for Alan
All four answered 2026-12-19: start steps 1 to 3 now; squads of 4; matches at home against bots count, with the limit; voice at launch
([decision](../decisions/2026-12-19-steam-online-play-squads-and-voice.md)).

## Related
[Steam plan](STEAM-PLAN.md) · [What Roblox gave us and Steam doesn't](STEAM-ROBLOX-GAPS.md) · [Change-once list](STEAM-CHANGE-ONCE.md) ·
[Invites go](../decisions/2026-12-18-steam-no-invites.md)
