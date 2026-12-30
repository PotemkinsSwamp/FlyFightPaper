-- The small maps (lessons first, duels later; Alan 2026-12-30, docs/decisions/2026-12-29-no-planes-fighting-while-away.md), cut from the real
-- town along its rug's 100-stud tiles, so every picture in them is one the game already has. server/SmallTown puts one up.
-- All places are the town's own (studs; x to the right, z down on the drawing, .planning/mini-town/four.jpg):
-- `rug`: the piece of the rug, left, top, right, bottom · `keep`: the buildings that stay (whole ones; the rest go) · `swap`: a tile laid from
-- another one, by their left top corners · `move`: buildings from elsewhere in the town, by the place of their middle · `trees`: over the beige plots left empty · `train`: the monorail, straight from wall to wall at this z
-- · `desks`: side (-1 left, 1 right), z, and studs further out than usual · `ceiling`: its height (the classroom's is 620).
-- · `hang`: what hangs from the ceiling: its name, x, z, turn in degrees and, for one hung lower, the height of its middle.
-- Whoever leaves one hangar must not see the way out of the other (Alan 2026-12-30: "that allows me to just shoot immediately once the shield
-- bubble disappears"): tall buildings stand between the desks, hanging things above the roofs. Measured with .planning/mini-town/sight.lua.
return {
 fanCircle={name="Fan Circle",rug={-1000,-400,-100,400},ceiling=520,train=-335,
  keep={"stapler-offices","tape-roll-tower","cereal-box-tower","ring-binder-tower","pencil-case-bridge","book-apartments","juice-carton-tower"},
  move={{"pencil-pillar-tower",-869,-75},{"tissue-box-tower",-870,98}},
  swap={{to={-900,-400},from={300,-400}},{to={-800,-400},from={300,-400}}},
  trees={{-885,-380},{-690,-378}},
  -- (both desks look at tall buildings, and the fan is beside the line between them)
  desks={{-1,-145},{1,-145,60}},
  hang={{"Jupiter",-385,-150,0,325},{"Earth",-790,60},{"saturn",-400,30,30},{"cardboard-tube",-885,-150,90},{"cardboard-tube",-400,215,0},
   {"ceiling-ring",-750,-140,0},{"ceiling-ring",-640,-140,0},{"ceiling-ring",-240,-130,0},{"StarMobile",-850,250},{"PlanetChimes",-560,-330},
   {"paper-chain",-690,210,20},{"paper-chain",-230,0,90},{"PaperCrane1",-950,-40,40},{"PaperCrane1",-200,250,200},{"PaperCrane1",-600,310,110}}},
}
