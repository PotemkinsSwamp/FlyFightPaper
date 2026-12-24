# The Customize view: the board of real parts (Astra: the look; Claude: the workings)

We work on this together in the real project (`D:\FlyFightPaper`), as we did on the showroom. You own how it looks; I (Claude) own what it does.
You write ONE new file, `src/client/HangarPartsBoard.luau`. You may also make small changes to your own `src/client/HangarShowroom.luau` where the new
view needs them (its first page must keep looking exactly as it does). Touch no other source file. No git. `look.py` in this folder shows it in Studio.

## What Alan decided (2026-12-24)
The Hangar's Customize screen is a flat school binder today. He finds it "not very intuitive at all" and wants "a menu on one side and then the plane on the
other side", "the skins, the parts, the boosters, the trails", "you can see the stats in a way that works with our theme". You painted three pictures of it
and he said: **"yes, build it like the pictures"**. They are attached, in this order: guns, wings, skins. The fourth picture is the real showroom today.
So this is not a new design: build those pictures, from real pieces, in the same room. Nothing may look like a screen panel pasted into a room.

## What you build
In the showroom's room, seen from a closer camera:
1. **The parts board** at the right: a tall pegboard in a light wood frame, close to the camera, as painted. On it: the eight torn paper tabs in two rows (Guns, Body, Nose, Wings,
   Tail, Boost, Skins, Trails; the open one yellow with a red crayon underline), the parts in two columns on wooden pegs (I hang the REAL part models, or real little planes for skins,
   on your pegs; for trails you show a printed picture as a paper print hanging from the pegs), a torn paper card under each, the yellow crayon box round the one being tried,
   and at the bottom the paper slip that says what the part does, the buttons, and the page arrows with "1/8".
2. **The clipboard easel** at the lower left, as painted (your easel's own materials): the build's name with a pencil and a red crayon line, then the rows.
3. The turntable and the closed doors behind stay; the first page's pegboard with its hung planes, its tabs, its easel and the mechanic go away while this view is open.
4. The view's camera, for every screen shape below. Keep calm room for screen buttons I draw flat, as in the pictures: Back at the top left, the Paper count right of it, Undo and Fly
   at the bottom middle under the turntable. On a phone Back sits at the top right instead, so there the board's top right corner stays clear of the outer 300 x 130 of a
   1920 x 1080 sheet, or the board stands lower or further in: your call.

Mine, so leave them out: the plane, its float, its yellow outline, the plus circles and the little mouse tags on it, the hung models, taps, Back, Paper, Undo, Fly, all data.

## Where the pictures and the game differ, the game wins
- Names, numbers and prices are the ones I hand you. Names are up to 21 letters ("Rubber Band Repeater", "Cardboard Gunship", "Twin Bottle Rockets"), a build's name up to 20.
- A part you own goes on the plane when it is tapped, so there is no "Wear" button; the button there says "Take off". A part that is not yours needs TWO buttons side by side, Paper (yellow)
  and Robux (green, the game's Robux symbol, as `PaperUI.robuxButton` draws it), and the slip with what it does must be readable at the same time.
- Weight can have up to 10 boxes on the clipboard, up to 5 on a gun's card.

## The function shape (fixed, so my code can drive it)
```lua
local PartsBoard = {}
-- set: what HangarShowroom.build returned. origin, gui: the same ones it was given.
function PartsBoard.build(set, origin: CFrame, gui: Instance): View
return PartsBoard
```
`View` has:
- `open(on: boolean)`: this view's pieces appear and the first page's go; false puts everything back exactly. Starts closed. Instant (I do the camera's glide).
- `cameraFor(aspect: number, phone: boolean): (CFrame, number)`: as the showroom's.
- `perPage(phone: boolean): number`: 6 on a PC or tablet (two columns, three rows, as painted). On a phone fewer and bigger: 4.
- `hover: CFrame` and `heroSize: number`: where the plane floats and how big, as the showroom's (level; I turn it). Big, left of the middle, as painted. You may return a
  function `hoverFor(aspect, phone): (CFrame, number)` instead if a shape needs another place.
- `show(data)`: draws the whole board from data. I call it on every change, often several times a second: keep and change the pieces you have, never rebuild the page (rebuilt
  pictures blink). When `data.tab` or `data.page.n` changes the new cards may settle on their pegs with one small calm movement (under 0.25 s, no fly-outs, no bounce); otherwise nothing moves.
- `holds: { [number]: { cframe: CFrame, size: Vector3 } }`: after `show`, where card i's real part goes: its middle, facing the camera (LookVector out of the board toward the room, UpVector up the
  board), and the box it must fit (width, height, depth in studs). I scale each part to its box and pick its best angle.
- `spots: { [string]: { cframe: CFrame, size: Vector2 } }`: flat rectangles I turn into tap areas, as the showroom's: `Tab_<key>` for each tab, `Card1`.. (the part and its card together), `Prev`, `Next`,
  `Action1`..`Action3`, `Name`, `Pencil`, `Board` (all of the board), and each clipboard row by name. A spot that is not on show is nil.
- `step(t)`: called each frame; may be empty.

`data`:
```lua
{
  phone = false,
  tabs = { { key = "weapons", label = "Guns" }, ... }, tab = "weapons",     -- fewer than eight on a ready-made plane: only Skins and Trails
  cards = { -- up to perPage; missing ones hide with their pegs
    { name = "Staple Burst Gun",
      hit = 2, weight = 2,                 -- guns: red boxes of 5, purple boxes (as many as it weighs); nil on other parts
      line = "700 Paper",                  -- one short plain line ("+35% speed, 4 seconds", "700 Paper"); may be nil
      lock = "Level 6",                    -- padlock and words; may be nil
      slip = { text = "Bigger spot", tone = "blue" }, -- the small coloured paper; tone: blue, red, gold, common, rare, legendary, mythical, secret; may be nil
      tick = true,                         -- it is on the plane: the green tick
      trying = true,                       -- the yellow crayon box
      grey = true,                         -- not reachable yet: quieter paper
      mark = "left",                       -- the button that fires it: the little mouse with that side coloured; "left" / "right"; on phones a paper tag "FIRE" / "2" (mark = "fire" / "two"); may be nil
      print = { image = "rbxassetid://..", size = Vector2, offset = Vector2 } }, -- trails: the picture to hang as a paper print (ImageRectSize / Offset)
  },
  page = { n = 1, of = 8 },                -- arrows and count only when of > 1
  about = { text = "Quick bursts of three staples, fast and far.", small = "It kicks your aim up: pull down.", warn = false }, -- may be nil; small may be nil; up to about 110 letters together
  actions = { { text = "700 Paper", tone = "yellow" }, { robux = "99", tone = "green" } }, -- 0 to 3; { text = "Take off", tone = "red" }, { text = "Level 6", tone = "grey", lock = true }, { text = "Find in chests", tone = "yellow" }
  clip = {
    title = "Loadout 1", pencil = true,
    rows = { { name = "Health", text = "126", change = 6, filled = 2, cells = 5, warn = false }, ... }, -- change: green "+6" or red "-8" after the number; nil for none. 1 to 6 rows: fewer rows are written bigger (phones)
    look = { tier = "Rare", tone = "rare", name = "Lava", line = "Looks only. Your stats stay the same." }, -- instead of rows, on Skins and Trails
    goals = { title = "4 of 8 done", rows = { { text = "Win 5 matches", done = true }, ... } }, -- instead of rows, for the hidden Secret skin; up to 8 rows
  },
}
```

## Materials
The game's own: `PaperUI.font`, `TornPaper.dress`, `UIAssets` pictures, the showroom's wood, pegboard, pins and paper. No uploads. Every part anchored, `CanCollide`, `CanQuery`, `CanTouch` off.
Budget about 250 parts. Words dark ink on cream, white with the dark edge on coloured buttons as the game's buttons are. Torn on every side; no two neighbours alike; every word well inside the paper you can see;
nothing floating; no sticky notes, no cardboard tabs, no ruled notebook slips. The crayon box must not cover the words. Light: the part models and the cards are clearly lit, no glare on cream.

## Sizes that must hold (measure on the pictures)
- 16:9 at 1536 x 864: as painted; the smallest words ("Hit", "Weight") at least 11 px tall capitals.
- Phone, 19.5:9, seen on a real screen 844 x 390 points: tabs, cards, arrows and buttons at least 44 points tall to tap, names at least 12 points, no word under 10 points. Two columns, two rows. Leave out the words
  "Hit" and "Weight" there if they can't be that big, and let the boxes speak.
- Also good at 4:3 and 2.4:1. The plane (I float it at `heroSize`, any way it is turned) must not go behind the board or over the clipboard.

## Looking
`python .planning/hangar-rebuild/build/look.py OUT.png "{ options }"` copies your two files into Studio's editor, builds the room and your view at `CFrame.new(0, 3000, 0)` with real sample parts, and saves the
picture cut to the asked shape. Options: `kind = "guns" | "buygun" | "wings" | "boost" | "skins" | "trails" | "secret" | "presets"`, `aspect = 19.5 / 9`, `phone = true`, `front = true` (the first page, to prove it did not change).
`look.py --shot OUT.png X Y Z AX AY AZ` is a free camera; `look.py --clean` takes it all out. Editor only: no Play, no save, no other window, no computer control.

## Hand in (this folder)
`NOTES.md` (part count, camera per shape, letter heights in px at 1536 x 864 and points on the phone, what you changed in HangarShowroom, anything you could not do), and pictures from `look.py`: `guns.png`, `buygun.png`, `wings.png`,
`boost.png`, `skins.png`, `trails.png`, `secret.png`, `presets.png`, `phone-guns.png`, `phone-buygun.png`, `phone-wings.png`, `phone-skins.png`, `tablet-guns.png`, `wide-guns.png`, `front.png`.
Lay `guns.png`, `wings.png` and `skins.png` beside the painted ones and fix what differs before you hand in. Then `look.py --clean`.
If something in this order is wrong or missing, say so at the top of `NOTES.md` and make your best call.
