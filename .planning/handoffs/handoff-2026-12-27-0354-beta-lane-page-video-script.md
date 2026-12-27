# HANDOFF: 2026-12-27: the page video's script is being settled with Alan; nothing filmed yet

**Labels:** kind=product · lane=beta · branch=main · issues=none · areas=src/client, src/server, src/shared, config, assets/ui/guide, docs
**Time:** 2026-12-27 03:54 -05:00

★ START HERE: Alan picks the song (five links in `docs/plan/CLIP-SCRIPTS.md` section 6), then the script's times go onto its beats. Done = he says yes to the whole script; only then film.

> Read on demand: AGENTS.md; [the pay-back decision](../../docs/decisions/README.md) (2026-12-27) and "How fast it goes, measured" in `docs/plan/PART-UPGRADES-PLAN.md`; [the order](../../docs/plan/BETA-ROADMAP.md) (row 37), [no words needed](../../docs/decisions/2026-12-26-learnable-with-the-words-covered.md), [the payout plan](../../docs/plan/GOING-DOWN-PAYOUT-PLAN.md), [the break](../../docs/decisions/2026-12-26-the-break-in-your-hangar.md).

## STATE
- Public game live on **2515** (Alan published 2026-12-27 about 03:03); outdated servers restarted; `upgrade_token`, `unfold` on sale, the Starter Pack's words and picture renewed. Four matches recorded on 2515 by 03:18; script errors and frame rates there not read yet.
- `part-upgrades` is merged into `main` (`fe704a01d`), src and config identical to what is live; work goes on in `D:/FlyFightPaper`. The branch folder is no longer needed.
- Film bots: `cb5954551`, testing only (Root attribute `DevFilm`); in FFP Test's Studio (`510d1509-c05a-4828-a5ea-124a3d8f55ea`, Edit), not published, never seen in Play. In a test: 54 to 138 studs behind, sharpest turn 80 degrees a second.
- Tests on main: 1,270 passed, 1 known failure (Shapecast). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py` (**without FFP_GAME it tests another folder**).
- Cost since the last checkpoint: no agents.

## NEXT ACTION + PLAN
1. His song; time every shot to its beats. 2. With his go and the PC free (about 20 min): three winners' scenes in FFP Test, all as the plain R15 character (Book Kicker, Camera Flick, Fold It Up), recording only that Studio window. 3. First look at the film bots in Play, then a 10 s street chase. 4. The rough whole video for his yes. 5. Read 2515's records (errors, frame rates); take the 20 old plane-part items off sale; `ms.ours` on his iPhone 12.
- Alan's go, each: publishing either game, any upload, bot matches, recording his screen, a Play while he is at the PC.

## DECISIONS & WHY
- Alan, 2026-12-27: script before filming; three 1st-place emotes side by side, same basic R15 character, all covering the camera at once (not the Magician, not Bubblegum); no Dragon until it is remade, Shark Jet in its place; other camera angles fine, "nothing too crazy"; music exciting, not rock, not 8-bit, needn't fit the theme.
- Mine: three pictures, not three winners in one room (Roblox refuses what can't happen in the game). Street Race's outside song broke a written rule; the likeliest reason it was refused.
- Alan, 2026-12-27: his own flying is "janky", so "I don't play, you play"; "still real gameplay footage"; "stupid bots" that flee through the buildings when shot at. So real matches flown by bots, filmed by the Director; not the staged takes.
- Mine: the pilot flies the runner's own line (never swerves) and holds fire until the chase has lasted 8 to 13 s.
- Alan, 2026-12-27, on old buyers: Paper back for Paper, tokens worth the same for Robux, "we're not putting the parts in mint condition", nothing for skins, guns or chests; a note that says sorry, what came back, and how parts and tokens work.
- Alan, 2026-12-27: "put the upgrade token and unfold in the Robux shop", before publishing.
- Mine: a late receipt for an old plane part pays tokens; bought tokens still end at a prestige, as their note says.
- Alan, 2026-12-27: "copy FlyFightPaper test. Over to the public game"; for the page video he records his own matches in different skins, shows customizing, skins and emotes, and the Camera Flick's fall carries us to the next part.
- **No way back after this publish:** saves go from number 26 to 27, and 2509 can't open a 27. A fault is fixed forward.
- No PC settings change for a slow-phone test: he did not agree to it.
- Alan on planes freezing and teleporting: "if we could solve it, it would be amazing". Filled on each player's own screen, only while no word comes: the aim ring and shots stay as they were (his rule since 2026-12-04). Roblox's own body can't be moved for it, so each plane hangs on a second body there (lessons page).
- Mine: it waits after 1.2 seconds or at a wall, and a plane being flown on can't ram anyone.
- Alan on the outline: "I like the way the outline looks"; the orange shape behind the plane "is going to make the skins look horrible". So Roblox's own outline stays, round the paper and skin only.
- Alan: "ok lets just build these changes into low mode". No "Drawing test" button. The full look is unchanged on purpose.
- The colour wash (WarmTint) stays in low mode: without it the room changes colour, and the PC can't time it.
- Planes within 300 studs keep their outline in low mode; far ones wear their side's colour. Dropping the near ones was my mistake: Alan called it "game breaking".
- Alan, after 196, on the Crash Course: "Not after the match, in the second match, not after I went down the second time." The button no longer cares about takedowns; the pop-up is back in the break, after the gift. My mistake: the break had turned the pop-up into a small button.
- Alan, on going down: "boom, up a level, boom, up a level ... very exciting, explosive". A long show is fine because Launch is never held up; launching runs the rest in 1.6 s.
- Mine: the next match's mode is the one played longest ago; the strip names it. For him to change.
- Mine: the hand taps Launch only until a first match is done, and at the break after it. A fresh judge with every word covered missed Launch before that, and pressed it after.
- Mine: the ladder starts at the bottom and the gold star waits until you have points (everyone had "1st" with 0 points).
- Mine: on phones whose guns shoot by themselves the hand shows steering, never FIRE.
- The desk plane's hop is a copy (`DeskCare`, `Care.hop`): moving the real one made it drift.
- Alan 2026-12-26, on the break: "There's no balloons. The only balloons are in the crash course. So they shouldn't pay anything." and "Experienced players get the same break as the beginner matches." The rest: my picks stand (chest and weapon wait in the Hangar, one look at the going-down moment in the big test).
- Mine: small pay for simple flying is full for a pilot's first 3 matches and gone by the 11th; the finish bonus falls from 45 to 30 Paper the same way. The amounts are in `economy.json` `flight_pay`.
- Mine: flight pay passes no time to the save, so it uses the boost on now (the engine's own clock was refused).
- Alan 2026-12-26: ground toys may be simple for everybody; hints of toys in low mode. Mine: plain blocks instead of the flat pictures he suggested (same cost, right from above).
- Alan 2026-12-26: slow phones load no skins ahead during a match (built).
- Alan 2026-12-26: upgrades cost Paper; a token skips the Paper and the level; five free tokens as level rewards, the rest Robux; never tokens for Paper. His words are in the decision page.
- Alan 2026-12-26: several upgrades before the condition changes. Yes to three a condition at 200, 400, 600 Paper, one token filling the whole bar.
- Mine, for him to change: tokens at levels 10 to 50 by tens, Crisp at 15, Mint at 30, Creased open from the start.
- Unfold gives Paper back as Paper: turned into tokens it would be a way round the levels.
- A token is never used without a note that asks; Paper goes at once.
- No light copies of skins (Alan 2026-12-26: more to load, and looks are what makes them wanted). Thin them only where nothing shows.
- The Toilet Roll's Crisp pieces have their own boxes, a hair bigger than the old ones: squeezed into the old ones, the tube broke through the wrap.
- Planes in light mode still fly today's plain shape; they are dressed again when light mode ends.

- Thin skins dropped from the speed list: triangles are not what a skin costs (its moving parts and trail are). Tiny shadows dropped: about 0.1 ms. Numbers on the performance page (branch).
- SLIM (Roblox's own far copies) not tried: it needs Team Create, the town grouped into Models, and may look different: his choice, on a copy.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; memories no-quality-cuts-for-fps, look-at-textures-before-upload, click-check-like-a-player.

## CARRY NOTES / GOTCHAS
- Studio's `execute_luau` cuts answers at 100,000 characters without an error: my first compare said the town matched when it had not looked at it.
- `Director.luau` has not run since planes got a second body (`PlaneGlide`): try record and replay first in the trial.
- Outlines: 145,000 to 153,000 triangles for 10 or 11 planes before, 11,000 to 12,000 now, same line. The paper of other planes in the air sits in a group (`PaperGroup`): go through a plane's pieces with `Aircraft.pieces`, never `GetChildren`. Skins that replace the whole plane keep the old outline: a possible next saving.
- iPhone 12: public 2509 cool 59 frames, low 49; FFP Test 211 60, low 53, pictures 14.1 ms (201 on a hot phone: 53, 41, 15.3). Planes stood still 48 and 47 times a minute: the connection, not the drawing.
- On another player's plane the client sees `Root` (ours, jointed to it) and `Flown` (Roblox's). Only seen with bots; two real players not tried.
- Open question to Alan: did the Crash Course button show after his second time down on the iPhone 12?
- A `Highlight` that is off must not stay inside its model (lessons page).
- FFP Test's match records: `read_matches.py` reads only the public game; FFP Test's universe is 10793011117, the same store name.
- Not seen: the climbing bar on a phone screen, its sounds (the tests were muted), the Crash Course card after a gift left closed.
- Not checked in the big test: Unfold for Paper, a Mint part, the emote screen's plane, a break with several players, auto-fire under a real thumb, all frame rates (the PC was at 96%). The team card's X and the Range note's gun name were fixed but not seen again.
- "Folded itsfinn" on the fold camera is the rank name "Folded", and reads like an action: tell Alan.
- Still weak with no words: Brake and Boost on a keyboard, the fan, whose plane the fold camera shows.
- `UnlockCard` opens from the Dev menu only now: delete it after the test if he likes the flow.
- Unity's picture baker has no licence now: `$TEMP/tex.py` writes a picture straight into the hidden version.
- Far-plane tint (row 24): pictures at 0, 0.4 and 0.75 differ too little to choose by; low mode had come on by itself (PC at 99%, five Studios open). Take them again in full mode, or keep 0.5.
- That busy PC makes every frame time from this session useless; the launch hitch is not measured.
- Memory in Play: our scripts 33 MB, sounds under 2 MB: only pictures are left to save.
- An FFP Test save that already had a bought part Mint keeps it (test game only); the pay-back runs only on saves coming from the public game (26 to 27).
- A bent sticker lying perfectly flat made the plane's place 0/0 and hid the plane (Creased Swept Wings only, never published); fixed in `settle`/`moved` in PlaneLooks. All 24 parts x 4 conditions built clean after it.
- FFP Test 162's saves hold two numbers a part; the new code loads them Crumpled with their tokens back (unit test).
- Every lesson step needs an `update` function, or the lesson stops with an error (the unit tests don't see it).
- The hidden PC version: `$TEMP/start.sh` and `$TEMP/go.sh`, and the Settings stand-in in testing.md.
- Looking at new pieces: build planes in a muted Play with `Aircraft.build`, set `OnShow` and `Conditions`, `PlaneLooks.dress`, a bright pink wall behind, today's piece beside it. Blender alone missed three faults (lessons, Making 3D models).
- A piece in `AircraftPieces` has its own turn: change `Position`, never write a bare `CFrame.new(x, y, z)`.
- In a phone-view Play the Studio mouse tool does nothing: open screens with the `DevScreen` player attribute ("missions", "boosts").
- The Mech never tore in Play (its 13 pieces asked for too much room); fixed on the branch, **the public game still has it**, with the cork fix for its next update.
- The gap between the roll and its wings is in today's plane too; left as it is.
- FFP Test's File menu takes only a real mouse: full screen control, File, Publish (never Publish As). Never press a Robux button in a test.
- Still unseen: a part's Mint "Done" card, a gun card with Paper and Robux, "Next:" near the top level, the token plate moving, Unfold for Paper, an old-shop part, the emote screen's plane, the fold camera on another plane, the crash course.
- Rams on 2509 against 365 and 523 in 2,747 minutes: still to read. A Chrome tab of Creator Hub's performance page may still be open.
- Not mine, never commit: `docs/plan/MARKETING-PLAN.md` changes, `tools/art/hero.py.old`, `tools/face_rig.py`, `.claude/skills/player-psychology/`; the branch folder's picture copies.

## WHAT SHIPPED / OTHER QUEUED
- On `main`: `cb5954551` film bots; `fe704a01d` the live version merged. On `part-upgrades`: `6bfdb2b0f` old buyers paid back, the note, the two items' ids, progression measured; before: `8fb29d8f1` how to copy into the public game, and the video beats; `64337cab5` planes flying on cost a seventh; `d5868c62e` the iPhone 12 result and the phone to buy (docs); `36ca1530b` planes fly on through a gap; `674ba0944` cheaper outlines; `4b6f4fd7f` near planes keep their outline in low mode; `fa202d36d` low mode draws far less; `c0db51103` the iPhone 12 numbers; before: `300af7fa5` the bar climbs level by level; `0eaf8c756` the Crash Course asks again; before: `06e5995bc` the big test's faults fixed; `bdd2eb646` the picture sheet's real number; before: `658ff5374` pictures, ladder, Crash Course hand; `ca21f2f26` the teaching hand; `77c4d1c53` the break and the closing report card; before: `56aa4139b` going down pays out, `681474cd0` main merged in; on `main`: `daa9a4046` the break's rulings; before: `c1e984b98` simple ground toys, low mode's lamps, cars and trees, the skin pause; `6d5e5bb87` arrows, wall help, way out, auto-fire, course button, Boost key, timings; `454807661` hidden pictures no longer painted, updates only when changed; `8950d91ea` hangars a slice a frame, thin town shapes; before: `3958efe70` and `69345fcb7` the slits fixed and holes counted, `cbdacb2c8` the Mech tears, `ecc133e30` all pieces in the game, `d0719d9e2` upgrades cost Paper, `ccce0a172` three small upgrades a condition and the flat-sticker fix, `25b23ca4d` a token can be used any time in the Hangar and the Shop's note. Queued: black plane at the start, phone lag, `SkinShadow` error.

## KNOWLEDGE UPDATED
- Bots page (film bots); docs check OK; before: the pay-back decision, the upgrade plan (who has what, measured pace), economy page; docs check OK; before: studio-and-rojo (copying, no way back past 27), clip scripts 6; before: performance (the before and after table), the weak-devices decision, lessons (the Highlight); docs check OK; before: the payout plan, menus and HUD, tutorial, the Crash Course decision, performance (his iPhone, the public phones); before: a playtest note, tutorial, menus and HUD, testing, telemetry plan, lessons (a first visit starts from a real press); before: modes and scoring (the break), menus and HUD, tutorial (the hand), the word-covered decision with its test result; before: economy (small pay), menus and HUD (going down), tutorial (two new files); before: performance (ground toys, low mode, memory), decision page on the toys and slow phones; before: performance (second round), menus, flight, hangar, audit and two decision pages. Tutorial and telemetry pages still lack the phone words and `row.ms`. Before that: the plan, the audit page, damage and deaths, lessons (box from used corners; meshes opened to read are fixed-size). Checker OK.

## POINTERS
- `src/client/Hand.luau`, `src/client/PlaceLadder.luau`, `RoundRuntime:stepBreak`, `src/client/QuickLaunch.luau` (`drawBreak`, `point`).
- `Runtime:flightEarn`, `payFlight`, `flightDown` in `src/server/RoundRuntime.luau`; `src/shared/FlightPay.luau`; `src/client/GoingDown.luau`, `src/client/Guide.luau`. For the break: `Runtime:phaseChanged`, `MatchService:_advance`, `src/client/RoundEnd.luau`, `src/client/DeskHangar.luau`.
- `Upgrades.pay`, `refuses`, `nextAt` in `src/shared/PartUpgrades.luau`; `upgradeFoot` in `src/client/HangarParts.luau`; `part_upgrades` in `config/economy.json`.
- `seen`, `holes`, `joining` in `tools/art/part_conditions.py`; `dressPart`, `settle` in `src/client/PlaneLooks.luau`; `src/client/HullBites.luau`; `tools/hit_shapes.lua`.
