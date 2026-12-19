# The hangar workshop, this time built and judged in the real game

You (Astra) and I (Claude) are partners on this project. You do the visual design; I do the back end (taps, data, the
camera's code, the launch). Last time I had you work blind from numbers and your own Blender renders. Alan, the owner,
refused that method, in his words: "Why didn't you have Astra actually just do it in the game? ... do it again, but now
have it create it in the actual Roblox game ... work with it. You guys are working on the same project. It's your partner."

He LIKES your design: "I think it looks good. The walls and whatnot. It's like a little workshop." So this is not a
redesign. It is your workshop seen for the first time in the real game's camera and light, corrected by you where the
real picture shows something your renders could not. The two attached pictures are the real game right now: the first
with the game's camera (lens 72, 24 behind the plane), the second with the camera you proposed (79, 22.4).

## Where you work
- Folder: `D:\FlyFightPaper` (you are started in it). **The one file you own: `src/client/HangarWalls.luau`.** I will not
  touch it while you work. The whole hangar inside is built by that file from plain Roblox parts at run time: your
  `workshop()` and `mechanic()`, plus the boards, their paper and words, and the sign, further down. Change any of it.
- Do not edit any other file under `src/`, `config/`, `tests/`, `docs/` or `tools/`. If the right fix is in another file
  (the camera's numbers in `src/client/ChaseCamera.luau`, a tap, data), write it in your notes and I do it.
- Your pictures and notes go in `.planning/hangar-look/ingame/`. No `_work` or dependency folders left behind.
- No git commands that change anything (no commit, checkout, stash, reset). I commit your work.

## How you see the real game
Roblox Studio is open on the real place, in its editor, and Rojo (the live code sync) is connected: about a second after
you save `HangarWalls.luau`, Studio has it. Then:

    python .planning/hangar-look/ingame/look.py .planning/hangar-look/ingame/a.png "{}"
    python .planning/hangar-look/ingame/look.py .planning/hangar-look/ingame/left.png "{ yaw = 40 }"
    python .planning/hangar-look/ingame/look.py .planning/hangar-look/ingame/cam.png "{ fov = 79, back = 22.4 }"
    python .planning/hangar-look/ingame/look.py .planning/hangar-look/ingame/all.png "{ others = true }"
    python .planning/hangar-look/ingame/look.py --shot OUT.png  X Y Z  AX AY AZ      (free camera: from a point, looking at a point)
    python .planning/hangar-look/ingame/look.py --lua "return tostring(workspace.CurrentCamera.CFrame)"

Read `look.py`'s top lines for every option. The first line it prints must start with `ok true`; `require failed: ...`
is a mistake in your file, with the error. Open the saved PNG and look at it: that picture is the judge, not arithmetic.
Build, look, fix, look again. The picture is 16:9. The lens number is the vertical angle, so the middle 4:3 of the
same picture is exactly what a tablet shows; a phone is a little wider than 16:9 at the same height.
`workspace.HangarWalls` is the built hangar (read sizes and positions from it with `--lua`); after `others = true`
there is one per hangar, and the free camera can look at a neighbour's or a bot's hangar from the room.
Before you hand in, check your file compiles: `D:/FlyFightSteam/tools/luau/bin/luau-compile.exe --null src/client/HangarWalls.luau`.

**Limits in Studio, no exceptions:** only through `look.py` (it is fixed to the right Studio window; a second window,
ThreeMaps-FlightTest, belongs to another job: never touch it). Editor only: never start Play, never save, publish or
upload, never insert assets from the store, never delete `ServerStorage.ClaudePreview`. With `--lua`, only read and
measure; anything you want to keep must be in `HangarWalls.luau`, because the game builds from the code and nothing is
stored in the place. Do not turn on your own Roblox Studio connection and do not use computer control (mouse,
keyboard, screenshots of the desktop): Alan may be at this PC.

## What stays
- Plain Roblox parts only (blocks, cylinders, wedges, balls; built-in materials; text on SurfaceGuis as now). No meshes
  to upload, no new images. Hand-made look: a kid's cardboard-and-toy workshop, not a clean generic Roblox room.
- The hangar's paper sleeve, mouth, runway and back wall; the three free board models (cork, pegboard, clipboard); the
  layout he liked (walls about 9 studs in, turning in toward the runway; goals board left, loadout board right, the
  mechanic beside the loadout board on its right with his sign at his waist, tool tote on the left).
- The function shapes: `workshop(parent, floor)` returns the same frames (`cork`, `pegboard`, `mechanic`, `sign`,
  `slots`), `mechanic(parent, at, tall)` returns what it returns now. The code after them depends on it.
- The words on the sign and the meaning of every word on the boards (you may change size, lines, placement).
- Clearances from your own notes: nothing nearer than 32 studs to the centreline (the launch throws the plane with a
  giant hand between these walls, and planes land back in here).
- About 300 parts per hangar now, 12 hangars always built. Do not add more than about 30 per hangar; fewer is welcome.
- Every hangar is real for everyone: other players and bots have the same room. Only your own mechanic waves and has
  a sign.

## What to judge and fix, looking at the real pictures
1. **Wall material and colour.** You chose Cardboard; in this game's light it went olive-brown, so I swapped it to
   SmoothPlastic, which now reads as a flat painted wall. Find what reads as manila card here. Try materials and
   colours and look.
2. **Edges of the screen.** At 72/24 the wrench and the tote are cut off; at 79/22.4 the tote fits and the wrench
   nearly does. See item 6.
3. **The boards' words.** You wanted the long goal on two lines and bigger lettering on the clipboard. Do it and check
   it reads at phone size: scale the picture down to 780 wide and read it.
4. **The mechanic and his sign** in the real light: his place, size, the sign's size and tilt, that the sign does not
   hide his face or the loadout board, that he reads as the thing to tap.
5. **A bot's hangar**: its cork board says "Today's goals" with nothing under it. Make an empty board look intended
   (your call how, within plain parts and the existing paper).
6. **The desk camera.** The game has lens 72 and 24 behind the plane; you proposed 79 and 22.4 (tablet 85 / 20.75,
   turned 6 degrees right). Try values with `fov` and `back`, look straight and at `yaw` 40 and -40, and recommend
   one setting, with the plane's size on screen against today's. I change the camera code, and Alan decides from your
   picture. One setting for all screens is much preferred; say so if a tablet truly needs its own.
7. Anything else the real picture shows you that your renders hid: light, shadow, scale, a join that floats, a colour
   that fights the room. Fix it if it is inside your file.

## Hand in
- `src/client/HangarWalls.luau`, compiling, with the preview printing `ok true`.
- In `.planning/hangar-look/ingame/`: `final-desk.png` (your recommended camera), `final-left.png`, `final-right.png`,
  `final-all.png` (the row of hangars from the room, a bot's among them), `final-phone.jpg` (the desk picture at 780
  wide), and `before-after.jpg` (the attached first picture beside your final one).
- `NOTES.md`, short: what you changed and why (one line each), the camera you recommend with its numbers, what you
  want from me (back-end changes), and what you could not judge from the editor.

One pass: aim for about 30 minutes. If something blocks you (the preview fails for a reason that is not your file,
Studio stops answering), stop and write what happened in `NOTES.md` rather than working blind.
