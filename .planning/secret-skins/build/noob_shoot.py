"""Pictures and a short film of the rider test scene in Studio's Edit, through Studio's own MCP (one connection).
  python noob_shoot.py STUDIO_ID OUT_FOLDER"""
import base64, json, os, subprocess, sys, threading, time
from pathlib import Path

studio, out = sys.argv[1], Path(sys.argv[2]); out.mkdir(parents=True, exist_ok=True)
here = Path(__file__).resolve().parent
proxy = subprocess.Popen(["python", "studio_mcp_proxy.py", "cmd", "/c", r".\mcp.bat"], cwd=os.path.expandvars(r"%LOCALAPPDATA%\Roblox"),
                         stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
replies, count = {}, [0]


def reader():
    for line in proxy.stdout:
        try:
            m = json.loads(line)
            if "id" in m: replies[m["id"]] = m
        except Exception: pass


threading.Thread(target=reader, daemon=True).start()


def send(m): proxy.stdin.write((json.dumps(m) + "\n").encode()); proxy.stdin.flush()


def call(method, params, timeout=120):
    count[0] += 1; i = count[0]; send({"jsonrpc": "2.0", "id": i, "method": method, "params": params}); start = time.time()
    while i not in replies:
        if time.time() - start > timeout: raise SystemExit("timeout " + method)
        time.sleep(0.02)
    r = replies.pop(i)
    if "error" in r: raise SystemExit(json.dumps(r["error"])[:600])
    return r["result"]


def luau(code):
    c = call("tools/call", {"name": "execute_luau", "arguments": {"studio_id": studio, "code": code, "datamodel_type": "Edit"}}).get("content", [])
    return "".join(x.get("text", "") for x in c).strip()


def shot(name, eye, at):
    for _ in range(3):
        c = call("tools/call", {"name": "screen_capture", "arguments": {"studio_id": studio, "capture_id": name, "camera_position": eye, "look_at_position": at}}).get("content", [])
        for x in c:
            if x.get("type") == "image": (out / (name + ".jpg")).write_bytes(base64.b64decode(x["data"])); return True
        time.sleep(1)
    print("no picture", name, json.dumps(c)[:200]); return False


call("initialize", {"protocolVersion": "2025-11-25", "capabilities": {}, "clientInfo": {"name": "c", "version": "1"}}, 20)
send({"jsonrpc": "2.0", "method": "notifications/initialized"})
print(luau((here / "noob_look.lua").read_text(encoding="utf-8")))
H, S = -7, 7                                            # the hanging craft's x, the sitting craft's x (y 3000)
stills = {"hang-side": ([H + 3.0, 3001.7, 5.4], [H, 3000.45, 2.5]), "hang-chase": ([H + 0.6, 3002.2, 8.2], [H, 3000.4, 2.2]),
          "hang-front": ([H + 3.2, 3001.6, -1.2], [H, 3000.4, 2.3]),
          "sit-chase": ([S + 0.6, 3002.2, 8.2], [S, 3000.6, 2.4]), "sit-side": ([S + 3.0, 3001.7, 5.4], [S, 3000.6, 2.6]),
          "sit-far": ([S, 3004.5, 16], [S, 3000.5, 0])}
for name, (eye, at) in stills.items(): shot(name, eye, at)
if "--film" in sys.argv:
    # hanging on and flapping, up and round, waving, back down, flapping: 24 pictures a second of his time
    fps, UP, DOWN = 24, 0.9, 0.75
    def blend(t): return 0 if t < 2.5 else min(1, (t - 2.5) / UP) if t < 5.8 else max(0, 1 - (t - 5.8) / DOWN)
    for i in range(int(8.2 * fps)):
        t = i / fps
        luau(f"local L = _G.NoobLook L.Rider.show(L.riders[2], {blend(t):.4f}, {t:.4f}) return 'ok'")
        shot(f"film-{i:03d}", [S + 3.3, 3002.0, 7.0], [S, 3000.6, 2.7])
proxy.kill()
