# The desk workshop

Start with [the phone view](view-desk-phone.png) and [the floor plan](view-top.png). The main tradeoff is print size. Both boards fit beside the mechanic, but their faces are narrower on screen than in [today's view](desk-view-today-16x9.jpg). Keep the long goal on two lines. The phone counters are still small.

## What to build

Use [workshop.luau](workshop.luau) with the existing part helper. The function builds the workshop and the low sign holder. The game supplies the two boards, mechanic, written sign and plane. Nothing moves with the viewer. The sleeve, mouth, runway and back wall stay as they are.

The manila walls stand **8.93 studs in** from the paper sides behind the plane. From z +6 they turn **3.25 degrees inward** toward the runway, ending 11.95 studs in at z +59.10. The front sheets face slightly back toward the player. Both boards sit flush. The aisle between card faces is 89.13 studs wide at the fold and 83.10 at the front.

The lower rear sheets leave the paper arch visible. The two pencil rails and the blue strips along the floor lead the eye out to the runway. The wood feet hold up real walls. A red tool tote balances the mechanic without putting another sign on the left.

## Where everything goes

All numbers are in studs. In this table +z means forward. In the function that is the floor frame's local -Z. Use the returned frames directly. Their LookVector points out of each object's front.

| Piece | x | y | z | Placement |
|---|---:|---:|---:|---|
| Rear sheets | +/-44.57 | 0 to 20 | -28 to +6 | Straight, with a ruler on the left and a hammer and screwdriver on the right at -21 |
| Front sheets | +/-44.57 to +/-41.55 | 0 to 24.20 | +6 to +59.10 | Pencils reach 25.59 high |
| `cork` | -42.60 | 13.15 | +40.65 | Back centre, 29 x 21, spans +26.17 to +55.13 |
| `pegboard` | +42.47 | 13.15 | +42.90 | Back centre, 29 x 21, spans +28.42 to +57.38 |
| Tool tote | -38.60 | 0 | +10.60 | Floor centre, spans +5.14 to +16.06 |
| `mechanic` | +38.35 | 0 | +13.45 | Feet, use 13 for tall. Body turns 20 degrees back from facing straight across the aisle |
| `sign` | +33.68 | 3.66 | +8.35 | Paper centre, 11.4 x 6 x 0.18, facing 9 degrees back from across the aisle |

For a board with a centre pivot, move it half its thickness along the mount's LookVector. Put the clipboard and crayons on the exposed face. The sign reads "Change planes?" above "Tap me." Its bottom sits in the blue lip. It hides the mechanic's lower overalls from the desk, leaving his face, waving tool and board clear. From [the room](view-from-the-room.png) the pegboard and toy are visible in profile. The near wall hides the goals from this angle.

## Camera and screen sizes

I tested the specified camera first. At 72 degrees and 24 studs back it cuts off the end of the wrench and the left end of the tote. I recommend these starting views. Keep the camera 10.5 high, aim at (0, 4.5, +60) before any horizontal turn, and keep the usual look limits from straight ahead.

| View | Distance behind plane | Vertical field | Starting turn | Plane width / height vs original |
|---|---:|---:|---:|---:|
| [Widescreen](view-desk-16x9.png) and [phone](view-desk-phone.png) | 22.40 | 79 degrees | Straight | 93.8% / 94.2% |
| [Tablet](view-desk-4x3.png) | 20.75 | 85 degrees | 6 degrees right | 91.3% / 91.6% |

The tablet starts slightly right so both boards and the mechanic fit. The plane sits a little left of centre and the tote comes into view when looking left. The [left](view-look-left.png) and [right](view-look-right.png) pictures use the widescreen position with 40 degrees of turn and no extra tilt. The plan's blue rays follow the left and right edges at the centre row of that picture.

| Object | 16:9 screen height | At 1920 x 1080 | At 780 x 439 |
|---|---:|---:|---:|
| Goals | 26.6% | 287 px | 117 px |
| Loadout | 25.4% | 275 px | 112 px |
| Mechanic, cap to sole | 25.1% | 271 px | 110 px |
| Low sign | 16.9% | 182 px | 74 px |

These are projected top-to-bottom bounds, including the nearer edge of each board. The mechanic measurement includes the part behind the sign. His face alone is about 42 pixels high on the phone. Keep the sign and toy on the same tap action. The widest wrench pose comes within about 11 pixels of the right edge on the 1600-wide tablet.

## Space for later

The six frames in `slots` reserve empty spaces. Port is left from the desk. Starboard is right.

| Frames | Centre | Allowance |
|---|---|---|
| `PortBench`, `StarboardBench` | x +/-39.17, y 0, z -6 | Floor centre, 14 along the wall x 7 deep, up to 8 high |
| `PortPoster`, `StarboardPoster` | x +/-44.57, y 14.4, z -6 | Back centre, 14 wide x 9 high above each bench |
| `PortBadge`, `StarboardBadge` | y 19, left z +14.49, right z +18.98 | Back centre, 8 wide x 5 high. Keep these flat above the tote and cap |

## Budget and checks

**130 parts per hangar**, or 2,080 for 16. The wall pairs and rails use 74, the ruler 17, the rack and tools 13, the tote 23 and the sign holder 3. Only blocks, cylinders and wedges are used, in Cardboard, Wood and SmoothPlastic. The separate paper sign would bring the count to 131 if made from one part.

I ran the function with a stand-in for the Roblox part helper and used its output in background Blender. The workshop and staged objects stay at least 32.1 studs from the centreline. Both the 16-stud roll clearance and the 26-stud hand clearance hold. The closest pencil has about 0.8 stud of vertical clearance under the specified ellipse. The last foot stops at z +59.65.

The pictures use the supplied mechanic geometry, mock board lettering, a folded plane and a simplified classroom. The two-line goal and larger clipboard lettering are part of the visual proposal. Check the actual longest goal, counters, buttons, tablet edge and roof scallops in Play before shipping. Roblox lighting, text rendering and frame rate were not tested.
