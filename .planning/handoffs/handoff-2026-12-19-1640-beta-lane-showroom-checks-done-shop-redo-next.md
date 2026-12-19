# HANDOFF — 2026-12-19 — Beta lane: the showroom's leftover checks are done and fixed; next, the Roblox shop follows the Steam shop's new look

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/HangarStage.luau, src/client/PlaneLooks.luau, src/client/PanelMotion.luau, src/client/AccessoryPrint.luau, src/client (four more), docs/playtests, docs/decisions, docs/plan
**Time:** 2026-12-19 16:40 -05:00

★ START HERE: Goal: the beta is ready to open to strangers, and before that its shop works as well as the Steam version's
new one. Alan's call (2026-12-19): redo the Roblox shop along the lines of the Steam look, "not completely". Opening
action: put the idea to him **in words**: what we take from the Steam look, what stays ours, how it sits on a phone, and
whether the weekly deals come too. Done when he has said yes to that list; nothing is drawn, built or priced before it.

> Read on demand: AGENTS.md → this file → [his ruling](../../docs/decisions/2026-12-19-roblox-shop-follows-the-steam-look.md)
> → [the Steam look](../../docs/decisions/2026-12-19-steam-shop-weekly-deals.md) and its two pictures in
> `.planning/steam-shop-concept/` → `docs/plan/STEAM-SHOP-PLAN.md` ("Weekly deals") → `docs/systems/economy-and-shop.md`.
> Skills: player-psychology, design-theory. Memories: idea-in-words-before-concepts, familiar-roblox-layouts,
> load-first-reuse-art, prices-need-other-games-first, count-everything-in-beta.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `e92e750bb`; pushed by the hook. `git log --oneline -3`.
- Tests: **1,049 passed, 0 failed, 67 suites**, in a Studio Play after the last code change. [How to run](../../docs/workshop/testing.md).
- **First Fold** is open in Edit (from version 2225), Rojo connected, `DevMute` cleared, device simulator off. Every fix
  is in the window, **not in the saved place or the live game**.
- **The cloud place's 16:02 change: save or publish, still unknown** (asked twice, not answered). `ServerStorage.ClaudePreview`
  and `ClaudeShowroomPreview` are still in the window.
- The other Studio window (`ThreeMaps-FlightTest`, Codex's) was in a Play at the start of the session.
- Cost: no agents, no Codex, no uploads, no saves; eight muted Plays, about 35 minutes. Context passed 40% near the end.

## NEXT ACTION + PLAN
1. **The shop** (START HERE). After his yes to the words: pictures if he wants them, then the build, then his look.
2. **Item 27:** play the game as a brand-new player at PC, laptop and phone size and fix what is wrong, then his four looks
   (first visit's order, four tips, the backpack on a new level, first-buy Paper cards). I proposed the new-player run;
   he has not answered it.
3. **Item 28:** preview folders out, his save and publish, servers restarted (the save's number is 24), the live test with
   two real players, the questionnaire, the page, public.
4. **Frame rate with 12 planes:** put off by him, the first thing on another day ("maybe tomorrow"), on a quiet PC.
- **Stop rule:** the showroom checks are closed unless he raises something. One look per fix on the shop.

**Holds, his explicit go each:** uploads, place saves, publish, the live testers' list, the shop's prices and any new Robux
product, taking the screen beyond check Plays, new mechanics or numbers he hasn't asked for. Never press a Robux button.
Codex only for pictures and big visual work unless he asks.

**Open with Alan:** was 16:02 a publish? (If only a save, and 15:09 wasn't a publish with the fix either, live players
still have the broken Customize.) Whose name the game is under, him or a group: cheapest to settle before public.

## DECISIONS & WHY
- **The skin goes on twice in the Hangar** (dress, size, dress again): moving parts remember the places they had when
  dressed, so sizing afterwards pulled the Crane apart. A fit on a sized plane is the same fit, sized (96 mixes compared).
- **The floating plane counts as flying** (`State`, `Cruising`): the Hot Rod's pipes and the Ninja's scarf need it.
- **Late plain paint is removed from a skinned part** (`PlaneLooks` `watch`), not waited for: a part can arrive before its children.
- The Range's purple strip says "Practice only": the pink tab beside it already says Range.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; words and papers fit, checked on screenshots; check Plays muted; commits by exact path (the Steam lane
  commits here too); the Steam lane's shop files and notes are theirs to change.

## CARRY NOTES / GOTCHAS
- **The Steam shop is a picture and a plan so far:** its plan page said "Nothing of this is built" on 2026-12-19. Check
  `D:\FlyFightSteam`'s log for what is built since. Steam sells for Stamps; ours sells for Robux.
- **Our shop today:** tabs Featured, Chests, Passes, Boosts, Paper (`ShopScreen.luau`), plus friend gifts, Today's parts,
  Your next part and the starter pack. The Steam pictures have no place for passes, gifts or parts.
- A deal price on Roblox likely needs its own product for each item (a product has one price): check the current docs
  before promising deals. The tabs along the top must also fit a phone.
- Not checked: phone size after today's changes (the Range strip and Customize's tape are what changed there).
- To click the toy mechanic with the Studio tool, move the mouse there first, then press. The Range's Hangar sign opens by
  aiming at it (`DevAim` from the camera to the sign) and clicking.
- A real landing by script: `DevAim` out 330 studs in front of the ring, then back at it; it lands in about 6 seconds.

## WHAT SHIPPED / OTHER QUEUED
- `6eeff2417` Hangar skins hang and float in one piece; late plain paint no longer covers a skin; Range strip and message tidied
- `e92e750bb` Showroom checks note: the Shark Jet and three more Rare skins seen
- this handoff's commit: the shop ruling, roadmap order, STATE, LATEST
- Queued: the plan above.

## KNOWLEDGE UPDATED
- Playtest (new): [the leftover checks](../../docs/playtests/2026-12-19-showroom-leftover-checks.md), with before and after
  pictures. Decision (new): the shop follows the Steam look. Systems: planes and hangar. Lessons: size first, dress after;
  parts arrive before their children. Roadmap 20, 26, 30. STATE. Checker: docs OK.

## POINTERS
- Code: `HangarStage.luau` (`make`), `PlaneLooks.luau` (`watch`, `dressPart`), `ShopScreen.luau` (`TABS`), `config/commerce.json`.

## AAR
- Planned: three checks. Actual: those, plus six faults found and fixed.
- Why more: the showroom was passed on two skins (Shark Jet, Dragon) that happen not to show the fault; the other 14 were
  listed as "not looked at", and one was in pieces. A change that touches every skin gets every whole-shape skin looked at.
- Differently: when he says hand off and names the next thing, write it down and hand off; don't start researching it
  (he stopped me for that).
- Cost check: fair; about 45 captures were the bulk of it.
