# Desks and service

## What the player sees
Every pilot has a desk. You launch from it and can fly back to land: Lift and Boost fill by themselves, a hurt plane is made whole by itself, change your plane for free at the **pit stop** (it keeps your streak, and your health and wear as a share of full health), or take a free fresh plane that ends the streak. While parked you get up to 120 seconds of protection per life. **Pit stop** opens one sheet with your five loadouts and the six presets as photos: tap one to see its photo and stats; Customize opens the full hangar on it; Fly this swaps to it ([decision](../decisions/2026-12-17-desk-becomes-a-pit-stop.md)).

## Where it stands
**The takeoff is flown on your own device, and the first launch has its throw (built 2026-12-15,
[decision](../decisions/2026-12-15-aim-locks-last-weapon-smooth-first-launch.md); not yet tried on Alan's phone):** at
LAUNCH the server gives the player's device the plane (`TakeoffFrom`, network owner) and `FlightController` flies the
path (`ServiceRules.takeoffAt`), then straight on until the server, seeing the plane at the path's end, says FLYING.
Nothing is handed over in the air. A plane that comes no nearer to the end for `takeoff_late_seconds` 3 is put there.
Bots are still flown by the server. **Nothing holds a launch back since 2026-12-23** ([decision](../decisions/2026-12-23-your-own-day-launch-at-once.md)): before the kid is seated it goes without the throw; the avatar is made as the player joins (`AvatarService`), and the plain body and the hangar's doors
are fetched ahead. Checked in Play on a simulated bad connection (about 330 ms round trip, 11 frames a second): steps
even all the way (were 5 to 14 studs a frame), no jump at the end (was about 13 to 20 studs), the kid seated before the
desk opened, the throw on the first launch; and through a 2.5 s freeze mid-takeoff the plane carried on from where it was.
**Launch rescue (a net since then; built 2026-12-14, [decision](../decisions/2026-12-14-thumb-tip-hold-2-launch-rescue.md)):** three
times on Alan's phone, jumping straight into a match (no throw), the plane went down into its desk after takeoff, stuck
there and folded as the 3-second launch bubble ended (the bubble stops only enemy fire; the room hurt it). Cause: the
handover above. Now, in that bubble, the room costs nothing, the pilot's screen never crumples the plane, and 0.5 s stuck against
the room puts it back where its takeoff ends, still flying (`FlightService:rescue`). Each rescue warns in the server
log ("Launch rescue: ...": the part, seconds after launch, spot from the desk, distance from the handover, ping).
**Fault fixed (2026-12-10; Alan: "the character begins to pick it up, and then I'm back at the hangar"):** LAUNCH
pressed while the desk was still busy with a repair or a refold (3 s each; "Fly this build" from the hangar starts a
refold) began the throw, but the server refuses a launch during a service, so 1.2 s after asking the throw found no
takeoff and dropped back to the desk. The throw now does not start while the plane carries `ServiceBusy`: LAUNCH
does nothing until the service is done, as it did before the throw existed. Reproduced and checked in Play with a
repair. On a slow connection the throw waits longer for the server's answer (1.2 s plus four pings; 2026-12-15).
**Fault fixed (2026-12-03; Alan in Play: "its good"):** during the throw the real plane's moving gun pieces
went down the runway beside the thrown one (drawn apart from the plane, so the hide missed them; the trail too), and
after the throw a shape skin's hidden body showed again. While the plane carries `InHand` they now hide with it
(`WeaponMotion`, `PlaneTrails`), and the throw's un-hide leaves a skin's hidden parts hidden.
**The launch throw (built 2026-12-02, waiting for Alan's look in Play):** pressing LAUNCH (or Enter) at your own desk,
your kid reaches into the hangar's open back, grabs the plane, winds up and throws it down the runway, and the camera
rides the plane into the chase view ([shot card and log](../workshop/launch-throw.md)); 2.8 s from the click to the
release. It plays on your own screen only, over the game's own takeoff: your real plane rolls out hidden while a copy
is in the kid's hand; the copy flies onto the real plane's path and the real one shows again once they meet. The
launch is sent so the takeoff ends about a second after the release: you get the controls through the ring as
always, up to a second later than without the throw. Bots and other players see the old takeoff. The kid on
screen is a stand-in: your own body when its arm reaches the plane, else Roblox's plain body wearing your head, hair,
hats and clothes. A click, tap, Space or Enter skips it; Settings > Launch throw turns it off. No throw from a
friend's desk or a spare pad (your kid isn't there), in the lesson rooms, before your kid has sat down, or while
the desk is busy with a repair or refold (that launch is refused).
**Tally marks carved in the desk top (built 2026-12-02, Alan's pick of the cut look in a 2x2 block):** each player's
held marks are scratched into their desk on the pilot's left of the runway beside the hangar, seen by everyone; approved
in Play. Match bots carry marks too so they look like real players (Alan 2026-12-02): a third sit down with none, the
rest 1 to 19 (small numbers most often), then they earn like players; desk only, nothing paid (`EconomyRules.botTallyStart`); picture `.planning/tally-marks/4-desk-carving.jpg`, rules on the [tally marks plan](../plan/TALLY-MARKS-PLAN.md).
**Changing planes (Alan 2026-11-06):** a plane that hasn't flown this life swaps to the picked loadout or preset at once
and free, at a match's start and after every respawn (`ServiceRules.freeSwap`); hangar safety doesn't top up. Once it has
flown, the pick waits for a fold, Fresh plane or Full refold, and the game says so.
 (2026-10-22)
**New quick menu approved by Alan in a match (2026-10-22)** ([decision](../decisions/2026-10-22-desk-quick-menu.md)):
photo, name and a four-row stat sheet top left, the five builds as small turned photos on a cork strip down the left,
pinned service strips and Customize (opens the Hangar's binder) down the right, the note and LAUNCH! bottom middle; the
match strip and kill feed stay up (`FlightHUD`'s MatchInfo layer). New art in `assets/ui/deskmenu/` (`UIAssets.deskMenu`,
uploaded 2026-10-22); the rest reuses Hangar and HUD pieces.

Works (connected since Oct 7). Landing guide ("Line up here") is in. Builds change only at the desk
([decision](../decisions/2026-10-17-builds-change-at-the-desk.md)): Edit button, picked-build preview, and a refold
into the build you already fly is refused without charge.

## Rules
*Moved word for word from the old rulebook (GAME_SPEC.md, version 1.0). Starting tuning, not tested balance.*

| State | Body in arena? | Weapons | Damage/protection | Permitted transitions |
|---|---|---|---|---|
| MENU | No | None | Not a combat target | Queue, practice, shop/edit presets |
| QUEUED | No | None | None | Cancel to menu; join next available legal slot |
| SPAWN_READY | Yes at desk | Disabled | Desk allowance during active match | Launch, configure fresh plane |
| FLYING | Yes | Valid triggers | Normal except fresh-spawn protection | Landing approach, destroyed, withdraw |
| LANDING | Yes | Disabled | Vulnerable until eligible zone entered | Service or cancelled approach |
| SERVICING | Yes on pad | Disabled | Own remaining desk allowance only | Refill/repair/refold/fresh plane/launch |
| DESTROYED | No live target | None | No double kill | Respawn, menu |
| RESULTS | No active combat | None | None | Launch says ready; menu |

A menu overlay is a UI flag on an existing state, not an invulnerable state. During overlay keep last heading,
normal movement/Lift and damage; stop accepting new firing input. Saved presets can be edited but not applied
to a flying actor. No auto-return to safety.

**Your own ring takes you in from any angle** (Alan 2026-12-22: "if you enter the ring in any form or fashion"; `ServiceRules.entersRing`): from
the side, from above, from below. Only flying out through it, from the wall's side, doesn't count. Teammates' and shared desks still want
you lined up (`ServiceRules.linedUp`, 35 degrees to the side at most), so chasing somebody past them doesn't end the chase.

Landing approach accepts eligible direction/speed inside a marked ring and reserves a free pad atomically.
The catch box (`approach_box_studs`) reaches past the drawn ring on every side, and at a teammate's a plane may dive or climb at it
up to `approach_max_pitch_degrees` (Alan 2026-11-07: clipping the ring's edge or diving at it crashed you).
Initial guided final approach lasts 1.5 seconds; no hard landing minigame. Invalid/enemy desks reject service.
For team mates/neutral pads provide small queued holding approaches rather than stacking planes. Pad capacity
and visual slots must match; each personal desk starts with one service pad, each neutral desk with two.
Desks remain static through a round even if owner leaves; reassign at a boundary without moving scenery into
planes. Neutral pads remain available to both teams under the same per-pilot protection rules.

### Protection
120 seconds accumulated per life ONLY while in an eligible service zone during an active round. Warn at
30 and 10 seconds. Outside pauses; paid refold/menu/re-entry do not reset. Spawn-ready preparation during an
active match counts; out-of-match menu/results do not. Only actual new life/new round restores the allowance.
Spawn outside shield starts at three seconds and ends before a shot resolves. Repaired relaunch grants no new
outside shield. Desks are not destructible scoring targets.

Dome visuals are not a shared impenetrable physical shell: use per-target protection in hit validation, so a
plane whose allowance expired can actually be shot. All weapon origins within service zones are disabled,
even after protection expires. A protected pilot cannot fire out; an attacker cannot damage a protected pilot.
Do not let one plane's expiry remove a teammate's protection. Document this as the implementation of the
owner's per-pilot timeout, not a universal glass wall that accidentally protects everyone forever.

### Repair, and health in the air
**Built 2026-12-30, not published** ([why and the numbers](../decisions/2026-12-29-health-comes-back-slowly.md); the public game still wears a plane down at each repair).
- **At the desk:** by itself, no button ([Alan 2026-12-30](../decisions/2026-12-30-the-desk-repairs-by-itself.md)): landing hurt is one job of three seconds that mends, fills Lift and Boost, and lets the air heal to full again (`ServiceRules.repair`, `DeskService`; `FlightService:step` starts it for any player hurt at the desk). A launch finishes it at once.
- **In the air:** after a while without a hit health comes back by itself (`FlightService:airHeal`; speeds in `config/gameplay.json`, `service.air_heal`: beginner rooms and all others). `MaxHealth` on the plane is how far the air heals it; `OriginalHealth` is its full health.
- **Each heal lowers how far the next goes,** taken off at the hit that ends it (`ServiceRules.airWear`), never below the floor. The plane never loses health it has: what can't come off yet waits for the next hit.
- **Not in lessons, on the Range or on the duel's stand-in; bots not in beginner rooms.** A stuck spitball's soaking counts as a hit, so a wet plane doesn't heal until it is dry.

**Every change to the plane on your desk is a refold you can watch** (roadmap item 11, backlog B12; Alan 2026-12-11:
"because there's no visual indicator, it's hard to know"; his pick of option A 2026-12-12; his notes on the first
build the same day: the sheet was two thirds hidden, "super white" and "very jarring", and a skin change still
blinked: "there's never be like an instant swap ... it's being refolded"). Whenever the plane at your desk changes
(a paid refold, a plane swapped before the first launch, a skin put on or taken off) the old plane presses flat
into a sheet of card printed with the new plane's colours (0.5 s); the sheet folds itself into a paper dart in four
quick folds, a sixth of a second each (creased down the middle, the two front corners in, the sides in again, the
middle pinched into a keel with the wings out); and the dart pops into the new plane (0.2 s). About 1.4 s in all for
a skin or a swapped plane. A paid
refold takes the desk 3 s, so its four folds are spaced out to fill them, and the dart waits until the server is
done and the new plane has stopped changing. Your screen only,
on copies; the real plane hides meanwhile (`RefoldShow`, which keeps a copy of the finished plane ready, because a
swapped plane is gone before the show starts). The plane presses flat at about its wings' height, not its belly or
the hangar floor: from the desk's camera the note and LAUNCH cover everything lower. While it plays the plate
says "Folding..." (`Refolding` on the shared folder), and during a repair or a refill the job's word (the plane's
`Service` attribute with `ServiceBusy`: Taping..., Refilling...). A tap flies at once all the same (Alan 2026-12-23): the
show ends (`Refold.finish`) and the job is done on the spot (`DeskService:job`, `p.finishService`). A refused refold (too little Paper) folds and pops back into the same plane. A new plane after a fold, or your first
one, just appears. Studio: Dev > Room > "Refold show (at your desk)" plays a 3 s refold on the plane you have,
nothing changed or charged. **His notes on the second build (same day):** it played behind the Hangar menu when he
clicked a skin ("I can hear it rebuilding while I'm still in the hanger menu"), so back at the desk "the new plane
was already there, and then it redid it"; and the notebook sheet "looks bad. It has tape on it ... it should be like
cardstock". So a change made while a menu covers the desk (`OverlayOpen`) waits and plays once the desk is on screen
again, starting from the copy of the plane as he left it; a change that leaves the plane looking the same plays
nothing; and the sheet is a plain card-coloured slab (Plaster, 226/217/198), no picture. Seen in Play 2026-12-12 ([frames](../../.planning/item11-refold-strip.jpg)): a skin put
on, a shape skin (Dragon), a class picked before the first launch, the Dev button, and a skin changed while the
menu flag was set by hand (nothing played until it cleared, then the old plane pressed and the new one rose); not a
paid refold after a real flight, not a change made through the real Hangar screen, and not "Taping..." or
"Refilling...". **The quick folds (Alan 2026-12-13, "looks good, build"; built the same day; his watch of the printed version: "looks good, lets move on";
[decision](../decisions/2026-12-13-refold-you-can-watch.md)).** The sheet is fourteen flat card pieces hinged
along the creases, made in the game, no upload; one dart for every plane. **The paper is printed (his idea the
same day: "a piece of paper with all the colors the skin is made up of so it looks like the paper folds up into the
plane"; "yes" to the beats).** A pattern skin's sheet wears that skin's own printed picture, running unbroken over
all fourteen pieces; a whole-shape skin's sheet wears its colour picture, every colour it is made of in patches; with
no skin each half is the colour of that side's wing. Printed on both sides, so the dart is in colour all the way,
and it pops straight into the finished plane: the bare-card plane and the colour wash of the first build are gone.
The picture is fetched as the show begins and the pressed plane waits up to 0.8 s for it, so the sheet never shows
blank. The new plane's copy is made as soon as its look stands still and waits at a twentieth of its size under the
sheet, and the small plane pops up from where the dart stood, above the note: both from what Play showed
([frames](../../.planning/item11-quickfolds-strip.jpg): no skin to Tiger Stripes). Seen in Play 2026-12-13, on
film: no skin to a pattern skin, a pattern skin to a shape skin (Dragon, Mech), a skin taken off, and the Dev
button's 3 s refold. Not seen: the same list as above (a paid refold after a real flight, the real
Hangar screen), and not heard: its sounds (a paper flap on each fold, a soft pop), my Plays are muted.

**The pit stop (Alan 2026-12-18; replaces the paid Full refold):** free, three seconds, only at your own desk. Health
and repair wear carry over as a share of full health (`ServiceRules.carry`: half health on an 85 plane is half on a 220
one; repair before or after a swap ends the same); damage done to you still counts toward a fold until you repair, as on
any plane; the safety clock keeps running; reload waits are not carried (Alan: no weapon waits that long). Lift and Boost
fill, as landing does. Built 2026-12-18 (`DeskService` `refold`, `FlightService:refold(p, loadout, true)`), compiled in
Studio, **not yet run in Play**. Old saved refold intents are still refunded once on load (`ProfileService`).
The paid Full refold's rules, kept for the record: it cost Paper, took three seconds, restored selected eligible build's original health
and reserves, and could change loadout while preserving life/streak/protection allowance. Validate affordability,
ownership and capacity before debit. Complete once per server-issued service transaction; a replay cannot
charge again or apply twice. Reserve/commit/cancel behavior must be defined when damage or departure interrupts
service: no delivery means no final debit (or a recoverable matching credit); no generic client-side refund.
A free fresh plane ends the life/streak and respawns normally. Streak has no escalating damage/earnings bonus.

## Code
| File | What it does |
|---|---|
| `src/server/DeskService.luau` | Refill, repair, the free pit stop (`refold`), fresh plane |
| `src/shared/ServiceRules.luau` | Repair math, protection, landing ring and takeoff path |
| `src/client/DeskHangar.luau` | The pit stop desk: the plane as the launch (tap, flick, Space, Enter, A) with its plate, Invite friends bottom-right (the friends tag's scrap on a blue strip) (the Pit stop button is gone since 2026-12-18: the toy mechanic in the hangar opens the sheet, Y on a controller; a clear `Mechanic` frame follows him on screen for the help ring), and the Pit stop sheet (photos on cork, the tapped plane's photo and stats, Customize, Fresh plane, Fly this); the earned time capsule's box in the desk's hangar (`showBox`; at the end of the hangar by the right wall since 2026-12-23). 2026-12-18 build ([decision](../decisions/2026-12-17-desk-becomes-a-pit-stop.md)) |
| `src/client/DeskPieces.luau` | Landing rings and runway lights |
| `src/client/RoomLife.luau` | The kids at the desks are never still ([decision](../decisions/2026-12-08-room-liveliness.md)): on this screen, each frame, joints turned on top of the frozen sitting pose. Always on: breathing, head drift, a new posture every 6-12 s. On top: watching their own plane, looking around, fidgets (hand tap, foot swing, shrug, head scratch, chin on a hand), doodling and drawing on a sheet on the lap with a pencil in the hand (the drawing trail's pencil mesh, made jumbo; bodies whose arms can't reach the lap never draw), a fist pump when their plane folds someone and a slump when it is folded (pass 2, 2026-12-09). Studio: Dev > Room > Room life on/off, Show a move. For films (Studio only, player attributes): `DevRoomWatch` = a plane's name makes every kid follow that plane and keep their hands still; `DevRoomMove` = "pump" with `DevRoomMoveAt` = now makes them all cheer ([Director](director.md)) |
| `src/client/ArmBend.luau` | A hand put on a point on any body (two-bone arm, after the animation's pose); shared by the winners' emotes and RoomLife |
| `src/client/DeskCare.luau` | The repair and refill on your own screen, on a copy of the plane (as `RefoldShow`). Repair: each [piece shot off](damage-and-deaths.md#paper-bites) flies back into its hole, a strip of tape sized to it slaps over the place and the paper is whole under it; the plane dips at each, then shakes; the tape stays until LAUNCH ([pictures](../../.planning/hit-feedback/desk-repair-2026-12-24.jpg); 2026-12-24, not published, seen only in Studio's editor). Nothing torn off: three strips, on the wings and the body. Refill: crayon wind lifts it, it wobbles and settles. The strips find their own place on the plane's crash shapes (`Colliders`), so any skin works; `DeskHangar` takes the note away meanwhile |
| `src/client/RefoldShow.luau` | The refold on your own screen: the plane's copy pressed flat into a sheet of card printed with the new plane's colours, the sheet folded into a dart, the dart popped into the new plane; hides the real plane meanwhile |
| `src/client/HangarWalls.luau` | Every pilot's hangar furniture, on every screen ([overhaul plan](../plan/DESK-HANGAR-OVERHAUL-PLAN.md); Alan 2026-12-18: a hangar's things are real parts of it). **The 12 numbered hangars are 95 studs long** (25 added toward the room in `assets/rug/toy-placements.json`; the 4 blank ones on the two small desks, where anyone may land, stay 0.85 size and unfurnished) and a plane parks 35 from the back wall (`hangar_back_studs` 69), so the desk camera sits inside a closed hangar. **Whose hangar:** each plane carries its pilot's own desk (`Desk` attribute, server FlightService); the client furnishes that desk's hangar for every plane in `workspace.Planes`, one new hangar per 0.1 s, and clears one 20 s after its pilot is gone. **Left wall:** a cork board of today's goals: your own missions in your hangar; in another player's, their first three daily goals (the player's `HangarGoals` attribute, set by the server with every profile send); a bot's is bare. **Right wall:** a pegboard with a clipboard page: the plane's name in your own hangar, the pilot's name in another's, with that plane's Health and Lift on the Pit stop sheet's scale, and two crayons. Boards are free Creator Store models (6798421007, 17236013245, 9329135728), 29 x 21 studs, flat on the wall; they show only when the place holds `Assets.HangarBoards` (`.planning/hangar-look/prep-boards.lua`), which no saved place does yet. Other pilots' words are drawn only within 450 studs. **The toy mechanic** (Alan's idea): a wooden peg doll of 110 plain parts, no uploads, Astra 6.3's design and wear (`.planning/hangar-look/mechanic/astra/`, `astra2/`): carved wood under paint, chips, tooth marks. In your own hangar he waves his wrench (Astra's motion sheet: a wave while he waits, a hop when tapped, a gentle sway after), casts a shadow, and has a paper sign saying what a tap does (two short lines, a new one every 8 s; "Plane hurt? Hit Repair." while hurt); in others' he stands still with no sign. Tapping him or the sign opens the Pit stop sheet while your plane is parked in that hangar. **The workshop** (Alan 2026-12-18; Astra 6.3's design, rebuilt by it in the real game the same night: orders, notes and pictures in `.planning/hangar-look/ingame/`): warm plaster card walls about 9 studs in from the paper sides, rising to the roof and folded out to the sleeve at both ends, so no view gets behind them; everything stops 11 studs inside the mouth's striped rim and 32 studs clear of the centreline. The two sides are staggered, not mirrored: on the left the goals board near the camera (27.4 wide) and the shop's stall at the far end; on the right the mechanic near, with his sign at his waist and the tool tote at his side, and the loadout board beyond him. A bot's cork shows a pinned crayon sketch of a paper plane. Your own goal slips are redrawn only when their words or numbers change (redrawing on every profile send made them flicker). On a PC the mechanic and the goals board light up under the pointer (`glow`, a Highlight). On a phone, which has no pointer, the same light passes softly in white over the goals board, the chest and the mechanic, one after the other, every 10 s while you are parked (`SHEEN_EVERY`; seen in a phone-size Play 2026-12-18; a shape's light cannot show a band moving inside it, so the glide is the light going from thing to thing). The back wall reads as two flaps: a centre seam, teal tape hinges, two red tabs with brass fasteners (parts named `FlapLeft...` / `FlapRight...`, which `LaunchThrow` swings with the doors). About 360 parts in your own hangar, 345 in another's; 59 frames a second with 12 furnished hangars in one rough Play reading (another Studio was running a Play). Six named spots are kept for later benches, posters and badges (`workshop()` returns them). **Seen in a Play (2026-12-18):** the closed walls, the camera, the first layout. **Not yet seen in a Play:** the staggered layout, the flicker fix, the highlight, the flaps and their swing, the mechanic's tap now that the Pit stop button is gone. Editor preview: `.planning/hangar-look/edit-preview.lua` through `.planning/hangar-look/ingame/look.py`. **The treasure chest (2026-12-18, editor preview only, his Play owed):** Astra's Treasure Map chest (27 plain parts, a hinged `Lid`) and its chunky yellow "!" (`Bang`, 8 parts) at the near end of the cork in every hangar; while you are parked there it hops twice with the lid bumping every 10 s (3 s while a Treasure Map prize waits, when the "!" shows and bobs), lights up under the pointer and opens the Treasure Map on a tap (`api.rewards`; X on a controller, `DeskHangar`). The cork blinks green twice on arrival and every 10 s while a goal's reward waits (`glow` returns the blink), and a finished weekly goal hangs a "Weekly goal done!" slip under the cork (`waitingMarks`). Notes and pictures: `.planning/hangar-chest/`. **The shop's stall (Alan 2026-12-23; seen in the editor, its tap not yet pressed in a Play; [picture](../../.planning/shop-stall-hangar.jpg), [why](../decisions/2026-12-23-the-menu-keeps-your-desk-and-streak.md)):** a yellow counter, two crayon posts, a striped awning and a SHOP sign (`stall`, `STALL`, 71 plain parts), past the goals board on the left in every hangar. In your own it holds what the shop's Featured page shows (`showFeatured`, `Deals.shown`): the big one on a turntable that eases from side to side, and the next two on strings; printed cards until the planes are dressed. It lights up and takes its turn in the phone's pass of light like the others, and a tap opens the shop while you are parked there (`api.shop`; Back returns to the desk). A wide plane's launch area stops short of it (`walls.stall`). |
| `src/client/LaunchThrow.luau` | The launch throw on your own screen: the stand-in kid, the plane's copy, the hangar's doors, the camera; hides the real kid, plane and hangar meanwhile; skip and the Settings switch |
| `src/shared/LaunchThrowMoves.luau` | The throw's moves as numbers: every joint's turn, the plane in the hand, the lens and its distance from the head, the thrown plane's path onto the real one |
| `src/client/DeskTally.luau` | Carves each desk's tally marks (the desk's `TallyMarks` attribute: its player's marks, or a match bot's; kept by `FlightService`, bots' grown at a match's end in `RoundRuntime`) |
| `src/client/BoardDetail.luau` | Boards that sharpen as you come closer: a board with a lot on it is written in several versions, and only the one its size on screen needs is on (the Top Pilots chalkboard, the tally marks; [decision](../decisions/2026-12-21-boards-sharpen-as-you-come-closer.md)). Tests: `InView.spec.luau` |

## Tuning numbers
`config/gameplay.json` `service`; refold price in `config/economy.json` `full_refold_cost_paper`.

## Related
- [Takeoff is automatic](../decisions/2026-10-13-automatic-takeoff.md)
- [Flight](flight.md)
- [Economy and shop](economy-and-shop.md)
- [Classroom (where the desks are)](../world/classroom.md)
- [Glossary](../GLOSSARY.md)

Back to [HOME](../HOME.md)
