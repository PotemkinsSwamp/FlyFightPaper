#!/bin/sh
# Usage: sh go.sh <brief> <close-ups...>  (runs one Codex picture job with sheet.png first; log <brief>-log.txt)
cd /d/FlyFightPaper/.planning/daily-gift/build || exit 1
b=$1; shift; args="-i refs/sheet.png"; for r in "$@"; do args="$args -i refs/$r.png"; done
codex exec -s workspace-write - $args < "$b.txt" > "$b-log.txt" 2>&1; echo "exit $?" >> "$b-log.txt"
