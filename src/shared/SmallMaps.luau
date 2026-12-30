-- The small maps (the Crash Course's, Fan Circle; the three for duels wait in .planning/mini-town/duel-maps.luau): pieces of the real classroom town, cut along its rug's 100-stud tiles, and everything in
-- them copied from the classroom when somebody goes in (server/SmallTown), so no uploads and nothing extra in the place file. Places are the real
-- town's, x and z in studs (docs/world/small-maps.md).
-- · `rug`: the piece of the rug, left, top, right, bottom · `edge`: studs from it to the walls beside the town · `keep`: the buildings that stay
-- (whole ones; the rest go) · `swap`: a tile laid from another one, by their left top corners · `move`: buildings put elsewhere, by the place of
-- their middle and their quarter turns · `fans`: floor fans on empty plots · `trees`: over the beige plots left empty · `train`: the monorail,
-- straight from wall to wall at this z · `desks`: side (-1 left, 1 right), z, and studs further out than usual · `ceiling`: its height (the
-- classroom's is 620) · `hang`: what hangs from it: its name, x, z, turn in degrees and, for one hung lower, the height of its middle.
-- `course`: the Crash Course's flight (x, height, z; clear air, looked up on the built map): where it starts and what it faces, then the red
-- plane's way from the fan round the river side toward the left hangar, and from its last point round again from `again`.
-- Whoever leaves one hangar must not see the way out of the other (Alan 2026-12-30: "that allows me to just shoot immediately once the shield
-- bubble disappears"): tall buildings stand between the desks, hanging things above the roofs. The places of the desks, the moved buildings and the
-- planets and tubes come from .planning/mini-town/search.py; measured on the built maps with sight.lua there.
return {
 fanCircle={name="Fan Circle",rug={-1000,-400,-100,400},ceiling=520,train=-335,
  keep={"stapler-offices","tape-roll-tower","cereal-box-tower","ring-binder-tower","pencil-case-bridge","book-apartments","juice-carton-tower"},
  move={{"pencil-pillar-tower",-869,-75},{"tissue-box-tower",-870,98}},
  swap={{to={-900,-400},from={300,-400}},{to={-800,-400},from={300,-400}}},
  trees={{-885,-380},{-690,-378}},
  desks={{-1,-145},{1,-145,60}},
  hang={{"Jupiter",-227,27,0,388},{"Earth",-675,-135,0,370},{"saturn",-631,129,0,408},{"cardboard-tube",-407,-283,90,294},{"cardboard-tube",-825,-231,90,284},
   {"cardboard-tube",-411,-13,90,265},{"StarMobile",-850,250},{"PaperCrane1",-950,-40,40},{"PaperCrane1",-200,250,200},{"PaperCrane1",-600,310,110}},
  course={start={-40,260,300},facing={-1000,260,300},again=3,
   over={{-1010,230,0},{-1000,330,120},{-750,340,120},{-600,330,20},{-470,330,100},{-1030,200,-60}}, -- (more clear air, for the line that shows the way)
   away={{-430,300,60},{-390,290,210},{-480,280,350},{-760,260,370},{-980,250,330},{-900,290,200},{-480,290,200}}}},
}
