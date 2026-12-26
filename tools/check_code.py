"""Finds likely bugs in Luau code with luau-analyze (part of the official Luau download, no install of its own).

    python tools/check_code.py [files or folders]     (default: src)
    python tools/check_code.py --staged               only the Luau files in the commit being made (.githooks/pre-commit)

luau-analyze doesn't know Roblox's own names, so nearly all it says is noise. Only the kinds below are shown: none of
them was wrong on our code when this was made (2026-12-26). Exit 1 when something new is found.
"""
import os, re, shutil, subprocess, sys
from pathlib import Path

KINDS = {"SyntaxError", "UnbalancedAssignment", "UninitializedLocal", "DuplicateLocal", "DuplicateFunction", "UnreachableCode",
         "FormatString", "TableLiteral", "MisleadingAndOr", "ComparisonPrecedence", "PlaceholderRead"}
# Found and waiting on the backlog (docs/plan/BETA-ROADMAP.md, row 30): shown, but they don't stop a commit. Take a line out when it is mended.
KNOWN = {
    "local _, goalSeen = goalAt and camera:WorldToViewportPoint(goalAt)",
    "zoneArrow.Visible = flying and goalAt ~= nil and not goalSeen and not zoneMoveArrow.Visible",
    "local ok,reason=loadout and self.catalog:validateLoadout(loadout,nil,1000000000)",
    'if not ok then self:message(player,reason=="two weapon types per plane"',
}


def main(args):
    exe = shutil.which("luau-analyze") or str(Path(os.environ.get("LOCALAPPDATA", "")) / "Luau/luau-analyze.exe")
    if not Path(exe).exists():
        print("code check skipped: luau-analyze not found (official download: github.com/luau-lang/luau/releases)")
        return 0
    if "--staged" in args:
        names = subprocess.run(["git", "diff", "--cached", "--name-only", "--diff-filter=ACMR", "--", "*.luau"], capture_output=True, text=True, check=True).stdout.split("\n")
        files = [n for n in names if n and Path(n).exists()]
    else:
        files = []
        for a in args or ["src"]:
            if not Path(a).exists():
                print("code check: no such file or folder:", a)
                return 2
            files += [str(f) for f in sorted(Path(a).rglob("*.luau"))] if Path(a).is_dir() else [a]
    files = [f for f in files if "Packages" not in Path(f).parts]  # other people's code
    new = known = 0
    for i in range(0, len(files), 60):  # (Windows' limit on a command's length)
        run = subprocess.run([exe, *files[i:i + 60]], capture_output=True, text=True, encoding="utf-8", errors="replace")
        for line in (run.stdout + run.stderr).splitlines():
            m = re.match(r"(.+)\((\d+),\d+\): (\w+): (.*)", line)
            if not m or m[3] not in KINDS:
                continue
            code = Path(m[1]).read_text(encoding="utf-8", errors="replace").splitlines()[int(m[2]) - 1].strip()
            old = any(code.startswith(k) for k in KNOWN)
            known, new = known + old, new + (not old)
            print(f"{'known' if old else 'NEW'}  {m[1]}:{m[2]}  {m[3]}: {m[4]}\n       {code[:160]}")
    print(f"code check: {len(files)} files, {new} new, {known} known")
    return 1 if new else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
