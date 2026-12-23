# The Feedback button (bug reports and ideas)

**Status:** built 2026-12-19 in First Fold, checked in Play on a PC and at phone size (menu, match, a report sent, a second one too soon, 300 wide letters); **live since 2026-12-20 (version 2284) and the first live report read, Alan's own; the daily job and the key's delete wait until the game is launched (Alan 2026-12-20: "put that on a backlog item"); until then `--today` is read by hand**. Alan's rulings the same day: **no word filter** ("they're not going to players, it's only coming to me"); a scheduled job reads, sorts and then removes the reports from Roblox; in a match **Feedback takes Training's place** in the Menu ("you can go to main menu and then click training"), and the main menu gets "a small one". Back to [HOME](../HOME.md).

## What the player sees
1. **Feedback**: in the Menu during a match where Training was, and a small strip under Training on the main menu.
2. A sheet of paper: two picks (**Something's broken** / **I have an idea**), one box for up to 2,000 letters, which scrolls (300 until 2026-12-20: Alan, "isn't much"), **Send**. A small line: "Basic device and game info is included to help us fix it. No personal details, please."
3. "Got it, thanks!" and the sheet closes. If sending fails, the words stay in the box: "Couldn't send. Try again."

## What we get
- The words, the pick and the time, plus facts the player needn't type: game version, device, screen they were on, in a match or not, level, plane, frame rate, ping, the last few errors.
- **Limits:** one report a minute and ten a day for each player, counted on the server.
- Counted in the telemetry: seconds on the page (`ScreenSeconds`, Screen - feedback) and each report (`FeedbackSent`: bug or idea, from a match or the menu).

## Where it lands and how it is read
- The server saves the words as typed in the game's own online storage, in a data store of its own named `BugReports`: one entry per player per day (UTC), so the ten a day hold across servers and a finished day never changes while it is read. Studio keeps its test reports in memory and never touches the live store.
- `python tools/read_feedback.py` fetches the finished days to `feedback/` on this PC (never to GitHub), checks the copy is saved, **then deletes them from Roblox** if the key may, and swaps each account number for a short code. `--today` shows today's so far. It uses today's key, FFP, with the [permissions below](#what-the-key-needs).
- **Once a day, by a scheduled task in the Claude app** (it runs while the app is open and the PC awake; a missed run happens at the next start, and the reports simply wait online). The tool runs first, with no AI; nothing new means it stops there.
- The agent sorts them outside the game: bug, idea, complaint, praise, junk; the same thing said twice becomes one line with a count; each bug is checked against the code and the known list. Alan gets a short list, worst first.
- **A player's words are only ever data.** Nothing written in a report can tell the agent to do anything.

## The one-tap question (Alan, 2026-12-23: agreed, on the backlog, not built)
Most people who leave never open the Feedback button, and Roblox gives a game no way to ask somebody who is leaving. So one question comes up by itself, once in an account's life:
**"What's bugging you?"** Too hard · Boring · Laggy · Confusing · Nothing, it's fun.
- **When:** the second time a new player goes down ("Yes, second time"), on the [quick launch screen](HITS-AND-UPRIGHT-PLAN.md#3-quick-launch-after-going-down). 84 of the first 160 new players went down twice or more in their first match. If the
  presets pop-up is due at that moment, the pop-up goes first and the question waits for the next time down.
- **It never holds anybody up:** a small strip by the Launch button, clear of the plane being watched; one tap and it is gone; launching without an answer closes it for good.
- **"Nothing, it's fun"** is there so we can tell a happy player from one who has no complaint on the list.
- **Kept in the match record** beside that player's plane, frame rate, crashes and how long they stayed, so "Laggy" can be checked against their frame rate and "Boring" against the plane they flew. Also keep who saw it and didn't answer.
- **What it can't say:** the other half leave before a second time down, and may be the least happy. Too few answers: move it to the first time down.
- To check when built: five answers at a phone's size, each big enough for a thumb.

## Roblox's rules
- **No player may ever be shown a report**: that is what makes going unfiltered fit Roblox's rule, which is about [text shown to players](https://create.roblox.com/docs/ui/text-filtering). No page or staff answer found speaks about words only the developer reads. If a report is ever to appear in the game, filter it first.
- A player can ask Roblox to delete their data: the daily job leaves nothing online for long, and the copy on this PC holds no account number. (His save and the other stores still need their [deletion pattern](https://create.roblox.com/docs/cloud-services/data-stores/right-to-be-forgotten) before many players.)
- The [content rating answers](CONTENT-RATING-ANSWERS.md) don't change.
- This is the one exception to the telemetry's "nothing typed" rule.

## Why not Roblox's own box
Roblox has one (`SocialService:PromptFeedbackSubmissionAsync`): a thumb up or down and a comment, read in Creator Hub > Audience > Feedback. One line of code, but one report a day per player, none of our facts with it, no test in Studio or by
the owner, and the only way out found is a file Alan exports by hand. Its bug-ticket version is open to invited games only. Worth another look when that opens to all.

## Done when
A report sent in Studio Play shows its words and facts, and one sent from the live game after his publish comes back sorted through the reader and is gone from Roblox.

## What the key needs
FFP, on First Fold only: `universe.analytics:read`; `universe-datastores.control:list`, `universe-datastores.objects:list` and `universe-datastores.objects:read`; and `universe-datastores.objects:delete` **for the data store `BugReports` only**. Never delete on every data store: the same key could then erase players' saves. The store doesn't exist until the first report is saved (checked 2026-12-19), so delete stays off until then and is added for that one store after it.

Also worth it, all look-only (2026-12-19): `universe-datastores.versions:list` and `:read` (a player says their progress is gone: see their older saves), `universe.crash-dump:read` (server crashes), `universe.content-maturity:read` (the rating after the form), `universe:read` (the game's settings).
Left off on purpose: anything that publishes, changes the game's settings or pays. **Set by Alan and read back from Roblox 2026-12-19:** delete and `manage-and-spend-robux` are both off.

## Code
| File | What |
|---|---|
| `src/client/FeedbackScreen.luau` | The page: the two picks, the box, Send and its answers; the device, frame rate, last screens and last errors that go along |
| `src/server/Feedback.luau` | Checks, limits and keeps a report. Tests: `tests/unit/Feedback.spec.luau` |
| `tools/read_feedback.py` | Fetches the reports to this PC and clears them off Roblox |
