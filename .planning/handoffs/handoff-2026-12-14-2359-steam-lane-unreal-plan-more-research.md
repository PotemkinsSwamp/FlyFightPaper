# HANDOFF — 2026-12-14 — Steam plan rewritten for Unreal, real servers and cosmetics only; more research before anything starts

**Labels:** kind=docs · lane=steam · branch=main · issues=none · areas=docs/plan/STEAM-PLAN.md, docs/decisions
**Time:** 2026-12-14 23:59 -05:00

★ START HERE: keep researching and talking the Steam version through with Alan. Next: finish the research list below, put it in `docs/plan/STEAM-PLAN.md`, and give him a plain list of what he would need for Unreal. Done when the $0 launch problem has real options with sources and he has the needs list. Build and install nothing.

> Read on demand: `docs/plan/STEAM-PLAN.md`, `docs/decisions/2026-12-14-steam-real-servers-free-cosmetics-unreal.md`. Memories: plan-before-building-features, prices-need-other-games-first, big-workflows-cost, codex-code-jobs-broken-new-pc.

## STATE
- Branch main; this lane's last plan commit is in WHAT SHIPPED; the commit hook pushes. Confirm: `git log -5 --oneline`.
- Tests: no code touched. Docs: `python tools/check_docs.py` was OK (423 pages).
- Servers/runs: none. Nothing installed, bought or signed up for.
- Cost: 0 helper agents, 0 Codex. About 50 web searches and page reads, all in this session. Context about 62% at handoff.

## NEXT ACTION + PLAN
1. **Research still owed** (Alan: "we have more research to do"):
   - Who pays for real servers at a $0 launch: Epic's grants, Amazon and Microsoft credits (terms and who qualifies), Edgegap's startup offers, a room limit, bot matches on the player's own PC, letting players rent their own servers as older shooters do.
   - XP boosts in other shooters (Battlefield, Halo, THE FINALS, Splitgate 2, Siege): earned or sold. Only Call of Duty is checked.
   - How many players buy in free PC games. No trustworthy number found yet.
   - Small free online games that lasted or closed, and why. Only Spectre Divide is checked.
   - Dogfight games on Steam and flying islands in Fortnite: is there an audience, and what did they get right?
   - Fortnite: can plane controls feel right, what fits in an island's memory limit, what islands earn.
   - Games that run on Roblox and elsewhere, and how they keep versions level.
2. **What Unreal needs from him and his PC:** accounts, downloads, disk space, time to build, and how the "server on your own PC with bots" test would feel to him.
3. Then talk the plan through and ask for a go on step 0.
- **HOLDS (his explicit go, each):** any start of the first-night list, any install or download, any account, any money, anything in the Roblox game.

## DECISIONS & WHY
- Alan's rulings are in the decision note: no Godot, real servers, free, cosmetics only, Unreal, Fortnite and more later, one update for every version, release much later, $0 a month, nothing starts yet.
- XP boosts earned or bought with Paper: his lean, not final.
- The plan keeps our Luau rule files and runs them inside Unreal instead of translating them: that is what makes "one update, every version" real. Alan Wake 2 and Warframe already run Luau.
- Unreal won only after his rulings; the first version scored it last on different needs.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; plain English for Alan; beta first, Steam second; touch only `docs/` in this lane.

## CARRY NOTES / GOTCHAS
- Alan compacts this same session and sets a 500K context limit. He turned the context hook's wrap-up rule off for it: keep working, still write handoffs.
- He may be asked once for one thing: File > Save to File, because the rebuilt town exists only in the Roblox-saved place.
- Epic's pages disagree on when the 100% island payout ends (end of 2026 or 31 January 2027).
- Server sums are estimates: one processor and about 139 KB a second for a full room; nothing measured.
- Some sites refuse automated reads (Unreal, Pixabay, Fortnite news); the Exa page reader opened the first two.

## WHAT SHIPPED / OTHER QUEUED
- `8cfbd4fbb` first Steam plan · `fe8eae8d4` rewritten on his rulings · `6b22ef73c` one line corrected · `8a495f742` his $0 and XP answers.
- Queued, needs his go: the first-night list in the plan.

## KNOWLEDGE UPDATED
- `docs/plan/STEAM-PLAN.md` (rewritten), `docs/decisions/2026-12-14-steam-real-servers-free-cosmetics-unreal.md` (new) with its line in the README, `docs/HOME.md` (link). Checker OK.

## POINTERS
- Shared note for the session that started this one: `steam-plan-handover.md` in its side-session notes folder.
