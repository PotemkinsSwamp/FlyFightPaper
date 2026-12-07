#!/bin/bash
# Six Codex picture jobs side by side, one model sheet each. Pictures are collected by hand afterwards from
# ~/.codex/generated_images/<session id>/ (the session id is at the top of each log.txt).
cd "$(dirname "$0")"
for id in ufo crystal-jet pixel-invader phantom golden-scarab boombox; do
  (cd "$id" && codex exec -s workspace-write - -i design.png -i shark-jet-a4.png < prompt.txt > log.txt 2>&1; echo "$id exit $?") &
done
wait
