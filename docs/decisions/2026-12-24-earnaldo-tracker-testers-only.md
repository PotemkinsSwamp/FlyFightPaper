# Earnaldo's tracker goes in for paid testers only

**Decided:** 2026-12-24 (Alan: "I would like to put the script in for testers only", then "Let's just put it in as it is. Let's not edit it").
**Status:** published 2026-12-24, 18:06 (version 2503). Earnaldo's page saw it and started the second campaign by itself.

## Decision
- **Testers only.** Ordinary players are never reported: no id, no scrambled id, no buttons, no device.
- **As it came, not a letter changed.** Alan turned down Claude's three edits (key moved to Roblox's Secrets, no script errors sent, our own milestones).
- **How it can tell without sending names:** Earnaldo sends our server a scrambled list of its testers; our server scrambles each player who joins the same way and compares, by itself. Only a match is reported, under a throwaway code.
- **Why it is wanted:** to see that paid testers really played.

## Where it is
- `ServerScriptService.EarnaldoTracker` in the public place only, beside our own folder, so Rojo leaves it alone. From Alan's **first** download, `EarnaldoTracker.rbxmx` of 2026-12-22 (Defender clean).
  The second one, `EarnaldoTracker (1).rbxmx`, has every player's tracking switched on: never that one.
- **Never in this repo and never in `FlyFightPaper-WORKING.rbxlx`:** the script holds the campaign's private key, and both go to GitHub. So a place rebuilt from the repo does not have it.
- Allow HTTP Requests was already on in the public place.

## The second campaign (2026-12-24, 17:00): nothing to swap
- Alan bought 200 more sessions; Earnaldo made it a new campaign and its page says the script is missing. He asked for the old script to be replaced with the new download, `EarnaldoTracker (2).rbxmx`.
- **Not replaced: it is the same script.** Same key, same campaign number inside; the only real difference is that the new file tracks **every** player (the page's "Full Studio Pulse" choice). The installed one is the "Playtesters Only" version, which is what he decided.
- **The page says "missing" because the script had never been published.** It waited for the game to report; after the 18:06 publish **the campaign started by itself**.
- **Players by country: no such setting** on the dashboard, its Tools tab or the first page of a new order (read 2026-12-24; the paid extras on the order's second page were not opened). Left to try: asking their team (Tools > Message our team), before the publish starts the sessions.

## The campaign is paused from midnight to 10 AM (Alan, 2026-12-25)
- **Why:** he wants the paid sessions used by people who write English; many first-campaign testers wrote in Arabic and their answers helped less. Earnaldo has no country setting, so the hour is the only control.
- **What the first campaign's 130 answers show (our time):** 10 PM to 1 AM, 0 of 14 in Arabic; 2 AM to 1 PM, 26 of 116. Only 14 answers, and many who write English are not from English-speaking countries, so this is a lean, not a filter. No answers exist for 1 PM to 10 PM.
- **The hours are Alan's:** "i want it to be paused from 12am to 10am", when most English speakers are asleep. Claude's first pick (running 7 PM to 1 AM only) is gone. **Against it, told to him:** the running hours include the late afternoon, where 16 of 25 answers were in Arabic on 2026-12-24; in the paused hours it was 20 of 88 in the first campaign. Count again after a day or two of answers.
- **First evening (read 23:50):** answers before 8 PM, 16 of 25 in Arabic; after 8 PM, 1 of 7. Only 7 sessions finished in the four hours after 8 PM.
- **How:** a scheduled job on Alan's PC, `earnaldo-pause-by-hour` (app sidebar, Scheduled), presses Pause at midnight and Resume at 10 AM, looks again an hour later, and switches itself off when all 200 sessions are used. It needs the PC on, the Claude app open and Chrome signed in. It presses nothing else.
- **To run the campaign at other hours by hand, switch the job off first,** or it sets it back.

## Checked
Both scripts are byte for byte the file's. One muted Play: about 45 seconds, no errors, no warning about the key or the connection, and the player there, not a tester, got nothing on their device. **Not shown yet:** a real tester
being counted. Earnaldo's page still said "Add the tracker" after the Studio test; look again after the publish.

## What still goes out, and what is still not certain
- About once a minute, testers or not: the game's and server's ids, its version, and how many players are in it. For a tester: time, taps and keys, device, frame rate, screens, buttons and number stats such as XP. While a tester is there, our script errors too.
- **It may misjudge honest testers:** it looks for walking, tools and map areas, and our players are planes; and a beginner is moved to another server while loading, which may look like leaving.
- **Earnaldo's server decides who is on the list.** Nothing in the script can prove a name on it is a tester. If their dashboard shows more people than he pays for, it comes out.
- **Roblox has not ruled on it;** testers only is a grey area ([what was read](../research/GROWING-THE-GAME-2026-12-22.md#rules-checked-the-same-evening)). To undo it: delete the script and publish.

Back to [decisions](README.md)
