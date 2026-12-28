# Creators who make our videos get everything unlocked on their own account (2026-12-27, live)

**Alan:** "I don't want ... the test button that's in the corner to be shown when they're recording ... Let's not give them the test panel. Let's just unlock everything for them in the game. Except the noob skin. Do not give them the noob skin. Keep it a secret on their account. But give them all the skins and all the trails, and then just give them a bunch of upgrade tokens and a bunch of paper. And then give them like 2 times XP and stuff."

This replaces the [test account](2026-12-15-live-test-account.md) for creators. That one stays for beta testers.

## What they get, on their real save, for good
- Every skin and trail **except the Noob Blade and its trail.** Both stay the "???" card everybody else sees.
- Every weapon, booster and plane part, whatever their level.
- Every emote (Claude's reading of "unlock everything for them in the game"; Alan can take it back).
- Claude's amounts for "a bunch": **72 upgrade tokens** (enough to take all 24 plane parts to Mint) and **100,000 Paper.**
- **2x XP and 2x Paper,** always on.
- Claude's pick: **their level stays their own,** so 2x XP does something and level-ups can be in the video.
- **Nothing on the screen:** no button, no "TEST", no note.

## How it's given
- A list of Roblox account numbers in the game's live settings, like the testers' list, under its own key. A name can be added without a publish.
- Given **once** per account, when the save loads, and noted on the save, so spent Paper and tokens don't come back by rejoining. Works for somebody who has never played.
- The list decides, never the player's own device. No list, or a broken one: nobody gets anything.
- Their free skins and trails stay out of the owner counts, so "owned by" stays true for real players.
- Taking a name off the list stops new gifts; what was given stays.

**Built 2026-12-27:** the live setting `creators`, written like `testers`: { "Their name": their account number }. `ProfileRuntime:update` asks once a visit, `ProfileService` `creatorGift` gives it, amounts in `economy.json` `creator_gift`, the note on the save is `extensions.creator`. The 2x is given as the two "forever" passes, so the shop shows those as owned. A gift that arrives while the menu is open would have shown 75 "Unlocked" papers one by one (seen in Studio): twenty or more new looks at once now show none; checked in Play on 2026-12-27 (FFP Test, PC and iPhone 13 size, gift at the open menu and at joining): no papers, 103,000 Paper, 73 tokens, every skin and trail, the Noob Blade still "???", shop "You own it", both 2x "Yours", nothing says test. A creator's chest can only give repeats, since they own everything; Alan, 2026-12-27: "it still shows them. Like they got it fresh. And so there's no duplicate thing." So their prize screen says "Added to your collection" every time; the chances are everyone's and the repeat's Paper is still paid.

## Checks
A new save and a played one; joining twice; Paper spent, then joining again; the Noob Blade still "???" and its trail not listed; nobody else gets anything; a full look at the screen on PC and phone for anything that says test.

## When
**Live since 2026-12-27:** version 2516 (Alan published it, 17:43) and three creators on the live list (22:41). Not seen yet: one of them joining the public game. The first video preview is due around 2026-12-30. The names and numbers are in the private creators folder, never on GitHub.
On the [roadmap](../plan/BETA-ROADMAP.md) as row 40. Back to [decisions](README.md)
