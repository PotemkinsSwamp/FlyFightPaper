# After an edit to a client screen file: remind Claude of the design-theory skill (Alan 2026-12-05, "you continuously
# break my design rules"). Reminder only, never blocks.
import json, sys

try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)
path = str((data.get("tool_input") or {}).get("file_path", "")).replace("\\", "/")
if "/src/client/" in path and path.endswith(".luau"):
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext":
        "You changed a client screen file. Before Alan sees it: load the design-theory skill (if not loaded this task) "
        "and run its checklist on a real screenshot, house rules included: no loose words (every line on its own paper), "
        "torn edges, matching lettering, paper fits content, nothing overlaps."}}))
