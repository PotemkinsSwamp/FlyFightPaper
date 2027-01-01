-- The small maps (Fan Circle is the Crash Course's too; Town Square and Fan Circle are the duels' for one against one, River Run and The Gates for two against two: server/DuelService): pieces of the real classroom town, cut along its rug's 100-stud tiles, and everything in
-- them copied from the classroom when somebody goes in (server/SmallTown), so no uploads and nothing extra in the place file. Places are the real
-- town's, x and z in studs (docs/world/small-maps.md).
-- · `rug`: the piece of the rug, left, top, right, bottom · `edge`: studs from it to the walls beside the town · `keep`: the buildings that stay
-- (whole ones; the rest go) · `swap`: a tile laid from another one, by their left top corners · `move`: buildings put elsewhere, by the place of
-- their middle and their quarter turns · `fans`: floor fans on empty plots · `trees`: over the beige plots left empty · `train`: the monorail,
-- straight from wall to wall at this z · `desks`: side (-1 left, 1 right), z, and studs further out than usual · `ceiling`: its height (the
-- classroom's is 620) · `hang`: what hangs from it: its name, x, z, turn in degrees and, for one hung lower, the height of its middle.
-- `course`: the Crash Course's flight (x, height, z; clear air, looked up on the built map): where it starts and what it faces, then the red
-- plane's way from the fan round the river side toward the left hangar, and from its last point round again from `again`.
-- · `roof`: where a duel's winners stand (client/DuelRoof): x, z and height of the tallest flat roof; the
-- side the camera holds on and how far round it climbs, in degrees (looked at on the built maps: a full view behind them, nothing in the way).
-- Whoever leaves one hangar must not see the way out of the other (Alan 2026-12-30: "that allows me to just shoot immediately once the shield
-- bubble disappears"): tall buildings stand between the desks, hanging things above the roofs. The places of the desks, the moved buildings and the
-- planets and tubes come from .planning/mini-town/search.py; measured on the built maps with sight.lua there.
return {
 fanCircle={name="Fan Circle",roof={-868,-74,326.4,300,130},rug={-1000,-400,-100,400},ceiling=520,train=-335,
  keep={"stapler-offices","tape-roll-tower","cereal-box-tower","ring-binder-tower","pencil-case-bridge","book-apartments","juice-carton-tower"},
  move={{"pencil-pillar-tower",-869,-75},{"tissue-box-tower",-870,98}},
  swap={{to={-900,-400},from={300,-400}},{to={-800,-400},from={300,-400}}},
  trees={{-885,-380},{-690,-378}},
  desks={{-1,-145},{1,20,60}}, -- (the right one looks down the gap beside the books: at -145 they stood 250 studs ahead, Alan 2027-01-01)
  hang={{"Jupiter",-227,27,0,388},{"Earth",-675,-135,0,370},{"saturn",-631,129,0,408},{"cardboard-tube",-407,-283,90,294},{"cardboard-tube",-825,-231,90,284},
   {"cardboard-tube",-411,-13,90,265},{"StarMobile",-850,250},{"PaperCrane1",-950,-40,40},{"PaperCrane1",-200,250,200},{"PaperCrane1",-600,310,110}},
  course={start={-40,260,300},facing={-1000,260,300},again=3,
   over={{-1010,230,0},{-1000,330,120},{-750,340,120},{-600,330,20},{-470,330,100},{-1030,200,-60}}, -- (more clear air, for the line that shows the way)
   away={{-430,300,60},{-390,290,210},{-480,280,350},{-760,260,370},{-980,250,330},{-900,290,200},{-480,290,200}}}},
 townSquare={name="Town Square",roof={78,-186,326.4,345,-100},rug={-400,-300,400,300},ceiling=540,train=-278,fans={{227,-126},{-212,221}},
  keep={"bell-tower","gateway-towers","book-apartments","notebook-tower","pencil-pillar-tower","tissue-box-tower","juice-carton-tower"},
  desks={{-1,235},{1,-141}},
  hang={{"Jupiter",-323,52,0,410},{"Earth",-9,183,0,325},{"saturn",398,-175,0,409},{"cardboard-tube",-112,-218,90,410},{"cardboard-tube",393,57,90,411},
   {"cardboard-tube",172,184,90,423},{"StarMobile",-340,-190},{"PaperCrane1",60,-270,40},{"PaperCrane1",330,250,200},{"paper-chain",-40,280,0}}},
 riverRun={name="River Run",roof={-497,368,326.4,240,130},rug={-600,100,600,600},edge=160,ceiling=520,train=450,fans={{-203,237}},
  keep={"gateway-towers","monorail-station-south","sticky-note-tower","log-cabin-tower","pencil-case-bridge"},
  move={{"brick-water-tower",192,152,0},{"jenga-tower",489,509,1},{"book-stack-spire",-500,553,3},{"stacking-cup-tower",324,533,1},
   {"pencil-pillar-tower",-494,370,1},{"tape-roll-tower",196,272,0}},
  desks={{-1,115},{-1,469},{1,176},{1,585}},
  hang={{"Jupiter",321,119,0,218},{"Jupiter",-363,171,0,279},{"Earth",513,314,0,387},{"saturn",401,506,0,422},{"saturn",116,295,0,405},{"cardboard-tube",-79,399,90,227},
   {"cardboard-tube",-142,560,90,286},{"cardboard-tube",-388,348,90,384},{"cardboard-tube",344,337,90,257},{"StarMobile",60,520},{"paper-chain",-40,150,0},
   {"StarMobile",-420,520}}},
 theGates={name="The Gates",roof={636,-198,330.6,150,130},rug={100,-600,1000,-100},edge=160,ceiling=520,train=-320,fans={{622,-500}},
  keep={"block-arch","ruler-stilt-tower","porthole-book-tower","clock-tower","sharpener-tower"},
  move={{"monorail-station-north",753,-320,0},{"brick-water-tower",305,-168,1},{"juice-carton-tower",741,-530,1},
   {"tissue-box-tower",212,-393,3},{"book-stack-spire",179,-230,2},{"tape-roll-tower",848,-145,0}},
  desks={{-1,-475},{-1,-125},{1,-579},{1,-225}},
  hang={{"Jupiter",211,-309,0,392},{"Jupiter",459,-575,0,218},{"Earth",298,-511,0,401},{"saturn",619,-370,0,218},{"saturn",690,-210,0,430},{"cardboard-tube",419,-367,90,227},
   {"cardboard-tube",971,-338,90,392},{"cardboard-tube",786,-401,90,273},{"cardboard-tube",422,-195,90,333}}},
}
