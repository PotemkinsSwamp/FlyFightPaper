# Voting at the desk

[Trial decision](../decisions/2026-12-15-desk-ballot.md) and [rehearsal controls](../../future/science-lab/README.md#desk-intermission).

Tested with one human slot and eleven bots in the existing local ThreeMaps-FlightTest. No purchases or cloud uploads.

- Ended a running round through Dev. The podium played, the server moved all twelve pilots to distinct healthy planes while the winners were on screen, and the report card led to the desk vote. A first-time tally tip initially covered the first seconds. It now closes with results.
- Used Maps > Test vote with the desktop view and Studio's DevPhone layout. Checked the illustrated line, captions and vote tally, player thumbnail, check sticker, countdown and retracting papers. The 1536-wide source decodes at 1024 locally. Corrected the source rectangles and separated the map strip from the blue plane. The actual camera viewport measured 2177 by 812. Verify physical phones separately.
- Changed to Loadout 2 during the vote and saw it replace the plane without refolding. Voted for the lab, reopened the ballot and changed to Snow Day. Only the second selection counted. Cancel left the pilot at the desk. A Ready vote from Snow Day to Science Lab launched after arrival. A same-room win kept the desks and changed mode. No votes also started a new match.
- During voting, sent early launch, fresh plane, paid refold, invalid map-as-mode and competing developer travel requests. The pilot remained on the same desk life and the invalid vote did not register. Hide and reopen worked. DeskChecks passed on client and server. Check a crowded lobby with multiple human voters before release.

Review the screenshots in the local FlightTest/SnowStudy folder. DeskLineCheck, DeskLineMobileChoice, DeskMobileFold and DeskLineWinner show the ballot, phone selection, retracted state and winner.
