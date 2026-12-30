-- Three finished small maps for the 0.5 event's duels (Alan 2026-12-30: "We're saving those for an event"). To use them, put these entries back
-- into src/shared/SmallMaps.luau, whose notes say what each word means, and a button beside Fan Circle's in src/client/DevTools.luau.
return {
 townSquare={name="Town Square",rug={-400,-300,400,300},ceiling=540,train=-278,fans={{227,-126},{-212,221}},
  keep={"bell-tower","gateway-towers","book-apartments","notebook-tower","pencil-pillar-tower","tissue-box-tower","juice-carton-tower"},
  desks={{-1,235},{1,-141}},
  hang={{"Jupiter",-323,52,0,410},{"Earth",-9,183,0,325},{"saturn",398,-175,0,409},{"cardboard-tube",-112,-218,90,410},{"cardboard-tube",393,57,90,411},
   {"cardboard-tube",172,184,90,423},{"StarMobile",-340,-190},{"PaperCrane1",60,-270,40},{"PaperCrane1",330,250,200},{"paper-chain",-40,280,0}}},
 riverRun={name="River Run",rug={-600,100,600,600},edge=160,ceiling=520,train=450,fans={{-203,237}},
  keep={"gateway-towers","monorail-station-south","sticky-note-tower","log-cabin-tower","pencil-case-bridge"},
  move={{"brick-water-tower",192,152,0},{"jenga-tower",489,509,1},{"book-stack-spire",-500,553,3},{"stacking-cup-tower",324,533,1},
   {"pencil-pillar-tower",-494,370,1},{"tape-roll-tower",196,272,0}},
  desks={{-1,115},{-1,469},{1,176},{1,585}},
  hang={{"Jupiter",321,119,0,218},{"Jupiter",-363,171,0,279},{"Earth",513,314,0,387},{"saturn",401,506,0,422},{"saturn",116,295,0,405},{"cardboard-tube",-79,399,90,227},
   {"cardboard-tube",-142,560,90,286},{"cardboard-tube",-388,348,90,384},{"cardboard-tube",344,337,90,257},{"StarMobile",60,520},{"paper-chain",-40,150,0},
   {"StarMobile",-420,520}}},
 theGates={name="The Gates",rug={100,-600,1000,-100},edge=160,ceiling=520,train=-320,fans={{622,-500}},
  keep={"block-arch","ruler-stilt-tower","porthole-book-tower","clock-tower","sharpener-tower"},
  move={{"monorail-station-north",753,-320,0},{"brick-water-tower",305,-168,1},{"juice-carton-tower",741,-530,1},
   {"tissue-box-tower",212,-393,3},{"book-stack-spire",179,-230,2},{"tape-roll-tower",848,-145,0}},
  desks={{-1,-475},{-1,-125},{1,-579},{1,-225}},
  hang={{"Jupiter",211,-309,0,392},{"Jupiter",459,-575,0,218},{"Earth",298,-511,0,401},{"saturn",619,-370,0,218},{"saturn",690,-210,0,430},{"cardboard-tube",419,-367,90,227},
   {"cardboard-tube",971,-338,90,392},{"cardboard-tube",786,-401,90,273},{"cardboard-tube",422,-195,90,333}}},
}
