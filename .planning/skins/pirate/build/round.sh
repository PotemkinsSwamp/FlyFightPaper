#!/bin/sh
# Pirate: one build round, start to close-ups.   sh .planning/skins/pirate/build/round.sh ROUND [only map numbers...]
# (run from the repo root; Blender in the background only)
set -e
B=.planning/skins/pirate/build; M=.planning/skins/pirate/measure/piece-map.json; T=.claude/skills/concept-to-blender; R=$B/$1
python $B/make_spec.py "$@" | tail -1
python tools/art/sheet_model.py $R/spec.json 2>&1 | grep -E "^triangles|Traceback|Error" || true
echo "--- count:"; python $T/sheet_tools.py map $M $R/spec.json | tail -n +2
echo "--- numbers:"; python $T/sheet_tools.py numbers $M $R/mesh.npz
python $T/match_views.py $M $R 2>&1 | grep -E "close-|check|Traceback|Error" || true
