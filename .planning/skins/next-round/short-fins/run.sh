#!/bin/sh
# Five Codex picture jobs side by side, one short-fin concept each. Pictures are collected by hand afterwards from
# ~/.codex/generated_images/<session id>/ (the session id is at the top of each log.txt): sh collect.sh
cd "$(dirname "$0")"
for id in ${*:-ufo crystal-jet pixel-invader phantom boombox}; do
  (cd "$id" && codex exec -s workspace-write - -i design.png -i our-plane.png < prompt.txt > log.txt 2>&1; echo "$id exit $?") &
done
wait
