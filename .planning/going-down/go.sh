#!/bin/sh
cd /d/FlyFightPaper-upgrades/.planning/going-down || exit 1
codex exec -s workspace-write - -i refs/style.png < "$1.txt" > "$1-log.txt" 2>&1; echo "exit $?" >> "$1-log.txt"
