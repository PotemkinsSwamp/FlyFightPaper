-- The small maps (lessons first, duels later; Alan 2026-12-30, docs/decisions/2026-12-29-no-planes-fighting-while-away.md), cut from the real
-- town along its rug's 100-stud tiles, so every picture in them is one the game already has. server/SmallTown puts one up.
-- All places are the town's own (studs; x to the right, z down on the drawing, .planning/mini-town/four.jpg):
-- `rug`: the piece of the rug, left, top, right, bottom · `keep`: the buildings that stay (whole ones; the rest go) · `swap`: a tile laid from
-- another one, by their left top corners · `trees`: over the beige plots left empty · `train`: the monorail, straight from wall to wall at this z
-- · `desks`: side (-1 left, 1 right), z, and studs further out than usual · `ceiling`: its height (the classroom's is 620).
return {
 fanCircle={name="Fan Circle",rug={-1000,-400,-300,400},ceiling=450,train=-320,
  keep={"stapler-offices","tape-roll-tower","cereal-box-tower","ring-binder-tower","sweet-shop","scissors-gate-house","pencil-case-bridge"},
  swap={{to={-900,-400},from={300,-400}},{to={-800,-400},from={300,-400}}},
  trees={{-316,-200},{-317,-172},{-314,-140},{-317,-108},{-315,-74},{-885,-380},{-690,-378}},
  -- (the fan isn't in the middle of this piece of rug: the right desk stands further out, so both are as far from it)
  desks={{-1,0},{1,0,100}}},
}
