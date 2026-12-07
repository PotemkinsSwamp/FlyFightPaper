# A second copy of the game, and deleting a player's data (2026-12-07)

Alan's plan: the beta is its own Roblox game; the full game is published separately later with fresh numbers
([backlog](../plan/RELEASE-BACKLOG.md) J1, [roadmap](../plan/BETA-ROADMAP.md)). Before going public: does Roblox allow a
second copy, and what are Roblox's steps when a player asks for their data to be deleted? Read 2026-12-07 from Roblox's
own pages unless marked "forum" (players' posts, not policy) or "ours". Back to [HOME](../HOME.md).

## The short answer
- **No Roblox rule forbids publishing your own game a second time,** and Roblox's help pages show how to copy your own
  game. What Roblox does forbid is spam: experiences that are "repetitive of existing experiences" (its paid-access rules)
  and copycat games from burner accounts (the reason for the December 2025 publishing rules). **Ours:** two public
  copies side by side is the risky shape; the beta made private (or closed) when the full game opens is the safe one.
- **Roblox now has "Experience Betas"** (11 December 2025): the same game, public by link and search but kept out of
  "Recommended For You", keeping its link when the beta ends. Not a fit for our beta: Alan's goal is a beta that can
  reach the charts, and beta mode keeps it off Home's recommendations. Roblox's page does not say whether its numbers
  or purchases carry on after the beta.
- **Publishing a public game needs, from the publishing account:** ID verification, or a real-money or gift-card
  purchase on the account since 1 January 2025 (since 17 December 2025; also for updates and Open Cloud publishing).
  Private games are not covered. Alan checks his account at
  [eligibility](https://create.roblox.com/settings/eligibility/public-publish). A public game also needs its maturity
  label (the questionnaire, already on Alan's list).
- **Deleting a player's data:** the request arrives in the game owner's Roblox messages; the creator deletes it and
  checks it is gone within 30 days. Roblox can delete it automatically when each player's data sits under a key with the
  user ID in a fixed pattern: a "deletion template" (Creator Hub: the game > Configurations > Data stores manager > RTBF
  Deletion > Create Template, e.g. `Player_{UserId}`; up to 100 templates). Anything else is deleted by hand or by a
  small tool through Open Cloud.

## Where our game keeps a player's ID (ours, read from the code 2026-12-07)
| Store | What | Template covers it? |
|---|---|---|
| `PPD_ProfileStore_DEV_v1`, key `Player_{UserId}` (`config/server.json`, [saving](../systems/saving.md)) | The whole save, with the purchase record | **Yes:** one template, `Player_{UserId}` |
| `…_LookOwners1` (`src/server/CosmeticOwners.luau`) | Which looks each player owns, for the "how many own this" counts; the player's slot sits inside a shared key | No: by hand (remove the slot) |
| `LoadTimes`, key `recent` (`src/server/LoadLog.luau`) | The newest 50 joins' loading times, each with the user ID | No; rolls off after 50 joins. The ID isn't needed there: dropping it ends the question |
| Gift messages in a friend's save (`HangarService`, `CommerceService`) | The giver's ID and display name, in the friend's save | No: by hand |
| Matchmaking memory store (`MatchmakingAdapter.luau`) | Where a player is, while playing | Not needed: entries expire on their own |

## Sources
- [Experience Betas](https://devforum.roblox.com/t/a-new-way-to-test-before-launch-experience-betas/4144485) (Roblox, 2025-12-11)
- [New requirements to publish and update public experiences](https://devforum.roblox.com/t/new-requirements-to-publish-and-update-public-experiences/4143953) (Roblox, 2025-12-11, updated 2025-12-17)
- [How to copy an experience](https://en.help.roblox.com/hc/en-us/articles/203313900-How-to-Copy-an-Experience) (Roblox help)
- [Data store right to be forgotten](https://create.roblox.com/docs/cloud-services/data-stores/right-to-be-forgotten) and
  [automate right to erasure with webhooks](https://create.roblox.com/docs/cloud/webhooks/automate-right-to-erasure) (Roblox docs)
- Forum: [what a Right to Erasure message is](https://devforum.roblox.com/t/dear-roblox-developers-what-the-hell-is-a-right-to-erasure-request/3743755);
  a quoted notice says to delete the ID "from all of your records", not just data stores.
