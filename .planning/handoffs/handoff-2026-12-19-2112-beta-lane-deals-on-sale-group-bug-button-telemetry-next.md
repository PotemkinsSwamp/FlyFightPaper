# HANDOFF — 2026-12-19 — Beta lane: live is whole (2260), the weekly deals are on sale; next, group or not, a bug report button, telemetry proven

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=src/client/RoundEnd.luau, src/client/DeskHangar.luau, config/commerce.json, tests/unit/Commerce.spec.luau, docs, state
**Time:** 2026-12-19 21:12 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: weigh for Alan whether the game should sit under a Roblox group (CatNap Games) or stay on his account. Done when he has a short plain comparison
with a recommendation, the four unknowns answered from Roblox's own pages or named as unanswerable (what happens to saves, products, badges and the 100-player count), and he has ruled.

> Read on demand: AGENTS.md → this file → [roadmap](../../docs/plan/BETA-ROADMAP.md) items 27 to 29 and "Moving the game to a group". Memories: studio-is-catnap-games, count-everything-in-beta, not-just-for-kids, plan-before-building-features.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `f021bab45`; the hook pushes. `git log --oneline -3`.
- Tests: **1,062 passed, 0 failed** (outside Studio, with the deals on, about 20:35). [How](../../docs/workshop/testing.md).
- **Live is version 2260 (19:55): whole, both live bugs fixed, and Alan tried both in the real game: "both work".** `python tools/place_versions.py`. Never roll back (saves carry number 25).
- **First Fold is whole and ahead of live by one thing: the weekly deals switched on.** The seven products are on sale on Roblox (read back), but players see no Deals tab until he publishes. **He said he isn't publishing yet.**
- First Fold open in Edit, Rojo connected; `DevMute`, `DevAccountLevel` and the device simulator are off. The FlightTest window is another lane's.
- Cost: no helpers, no Codex, nine short muted Plays, about an hour and a half; context at about 41%.

## NEXT ACTION + PLAN (Alan's order, 2026-12-19, 21:00; his words are in roadmap 29)
1. **Group or not** (START HERE).
2. **The bug report button.** He wants a button in the game whose comments land "somewhere that can be sorted and read by an agent workflow". First a how-it-works note for his yes: Roblox's own feedback prompt if there is one,
   against our own box; Roblox's rules on words players type; where reports land; how the agent reads them. Done when a report sent in Play (then live) turns up sorted on our side.
3. **Telemetry proven.** Done when every record in the [plan](../../docs/plan/TELEMETRY-PLAN.md) has been seen arriving from the live game and a first reading is written. **Blocked on one thing only he can make:** an Open Cloud key with
   `universe.analytics:read` (and data-store read), in `.env` as `ROBLOX_ANALYTICS_API`. Tried 21:10 with today's key: refused, "Scope not authorized". Checking the records against the code needs no key.
4. **"The survey or review":** I take it to be Roblox's content rating form; [every answer is written](../../docs/plan/CONTENT-RATING-ANSWERS.md), he fills it in. If he meant a survey for players, that is new.
5. Then his looks (27, plus Boosts and Deals; all can be seen in Studio), the 12-plane frame rate on another day, then 28: the two empty preview folders out (`ServerStorage.ClaudePreview`, `ClaudeShowroomPreview`), his publish, the live test.

**Holds, his explicit go each:** uploads, publish, place saves by hand, moving the game to a group or any account setting, the live testers' list, shop prices and any new Robux product, the screen beyond check Plays, new mechanics or
numbers he hasn't asked for. **Never press a Robux button, practice buys included.** Codex only for pictures and big visual work unless he asks.

## DECISIONS & WHY
- **The phone's vote cards use the main menu's taller strips** (a PC keeps its own): the old strip is 5 to 1, too thin for two big lines, and these were already loaded, so no upload.
- **Two more faults at a match's end fixed** (he asked for anything half built): the report card's "Double this match" paper had lost its right tack and torn edge (live too), and Invite friends showed through behind the card.
- **The Commerce test now wants every product on**; the exception for the deals is gone.
- **Group, what is known so far:** easiest before the game is public, because Roblox takes it offline for a move and allows one move in 30 days; the group owner's account then has to meet the conditions. An earlier list had it "at the end" (Update 1, E2).

## CONSTRAINTS / PRINCIPLES
- AGENTS.md: no AI calls in the game, so an agent reads reports outside it. Commits by exact path (the Steam lane commits here too). Alan's own name stays private.

## CARRY NOTES / GOTCHAS
- **The main menu already has "Join our group: Ideas · Feedback · News"** with a free chest (`MenuBoard.luau`, `InviteFriends.luau`), which may be why he assumed feedback goes through the group. **That group exists** (`friends.group_id` 241387658 in `config/economy.json`); its name, owner and Catnap LLC's place in it are not checked.
- **The telemetry's own rule says "nothing typed".** A bug report box is the one exception; write it down, with Roblox's filter and data-deletion rules.
- **Rojo puts every edit in First Fold at once:** say "don't publish" at the first edit, "you can publish" at the end.
- Nobody has bought a deal with real Robux; the flicker he once saw was never reproduced, and he didn't mention it after trying 2260. His account sees prices about 20% lower (most likely Roblox Plus).
- The deals change every Monday at 12:00 UTC (7:00 his time).
- A click on a screen button wants its `AbsolutePosition`, also at a computer size (testing page, corrected).
- Not tested: today's fixes on a real phone.

## WHAT SHIPPED / OTHER QUEUED
- `f1de25bce` Phone vote cards' words sit inside their paper, the report card's Double paper has both tacks again, and Invite friends steps aside behind the report card
- `08efd2a94` Live is version 2260: whole, with both live bugs and the phone vote cards fixed
- `564e4da10` The seven weekly deals are on sale: switched on in the game, and the test now wants every product on
- `f021bab45` Roadmap: the shop is done, the deals go live with the next publish
- this handoff's commit: Alan's four next items on the roadmap, STATE, the testing page, LATEST. Queued: the plan above; the marketing plan's open answers.

## KNOWLEDGE UPDATED
- Systems: menus and HUD (RoundEnd), economy and shop (deals on sale). Roadmap 29, 30. Playtest: both bugs tried live. Lessons: a packed picture's slice counts its own pixels. Testing: where a click goes. STATE. Checker: docs OK.

## POINTERS
- [The deals](../../docs/systems/economy-and-shop.md#the-shop-screen-and-its-weekly-deals-2026-12-19). Roblox's page on moving a game is linked on the roadmap. Telemetry code: `src/server/Telemetry.luau`, `src/client/Report.luau`; reader: `tools/read_telemetry.py`.

## AAR
- Planned: the vote cards, both bugs tried live, the deals. Actual: all three, plus two small faults at a match's end.
- Went wrong: three tries at the report card's paper, because the first fix set its cuts but not the room round its tacks; two misplaced clicks, from a wrong line on the testing page (now right).
- Cost check: fair; the report card took more Plays than the vote cards.
