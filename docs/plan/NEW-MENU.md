# New Menu

**January 2, 2027 | Fly Fight Paper | Design record for Claude**

- [0.5 Beta menu change](#05-beta-menu-change) covers the Launch Desk for returning pilots.
- [Update 1 conceptual](#update-1-conceptual) keeps Flight Club, the walkable social lobby, available for a later decision.

Alan wants a menu that feels active even when very few people are online. An empty plaza could make the game feel quieter than it is. The desk puts the player's own plane in front of them and gives them a direct route into flight. **The Launch Desk is built (2027-01-02, [what changed from the pictures](../decisions/2027-01-02-launch-desk.md)), in FFP Test's Studio window, not published.** The public game's menu is unchanged. Flight Club has no approval.

## 0.5 Beta menu change

### Launch Desk | A + C

The returning player sees their equipped plane on the hangar runway, facing the classroom. One press of **Play** should start the launch. They shouldn't have to walk to a pad, choose the same plane again or press a second launch button. **Duel** stays beside Play. The bright yellow cart gives Shop a recognizable home.

**Review the four concepts below.** In the [interactive gallery](menu-concepts/launch-desk.html), select Pibbler, tap outside to collapse the card, then press Play. Switch between Game capture and Original artwork to compare the exact same controls. In the extracted pack, open `launch-desk/index.html`.

#### 1. Desktop

![Desktop Launch Desk over the game's runway](menu-concepts/desktop.png)

| Position | What the pilot sees | What it opens |
| --- | --- | --- |
| Upper left | Portrait, name, rank badge, level and arrow | Expand the mini profile in place. |
| Upper middle | Today's mode and time left | Class schedule and rules. Omit the mode tile when no mode is scheduled. |
| Upper right | Paper balance, Codes and Settings | Keep Codes as a direct route into Shop when available. Put Feedback and What's New in Settings. |
| Left edge | Shop, Hangar and Emotes | Open their existing screens. Returning from Hangar should update the displayed loadout and skin. |
| Right edge | Missions, Rewards and Chests | Homework Planner, Treasure Map and chest shelf. Keep readiness marks, chest count and the eligible group chest offer. |
| Bottom left | Invite and Training | Friend rewards and invite action, or the Training Board with Crash Course and replayable lessons. |
| Bottom center | Play and Duel | Join and launch, or open the existing duel chooser, including bot practice. |
| Bottom right | Boosts | Current inventory and activation. |

The shortcuts in the gallery explain the proposed destinations. Only the profile expansion and launch replay are interactive demonstrations. Stats, timer and notification counts are examples. Before implementation, check the latest FFP Test menu for changed actions, eligibility, reward prompts and error states. Preserve the existing join feedback and recovery if a room is unavailable.

#### 2. Landscape phone

![Landscape phone layout with larger touch targets and an unobstructed runway](menu-concepts/landscape.png)

The phone study uses an 844 x 390 landscape frame at double resolution. Keep Roblox's controls clear, leave the middle open and keep Play and Duel distinct. Check smaller screens, cutouts and long names on real devices before choosing the final sizes.

#### 3. Expandable mini profile

![The full mini profile open on desktop and phone](menu-concepts/profile.png)

Tap anywhere on the compact badge. It unfolds into the complete mini profile, temporarily hiding Shop, Hangar and Emotes. Show the portrait once, name, rank, level, XP bar, next unlock, Paper, folds, wins and matches. Keep the My profile route available. Back from that page should restore the expanded card. The X, tapping outside or Escape folds it away without activating anything underneath. Restore the shortcuts in their original positions.

Reuse the existing card pieces and player data. The Update 1 pilot card, title and stamp can extend this design later. They are separate from the 0.5 requirement.

#### 4. Launch sequence

![Six frames from Play through pickup and release into chase view](menu-concepts/sequence.png)

The first frame combines the proposed menu with the recorded runway. The remaining frames come from the existing throw recording. The menu clears, the camera turns to the pilot, the pilot picks up the plane, winds up and releases it, and the camera settles into chase view. The roughly three-second clip demonstrates continuity. It cannot demonstrate server timing. Keep the existing skip-throw route for players who use it.

**First visit remains open.** Alan wants to consider keeping the beginner launch separate or starting beginners at this same desk with Play leading into their beginner match. Preserve the current beginner path while that decision is pending.

### Art direction and loading

Compare the game captures above with the revised controls on the original illustrated desk below. The artwork frames a larger plane with books, tape and a corner of the cutting mat. Try the closer idle framing first. Keep the runway clear when the camera takes over.

![Revised desktop controls over the original A + C artwork](menu-concepts/desk-art.png)

![Revised landscape controls over the original A + C artwork](menu-concepts/phone-art.png)

Keep the camera steady at rest. Optional touches include the mechanic adjusting equipment, the train passing, an occasional flyby, existing high-rarity idle animations and dragging the plane to inspect it. Keep the equipped loadout separate from any future social Showcase Plane. Reuse the existing hangar and optimized room. Prioritize usable controls and the player's plane, then background activity. Compare time to usable Play with the current menu on a low-end phone.

### Original comparison

![First A + C concept on desktop and phone, before the revision](menu-concepts/original-ac.png)

### Why revisit the menu

The original corkboard asks a returning player to read a lot. Alan wonders whether some players miss the shop because it lacks the familiar shopping icon and placement. That is a hypothesis, not a measured conversion result. Keep the game's handmade character while making Play, Shop and Duel obvious at first glance. A Roblox-style social lobby was one possibility. Rivals was a reference for the idea of walking onto a pad.

The public menu gained Codes and Duel during this discussion. The old board image predates Codes. Keep an inventory of the current game before replacing anything. A quick returning pilot should be able to join with one action. A curious player should see merchandise, challenges and other pilots immediately. Don't make people walk across a town for a routine action.

### The four original menu directions

The letters in this table belong to the first menu comparison. They were reused later for physical locations. The original gallery calls A "Pilot's Desk" and the hybrid "A + C".

| Menu | First view and actions | Tradeoff to remember |
| --- | --- | --- |
| A. Pilot's Desk | Equipped plane on a workshop turntable beside the mechanic. Shop, Hangar and Emotes on the left. Missions, Rewards and Chests on the right. Play and Duel below. | Strong ownership and loadout focus. Keeps interaction close to today's menu. |
| B. Classroom Lobby | Shrunk pilot in a classroom town. Walk to a real storefront or challenge someone on a court. Shop and Duel shortcuts flank Play. Small groups of other actions sit near the edges. | Other people's planes and visible activity give a reason to stay. Phone movement, jump, camera drag, prompts and shortcuts compete for space. Alan explored this separately in the social prototype. |
| C. Classroom Flyover | Plane flying over the city. Left stack reads Play, Duel, Hangar, Shop. Activities on the right. | Makes flight immediate. Motion can compete with buttons and Shop falls to fourth in the stack. |
| A + C. Launch Desk | Desk runway points into the classroom. Featured plane above Play with Duel beside it. Yellow cart first on the left. The camera could follow launch straight into the city. | Retains a direct menu and some motion without requiring a walkable lobby. This became the 0.5 proposal. |

All four were drawn for desktop and landscape phone using project references and existing interface pieces. The comparisons used 1600 x 900 and 844 x 390 at 2x respectively. They are mockups. Across them, preserve access to profile, daily progress, Paper, Codes, settings, Invite, Boosts, Emotes, Hangar, Shop, Play, Duel, Missions, Rewards and Chests. Training / Crash Course also needs a clear route. A menu function does not automatically need a building. The walkthrough toolbar is developer equipment.

## Update 1 conceptual

### Flight Club | Social lobby

**Deferred.** Revisit the social lobby for Update 1 or when enough players are likely to share the space. No minimum population or release date has been chosen. Keep the working prototype isolated. The Desk Overlook below is a walkable town and is distinct from the 0.5 Launch Desk.

![Original classroom social lobby study on desktop and phone](menu-concepts/original-lobby.png)

### Prototype status and review

The [local build guide](https://github.com/PotemkinsSwamp/FlyFightPaper/blob/fb2187d46b98b86bb38f720ad739ec9356b4a767/future/flight-club/README.md), [original walkthrough](https://github.com/PotemkinsSwamp/FlyFightPaper/blob/fb2187d46b98b86bb38f720ad739ec9356b4a767/docs/playtests/2027-01-01-flight-club.md), [volcano plan](https://github.com/PotemkinsSwamp/FlyFightPaper/blob/fb2187d46b98b86bb38f720ad739ec9356b4a767/docs/decisions/2027-01-01-flight-club-plaza.md), [camera comparison](https://github.com/PotemkinsSwamp/FlyFightPaper/blob/fb2187d46b98b86bb38f720ad739ec9356b4a767/docs/playtests/2027-01-01-volcano-plaza.md) and [first detailed build](https://github.com/PotemkinsSwamp/FlyFightPaper/blob/fb2187d46b98b86bb38f720ad739ec9356b4a767/docs/playtests/2027-01-01-flight-club-build.md) document the earlier passes. The January 1 notes below apply only if work resumes on this concept.

Alan considers the first detailed volcano pass an early draft. He prefers the two **ground locations**, under the existing Bell Tower and inside the volcano. Keep Desk as a comparison. Improve those views before building live backend services. The menu, location studies and earlier decisions below are the design history.

Alan found the first detailed pass crowded the Shop and Duels against Hangar and Rewards while leaving gaps toward Training and Missions. The Hangar advertised a fixed Crystal Jet even without ownership. Missions and Rewards opened the full home board behind their own overlays. The courts lacked visual feedback. Use those issues when reviewing the revisions below. Keep all changes local to FlightClub.rbxlx.

#### Completed in the local file

- Walking speed is now 20 plaza units per second instead of 12 at all three sites. The Training shortcut and stand both bring up the lesson picker over the plaza. Back keeps the same walker in place. Choosing a lesson calls the existing exit before practice begins. Keep the invisible Warm layer active so the Training artwork can load.

- Fitted the six detailed stands to both Classroom City studies. Bell Tower keeps the original pillars and crosswalk. The smaller desk uses a cutting mat with scale marks, a runway, and a pencil gate. Dimensions are measured in pilot units, with 2 world studs per unit inside the volcano, 1.06 at the tower and 0.9 on the desk. Visitor scale, steps, display positions, camera and collision checks use the same multiplier.
- Shifted Shop and Duels toward spawn, moved Training and Missions toward the other exit and offset Hangar and Rewards along the sides. The closest two station envelopes were separated by 9.43 studs in the volcano, 5.00 at the tower and 4.24 on the desk. See [measurements and checks](https://github.com/PotemkinsSwamp/FlyFightPaper/blob/fb2187d46b98b86bb38f720ad739ec9356b4a767/docs/playtests/2027-01-01-flight-club-test-sync.md).
- Hangar now follows the player's selected custom loadout or ready-made class and its worn skin. No hardcoded Crystal Jet. The two Shop models are intentionally merchandise. Both buttons and proximity prompts open Missions and Rewards as overlays on the room.
- Reused FFP Test's duel screen, setup, bot option, team and scoring services. Visitors near pads are spectators. The server counts real standing players. Four independent courts fill by team with a three-second step-off window. The moving edge lights and occupied rings are a first effects pass. Alan still wants stronger presentation. No new Roblox uploads.
- The local build consumes FFP Test version 353's verified source plus Update 1 code. Recheck the input with `python -B check_test.py` from the Flight Club source directory. The edition on main can move after the snapshot. The local game's map data, mock accounts and mock purchases remain isolated. Special day modes currently route to Classroom City. Normal modes retain the multi-map deal. This is a provisional compatibility choice for the prototype.
- On Alan's PC the newest pictures are in `flight-club/locations.html` under the art folder listed at the end. The prior `built.html`, prototype, and concept galleries are historical. Earlier text below records the original discussion and proposals, not a statement of what is live.

#### When the social lobby is revisited

Review the ground-level walk first. Try the direct shortcuts and walk through the same routes without them. Check crowded courts, overlapping avatars and arrival sight lines before investing in more signs. A test avatar and an empty corridor are insufficient. Preserve room boundaries, stop unused exhibits from loading in the production path, and keep the social plane separate from the Hangar loadout.

The real bot duel and one standing pilot were exercised in Studio. Human pad launches, parties, cross-server queues, every day-mode/map transition, mobile performance and repeated rounds need more coverage. The lobby still shares a single exhibit across its Studio server. The broader social-server split, automatic intermission visit, AFK grace, safe live Autopilot substitution, persistent social plane and player inspection remain future work. Do not mistake the demo counter for a live bot substitution. No changes to the Roblox places were published.

### 3. How B became Flight Club

Alan liked the fantasy of being tiny in a handmade city in the actual classroom. A plane passing overhead or disappearing into a landing bay makes the world feel occupied. The name on the town entrance should read **Flight Club**, a playful city name. The player should understand where they are, spot Shop and Duels and see an interesting aircraft in the same opening view.

Physical destinations and buttons must coexist. A button can point the camera at the corresponding spot and open its familiar screen. Shop should open merchandise in one action. Duels must offer matchmaking even if nobody is standing on a pad. A physical pad lets a player see who is waiting and join them. A shortcut shouldn't drop someone in an occupied queue. Free a physical spot when its players leave for a duel. Keep a direct Play route. Returning from a station should leave the pilot oriented.

**Location labels below are a second set of options.** The first study also showed winter and an earlier Lab idea. Only three walkable comparisons were requested.

| Location study | The experience | What has to stay true |
| --- | --- | --- |
| A. Desk Overlook | A little town on an unoccupied desk looking across the room. Make the landing part of the show. Two hangar bays frame the rail. A plane can vanish behind a closing door or enter a service animation. | The original study recorded two neutral desks per map, 200 x 230 studs each in Classroom City and 420 x 230 in Flight Lab. Keep both landing lanes and Homework delivery points clear. No room was assumed for a new teacher's desk. |
| B. Bell Tower Plaza | Inside the actual city under the bell. Watch chases through the arch, low passes and occasional crashes close to the street. Alan preferred the feeling of being in the city. | Preserve the tower's 210 x 210 footprint, 430 height, streets, supports and aircraft clearance. Fit the additions around them. Repair only visible low-level details that fail on foot. The old art changes the tower's size between views. |
| B. Snow Day study | Same city and shortcuts with snow on curb edges and awnings. | Keep paths clear. Spectators should be safe from falling ice, cold and blizzard hazards. This was a seasonal application, never a fourth walkthrough request. |
| B. Earlier Flight Lab study | An elevated project bench above the fog. A pair of graduated cylinders frames a view across to the volcano. | Historical only. Lab surface was recorded near 176 studs and fog at 138. Alan replaced this location with the volcano itself. |
| B. Volcano | Enter a bustling chamber inside the real volcano on its existing lab table. Walk out and see the classroom beyond the fog. | This is the third comparison. Use the [revised two-deck plan](https://github.com/PotemkinsSwamp/FlyFightPaper/blob/fb2187d46b98b86bb38f720ad739ec9356b4a767/docs/decisions/2027-01-01-flight-club-plaza.md). The previous one-ended strip and any illustration that flips storefronts are obsolete. |

The original attraction was a real match visible from the town while pilots saw an ordinary map. A neutral desk would still appear empty to pilots and retain its landing function. Street visitors could watch real planes skim the road. The town, pedestrians and companions must never obscure or collide with active pilots. A staged match now serves the same visual goal with a controlled workload. Don't remove the real room to fake that view.

**Location art.** These are design references. The real local walkthrough and its limits are recorded above.

![Bell Tower Plaza in Classroom City](menu-concepts/bell.png)

![Volcano entrance and central plaza concept](menu-concepts/volcano.png)

![Desk Overlook, the walking comparison](menu-concepts/overlook.png)

### 4. What gives the lobby life

**Showcase Plane.** Let players save a social choice independently of their combat loadout. Other people can see it. It floats off the left shoulder, keeps moving like a hovering bird, banks to catch up when the pilot runs and settles back. Use existing idle animations. Keep trails off in a crowd. The early sheet suggested roughly 3 studs of span at a 5.5-stud avatar height. Check camera framing and personal space before treating that ratio as final.

- Tapping or clicking someone else's plane should identify the owner and show the build. The intended Update 1 inspection includes the player's actual pilot card, stamp and earned title. The earlier suggestion to port a reduced social lobby to 0.5 has been set aside. The 0.5 mini profile belongs to the Launch Desk.
- Nearby companions could acknowledge each other or briefly fake a playful exchange, dodge and settle. Purely cosmetic. Dragon could breathe a little fire, Crane could perform a signature flourish. Alan suggested a silent Legendary flourish and short sounds only for Mythicals. The treatment for Secret skins is undecided. Avoid constant noises from a crowd.
- A future optional side game could let two visitors throw planes and see which lands furthest, mostly by chance with possible small influences. It was a social diversion idea. No economy, stakes or competitive system was requested.

**Airshow.** Stage a few recognizable pilots with distinctive skins and trails, including two planes diving in, exchanging shots, one losing and the winner passing close by. Use the station's geography. A landing door can conceal a handoff at the desk, the Bell Tower frames a chase and the volcano decks frame the lab. Keep spectator traffic separate from live rewards and damage. Visible trails on a few show aircraft and disabled companion trails are deliberate.

### 5. Players, matches and intermission

Keep the following distinction. The social lobby a returning player joins and the brief club visit inside a match server can share the same art without being the same server.

| Question | Latest direction | Still open |
| --- | --- | --- |
| Why not host everyone around a live match? | A 12-plane match cannot take all the people in a larger social space. Some would have to switch servers anyway. Alan chose a dedicated arrival lobby with a simulated dogfight. | 24 and 38 were examples. No social capacity was chosen. Spectating another server and a larger shared server were explored, not requirements. |
| What does Play do? | Quick entry into a real match capped at 12 planes. Keep an obvious route from every location. | Joining with friends, filling seats, routing and transfer failures need design. Do not promise a seamless cross-server transfer. |
| After the winner circle? | Reuse Flight Club locally for that match's players during the roughly 30-second intermission. Avoid a second loading screen for this local move. Allow a return to the hangar or match and a choice to linger. | How voting, countdown, removing between-round free flight, late returns and entry during an active round fit together. Build the local club on demand only for people using it. |
| First visit? | Returning pilots were the original audience. Keep the current beginner match working for now. | Alan considered going straight into beginner play and introducing the club later, or starting in the club with a marked beginner area leading to Crash Course. No final choice. |
| Duels? | A visible opponent can join via the pads. Direct menu matchmaking should take players out of the normal match population. An in-match scoreboard challenge is the proposed same-server exception. | Alan suggested at most three rematches, then back to the menu or a dedicated duel server for further play. Court cleanup, parties, return routing and live rules remain open. |

**Autopilot and grace.** Alan confirmed that the "additional opportunity" was Autopilot itself. Alan wants a full-looking match even when someone steps away, stays in the club or duels. After a grace period, a substitute can fly the pilot's plane with the same name and seated avatar. He wanted continuity even for opponents who look at the server roster. A departing player can eventually be replaced by a new human. Stand-in skill was explored using the pilot rating. The grace duration, disclosure, return priority and safe takeover timing need production decisions. The local demo explicitly labels the plane Auto. There is no decision to ship that exact label.

The **hard rule** is that nothing a substitute earns or incurs goes onto the human's account. No Paper, XP, folds, rank, wins, assists, objectives, pass, mastery, badges, extra flight time, wear or repair costs. Keep the visible seat separate from the identity credited for each action. Test delayed hits, already engaged combat, repeated requests, recalls, disconnects and a new pilot taking a seat. Avoid swapping at the last instant to escape a fair loss. The demo can wait for a desk boundary. Production scoring for other participants and live transitions still needs review.

### 6. What the test does and what failed

1. A partial reconstruction of the world gave a misleading sense of scale. Alan rejected it. He asked for a complete independent Update 1 copy and models worth reusing. His earlier request for a quick walkaround limited backend scope. It did not lower the bar for the visible town.
2. The replacement uses the full offline game with private version 10 adaptations. There is one unpublished local place with three selectable locations. The original game screens, the staged visitors, aircraft, position highlights and simulated pilot counters are useful for testing. They don't establish a finished lobby or a real match running alongside the player.
3. Alan rejected that pass too. A single street arrangement was repeated in three environments. Shop and Duels hid Hangar and Training. The shop was a small counter, the courts were cramped, the benches couldn't seat anyone and the lettering looked foreign to the game. The volcano largely wasted its chamber. The strip version was never approved as finished art. Salvage working systems where useful.
4. A future review should show how the actual place works at pilot height. [The new floor plan and image process](https://github.com/PotemkinsSwamp/FlyFightPaper/blob/fb2187d46b98b86bb38f720ad739ec9356b4a767/docs/decisions/2027-01-01-flight-club-plaza.md) supersede the old dimensions and layout. A nice picture alone can't prove the walk or the views.

### 7. Loading and acceptance

Alan's main technical concern is time to first interaction and the cost of drawing a town, avatars, showcase planes and combat on low-end phones. A scripted airshow gives control over what is visible. It does not guarantee better performance. The full local copy is for visual comparison. It does not settle production loading or streaming.

Before shipping, compare against the current public menu on the same phone. Check cold start to usable Play, lobby memory, frame time at a crowded spawn and both decks, and repeated trips between lobby and round. Keep the distant room recognizable while prioritizing nearby interactive detail. Check touch targets with movement controls visible. Prove that an active pilot sees neither lobby additions nor their collisions. No phone benchmark or multiplayer sign-off exists for this walkthrough.

### 8. Original pictures and working files

The embedded art and [interactive Launch Desk](menu-concepts/launch-desk.html) live beside this plan in `menu-concepts/`. The historical prototype guides link to the Update 1 snapshot. On Alan's machine the additional gallery root is `C:/Users/gutie/.codex/visualizations/2026/12/08/01a25368-6476-7503-8712-eb236bb4494f`. The portable pack also includes a launch-desk folder with the revised 0.5 gallery. The old floor plan buttons in these galleries show the earlier thinking. Refer to the dated plaza decision for placement.

| Open under the art root | Contents |
| --- | --- |
| `returning-pilots/compare.html` | Original board, all four menu concepts, desktop and landscape phone. Select A, B, C or A + C. |
| `returning-pilots/{desk,lobby,flyover,launch}-{desktop,phone}.png` | Eight individual full-size menu views. |
| `flight-club/locations.html` | Latest real Studio walkthrough captures, including the revised stands and duel checks. |
| `flight-club/index.html` | Lobby studies. Switch location and view for spawn, above, flyby, social plane, historical plans and pilot references. |
| `flight-club/volcano-interior.png` and `flight-club/volcano-deck.png` | The later inside and outside concepts. Mood and materials only. |
| `flight-club/walkthrough.html` | Superseded first fit sheet. Preserve the actual map dimensions, discard the old stall sizes. |
| `flight-club/studio.html` | Thirteen real Studio captures of the rejected walkaround. Compare the overhead, shop close-up, tower spawn, volcano and deck before making changes. |
| `flight-club/studio/` | Full-size screenshots. They identify problems and cannot replace the next set of matching placeholder captures. |

The code and single local place remain in the Update 1 worktree. See the [build guide](https://github.com/PotemkinsSwamp/FlyFightPaper/blob/fb2187d46b98b86bb38f720ad739ec9356b4a767/future/flight-club/README.md). The picture archive does not include the place, account data or a second copy of the game.
