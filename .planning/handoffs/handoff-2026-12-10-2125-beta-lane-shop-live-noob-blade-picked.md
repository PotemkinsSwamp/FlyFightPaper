# HANDOFF — 2026-12-10 — beta lane: shop live; beta tester skin picked (Noob Blade), Blender build next

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues= · areas=docs/plan, docs/decisions, .planning/secret-skins, src/shared/RobuxPrices.luau, src/client, tools/make_products.py, config/commerce.json
**Time:** 2026-12-10 21:25 -05:00

★ START HERE: Goal: the beta tester reward skin, the "Noob Blade". Build its sword-craft in Blender from
`.planning/secret-skins/idea-4-noob-blade.png` (Alan will run this session on Fable 5.2). Done when Alan OKs the model
beside that picture. Then give the game the skin's own gun per weapon. Load `concept-to-blender` before building.

> Read on demand: AGENTS.md → this file → `docs/plan/BETA-TESTER-REWARD-PLAN.md`,
> `docs/decisions/2026-12-10-beta-tester-reward-noob-blade.md`. Memories: match-the-approved-concept,
> measure-concept-before-brief, soft-edges-not-outlines, mythical-reads-from-behind, every-side-needs-a-design,
> no-long-tail-fins, whats-next-list, codex-prompts-alan-runs.

## STATE (verify before acting)
- HEAD `a069c392b` (main) + this handoff's commit, pushed (the commit hook pushes to GitHub). Confirm: `git log -1 --oneline`.
- Tests: 931/931 at the shop switch (2026-12-09); not re-run since (other lanes have committed). Re-run in Play:
  `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()` (see `docs/workshop/testing.md`).
- Shop: LIVE since 2026-12-09 (`config/commerce.json` mode live, every product on sale). Alan published v1661 and his
  real test buy worked.
- Studio: First Fold window, Edit. My reference objects (ClaudeRef2008, ClaudeRefSpawn) are deleted. No place save.
- Blender MCP failed to start at the end of this session. Check that it is up before building.
- Cost: about 12 Codex picture jobs through the codex-rescue forwarder (~35k tokens each); 2 web-fetch/Explore
  agents (small). Primary context about 40% at handoff.

## NEXT ACTION + PLAN
1. **Blender: the Noob Blade sword-craft.** It is built from idea-4-noob-blade.png, not the pose sheet (whose
   crossguard came out shorter). The parts are the dark blade with a glowing white-gold edge (the nose), the gold
   crossguard as swept wings with curled tips and studs, the black grip and the glowing gold pommel (engine). Done
   when Alan OKs it shown beside that picture, from the chase camera too.
   - It needs a measured sheet first (concept-to-blender), and every side needs a design: the picture shows no
     underside, so ask Alan.
   - Studs on a mesh need Roblox's real stud look (`refs/ref-1`), never LEGO bumps.
2. **The noob** is Roblox's own blocky body (6 parts, the classic head mesh, `rbxasset://textures/face.png`), not
   Blender. Poses come from `noob-blade-poses.png`: he hangs on close up the handle (Alan: not stretched far back),
   and turns and waves when shot at in the last 2 s.
3. **Gun per weapon.** The game already hides a skin's plane guns and draws its own, but by weight only (three
   models; see `docs/systems/planes-and-hangar.md`, the skins lane owns `config/skin-shapes.json`). This skin needs
   one per weapon (list in the plan), plus click on fire and Roblox's official oof on a fold. Plan it with the skins
   lane's code. A how-it-works note goes to Alan first.
4. Later, from the plan's Open list: the goals that earn the capsule, the capsule's arrival, the cheeky line, and the
   Beta Tester badge with its save mark.

Holds (Alan's explicit go, each): uploads, place saves, publish, any new mechanic or number, anything on the
Robux shop, taking the screen while he's at the PC.

## DECISIONS & WHY (this session)
- No BOT tag; voice chat on, set when the beta's game is made ([decision](../../docs/decisions/2026-12-09-no-bot-tag-voice-chat-on.md)).
- The counting-up report card is dropped (Alan: "we don't need to show what the points added up to be").
- The what's-next list lives in `docs/plan/BETA-ROADMAP.md` section 1b. "What's next" is answered from it.
- Paper and XP numbers are left alone for the beta ([decision](../../docs/decisions/2026-12-09-average-match-left-for-the-beta.md)).
- The beta reward is a time capsule holding the Noob Blade ([decision](../../docs/decisions/2026-12-10-beta-tester-reward-noob-blade.md)).
  Prop-on-a-plane designs were rejected: one idea must make the whole shape, like the Mythicals.
- Real 2008 references come from Studio renders (`.planning/secret-skins/refs/`). The Roblox wiki (fandom) refuses
  automated reads, so don't retry it.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md model router and hard limits; memories listed above; `design-theory` before any screen.
- The skins lane works in parallel on the Mythicals' guns and shots. Check `git log` before touching
  `config/skin-shapes.json`, `FireShot.luau` or `MythicalMotion.luau` (memory check-other-lanes-before-uploading).

## CARRY NOTES / GOTCHAS
- Alan's first join after v1661 took 72 s (normally 8-25). He has not reported a second join. Ask him. If it's still
  slow, look at the loading ([note](../../docs/playtests/2026-12-09-shop-live-first-buy-and-slow-join.md)).
- Codex picture jobs through the plugin can't save into the repo (a Windows file error). Copy the files from
  `C:/Users/gutie/.codex/generated_images/<run>/` by newest time. Pass the prompt inline, because Codex can't read
  `.txt` files here. Once it tried screen control to save files; the prompts now forbid that.
- Still open from before: `DailyGift` string id (Alan), aim-cheat recording second try, balance look (I6), store page
  (parked until release), Alan's open Play checks in STATE.
- Alan gave no playtest notes this session; he said to go ahead with the handoff.

## WHAT SHIPPED / OTHER QUEUED
- Shipped (this lane): cd01deb02 switch and product tools · d8da8d1be roadmap · 19529734c boosters renamed ·
  9529a2aa7 shop live, tests · 7bc04eef4 docs · 02bf04355 first buy and slow join · 2a61553ae what's-next list, no
  BOT tag · cd5b64b20 drop count-up · c244315ab reward plan · 70b1dfc42 · 4f1314be2 · 0f3b063b6 · 6e33354a3 ·
  31932ed6a · 8640e345f · b40dafbf3 · e71a72657 · 856dc2c70 · 2decde1e6 · 1bf721fa9 · a069c392b (beta skin concept
  rounds) · this handoff's commit.
- Queued (list 1b): Mythicals worth $15-20, Legendaries' uploads, the Missions screen redo, the gift opening by
  itself, muffled sound while folded, the reward-screen open sound, greyed-out button reasons, the bigger day-7 chest.

## KNOWLEDGE UPDATED
- `docs/plan/BETA-TESTER-REWARD-PLAN.md`: new; the settled reward, the look, the poses, the open list.
- `docs/plan/BETA-ROADMAP.md`: section 1b added; the count-up struck out; item 3 links the reward plan.
- `docs/plan/RELEASE-BACKLOG.md`: I1 and I3 decided, C1 dropped.
- `docs/decisions`: no-bot-tag-voice-chat-on, beta-tester-reward-noob-blade (both listed in the README).
- Memory: whats-next-list (new, indexed).
- Checker: `docs OK: 382 pages reachable`.

## POINTERS
- Pictures: `.planning/secret-skins/` (idea-4-noob-blade.png is the look; noob-blade-poses.png the poses; refs/; the
  rejected rounds are kept for the record).
- Our approved bar for "cool": `.planning/skins/ufo/build/r08/ufo-for-alan.jpg`,
  `.planning/skins/phantom/build/r11/phantom-for-alan.jpg`.
