# HANDOFF — 2026-12-13 — Item 11 done: the printed paper folds into the plane; item 12 (kill feed colours) is next

**Labels:** kind=product+ui · lane=beta-lane · branch=main · issues=none · areas=src/client/RefoldShow.luau, src/client/PlaneLooks.luau, src/client/DevTools.luau, docs/systems, docs/decisions, docs/plan, docs/workshop, state
**Time:** 2026-12-13 01:01 -05:00

★ START HERE: The goal is a finished beta: the small agreed things on `docs/plan/BETA-ROADMAP.md` section 1b done one at a time, then saved and published on Alan's go. Item 11 is done ("looks good, lets move on"). Open with item 12: the kill feed's slips that are about you stand out in colour (gold when you fold someone, red when you are folded, blue when you assist), no plane pictures. Done when Alan has seen it in a match and said so. Then items 13 and 14, each told to him in plain words before it is built.

> Read on demand: AGENTS.md → this file; then `docs/plan/BETA-ROADMAP.md` section 1b (items 12 to 14), `docs/plan/RELEASE-BACKLOG.md` rows B4 and B5, and `src/client/FlightHUD.luau` (the `KillFeed` panel and its slips). Skill before any screen: `design-theory`. Memories: plan-before-building-features, mute-studio-tests, play-runs-to-check-are-authorized, alan-does-play-checks, text-fits-its-box, look-before-explaining.

## STATE (verify before acting)
- HEAD `5f50e1999` on main plus this handoff's commit; pushed by the hook. Confirm: `git rev-parse --short HEAD`, `git status -sb`.
- Tests: 946 of 946 passed in Play at `c89ce3ca2` (the commit after it is docs only). Re-run in Play on the Server: `require(game.ServerStorage.FlyFightPaperTests.unit.TestRunner).run()`.
- Studio "FlyFightPaper(First Fold)": in Edit, `DevMute` cleared, nothing of mine in the place. Rojo serve was syncing all session. Another Studio (`UpdateOne-FlightTest.rbxlx`) was in Play the whole time: not mine, left alone.
- **The published game still has the time capsule only.** Everything since is in Studio: not saved, not published.
- Cost: no agents, no uploads; about 10 short muted Plays and 12 short recordings; four edit-view pictures. Primary's context at handoff: about 45%.

## NEXT ACTION + PLAN
1. **Item 12, the kill feed marks your own rows.** Proof: a match in Play where your fold, your death and your assist each show their colour, checked on a screenshot (words still fit their slips), then Alan's look. I read the code only far enough to see four identical slips; confirm what the feed does today before changing it.
2. **Item 13** (a crash right after a hit always credits the hitter: a check, so a unit test may be the whole job), then **item 14** (the Prestige warning on Robux part purchases). Three plain lines to Alan before each; each needs his look before the next.
3. **Known bugs:** the Shark's fin through walls; the shake with slow planes.
- **HOLDS, Alan's explicit go each:** uploads, place saves, publish, any new mechanic or number, the shop, taking the screen while he is at the PC.

## DECISIONS & WHY (this session)
- **Item 11 is done, in two builds the same night.** First the agreed five beats (bare-card dart, pop, colour wash). Then his idea: "what if the blank paper started out as a a piece of paper with all the colors the skin is made up of so it looks like the paper folds up into the plane"; "yes" to the beats; watched: "looks good, lets move on". The bare-card plane and the wash are gone. All in the decision note.
- **Item 12's scope is my reading, not his word.** I described it twice as the three colours only and asked; he answered neither time and said "lets move on". Recorded on the roadmap as a go for three colours, his to reverse. Say so again in one line when showing it.
- **The paper is printed on both sides.** I had told him flaps would show an off-white back; both sides is simpler and keeps the dart in colour. Told to him; he did not object.
- **Whole-shape skins print with their own colour picture** (patches of every colour), not a hand-picked colour list as I first described: it needed no new data. Mech's paper is the darkest.
- **No skin: plain colour per half** (each side's wing colour). A game script cannot read which picture a bare piece wears; that only worked in Edit.
- **Fold 1 is a crease** (lifts into a V and opens again), and **a paid refold spaces its four folds over the desk's 3 s**. Both my calls, both told to him.
- **Sounds are unheard by anyone:** the Fold It Up emote's paper flap on each fold, the gift's soft pop at the pop. He watched with sound on and said nothing about them.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md hard limits; the holds above; one set of rules for every player. Design pass on enlarged crops before he sees a new screen piece.

## CARRY NOTES / GOTCHAS
- **Not seen in Play (item 11):** a skin changed through the real Hangar screen (I used the dev skin switch), a paid refold after a real flight, "Taping..." and "Refilling..." on LAUNCH. The Shark's white puff plays over the dart before the pop; untouched.
- **Still owed from earlier handoffs:** the pop on the pause menu's "Leave the match?" note and the Missions chest choice; the 3D part fade-in on shop cards; his look at screens arriving whole; the box from the desk camera on PC; top half of the scoreboard or of your own team; the Noob Blade in flight; the cheeky line's wording; nine guns not fired in a real flight; the hangar's trail picture since the swirl change; did the welcome show once on his phone; the three shop-tied buttons; the wing "built piece by piece" he described (ask him to point at it).
- **Reading a Play on film:** `video_capture` round a client script, then an ffmpeg strip cropped to the plane (the desk's plane is small on screen). Studio gave about 30 frames a second in front, 10 behind another window. Do not call `get_console_output` in this place: it returns thousands of lines; hook `LogService.MessageOut` in the test script instead.
- **Getting to the desk from a script:** on the Client, `Root.RoundAction:FireServer("join")`, wait for `workspace.Planes[<UserId>]` with `State` "DESK". Dev skin: `FireServer("devSkin", "<id>")` ("" takes it off); `"devRefold"` for the 3 s refold. After about two minutes the desk's safe time runs out and the plane is elsewhere: restart the Play.
- While Alan's own Play runs, the tool cannot reach Edit and a Play of mine would end his: say what was not run and ask him to stop it.
- STATE.md is at its 60-line limit.

## WHAT SHIPPED / OTHER QUEUED
- `83ac12ef8` Item 11, the quick folds: the sheet folds itself into a dart in four folds, pops into the new plane in bare card, and the colours wash on from nose to tail
- `c89ce3ca2` Item 11, Alan's printed paper: the sheet wears the new skin's colours from the start, folds into a dart and pops straight into the plane
- `5f50e1999` Item 11 done: Alan watched the printed-paper refold, "looks good, lets move on"; item 12 is next
- Queued, needs his go: a place save and a publish of everything since the time capsule; the shop-tied buttons.

## KNOWLEDGE UPDATED
- `docs/systems/desks-and-service.md`: the refold as it is now (press, printed sheet, four folds, pop), where each paper's print comes from, what was and was not seen; the Code table row.
- `docs/decisions/2026-12-13-refold-you-can-watch.md`: his printed-paper ruling in his words, status "built and watched", my calls he can reverse.
- `docs/plan/BETA-ROADMAP.md` section 1b: item 11 struck with his words; item 12 marked next with the scope reading.
- `docs/workshop/lessons.md`: a shape nobody has drawn shows late; check a test object is where the camera is; a thing grown about its middle at the desk is behind the note; flat triangles are two WedgeParts; a game script cannot read a SurfaceAppearance's picture; one picture over many flat pieces (the Decal numbers); a Decal shows on a see-through part and a first-asked picture comes late.
- `state/STATE.md`: item 11 done, item 12 next.
- Checker: `python tools/check_docs.py` OK (387 pages).

## POINTERS
- The refold: `src/client/RefoldShow.luau` (`printOf`, `dart`, `fresh`, the stages), `src/client/PlaneLooks.luau` (`skinOf`), `src/client/LaunchThrow.luau` (`planeCopy`, `Throw.show`).
- The kill feed: `src/client/FlightHUD.luau` (`KillFeed`, its slips), `src/shared/Lines.luau` (the feed's lines), `src/client/CombatEffects.luau`.
- Pictures: `.planning/item11-quickfolds-strip.jpg` (no skin to Tiger Stripes, the printed sheet).
