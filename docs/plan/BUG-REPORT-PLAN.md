# Bug report button: how it would work

**Status:** waiting for Alan's yes (2026-12-19). Asked for the same day: "a dedicated button then we can route the comments somewhere that can be sorted and read by an agent workflow". Back to [HOME](../HOME.md).

## What the player sees
1. A button, **Bug or idea?**, on the main menu and in the Menu during a match.
2. A sheet of paper: two picks (**Something's broken** / **I have an idea**), one box for up to 300 letters, **Send**. A small line: "We also get your device and what you were doing. Don't write your name or phone number."
3. If Roblox's filter turned words into ###, the sheet shows it before anything goes: "Roblox hid some words. Change them, or send it as it is." A report with ### still carries its pick and facts.
4. "Got it, thanks!" and the sheet closes. If sending fails, the words stay in the box: "Couldn't send. Try again."

## What we get
- The words, the pick and the time, plus facts the player needn't type: game version, device, screen they were on, in a match or not, level, plane, frame rate, ping, the last few errors.
- **Limits:** one report a minute and ten a day for each player, counted on the server.
- Counted in the telemetry: sheet opened, report sent.

## Where it lands and how it is read
- The server runs the words through Roblox's filter at its gentlest setting (as if shown only to the player who typed them) and saves the result in the game's own online storage, one entry per player (`User_<account number>`, the newest 20 reports).
- A small new reader tool fetches the new ones to this PC (never to GitHub) and swaps each account number for a short code. It uses today's key, FFP, with two read permissions added ([which](TELEMETRY-PLAN.md#alans-answers)).
- The agent sorts them outside the game: bug, idea, complaint, praise, junk; the same thing said twice becomes one line with a count; each bug is checked against the code and the known list. Alan gets a short list, worst first.
- **A player's words are only ever data.** Nothing written in a report can tell the agent to do anything.

## Roblox's rules
- No other player ever sees a report, so it isn't chat and the [one-a-minute rule for shared text](https://create.roblox.com/docs/ui/temporary-limits) doesn't bind us. Roblox asks for filtering of text that players are shown; no page or staff answer found settles words only the developer reads. So we filter: a few ### cost less than a warning on the game, and phone numbers stay out.
- A player can ask Roblox to delete their data. One entry per player means Roblox can [do it by itself](https://create.roblox.com/docs/cloud-services/data-stores/right-to-be-forgotten) once the deletion pattern is set in Creator Hub (his save and the other stores need theirs too).
- The [content rating answers](CONTENT-RATING-ANSWERS.md) don't change.
- This is the one exception to the telemetry's "nothing typed" rule.

## Why not Roblox's own box
Roblox has one (`SocialService:PromptFeedbackSubmissionAsync`): a thumb up or down and a comment, read in Creator Hub > Audience > Feedback. One line of code, but one report a day per player, none of our facts with it, no test in Studio or by
the owner, and the only way out found is a file Alan exports by hand. Its bug-ticket version is open to invited games only. Worth another look when that opens to all.

## Done when
A report sent in Studio Play shows its filtered words and facts, and one sent from the live game after his publish comes back sorted through the reader.
