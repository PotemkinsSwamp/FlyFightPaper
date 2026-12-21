# 2026-12-21 A playtester's notes: things that hang from nothing, and "toy car" for boats and the train

Passed on by Alan.

## What they saw
- "All of the paper cranes and a lot of the planets on the ceiling aren't connected properly." Alan: "This is true. A lot of
  them are just floating."
- Crashing into the rowing boats, plastic boats and monorail cars gives the "crashing into cars" message. Alan: "Not
  everything needs, like, a custom message ... There could be a catch-all message ... that doesn't point something out
  specifically."

## What was found
- Strings had been cut to the top of the box round each thing. A crane's box reaches its wing tips, so all five strings ended
  29 studs above the cranes' backs; Jupiter's 3. Two of the three big planet mobiles hung on hooks 60 and 80 studs under the
  ceiling, and the five planets by the clock on rods 15 to 31 short of it. The rest (tubes, rings, stars, Saturn, Earth) hold.
- A crash finds its words by searching the hit part's name. "Toy car" also took "rowing" and "tugboat", and the train's cars
  are named car-1 to car-3.

## What changed (in First Fold; live with Alan's next publish)
- Every string, rod and hook reaches what it holds and the ceiling, in First Fold and in
  `assets/models/classroom-decor.rbxmx`.
- **The strings are fishing wire** (Alan, on seeing the picture: "I don't want that thick black line there in the game. Make it
  white ... like fishing wire ... hardly noticeable"): every string, rod and rope up there is thin and white
  ([seen in Play](../../.planning/ceiling-strings-fishing-wire.jpg)). They had been black in the game before too: the cloth
  material draws a thin cream string dark. Planes fly through all of them now; the clock planets' thick rods and the big
  planets' wires used to be solid. The planet mobile's loose hooks are gone.
- **What has no words of its own gets a line that names nothing** ("You didn't see that coming"; `Lines.ways.bump`). The
  train says monorail, trucks say truck.
- A pattern now counts only where a word starts: "rowing" holds "wing" and had become the schoolyard, as "street" held "tree"
  the day before. Every name in the room compared, old words against new.

Back to [playtests](README.md)
