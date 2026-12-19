# HANDOFF — 2026-12-19 — Beta lane: the Hangar's first page is a 3D showroom, built with Astra; Alan's look at round 2 and his ruling on skins come next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/HangarStage.luau, src/client/HangarShowroom.luau, src/client/Hangar.luau, src/client/TutorialLessons.luau, docs/decisions, docs/playtests, docs/systems, docs/workshop, .planning/hangar-scene
**Time:** 2026-12-19 02:58 -05:00

★ START HERE: Goal: the beta is ready to open to strangers. Opening action: **get Alan's ruling on skins, then his look
at the showroom's second round.** He said "I changed the skin on one loadout, and it applied it to all of them. So
obviously something's broken there." It is the game's rule, not a fault of the room: a skin belongs to the player, not
to a loadout (the Customize page says "Wear puts it on every plane"; the old cubby shelf showed it the same way). Tell
him that plainly, with the choice: keep it (my recommendation before the beta: no save change), or one skin per loadout
(a new rule and a save change: a how-it-works note for his OK first). Done when he has ruled and has looked at round 2.

> Read on demand: AGENTS.md → this file → [his words and the checks](../../docs/playtests/2026-12-19-hangar-showroom-first-plays.md)
> → [the decision](../../docs/decisions/2026-12-19-hangar-scene-becomes-the-workshop.md) → the
> [hangar page](../../docs/systems/planes-and-hangar.md). Memories: idea-in-words-before-concepts (new),
> astra-makes-the-models, alan-does-play-checks, plan-before-building-features, hangar-things-are-real-parts,
> view-stays-still-unless-asked, mute-studio-tests.

## STATE (verify before acting)
- HEAD = this handoff's commit on main, after `2e941ac33` (mine) and the Steam lane's commits; pushed by the hook.
  `git log --oneline -8`.
- Tests: **1,042 passed, 0 failed** before Astra's second round (`FFP_GAME=D:/FlyFightPaper python D:\FlyFightSteam\tools\run_tests.py`);
  not re-run after it (it changed only `HangarShowroom.luau`, which compiled and ran in Play). Re-run to confirm.
- Studio First Fold: in Edit when this was written, sound on, nothing saved, Rojo carries today's code. My Studio
  account wears the Dragon skin from a check (nothing is saved in Studio). Only in the editor: the 12 hangars 95 long,
  `Assets.HangarBoards`, `ServerStorage.ClaudePreview` and `ServerStorage.ClaudeShowroomPreview` (**remove both
  before any save**).
- The save format is still 23. A publish needs the servers restarted.
- Cost: Astra on Alan's ChatGPT plan: six picture rounds (about 3 minutes each) and two build rounds (about 30 and 20
  minutes). Four Sonnet reviewers, about 135,000 tokens each. Four short muted Plays of mine. No uploads, no saves.
  Primary context about 55%.

## NEXT ACTION + PLAN
1. **His ruling on skins** (above) and **his look at round 2**: grab the wheel; grab the plane, tip it over, let go;
   tap a hung plane; Presets and back; tap the name or pencil; the walls' craft supplies (they sit toward the screen's
   edges: he may want more, or closer in); the easel beside the mechanic.
2. **Checks still owed on the showroom, none started:** the Hangar Tour's changed steps (Training > Hangar Tour); the
   room at phone size in a Play (Astra measured the stat words at 13 to 20 pixels there from editor pictures: small);
   the Hangar opened from a desk in a match (does any match piece show through, does the camera come back); the other
   moving skins on the floating plane (it is scaled to fit the stand: watch for pieces drifting apart).
3. **Not built, say so if he asks:** the picked plane flying down from its pegs (it swaps in place); a locked preset's
   plane darkened (its tag says "Unlocks at level N").
4. Then the list from before: his look at the first-buy pack cards, the first visit's new order and the tips; play
   every Training lesson and fix what is stale; the desk and match screens at 1366 x 768; the four small shared
   hangars; two players; frame rate at the very end; a place save (his go).
- **Stop rule:** no more concept pictures or reviewer passes on the showroom. Changes he asks for go straight to
  Astra (the look) or the code, then one muted Play of mine, then his look.

**Holds, his explicit go each:** uploads, place saves, publish, the live testers' list, the shop and prices, taking
the screen beyond check Plays, new mechanics or numbers he hasn't asked for (a skin per loadout is one). Never press a
Robux button. Codex only for pictures and big visual work unless he asks.

## DECISIONS & WHY
- **The room is a set of its own, not the match's hangar** (his words: "We can't use the actual hanger, but maybe it
  should look like a hanger"): built on this screen only at `CFrame.new(0, 3000, 0)`, closed on every side, and the
  game's camera is lent to it while the page is up.
- **Taps are unseen buttons laid over the room's pieces** (the camera is fixed, so each piece's place on the screen is
  known): big enough for a finger, and the Hangar Tour's highlight finds them by name as it found the cubbies.
- **The floating plane is built as a flying plane** (welds on an anchored Root) so a skin's movement plays; the hung
  ones are still. Its height is worked out from how it is turned, so it never clips the stand.
- **Wheel and plane are two grabs** (his ruling): the wheel carries the plane round; the plane's own turn and tip sit
  on top and ease back when let go.
- **Renaming:** a tap on the easel's name or pencil brings the old name tape up at the top of the screen to type on
  (a phone's keyboard covers the bottom). My pick.
- **The Hangar Tour's words changed** because "cubby" no longer exists: mine, his to change
  ([tutorial](../../docs/systems/tutorial.md)).
- `BuildShelf.luau` is deleted (replace, don't copy); its pictures stay in `UIAssets`, unused.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md; idea in words before pictures; Astra does the look in the real project, I do the code; Alan does the
  Play checks; mute my Plays; add files to a commit by exact path (the Steam lane commits here too).

## CARRY NOTES / GOTCHAS
- **My mistake:** five concept pictures and four reviewer passes before the idea was agreed; all refused. Lesson and
  memory written.
- A tap sent right after closing the Gift Calendar is lost: tap the menu's Hangar twice in a test.
- In Studio's editor, aim with `screen_capture`'s own camera settings; `CurrentCamera.CFrame` keeps the place and
  changes the aim.
- Astra's preview needs Edit mode: ask Alan to hold his Play while it works (his Play stalled round 1).
- `require` of `MenuController` from the Studio tools gives a fresh copy with no `show`: drive the menu by taps.
- Before changing a line in a Roblox script, search `D:\FlyFightSteam\tools\make_pack.py` for it (its one
  `Hangar.luau` rule, on `warmSkins`, still finds its line).
- From before: the weekly goals pay 1,000 where the old words said 2,000 (his number); the phone aim guide's hook is
  off; `state/STATE.md` is over its 60-line rule.

## WHAT SHIPPED / OTHER QUEUED
- `4fd5db0cd` three workshop concepts sent · `d26cce8f2` the showroom idea and its two pictures
- `16eb423ab` the first page is a 3D showroom (Astra's room, `HangarStage`, the Hangar and Tour wired, `BuildShelf` gone)
- `6393dd2da` no rename pencil asked for on a preset · `2e941ac33` Astra's second round (walls, easel, tags clear of Back)
- this handoff's commit: playtest note, decision outcome, lessons, STATE, LATEST
- (`b9ef3a98c`, `d2684dd0f`, `f9ae4abad`, `64b1471ba` are the Steam lane's.)
- Queued: the plan above, then `docs/plan/BETA-ROADMAP.md` section 1b.

## KNOWLEDGE UPDATED
- Systems: planes and hangar (the showroom: where it stands, Code table), tutorial (the Tour's new words).
- Decision: the hangar scene becomes the workshop (the idea, his pick, his rulings, the open skin question; index line).
- Playtest: `2026-12-19-hangar-showroom-first-plays.md` (new, indexed).
- Lessons: "A menu as a 3D room" (seven lines). STATE: the top bullet.
- Memory: idea-in-words-before-concepts (new); astra-makes-the-models (the partnership that worked).
- Checker: docs OK (479 pages).

## POINTERS
- Code: `HangarStage` (`make`, `hang`, `float`, `place`, `step`; `GAP`, `BACK`, `SPIN`), `HangarShowroom.build`
  (Astra's; its Set is described at the file's top), `Hangar.luau` (`pick`, the `stage` table, the shelf page in `render`).
- Astra's workbench: `.planning/hangar-scene/build/` (`ORDER.md`, `ORDER-2.md`, `NOTES.md`, `look.py`, `preview.lua`,
  its `v1-` and `v2-` pictures); its conversation: `codex exec resume 01a28d23-d9f5-7cc2-87b0-49c4e33af28f`.
- Pictures from his game: `.planning/hangar-scene/showroom-in-play-v2.jpg`, `showroom-in-play-dragon.jpg`; the
  approved concept `showroom-a2.png`; the block-in `showroom-blockin.jpg`.

## AAR
- Planned: a real screenshot, concepts over it, his pick, build, show. Actual: five concepts refused; the idea agreed
  in words; a block-in in the real room; the concept accepted; built with Astra in two rounds; his first Play's notes
  built and checked. Not done: his look at round 2, the Tour, phone size, the Hangar from a desk.
- Why: the first pictures stood the flat menu's pieces in the match's hangar before he had agreed what the screen was.
- Same next time: the fixed function shape and preview tool for Astra; my half written while it builds; a muted Play of
  mine before he looks. Differently: beats in words first; one reviewer at the end, not one a round.
- Cost check: the build was fair (two Astra rounds, the halves met on the first Play). The five refused pictures and
  their four reviewers, about 540,000 tokens, bought nothing.
