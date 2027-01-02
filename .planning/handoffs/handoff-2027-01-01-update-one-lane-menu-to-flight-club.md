# HANDOFF | January 1, 2027 | Returning pilot menu and Flight Club for Claude

**Labels:** kind=product+docs · lane=update-one · branch=codex/update-one · issues=none · areas=future/flight-club,docs/decisions
**Time:** 2027-01-01 20:46 -05:00

**START HERE.** Alan wants Claude to pick up the menu redesign. Read the [revised volcano layout](../../docs/decisions/2027-01-01-flight-club-plaza.md) before trusting any old drawing. When Alan resumes building, the first deliverable is a measured, walkable placeholder arrangement inside the real volcano, photographed from the actual cameras. The six stations face the center and two usable decks lie on opposite ends.

[Full discussion and picture index](../../future/flight-club/DESIGN.md) covers the original A, B, C and A + C concepts, the three walkable options, social play, server decisions, open questions and Alan's criticism. The previous handoff predates that criticism.

## STATE

- Work here, even if Claude opened in the public repo: `C:/Users/gutie/.codex/worktrees/update-one/FlyFightPaper`, branch `codex/update-one`. Follow AGENTS.md. The separate D drive checkout has work in progress. Leave it alone.
- Before this record, local `d5656768e` and remote snapshot `6957c2300` matched by content. Check with `git status -sb` and `git diff --exit-code HEAD origin/codex/update-one`. Local history and the snapshot differ by design. Preserve unrelated files.
- One existing unpublished place at `C:/Users/gutie/.codex/worktrees/update-one/FlightClub.rbxlx`. Last seen in local Studio Play. Verify with `python -B tools/studio_cli.py list_roblox_studios`. No need to launch for document review.
- Documentation passed `python -B tools/check_docs.py` with 551 reachable pages. No runtime changes or new gameplay test in the handoff pass. [Earlier PC playtest](../../docs/playtests/2027-01-01-flight-club.md). For the standalone rule checks, run `luau checks.luau` in `future/flight-club`.
- Handoff pass used no subagents. About six minutes to draft. Earlier build costs, token counts and context use unavailable.

## NEXT ACTION + PLAN

1. On Alan's next build direction, fit the actual chamber with a central gathering space. Check arrival, a left turn to Hangar, right to Rewards, diagonals to Shop, Duels, Training and Missions, open routes to both decks, realistic avatar scale and a full four-court crowd. Keep the active design in the same unpublished place.
2. Save the exact placeholder shots and camera settings. Once the overhead view and player views prove the fit, move to focused station concepts. Supply the matching site photograph to the image generator as the geometry reference along with real Fly Fight Paper style references. Preserve perspective, neighbors and openings. A prompt and generic style sheet alone failed.
3. Show Alan the proposed fit and station concepts before final models. Check the built footprint from the same viewpoints, including mobile controls and sitting. Then adapt the reusable work separately to the desk and the original Bell Tower. No final site has won.
4. Later, decide server routing, beginner flow, grace, scoring and release scope. No release, public changes, live rewards, queue wiring, asset upload or port is authorized by this handoff.

## DECISIONS & WHY

- Returning players should find Shop, Play and Duels immediately. Walk-up destinations and direct buttons must both work. Alan chose to explore Classroom Lobby. Launch Desk remains an alternative.
- Keep the complete game as the setting. Alan rejected a partial reconstruction and then the repeated strip layout. A short prototype limits backend work, not visual effort. Treat signs, kiosks, pads, benches and their placement as unapproved.
- Dedicated social arrival with a staged dogfight avoids tying the crowd to 12 seats. A local club inside a match server lets those 12 visit during intermission without another server transfer. These are distinct uses.
- Showcase Plane is social and inspectable. Build toward Update 1 and consider a smaller 0.5 version later. Match substitutes retain the pilot's visible identity. Protect all human progression and costs from bot actions.

## CONSTRAINTS / PRINCIPLES

Use the [local guide](../../future/flight-club/README.md), [menu direction](../../future/flight-club/DESIGN.md) and project design and modeling checks. Preserve the tower, streets and real map. Keep Studio muted unless testing sound. Don't create more copies. Never publish the walkthrough.

## CARRY NOTES / GOTCHAS

- The tour shares its active room across the server and locally hides tunnel lining. It does not establish live pilot isolation. Autopilot uses demonstration counters and an exhibition flight. The 16-counter rule tests do not prove integration.
- The old scale sheet used pilot units and the demo doubled them. Check real rigs before sizing anything. The floor missed the volcano center. A correct team highlight didn't prove the courts felt big enough.
- Old location art swaps sides in reverse shots and sometimes stacks mats. The older elevated lab bench is superseded. The real game has Codes and Duel even where older source pictures omit them.
- One unresolved Roblox content type warning is recorded in the playtest. Phone performance, crowds, live cutover and the earlier vague "additional opportunity" reference remain open.

## WHAT SHIPPED / OTHER QUEUED

- `263589c8e` / remote `a9b55c6f2` built the local full-map walkthrough.
- `1ddce9e2d` / remote `ba0ef4c43` recorded its original tests.
- `d5656768e` / remote `6957c2300` recorded menu history, the revised plaza and in-place concept workflow. This separate record points Claude to that work.
- The corrected plaza, photography, station art and construction have not started. No Roblox publication.

## KNOWLEDGE UPDATED

The menu system page and local guide point to the design record. The decisions index, workshop lesson and state page now reflect the rejected fit and next review. No new incident. Documentation check passed. No handoff memory helper in this checkout.

## POINTERS

- Art root on this PC is `C:/Users/gutie/.codex/visualizations/2026/12/08/01a25368-6476-7503-8712-eb236bb4494f`. Open `returning-pilots/compare.html`, `flight-club/index.html`, the two `volcano-*.png` concept originals and `flight-club/studio.html`. A portable copy of the pictures and notes is in `Flight-Club-Claude.zip` there.
- [Earlier walkthrough handoff](handoff-2027-01-01-update-one-lane-flight-club.md) for historical context only. [File map and controls](../../future/flight-club/README.md).
