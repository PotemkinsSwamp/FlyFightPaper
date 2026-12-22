# HANDOFF — 2026-12-22 — balance is tested, Alan ruled on six guns; now build them, today, before the beta opens

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=tools/balance_sim.py, tools/weapon_test.py, docs/decisions
**Time:** 2026-12-22 01:12 -05:00

★ START HERE: Build the six gun changes Alan ruled in [the decision](../../docs/decisions/2026-12-22-paperclip-bolt-action-pellet-weaker.md) (its table is the spec) in `src/` and `config/`, put them in the open First Fold Studio, play-test each gun, then run two muted bot matches with a 3 Staple plane and a Spitball plane in them. Done when the tests pass, the matches show no plane far over 60%, and Alan has a short list of what to feel. Strangers come in the early afternoon today.

> Read on demand (pointers, never "in full"): AGENTS.md → THIS → the decision page; then only what the step touches. The [23:13 handoff](handoff-2026-12-21-2313-beta-lane-weapon-test-ready-launch-tomorrow.md) still holds the launch plan. Memories: nerf-by-behaviour-on-theme, mute-studio-tests, play-runs-to-check-are-authorized, studio-play-grabs-mouse.

## STATE (verify before acting — state drifts between sessions)
- HEAD: this handoff's commit, main, pushed by the commit hook. Confirm: `git rev-parse --short HEAD`.
- Live: 2393 (`python tools/place_versions.py`). Saves 2395 (23:42) and 2396 (00:18) appeared around my Play runs, not made by hand, not published.
- **No game code or number changed this session.** Tests: 1,109 passed before the three script changes of 2026-12-21 evening; not re-run since. In a muted Play, Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio First Fold: open, Edit, test switches cleared, id by placeId 132768925825316. Rojo isn't serving; `tools/studio_push.py`, one file at a time.
- Cost last session: no agents, about 2 hours, one session on Opus 5.6, wrapped at the 40% context hook.

## NEXT ACTION + PLAN
1. **Build the six guns** (go given: "that's done for the pellet. You just need to make it happen"; Popper, Spitball and Paperclip each approved; the Rubber Band's 80 shots at damage 1.8 was in the set he answered without a word against it, so say it when you show him).
2. Bot matches: `tools/weapon_test.py suspects`-style set. Its planes with four Pellets are illegal once a Pellet weighs 2, so make a new set (3 Staples, 2 Rubber Bands + 2 Spitballs, free plane with 3 Pellets, 1 Paperclip + 2 Pellets, 2 Poppers). About 9.5 minutes a match; not while he is at the PC unless he says so.
3. Alan flies them: above all the Staple's recoil, whose size is his to feel.
4. Then the rest: a picture of the loading note; ask him again whether a room move may get a time limit; the full tests; his publish, restart, join once; public in the early afternoon (his click).
- If time runs short, say so early: the launch needn't wait. Damage, reloads and shots can change live through the Configs entry `balance` (half to double); weight, range, aim help and new behaviours need a publish.

## DECISIONS & WHY (this session)
- All six guns, his words and the numbers: the decision page. How balance is tested and what counts as unfair: [this one](../../docs/decisions/2026-12-21-balance-by-simulation-then-bot-matches.md).
- Spitballs and the Pencil: "leave alone", which I read as "Wet paper tears stays in, nothing more"; he approved that idea by name just before.
- Staple recoil: he wants "enough of a kick where there's somewhat of a skill to controlling it". The staples climbing by themselves was only my test.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md. His explicit go, each: any recording on his PC, uploads, publish, place saves by hand, account or page changes, gun or part numbers beyond the decision page, deleting the old skin-count rows, the testers' list, shop prices and new Robux products, new mechanics, going public. Never press a Robux button. Codex and Astra only for pictures and visual work.

## CARRY NOTES / GOTCHAS
- **Saved planes:** `Catalog:fitMounts` only trims a plane with more mounts than its body has. A saved plane that gets too heavy (four Pellets on a Classic Fold: 8 of 6) becomes illegal, not smaller. It must drop guns until the weight fits, when the save loads; I told Alan such a plane "would lose one". Test with a real old save.
- **Bot planes too heavy at Pellet weight 2** (`BotBuilds`): Popper Dart (3+2+2 of 6) and Tack Skirmisher (2+2+2+2 of 6). The ready-made planes (Fighter, Bomber, Carrier) still fit.
- **Recoil against the aim help:** within 3 degrees of the ring a shot goes exactly to the ring (`CombatEffects.aim`, `AimHelp.bend`), so a kick added before it is swallowed, and one added after it can't be steered out. Pulling down has to count. A burst lasts 0.18 s, faster than anyone reacts, so a kick that carries over from burst to burst while the trigger is held is what a hand can learn.
- **Aim help per gun:** `gun_assist_deg` is one number for all guns, read by `AimHelp`, `ClipGlint` (the warning flash) and `CombatRules.aimedAt`; phones have their own (6 degrees, plus the aim guide). Halve both for the Paperclip.
- **Paperclip damage** can stay `damage` 24 with shares of 0.5, 2.5 and 5 at 150, 600 and 1,000 studs, so the Hangar's hit pips and the live-balance limits don't jump. Its Hangar words change.
- **Double pop** as `fire_mode` "burst" (2, 0.2, 1.6) makes two Poppers fire together, as the simulation had it; today they take turns by click.
- The shooter's own shots are drawn from the same rules on the client (`CombatEffects` from line 440): change both sides.
- The simulation reads `config/catalog.json`; name the new fields as it does (`assist_deg`, `wet`, `kick_deg`) or change it with them. Then `check` and `sweep --levels 16,40`.
- With everything in, the best planes still win 61 to 68%, mostly with Spitballs or a Pencil. He knows and said to leave them.
- The Steam lane has uncommitted edits in `docs/workshop/lessons.md` and `docs/playtests/README.md`: leave them; commit by exact path.

## WHAT SHIPPED / OTHER QUEUED
- `ba2b3b376` The balance simulation, checked against the saved matches; five suspect planes for the bot matches
- `98426e218` Simulated people get the game's aim help; first live results beside its guesses
- `5c18cd73b` Alan's rulings on the Paperclip, Pellet, Popper and Spitball; the simulation can try behaviours
- `e241a9fae` Double pop and Wet paper tears are in, nothing about breath, the Rubber Band should fire longer
- `73bafb59a` The simulation can try a burst gun that kicks and a strip that runs out
- This commit: the final rulings, this handoff. (`07a7c9953` in between is the Steam lane's.)
- Queued: [roadmap](../../docs/plan/BETA-ROADMAP.md) items 27 and 28; Update 1 after the beta.

## KNOWLEDGE UPDATED
- `docs/decisions/` two notes and their index lines; `docs/systems/weapons.md` (how balance is tested, the lesson about simulated people, "ruled, not built"); STATE; memory nerf-by-behaviour-on-theme. Checker: OK (runs with the commit).

## POINTERS
- `tools/balance_sim.py`, `tools/weapon_test.py`, `match-records/test/` (tonight's four matches, not in git); `config/catalog.json`, `config/gameplay.json` `combat`, `tools/generate_config.py`; `src/shared/CombatRules.luau`, `AimHelp.luau`, `Catalog.luau`, `BotBuilds.luau`; `src/server/CombatService.luau`; `src/client/CombatEffects.luau`, `ClipGlint.luau`.
